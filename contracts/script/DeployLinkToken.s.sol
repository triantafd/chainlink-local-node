// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import {LinkToken} from "../src/LinkToken.sol";

contract DeployLinkToken is Script {
    function run() external returns (address) {
        vm.startBroadcast();

        LinkToken link = new LinkToken();

        vm.stopBroadcast();
        return address(link);
    }
}
