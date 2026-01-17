// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "forge-std/Test.sol";
import "../src/TechCrushAirdrop.sol";
import "../src/TechCrushToken.sol";

contract TechCrushAirdropTest is Test {
    TechCrushToken token;
    TechCrushAirdrop airdrop;

    address owner = address(0x123);
    address user1 = address(0x111);
    address user2 = address(0x222);
    address user3 = address(0x333);

    function setUp() public {
        vm.startPrank(owner);
        token = new TechCrushToken();
        airdrop = new TechCrushAirdrop(address(token));
        token.transfer(address(airdrop), 50_000 ether);
        vm.stopPrank();
    }

    function testConstructor_RevertsOnZeroAddress() public {
        vm.expectRevert();
        new TechCrushAirdrop(address(0));
    }

    function testAirdrop_Success() public {
        address[] memory recipients = new address[](3);
        recipients[0] = user1;
        recipients[1] = user2;
        recipients[2] = user3;

        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100 ether;
        amounts[1] = 200 ether;
        amounts[2] = 300 ether;

        vm.prank(owner);
        airdrop.airdrop(recipients, amounts);

        assertEq(token.balanceOf(user1), 100 ether);
        assertEq(token.balanceOf(user2), 200 ether);
        assertEq(token.balanceOf(user3), 300 ether);
    }

    function testAirdrop_RevertsIfArraysMismatch() public {
        address[] memory recipients = new address[](2);
        recipients[0] = user1;
        recipients[1] = user2;

        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 100 ether;

        vm.prank(owner);
        vm.expectRevert("Arrays must have same length");
        airdrop.airdrop(recipients, amounts);
    }

    function testAirdrop_RevertsIfNotOwner() public {
        address[] memory recipients = new address[](1);
        recipients[0] = user1;

        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 100 ether;

        vm.prank(user1);
        vm.expectRevert();
        airdrop.airdrop(recipients, amounts);
    }

    function testAirdrop_RevertsIfEmptyArray() public {
        address[] memory recipients = new address[](0);
        uint256[] memory amounts = new uint256[](0);

        vm.prank(owner);
        vm.expectRevert("Must have at least one recipient");
        airdrop.airdrop(recipients, amounts);
    }

    function testAirdrop_RevertsIfTooManyRecipients() public {
        address[] memory recipients = new address[](201);
        uint256[] memory amounts = new uint256[](201);

        vm.prank(owner);
        vm.expectRevert("Too many recipients (max 200)");
        airdrop.airdrop(recipients, amounts);
    }

    function testAirdrop_RevertsIfZeroAddress() public {
        address[] memory recipients = new address[](2);
        recipients[0] = user1;
        recipients[1] = address(0);

        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 100 ether;
        amounts[1] = 100 ether;

        vm.prank(owner);
        vm.expectRevert("Invalid recipient address");
        airdrop.airdrop(recipients, amounts);
    }

    function testAirdrop_RevertsIfZeroAmount() public {
        address[] memory recipients = new address[](2);
        recipients[0] = user1;
        recipients[1] = user2;

        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 100 ether;
        amounts[1] = 0;

        vm.prank(owner);
        vm.expectRevert("Amount must be greater than zero");
        airdrop.airdrop(recipients, amounts);
    }

    function testAirdrop_RevertsIfInsufficientBalance() public {
        address[] memory recipients = new address[](1);
        recipients[0] = user1;

        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 60_000 ether;

        vm.prank(owner);
        vm.expectRevert("Insufficient token balance in contract");
        airdrop.airdrop(recipients, amounts);
    }

    

    function testGetContractBalance_ReturnsCorrectBalance() public view {
        uint256 balance = airdrop.getContractBalance();
        assertEq(balance, 50_000 ether);
    }

    function testGetContractBalance_AfterAirdrop() public {
        address[] memory recipients = new address[](1);
        recipients[0] = user1;

        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 10_000 ether;

        vm.prank(owner);
        airdrop.airdrop(recipients, amounts);

        uint256 balance = airdrop.getContractBalance();
        assertEq(balance, 40_000 ether);
    }

    function testGetContractBalance_AfterWithdraw() public {
        vm.prank(owner);
        airdrop.withdrawTokens(owner, 20_000 ether);

        uint256 balance = airdrop.getContractBalance();
        assertEq(balance, 30_000 ether);
    }



    function testWithdrawTokens_Success() public {
        vm.prank(owner);
        airdrop.withdrawTokens(owner, 10_000 ether);

        assertEq(token.balanceOf(owner), 60_000 ether);
        assertEq(token.balanceOf(address(airdrop)), 40_000 ether);
    }

    function testWithdrawTokens_RevertsIfNotOwner() public {
        vm.prank(user1);
        vm.expectRevert();
        airdrop.withdrawTokens(user1, 1000 ether);
    }

    function testWithdrawTokens_RevertsIfInsufficientBalance() public {
        vm.prank(owner);
        vm.expectRevert();
        airdrop.withdrawTokens(owner, 60_000 ether);
    }


}