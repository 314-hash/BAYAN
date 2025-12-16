// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IBAYANToken {
    function balanceOf(address user) external view returns (uint256);
}

contract BAYANGovernance {
    IBAYANToken public immutable token;
    address public immutable owner;

    uint256 public proposalCount;

    struct Proposal {
        string description;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 startBlock;
        uint256 endBlock;
        bool executed;
        mapping(address => bool) voted;
    }

    mapping(uint256 => Proposal) public proposals;

    modifier onlyOwner() {
        require(msg.sender == owner, "NOT_OWNER");
        _;
    }

    constructor(address _token) {
        token = IBAYANToken(_token);
        owner = msg.sender;
    }

    function createProposal(string calldata description, uint256 durationBlocks) external onlyOwner returns (uint256) {
        proposalCount++;
        Proposal storage p = proposals[proposalCount];
        p.description = description;
        p.startBlock = block.number;
        p.endBlock = block.number + durationBlocks;
        return proposalCount;
    }

    function vote(uint256 proposalId, bool support) external {
        Proposal storage p = proposals[proposalId];
        require(block.number >= p.startBlock && block.number <= p.endBlock, "VOTING_CLOSED");
        require(!p.voted[msg.sender], "ALREADY_VOTED");
        uint256 weight = token.balanceOf(msg.sender);
        require(weight > 0, "NO_VOTE_POWER");

        if (support) p.votesFor += weight;
        else p.votesAgainst += weight;

        p.voted[msg.sender] = true;
    }

    function executeProposal(uint256 proposalId) external {
        Proposal storage p = proposals[proposalId];
        require(block.number > p.endBlock, "VOTING_NOT_ENDED");
        require(!p.executed, "ALREADY_EXECUTED");
        // Add execution logic externally (Treasury/Access)
        p.executed = true;
    }
}
 