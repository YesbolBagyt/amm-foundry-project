// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {StdInvariant} from "forge-std/StdInvariant.sol";
import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract Handler is Test {
    MyToken public token;

    address public alice = address(0x1);
    address public bob = address(0x2);
    address public charlie = address(0x3);

    constructor(MyToken _token) {
        token = _token;

        token.mint(alice, 1000 ether);
        token.mint(bob, 1000 ether);
        token.mint(charlie, 1000 ether);
    }

    function transferFromAlice(uint256 amount) public {
        amount = bound(amount, 0, token.balanceOf(alice));
        vm.prank(alice);
        token.transfer(bob, amount);
    }

    function transferFromBob(uint256 amount) public {
        amount = bound(amount, 0, token.balanceOf(bob));
        vm.prank(bob);
        token.transfer(charlie, amount);
    }

    function transferFromCharlie(uint256 amount) public {
        amount = bound(amount, 0, token.balanceOf(charlie));
        vm.prank(charlie);
        token.transfer(alice, amount);
    }
}

contract MyTokenInvariantTest is StdInvariant, Test {
    MyToken token;
    Handler handler;

    function setUp() public {
        token = new MyToken();
        handler = new Handler(token);

        targetContract(address(handler));
    }

    function invariant_TotalSupplyUnchanged() public view {
        assertEq(token.totalSupply(), 3000 ether);
    }

    function invariant_NoBalanceExceedsTotalSupply() public view {
        assertLe(token.balanceOf(address(0x1)), token.totalSupply());
        assertLe(token.balanceOf(address(0x2)), token.totalSupply());
        assertLe(token.balanceOf(address(0x3)), token.totalSupply());
    }
}