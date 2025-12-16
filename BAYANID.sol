// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC5192 {
    event Locked(uint256 tokenId);
    event Unlocked(uint256 tokenId);
    function ownerOf(uint256 tokenId) external view returns (address owner);
    function locked(uint256 tokenId) external view returns (bool);
}

contract BAYANID is IERC5192 {
    string public constant name = "BAYAN Soulbound ID";
    string public constant symbol = "BAYANID";

    uint256 public nextTokenId = 1;
    address public immutable owner;

    mapping(address => uint256) private _ownerToken;
    mapping(uint256 => address) private _tokenOwner;
    mapping(uint256 => bool) private _locked;

    modifier onlyOwner() {
        require(msg.sender == owner, "NOT_OWNER");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function mint(address to) external onlyOwner returns (uint256) {
        require(to != address(0), "ZERO_ADDR");
        require(_ownerToken[to] == 0, "ALREADY_OWNED");

        uint256 tokenId = nextTokenId;
        nextTokenId++;

        _ownerToken[to] = tokenId;
        _tokenOwner[tokenId] = to;

        _locked[tokenId] = true;
        emit Locked(tokenId);

        return tokenId;
    }

    function balanceOf(address user) external view returns (uint256) {
        return _ownerToken[user] != 0 ? 1 : 0;
    }

    function ownerOf(uint256 tokenId) external view returns (address) {
        address tokenOwner = _tokenOwner[tokenId];
        require(tokenOwner != address(0), "NOT_FOUND");
        return tokenOwner;
    }

    function locked(uint256 tokenId) external view returns (bool) {
        return _locked[tokenId];
    }
}
 