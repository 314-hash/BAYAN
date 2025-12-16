// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IBAYANToken {
    function transfer(address to, uint256 value) external returns (bool);
}

contract BAYANTreasury {
    IBAYANToken public immutable token;
    address public immutable governance;

    modifier onlyGovernance() {
        require(msg.sender == governance, "NOT_GOVERNANCE");
        _;
    }

    constructor(address _token, address _governance) {
        token = IBAYANToken(_token);
        governance = _governance;
    }

    function withdraw(address to, uint256 amount) external onlyGovernance {
        require(to != address(0), "ZERO_ADDR");
        token.transfer(to, amount);
    }
}
 