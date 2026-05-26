require("@nomiclabs/hardhat-truffle5");
require("@nomiclabs/hardhat-web3");

module.exports = {
  solidity: {
    version: "0.7.0",
    settings: {
      optimizer: {
        enabled: true,
        runs: 200
      }
    }
  },
  networks: {
    hardhat: {
      chainId: 5777,
      gas: 8000000
    },
    test: {
      url: "http://127.0.0.1:8545",
      chainId: 5777,
      gas: 8000000
    }
  },
  paths: {
    sources: "./contracts",
    tests: "./test",
    artifacts: "./artifacts",
    cache: "./cache"
  }
};
