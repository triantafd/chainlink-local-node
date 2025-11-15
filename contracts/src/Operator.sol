// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Operator} from "@chainlink/contracts/src/v0.8/operatorforwarder/Operator.sol";

contract ChainlinkOperator is Operator {
    constructor(address link) Operator(link, msg.sender) {}
}
