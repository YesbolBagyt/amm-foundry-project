// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {TokenA} from "../src/TokenA.sol";
import {TokenB} from "../src/TokenB.sol";
import {AMM} from "../src/AMM.sol";

contract AMMTest is Test {
    TokenA tokenA;
    TokenB tokenB;
    AMM amm;

    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        tokenA = new TokenA();
        tokenB = new TokenB();
        amm = new AMM(address(tokenA), address(tokenB));

        tokenA.mint(alice, 10_000 ether);
        tokenB.mint(alice, 10_000 ether);

        tokenA.mint(bob, 10_000 ether);
        tokenB.mint(bob, 10_000 ether);

        vm.startPrank(alice);
        tokenA.approve(address(amm), type(uint256).max);
        tokenB.approve(address(amm), type(uint256).max);
        vm.stopPrank();

        vm.startPrank(bob);
        tokenA.approve(address(amm), type(uint256).max);
        tokenB.approve(address(amm), type(uint256).max);
        vm.stopPrank();
    }

    function testAddLiquidity_FirstProvider() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        assertEq(amm.reserveA(), 1000 ether);
        assertEq(amm.reserveB(), 1000 ether);
    }

    function testAddLiquidity_SecondProvider() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        vm.prank(bob);
        amm.addLiquidity(500 ether, 500 ether);

        assertEq(amm.reserveA(), 1500 ether);
        assertEq(amm.reserveB(), 1500 ether);
    }

    function testRemoveLiquidityPartial() public {
        vm.startPrank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);
        uint256 lp = amm.lpToken().balanceOf(alice);
        amm.removeLiquidity(lp / 2);
        vm.stopPrank();

        assertEq(amm.reserveA(), 500 ether);
        assertEq(amm.reserveB(), 500 ether);
    }

    function testRemoveLiquidityFull() public {
        vm.startPrank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);
        uint256 lp = amm.lpToken().balanceOf(alice);
        amm.removeLiquidity(lp);
        vm.stopPrank();

        assertEq(amm.reserveA(), 0);
        assertEq(amm.reserveB(), 0);
    }

    function testSwapAForB() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        vm.prank(bob);
        uint256 out = amm.swap(address(tokenA), 100 ether, 1);

        assertGt(out, 0);
    }

    function testSwapBForA() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        vm.prank(bob);
        uint256 out = amm.swap(address(tokenB), 100 ether, 1);

        assertGt(out, 0);
    }

    function testSlippageProtectionReverts() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        vm.prank(bob);
        vm.expectRevert();
        amm.swap(address(tokenA), 100 ether, 1000 ether);
    }

    function testZeroLiquidityReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        amm.addLiquidity(0, 100 ether);
    }

    function testZeroSwapReverts() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        vm.prank(bob);
        vm.expectRevert();
        amm.swap(address(tokenA), 0, 1);
    }

    function testInvalidTokenReverts() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        vm.prank(bob);
        vm.expectRevert();
        amm.swap(address(0x999), 100 ether, 1);
    }

    function testGetAmountOutWorks() public view {
        uint256 out = amm.getAmountOut(100 ether, 1000 ether, 1000 ether);
        assertGt(out, 0);
    }

    function testKRoughlyPreservedAfterSwap() public {
        vm.prank(alice);
        amm.addLiquidity(1000 ether, 1000 ether);

        uint256 kBefore = amm.reserveA() * amm.reserveB();

        vm.prank(bob);
        amm.swap(address(tokenA), 100 ether, 1);

        uint256 kAfter = amm.reserveA() * amm.reserveB();
        assertGe(kAfter, kBefore);
    }

    function testLargeSwap() public {
        vm.prank(alice);
        amm.addLiquidity(5000 ether, 5000 ether);

        vm.prank(bob);
        uint256 out = amm.swap(address(tokenA), 2000 ether, 1);

        assertGt(out, 0);
    }

    function testRemoveZeroLiquidityReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        amm.removeLiquidity(0);
    }

    function testFuzzSwap(uint256 amountIn) public {
    vm.prank(alice);
    amm.addLiquidity(5000 ether, 5000 ether);

    amountIn = bound(amountIn, 1 ether, 1000 ether);

    vm.prank(bob);
    uint256 out = amm.swap(address(tokenA), amountIn, 1);

    assertGt(out, 0);
}
}