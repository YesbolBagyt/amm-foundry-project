// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";

interface IERC20Minimal {
    function totalSupply() external view returns (uint256);
}

interface IUniswapV2Router02 {
    function getAmountsOut(uint256 amountIn, address[] calldata path)
        external
        view
        returns (uint256[] memory amounts);
}

contract ForkTest is Test {
    address constant USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
    address constant WETH = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;
    address constant UNISWAP_V2_ROUTER = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D;

    function setUp() public {
        string memory rpcUrl = vm.envString("MAINNET_RPC_URL");
        vm.createSelectFork(rpcUrl);
    }

    function testReadUSDCTotalSupply() public view {
        uint256 supply = IERC20Minimal(USDC).totalSupply();
        assertGt(supply, 0);
    }

    function testGetAmountsOut() public view {
        uint256 amountIn = 1 ether;

        address[] memory path = new address[](2);
        path[0] = WETH;
        path[1] = USDC;

        uint256[] memory amounts =
            IUniswapV2Router02(UNISWAP_V2_ROUTER).getAmountsOut(amountIn, path);

        assertEq(amounts.length, 2);
        assertGt(amounts[1], 0);
    }
}