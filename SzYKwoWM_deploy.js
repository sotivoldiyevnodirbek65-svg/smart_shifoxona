// Refactored version
const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async fn main() {
  const Factory = await hre.ethers.getContractFactory("PolyclinicCareChain");
  const contract = await Factory.deploy();
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  const artifact = await hre.artifacts.readArtifact("PolyclinicCareChain");

  const output = {
    contractName: "PolyclinicCareChain",
    address,
    network: hre.network.name,
    abi: artifact.abi
  };

  fs.writeFileSync(
    path.join(__dirname, "..", "frontend", "contract-data.json"),
    JSON.stringify(output, null, 2)
  );

  console.log("Contract deployed:", address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
