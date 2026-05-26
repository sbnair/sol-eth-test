pragma solidity 0.7.0;

import "./IERC20.sol";
import "./IMintableToken.sol";
import "./IDividends.sol";
import "./SafeMath.sol";

contract Token is IERC20, IMintableToken, IDividends {
  // ------------------------------------------ //
  // ----- BEGIN: DO NOT EDIT THIS SECTION ---- //
  // ------------------------------------------ //
  using SafeMath for uint256;
  uint256 public totalSupply;
  uint256 public decimals = 18;
  string public name = "Test token";
  string public symbol = "TEST";
  mapping (address => uint256) public balanceOf;
  // ------------------------------------------ //
  // ----- END: DO NOT EDIT THIS SECTION ------ //
  // ------------------------------------------ //

  // ERC20 allowances
  mapping(address => mapping(address => uint256)) private _allowances;

  // Holder set: dynamic array for iteration + 1-based index mapping for O(1) add/remove.
  // _holderIndex[addr] == 0 means addr is not currently a holder.
  address[] private _holders;
  mapping(address => uint256) private _holderIndex;

  // Accumulated dividend balance per address.
  // Persists even after an address transfers away or burns all tokens.
  mapping(address => uint256) private _dividends;

  // ---- IERC20 ----

  function allowance(address owner, address spender) external view override returns (uint256) {
    return _allowances[owner][spender];
  }

  function transfer(address to, uint256 value) external override returns (bool) {
    _transfer(msg.sender, to, value);
    return true;
  }

  function approve(address spender, uint256 value) external override returns (bool) {
    _allowances[msg.sender][spender] = value;
    return true;
  }

  function transferFrom(address from, address to, uint256 value) external override returns (bool) {
    require(_allowances[from][msg.sender] >= value, "Insufficient allowance");
    _allowances[from][msg.sender] = _allowances[from][msg.sender].sub(value);
    _transfer(from, to, value);
    return true;
  }

  // ---- IMintableToken ----

  function mint() external payable override {
    require(msg.value > 0, "Must send ETH to mint");
    balanceOf[msg.sender] = balanceOf[msg.sender].add(msg.value);
    totalSupply = totalSupply.add(msg.value);
    _addHolder(msg.sender);
  }

  function burn(address payable dest) external override {
    uint256 amount = balanceOf[msg.sender];
    require(amount > 0, "No tokens to burn");
    balanceOf[msg.sender] = 0;
    totalSupply = totalSupply.sub(amount);
    _removeHolder(msg.sender);
    dest.transfer(amount);
  }

  // ---- IDividends ----

  function getNumTokenHolders() external view override returns (uint256) {
    return _holders.length;
  }

  function getTokenHolder(uint256 index) external view override returns (address) {
    if (index == 0 || index > _holders.length) {
      return address(0);
    }
    return _holders[index - 1];
  }

  function recordDividend() external payable override {
    require(msg.value > 0, "Must send ETH for dividend");
    uint256 supply = totalSupply;
    require(supply > 0, "No token holders");
    for (uint256 i = 0; i < _holders.length; i++) {
      address holder = _holders[i];
      uint256 share = msg.value.mul(balanceOf[holder]).div(supply);
      _dividends[holder] = _dividends[holder].add(share);
    }
  }

  function getWithdrawableDividend(address payee) external view override returns (uint256) {
    return _dividends[payee];
  }

  function withdrawDividend(address payable dest) external override {
    uint256 amount = _dividends[msg.sender];
    require(amount > 0, "No dividend to withdraw");
    _dividends[msg.sender] = 0;
    dest.transfer(amount);
  }

  // ---- Internal helpers ----

  function _addHolder(address holder) internal {
    if (_holderIndex[holder] == 0) {
      _holders.push(holder);
      _holderIndex[holder] = _holders.length; // store 1-based index
    }
  }

  // Swap-and-pop removal keeps the array dense and removal O(1).
  function _removeHolder(address holder) internal {
    uint256 idx = _holderIndex[holder];
    if (idx == 0) return;
    uint256 last = _holders.length;
    if (idx != last) {
      address tail = _holders[last - 1];
      _holders[idx - 1] = tail;
      _holderIndex[tail] = idx;
    }
    _holders.pop();
    _holderIndex[holder] = 0;
  }

  function _transfer(address from, address to, uint256 value) internal {
    require(balanceOf[from] >= value, "Insufficient balance");
    balanceOf[from] = balanceOf[from].sub(value);
    balanceOf[to] = balanceOf[to].add(value);
    if (balanceOf[from] == 0) {
      _removeHolder(from);
    }
    if (value > 0) {
      _addHolder(to);
    }
  }
}
