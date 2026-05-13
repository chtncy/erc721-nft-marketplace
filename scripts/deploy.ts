import { network } from "hardhat";

async function main() {
  const connection: any = await network.create();
  const ethers = connection.ethers;

  const [deployer] = await ethers.getSigners();

  const deployerBalance = await ethers.provider.getBalance(deployer.address);

  console.log("Network:", connection.networkName);
  console.log("Deployer address:", deployer.address);
  console.log("Deployer balance:", ethers.formatEther(deployerBalance), "ETH");

  console.log("Deploying NFTMarketplace...");

  const marketplace = await ethers.deployContract("NFTMarketplace");

  await marketplace.waitForDeployment();

  const marketplaceAddress = await marketplace.getAddress();

  console.log("NFTMarketplace deployed successfully!");
  console.log("Contract address:", marketplaceAddress);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
