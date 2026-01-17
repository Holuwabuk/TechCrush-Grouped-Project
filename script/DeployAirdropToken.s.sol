//SPDX-License-Identifier:MIT
pragma solidity ^0.8.30;
import {TechCrushToken} from "../src/TechCrushToken.sol";
import {TechCrushAirdrop} from "../src/TechCrushAirdrop.sol";
import {Script} from "../lib/forge-std/src/Script.sol";

contract DeployTechCrushAirdrop is Script {
    function run() external returns(TechCrushToken,TechCrushAirdrop){

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        TechCrushToken token=new TechCrushToken();

        TechCrushAirdrop airdrop=new TechCrushAirdrop(address(token));


         bool success = token.transfer(address(airdrop), 50_000 ether);
         require(success, "Token transfer to airdrop failed");

        vm.stopBroadcast();

        return(token, airdrop);
    }
}

// to confirm transfer using the balance : cast call 0xBDEe911d9c8c8443B8AF960fAb09292Bc7A5c9d0 "getContractBalance()" --rpc-url https://ethereum-sepolia.publicnode.com | xargs cast --to-dec | cast --from-wei
//contract TechCrushToken 0x5De35dC839Ca69C7766D3fadcde04946C69fc854
//contract TechCrushAirdrop 0xBDEe911d9c8c8443B8AF960fAb09292Bc7A5c9d0
//tnx hash: 0x3c7e55bbe6cd09866569892a27bbecc8a1c52ea3d2bc0b3f23e7d542fdb76ecc