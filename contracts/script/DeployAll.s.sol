// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {MockLinkToken} from "../test/mocks/MockLinkToken.sol";
import {ChainlinkOperator} from "../src/Operator.sol";
import {ATestnetConsumer} from "../src/ATestnetConsumer.sol";

contract DeployAll is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("\nDeployment Configuration:");
        console.log("Deployer Address:", deployer);

        vm.startBroadcast(deployerPrivateKey);

        // Deploy Mock LINK token - this will mint total supply to deployer
        MockLinkToken link = new MockLinkToken();
        uint256 deployerBalance = link.balanceOf(deployer);
        console.log(
            "\nInitial LINK supply:",
            deployerBalance / 10 ** 18,
            "LINK"
        );

        // Deploy Operator contract
        ChainlinkOperator operator = new ChainlinkOperator(address(link));
        console.log("Operator deployed with LINK token:", address(link));

        // Set authorized oracle address
        address nodeAddress = 0x90f6F01132Eb5fFF1519B21ea6a063a6fb55996d;
        address[] memory senders = new address[](1);
        senders[0] = nodeAddress;
        operator.setAuthorizedSenders(senders);
        console.log("Authorized oracle address:", nodeAddress);

        // Deploy ATestnetConsumer contract
        ATestnetConsumer aTestnetConsumer = new ATestnetConsumer(address(link));

        // Fund the node with LINK tokens and ETH
        require(
            link.balanceOf(deployer) >= 1000 * 10 ** 18,
            "Insufficient LINK balance for node funding"
        );
        link.transfer(nodeAddress, 1000 * 10 ** 18); // Transfer 1000 LINK to node
        console.log("Transferred 1000 LINK to node");

        // Fund with ETH
        (bool sentNode, ) = nodeAddress.call{value: 10 ether}("");
        require(sentNode, "Failed to send ETH to node");
        console.log("Transferred 10 ETH to node");

        // Fund the ATestnetConsumer contract with LINK tokens
        require(
            link.balanceOf(deployer) >= 100 * 10 ** 18,
            "Insufficient LINK balance for consumer funding"
        );
        link.transfer(address(aTestnetConsumer), 100 * 10 ** 18); // Transfer 100 LINK
        console.log("Transferred 100 LINK to ATestnetConsumer");

        // Additional ETH funding
        (bool sentNode2, ) = nodeAddress.call{value: 10 ether}("");
        require(sentNode2, "Failed to send additional ETH to node");
        console.log("Transferred additional 10 ETH to node");

        // (bool sentATestnetConsumer, ) = address(aTestnetConsumer).call{
        //     value: 1 ether
        // }("");
        // require(sentATestnetConsumer, "Failed to send ETH to ATestnetConsumer");
        console.log("Transferred 1 ETH to ATestnetConsumer");

        vm.stopBroadcast();

        console.log("\nDeployment Summary");
        console.log("=================");
        console.log("Deployed Contracts:");
        console.log("- LINK Token:", address(link));
        console.log("- Operator:", address(operator));
        console.log("- ATestnetConsumer:", address(aTestnetConsumer));

        console.log("\nOperator Configuration:");
        console.log("- Authorized oracle:", nodeAddress);

        console.log("\nFunding Status:");
        console.log("- Node:", nodeAddress);
        console.log(
            "LINK Balance:",
            link.balanceOf(nodeAddress) / 10 ** 18,
            "LINK"
        );
        console.log("ETH Balance:", nodeAddress.balance / 10 ** 18, "ETH");
        console.log("- ATestnetConsumer:", address(aTestnetConsumer));
        console.log(
            "LINK Balance:",
            link.balanceOf(address(aTestnetConsumer)) / 10 ** 18,
            "LINK"
        );
        console.log(
            "ETH Balance:",
            address(aTestnetConsumer).balance / 10 ** 18,
            "ETH"
        );
        console.log("- Deployer:", deployer);
        console.log(
            "LINK Balance:",
            link.balanceOf(deployer) / 10 ** 18,
            "LINK"
        );
        console.log("ETH Balance:", deployer.balance / 10 ** 18, "ETH");
    }
}
