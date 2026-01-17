//SPDX-License-Identifier:MIT
pragma solidity ^0.8.30;
import {TechCrushToken} from "./TechCrushToken.sol";
import {Ownable} from "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";

contract TechCrushAirdrop is Ownable {
    TechCrushToken public immutable TOKEN;

             // Event for tracking airdrops
    event AirdropExecuted(uint256 totalRecipients, uint256 totalAmount);
    event TokensWithdrawn(address indexed to, uint256 amount);

    constructor(address _tokenAddress) Ownable(msg.sender) {
        require(_tokenAddress != address(0), "Invalid token address");
        TOKEN= TechCrushToken(_tokenAddress);
    }
 
    function airdrop(address[] calldata recipients, uint256[] calldata amounts) external onlyOwner {
        require(recipients.length == amounts.length, "Arrays must have same length");
        require(recipients.length > 0, "Must have at least one recipient");
        require(recipients.length <= 200, "Too many recipients (max 200)");
        
        uint256 totalAmount = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            require(recipients[i] != address(0), "Invalid recipient address");
            require(amounts[i] > 0, "Amount must be greater than zero");
            totalAmount += amounts[i];
        }
        
        require(TOKEN.balanceOf(address(this)) >= totalAmount, "Insufficient token balance in contract");
        
        for (uint256 i = 0; i < recipients.length; i++) {
            require(TOKEN.transfer(recipients[i], amounts[i]), "Transfer failed");
        }
         emit AirdropExecuted(recipients.length, totalAmount);
    }
    
    function getContractBalance() external view returns (uint256) {
        return TOKEN.balanceOf(address(this));
    }

// Emergency withdrawal function (in case tokens get stuck)
    function withdrawTokens(address _to, uint256 _amount) external onlyOwner {
        require(_to != address(0), "Invalid address");
        require(TOKEN.balanceOf(address(this)) >= _amount, "Insufficient balance");
        require(TOKEN.transfer(_to, _amount), "Transfer failed");
        
        emit TokensWithdrawn(_to, _amount);
    
    }

}