// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IBAYANToken {
    function transfer(address to, uint256 value) external returns (bool);
}

interface IBAYANID {
    function balanceOf(address owner) external view returns (uint256);
}

contract BAYANRewards {
    IBAYANToken public immutable token;
    IBAYANID public immutable bayanID;
    address public immutable admin;

    modifier onlyAdmin() {
        require(msg.sender == admin, "NOT_ADMIN");
        _;
    }

    modifier onlyHolder(address user) {
        require(bayanID.balanceOf(user) == 1, "NO_BAYAN_ID");
        _;
    }

    constructor(address _token, address _bayanID) {
        token = IBAYANToken(_token);
        bayanID = IBAYANID(_bayanID);
        admin = msg.sender;
    }

    function distribute(address to, uint256 amount) external onlyAdmin onlyHolder(to) {
        token.transfer(to, amount);
    }
}
 