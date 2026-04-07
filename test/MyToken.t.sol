// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken token;

    address alice = address(0x1);
    address bob = address(0x2);
    address charlie = address(0x3);

    function setUp() public {
        token = new MyToken();
        token.mint(alice, 1000 ether);
    }

    function testMint() public {
        token.mint(bob, 500 ether);
        assertEq(token.balanceOf(bob), 500 ether);
    }

    function testTransfer() public {
        vm.prank(alice);
        token.transfer(bob, 100 ether);
        assertEq(token.balanceOf(bob), 100 ether);
        assertEq(token.balanceOf(alice), 900 ether);
    }

    function testApprove() public {
        vm.prank(alice);
        token.approve(bob, 200 ether);
        assertEq(token.allowance(alice, bob), 200 ether);
    }

    function testTransferFrom() public {
        vm.startPrank(alice);
        token.approve(bob, 200 ether);
        vm.stopPrank();

        vm.prank(bob);
        token.transferFrom(alice, charlie, 150 ether);

        assertEq(token.balanceOf(charlie), 150 ether);
        assertEq(token.balanceOf(alice), 850 ether);
    }

    function testTransferToSelf() public {
        vm.prank(alice);
        token.transfer(alice, 50 ether);
        assertEq(token.balanceOf(alice), 1000 ether);
    }

    function testTransferZeroAmount() public {
        vm.prank(alice);
        token.transfer(bob, 0);
        assertEq(token.balanceOf(bob), 0);
    }

    function testApproveZero() public {
        vm.prank(alice);
        token.approve(bob, 0);
        assertEq(token.allowance(alice, bob), 0);
    }

    function testTransferInsufficientBalanceReverts() public {
        vm.prank(bob);
        vm.expectRevert();
        token.transfer(alice, 1 ether);
    }

    function testTransferFromWithoutAllowanceReverts() public {
        vm.prank(bob);
        vm.expectRevert();
        token.transferFrom(alice, bob, 10 ether);
    }

    function testTransferFromExceedsAllowanceReverts() public {
        vm.startPrank(alice);
        token.approve(bob, 50 ether);
        vm.stopPrank();

        vm.prank(bob);
        vm.expectRevert();
        token.transferFrom(alice, bob, 100 ether);
    }
    function testFuzz_Transfer(address to, uint256 amount) public {
    vm.assume(to != address(0));
    vm.assume(to != alice);
    vm.assume(amount <= 1000 ether);

    vm.prank(alice);
    token.transfer(to, amount);

    assertEq(token.balanceOf(to), amount);
    assertEq(token.balanceOf(alice), 1000 ether - amount);
}
}