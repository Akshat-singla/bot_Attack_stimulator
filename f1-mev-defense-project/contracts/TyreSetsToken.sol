// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract TyreSetsToken is ERC20 {
    constructor() ERC20("Tyre Set", "TYRE") {
        _mint(msg.sender, 1000000 * 10 ** decimals()); // Mint 1 million TYRE tokens
    }
}
