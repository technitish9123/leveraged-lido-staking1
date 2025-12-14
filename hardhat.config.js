require("@nomiclabs/hardhat-ethers");
require("dotenv").config();

module.exports = {
  solidity: "0.8.18",
  networks: {
    hardhat: {
      forking: {
        url: process.env.MAINNET_RPC_URL, // Add your Infura/Alchemy RPC URL in .env
        blockNumber: 17400000, // Use a stable block number
      },
    },
    goerli: {
      url: process.env.GOERLI_RPC_URL, // For Goerli testing
      accounts: [process.env.PRIVATE_KEY],
    },
    mainnet: {
      url: process.env.MAINNET_RPC_URL, // For Mainnet deployment
      accounts: [process.env.PRIVATE_KEY],
    },
  },
};
