// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import { Test } from "forge-std/Test.sol";
import { Greeter } from "../src/Greeting.sol";


contract GreetingTest is Test {
    Greeter greeter;

    function setUp() public {
        greeter = new Greeter("Hello, World!");
    }

    function testInitialGreeting() public view {
        assertEq(greeter.greet(), "Hello, World!");
    }

    function testSetGreeting() public {
        greeter.setGreeting("Hi there!");
        assertEq(greeter.greet(), "Hi there!");
    }
}
