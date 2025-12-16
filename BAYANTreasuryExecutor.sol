// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface IBAYANGovernance {
    function proposalResult(uint256)
        external view returns (uint256 endTime, uint256 yes, uint256 no);
}

interface IBAYANTreasury {
    function releaseTokens(address, uint256, string calldata) external;
    function releaseETH(address payable, uint256, string calldata) external;
}

contract BAYANTreasuryExecutor {
    using SafeERC20 for IERC20;

    IBAYANGovernance public immutable governance;
    IBAYANTreasury public immutable treasury;
    address public immutable executor; // Optional: restrict who can call execute

    mapping(uint256 => bool) public executed;

    event Executed(
        uint256 indexed proposalId,
        address recipient,
        uint256 amount,
        bool isETH,
        string purpose
    );

    modifier onlyExecutor() {
        require(msg.sender == executor, "NOT_EXECUTOR");
        _;
    }

    constructor(address _gov, address _treasury, address _executor) {
        require(_gov != address(0), "ZERO_GOVERNANCE");
        require(_treasury != address(0), "ZERO_TREASURY");
        require(_executor != address(0), "ZERO_EXECUTOR");

        governance = IBAYANGovernance(_gov);
        treasury = IBAYANTreasury(_treasury);
        executor = _executor;
    }

    function execute(
        uint256 proposalId,
        address payable recipient,
        uint256 amount,
        bool isETH,
        string calldata purpose
    ) external onlyExecutor {
        require(!executed[proposalId], "EXECUTED");

        (uint256 end, uint256 yes, uint256 no) = governance.proposalResult(proposalId);

        require(block.timestamp > end, "ACTIVE");
        require(yes > no, "REJECTED");

        executed[proposalId] = true; // Checks-effects-interactions

        if (isETH) {
            treasury.releaseETH(recipient, amount, purpose);
        } else {
            treasury.releaseTokens(recipient, amount, purpose);
        }

        emit Executed(proposalId, recipient, amount, isETH, purpose);
    }
}
 