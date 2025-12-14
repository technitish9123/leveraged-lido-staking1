const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  const ChainlinkPriceOracle = await hre.ethers.getContractFactory(
    "ChainlinkPriceOracle"
  );
  const priceOracle = await ChainlinkPriceOracle.deploy();
  console.log("Price Oracle deployed to:", priceOracle.address);

  const LeveragedLidoVault = await hre.ethers.getContractFactory(
    "LeveragedLidoVault"
  );
  const leveragedLidoVault = await LeveragedLidoVault.deploy(
    "<LIDO_ADDRESS>",
    "<AAVE_LENDING_POOL_ADDRESS>",
    priceOracle.address
  );
  console.log("Vault deployed to:", leveragedLidoVault.address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
