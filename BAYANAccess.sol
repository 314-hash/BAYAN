// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IBAYANToken {
    function balanceOf(address user) external view returns (uint256);
}

interface IBAYANID {
    function balanceOf(address owner) external view returns (uint256);
}

contract BAYANAccess {
    IBAYANToken public immutable token;
    IBAYANID public immutable bayanID;
    address public immutable owner;
    mapping(address => bool) public trustedContracts;

    modifier onlyOwner() {
        require(msg.sender == owner, "NOT_OWNER");
        _;
    }

    modifier onlyHolder(address user) {
        require(bayanID.balanceOf(user) == 1, "NO_BAYAN_ID");
        _;
    }

    modifier onlyEOAorTrusted(address user) {
        uint256 size;
        assembly { size := extcodesize(user) }
        if (size > 0) {
            require(trustedContracts[user], "CONTRACT_BLOCKED");
        }
        _;
    }

    constructor(address _token, address _bayanID) {
        token = IBAYANToken(_token);
        bayanID = IBAYANID(_bayanID);
        owner = msg.sender;
    }

    function setTrustedContract(address contractAddr, bool status) external onlyOwner {
        trustedContracts[contractAddr] = status;
    }

    function canAccess(address user, uint256 minBalance) external view onlyHolder(user) onlyEOAorTrusted(user) returns (bool) {
        return token.balanceOf(user) >= minBalance;
    }
}
 