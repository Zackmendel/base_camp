// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract ERC20Mock is ERC20 {
    constructor(string memory name_, string memory symbol_, address initialHolder, uint256 initialBalance) 
        ERC20(name_, symbol_) 
    {
        _mint(initialHolder, initialBalance);
    }

    function decimals() public pure override returns (uint8) {
        return 6; // simulate USDC
    }
}
