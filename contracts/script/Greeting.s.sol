// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import { Script } from "forge-std/Script.sol";
import { Greeter } from "../src/Greeting.sol";

contract GreetingScript is Script {
    function run() external {
        vm.startBroadcast();
        new Greeter("Hello, blockchain!");
        vm.stopBroadcast();
    }
}
