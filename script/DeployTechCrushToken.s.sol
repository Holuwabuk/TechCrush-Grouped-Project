//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;
import {TechCrushToken} from "../src/TechCrushToken.sol";
import {Script} from "../lib/forge-std/src/Script.sol";

contract DeployTechCrushToken is Script{
    function run() external returns (TechCrushToken){
        uint256 deployerPrivateKey=vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        TechCrushToken token= new TechCrushToken();

        vm.stopBroadcast();

        return token;
    }
}