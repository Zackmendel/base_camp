// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function transfer(address to, uint256 value) external returns (bool);
    function balanceOf(address owner) external view returns (uint256);
}

contract FamilyWalletManager {
    // -----------------------------------------------------------------------
    // STATE
    // -----------------------------------------------------------------------
    IERC20 public immutable TOKEN;
    address public admin;

    struct PeriodSpend {
        uint256 daily;
        uint256 dailyTs;
        uint256 weekly;
        uint256 weeklyTs;
        uint256 monthly;
        uint256 monthlyTs;
    }

    struct Child {
        address childAddress;
        address parent;
        uint256 balance;
        uint256 dailyLimit;
        uint256 weeklyLimit;
        uint256 monthlyLimit;
        mapping(uint256 => bool) blockedCategory;
        bool exists;
        PeriodSpend spent;
    }

    mapping(address => Child) private children;
    mapping(address => address[]) public parentToChildren;
    mapping(address => bool) public paused;
    mapping(address => mapping(address => bool)) public authorizedSpenders;

    // -----------------------------------------------------------------------
    // EVENTS
    // -----------------------------------------------------------------------
    event ChildRegistered(address indexed parent, address indexed child);
    event ChildUnregistered(address indexed parent, address indexed child);
    event ParentTransferred(address indexed oldParent, address indexed newParent, address indexed child);
    event ChildFunded(address indexed parent, address indexed child, uint256 amount);
    event Spent(address indexed child, address indexed recipient, uint256 amount, uint256 categoryId);
    event LimitsUpdated(address indexed parent, address indexed child, uint256 daily, uint256 weekly, uint256 monthly);
    event CategoryBlocked(address indexed parent, address indexed child, uint256 categoryId, bool blocked);
    event ChildPaused(address indexed parent, address indexed child, bool paused);
    event AuthorizedSpenderSet(address indexed parent, address indexed child, address spender, bool authorized);
    event AdminWithdraw(address indexed admin, address indexed to, uint256 amount);
    event UnallocatedTokensRecovered(address indexed by, uint256 amount, address to);

    // -----------------------------------------------------------------------
    // MODIFIERS
    // -----------------------------------------------------------------------
    modifier onlyParentOf(address _child) {
        _onlyParentOf(_child);
        _;
    }

    modifier onlyChild(address _child) {
        _onlyChild(_child);
        _;
    }

    // internal logic extraction for size efficiency
    function _onlyParentOf(address _child) internal view {
        require(children[_child].exists && children[_child].parent == msg.sender, "not parent");
    }

    function _onlyChild(address _child) internal view {
        require(children[_child].exists && children[_child].childAddress == msg.sender, "not child");
    }

    // -----------------------------------------------------------------------
    // CONSTRUCTOR
    // -----------------------------------------------------------------------
    constructor(address _token) {
        TOKEN = IERC20(_token);
        admin = msg.sender;
    }

    // -----------------------------------------------------------------------
    // CORE FUNCTIONS
    // -----------------------------------------------------------------------
    function registerChild(address _child) external {
        require(_child != address(0), "bad child");
        require(!children[_child].exists, "child exists");

        Child storage c = children[_child];
        c.childAddress = _child;
        c.parent = msg.sender;
        c.exists = true;
        parentToChildren[msg.sender].push(_child);

        emit ChildRegistered(msg.sender, _child);
    }

    function fundChild(address _child, uint256 _amount) external onlyParentOf(_child) {
        require(_amount > 0, "no amount");

        bool ok = TOKEN.transferFrom(msg.sender, address(this), _amount);
        require(ok, "transferFrom failed");

        children[_child].balance += _amount;
        emit ChildFunded(msg.sender, _child, _amount);
    }

    // -----------------------------------------------------------------------
    // PARENT MANAGEMENT
    // -----------------------------------------------------------------------
    function transferChildParent(address _child, address _newParent) external onlyParentOf(_child) {
        require(_newParent != address(0), "bad new parent");

        Child storage c = children[_child];

        // remove from old parent's list
        address[] storage oldList = parentToChildren[msg.sender];
        for (uint256 i = 0; i < oldList.length; i++) {
            if (oldList[i] == _child) {
                oldList[i] = oldList[oldList.length - 1];
                oldList.pop();
                break;
            }
        }

        parentToChildren[_newParent].push(_child);
        c.parent = _newParent;

        emit ParentTransferred(msg.sender, _newParent, _child);
    }

    function unregisterChild(address _child) external onlyParentOf(_child) {
        Child storage c = children[_child];
        require(c.balance == 0, "balance not zero");

        delete children[_child];

        // remove from parent's list
        address[] storage list = parentToChildren[msg.sender];
        for (uint256 i = 0; i < list.length; i++) {
            if (list[i] == _child) {
                list[i] = list[list.length - 1];
                list.pop();
                break;
            }
        }

        emit ChildUnregistered(msg.sender, _child);
    }

    function setAuthorizedSpender(address _child, address _spender, bool _authorized)
        external
        onlyParentOf(_child)
    {
        authorizedSpenders[_child][_spender] = _authorized;
        emit AuthorizedSpenderSet(msg.sender, _child, _spender, _authorized);
    }

    // -----------------------------------------------------------------------
    // GETTERS
    // -----------------------------------------------------------------------
    function isRegisteredChild(address _child) external view returns (bool) {
        return children[_child].exists;
    }

    function getChildParent(address _child) external view returns (address) {
        return children[_child].parent;
    }

    function getChildLimits(address _child)
        external
        view
        returns (uint256 daily, uint256 weekly, uint256 monthly)
    {
        Child storage c = children[_child];
        return (c.dailyLimit, c.weeklyLimit, c.monthlyLimit);
    }

    function isChildPaused(address _child) external view returns (bool) {
        return paused[_child];
    }

    // -----------------------------------------------------------------------
    // RECOVERY & ADMIN
    // -----------------------------------------------------------------------
    function recoverUnallocatedTokens(address to) external {
        require(msg.sender == admin, "not admin");

        uint256 allocated;
        uint256 total = TOKEN.balanceOf(address(this));

        for (uint256 i = 0; i < parentToChildren[admin].length; i++) {
            allocated += children[parentToChildren[admin][i]].balance;
        }

        uint256 recoverable = total - allocated;
        require(recoverable > 0, "nothing to recover");

        bool ok = TOKEN.transfer(to, recoverable);
        require(ok, "transfer failed");

        emit UnallocatedTokensRecovered(msg.sender, recoverable, to);
    }

    function adminWithdraw(address to, uint256 amt) external {
        require(msg.sender == admin, "not admin");

        bool ok = TOKEN.transfer(to, amt);
        require(ok, "transfer failed");

        emit AdminWithdraw(msg.sender, to, amt);
    }
}
