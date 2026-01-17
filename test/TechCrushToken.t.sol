// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "../lib/forge-std/src/Test.sol";
import {TechCrushToken} from "../src/TechCrushToken.sol";

contract TechCrushTokenTest is Test {
    TechCrushToken token;

    address owner = address(0xA11CE);
    address user = address(0xB0B);

    uint256 constant MAXSUPPLY = 100_000 * 1e18;

    function setUp() public {
        vm.prank(owner);
        token = new TechCrushToken();
    }

    function testName() public view {
        assertEq(token.name(), "TechCrush Token");
    }

    function testSymbol() public view {
        assertEq(token.symbol(), "TCH");
    }

    function testDecimals() public view {
        assertEq(token.decimals(), 18);
    }

    function testInitialSupply() public view {
        assertEq(token.totalSupply(), MAXSUPPLY);
        assertEq(token.balanceOf(owner), MAXSUPPLY);
    }

    function testTransfer() public {
        vm.prank(owner);
        token.transfer(user, 100 * 1e18);

        assertEq(token.balanceOf(user), 100 * 1e18);
        assertEq(token.balanceOf(owner), MAXSUPPLY - (100 * 1e18));
    }

    function testTransferInsufficientBalance() public {
        vm.prank(user);
        vm.expectRevert();
        token.transfer(owner, 1);
    }

    function testTransferToZeroAddress() public {
        vm.prank(owner);
        vm.expectRevert();
        token.transfer(address(0), 100 * 1e18);
    }

    function testTransferZeroAmount() public {
        vm.prank(owner);
        token.transfer(user, 0);

        assertEq(token.balanceOf(user), 0);
        assertEq(token.balanceOf(owner), MAXSUPPLY);
    }

    function testApprove() public {
        uint256 amount = 50 * 1e18;

        vm.prank(owner);
        token.approve(user, amount);

        assertEq(token.allowance(owner, user), amount);
    }
}