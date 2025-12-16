// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

abstract contract ERC2771Context {
    address public immutable trustedForwarder;

    constructor(address _trustedForwarder) {
        require(_trustedForwarder != address(0), "FORWARDER_ZERO");
        trustedForwarder = _trustedForwarder;
    }

    function isTrustedForwarder(address forwarder) public view returns (bool) {
        return forwarder == trustedForwarder;
    }

    function _msgSender() internal view virtual returns (address sender) {
        if (msg.data.length >= 20 && isTrustedForwarder(msg.sender)) {
            assembly {
                sender := shr(96, calldataload(sub(calldatasize(), 20)))
            }
        } else {
            sender = msg.sender;
        }
    }
}

interface IBAYANID {
    function balanceOf(address owner) external view returns (uint256);
}

contract BAYANToken is ERC2771Context {
    string public constant name = "Bayan Utility Token";
    string public constant symbol = "BAYAN";
    uint8 public constant decimals = 18;
    uint256 public immutable totalSupply = 200_000_000 * 1e18;

    IBAYANID public immutable bayanID;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    mapping(address => bool) public trustedContracts;

    address public immutable owner;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event TrustedContractSet(address indexed contractAddr, bool status);

    modifier onlyOwner() {
        require(_msgSender() == owner, "NOT_OWNER");
        _;
    }

    modifier onlyBAYANIDHolder(address user) {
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

    constructor(
        address recipient,
        address _trustedForwarder,
        address _bayanID
    ) ERC2771Context(_trustedForwarder) {
        require(recipient != address(0), "ZERO_ADDR");
        require(_bayanID != address(0), "ZERO_BAYAN_ID");

        owner = _msgSender();
        bayanID = IBAYANID(_bayanID);

        require(bayanID.balanceOf(recipient) == 1, "RECIPIENT_NO_ID");
        balanceOf[recipient] = totalSupply;
        emit Transfer(address(0), recipient, totalSupply);
    }

    function setTrustedContract(address contractAddr, bool status) external onlyOwner {
        require(contractAddr != address(0), "ZERO_ADDR");
        trustedContracts[contractAddr] = status;
        emit TrustedContractSet(contractAddr, status);
    }

    function approve(address spender, uint256 value)
        external
        onlyBAYANIDHolder(_msgSender())
        onlyEOAorTrusted(_msgSender())
        returns (bool)
    {
        allowance[_msgSender()][spender] = value;
        emit Approval(_msgSender(), spender, value);
        return true;
    }

    function transfer(address to, uint256 value)
        external
        onlyBAYANIDHolder(_msgSender())
        onlyBAYANIDHolder(to)
        onlyEOAorTrusted(_msgSender())
        returns (bool)
    {
        _transfer(_msgSender(), to, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value)
        external
        onlyBAYANIDHolder(_msgSender())
        onlyBAYANIDHolder(from)
        onlyBAYANIDHolder(to)
        onlyEOAorTrusted(_msgSender())
        returns (bool)
    {
        uint256 allowed = allowance[from][_msgSender()];
        require(allowed >= value, "ALLOWANCE");

        if (allowed != type(uint256).max) {
            allowance[from][_msgSender()] = allowed - value;
        }
        _transfer(from, to, value);
        return true;
    }

    function _transfer(address from, address to, uint256 value) internal {
        require(to != address(0), "ZERO_ADDR");
        uint256 bal = balanceOf[from];
        require(bal >= value, "BALANCE");

        unchecked {
            balanceOf[from] = bal - value;
            balanceOf[to] += value;
        }
        emit Transfer(from, to, value);
    }
}
 