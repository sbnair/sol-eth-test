pragma solidity 0.7.0;

interface IMintableToken {
  /**
   * Mint tokens by depositing ETH.
   *
   * The number of tokens minted equals `msg.value`.
   *
   * Throws an error if no ETH is supplied.
   */
  function mint() external payable;

  /**
   * Burn all of the caller's tokens, transferring the ETH equivalent to the given destination.
   *
   * @param dest the destination address to receive the ETH.
   */
  function burn(address payable dest) external;
}
