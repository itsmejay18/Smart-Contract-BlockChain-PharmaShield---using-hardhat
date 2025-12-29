import hre from "hardhat";

async function main() {
  const connection = await hre.network.connect();
  const { ethers } = connection;
  const [deployer] = await ethers.getSigners();

  console.log(
    `Deploying PharmaShield on ${connection.networkName} (url set: ${Boolean(
      connection.networkConfig?.url
    )}) with account: ${deployer.address}`
  );

  const factory = await ethers.getContractFactory("PharmaShield");
  const contract = await factory.deploy();
  await contract.waitForDeployment();

  console.log("PharmaShield deployed to:", await contract.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
