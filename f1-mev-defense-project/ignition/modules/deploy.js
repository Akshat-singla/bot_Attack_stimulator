const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  // --- Deploy FuelUnitsToken ---
  const FuelUnitsToken = await ethers.getContractFactory("FuelUnitsToken");
  const fuelUnits = await FuelUnitsToken.deploy();
  await fuelUnits.waitForDeployment();
  const fuelUnitsAddress = await fuelUnits.getAddress();
  console.log("FuelUnitsToken deployed to:", fuelUnitsAddress);

  // --- Deploy TyreSetsToken ---
  const TyreSetsToken = await ethers.getContractFactory("TyreSetsToken");
  const tyreSets = await TyreSetsToken.deploy();
  await tyreSets.waitForDeployment();
  const tyreSetsAddress = await tyreSets.getAddress();
  console.log("TyreSetsToken deployed to:", tyreSetsAddress);

  // --- Deploy VulnerablePitStopSupplySwap ---
  const VulnerableSwap = await ethers.getContractFactory("VulnerablePitStopSupplySwap");
  const vulnerableSwap = await VulnerableSwap.deploy(fuelUnitsAddress, tyreSetsAddress);
  await vulnerableSwap.waitForDeployment();
  const vulnerableSwapAddress = await vulnerableSwap.getAddress();
  console.log("VulnerablePitStopSupplySwap deployed to:", vulnerableSwapAddress);

  // --- Deploy HardenedPitStopSupplySwap ---
  const HardenedSwap = await ethers.getContractFactory("HardenedPitStopSupplySwap");
  const hardenedSwap = await HardenedSwap.deploy(fuelUnitsAddress, tyreSetsAddress);
  await hardenedSwap.waitForDeployment();
  const hardenedSwapAddress = await hardenedSwap.getAddress();
  console.log("HardenedPitStopSupplySwap deployed to:", hardenedSwapAddress);

  // --- Initialize Reserves for Vulnerable Swap ---
  console.log("\nInitializing reserves for Vulnerable Swap...");
  // Approve the swap contract to pull tokens from deployer's balance
  await fuelUnits.approve(vulnerableSwapAddress, ethers.parseEther("100000"));
  await tyreSets.approve(vulnerableSwapAddress, ethers.parseEther("100000"));
  // Initialize with 100,000 of each token
  await vulnerableSwap.initializeReserves(ethers.parseEther("100000"), ethers.parseEther("100000"));
  console.log("Vulnerable Swap Reserves Initialized with 100,000 FUEL and 100,000 TYRE.");

  // --- Initialize Reserves for Hardened Swap ---
  console.log("Initializing reserves for Hardened Swap...");
  await fuelUnits.approve(hardenedSwapAddress, ethers.parseEther("100000"));
  await tyreSets.approve(hardenedSwapAddress, ethers.parseEther("100000"));
  await hardenedSwap.initializeReserves(ethers.parseEther("100000"), ethers.parseEther("100000"));
  console.log("Hardened Swap Reserves Initialized with 100,000 FUEL and 100,000 TYRE.");

  console.log("\nDeployment and Initialization Complete!");
  console.log("Record these addresses for your dashboard and demo:");
  console.log("FUEL Token Address:", fuelUnitsAddress);
  console.log("TYRE Token Address:", tyreSetsAddress);
  console.log("Vulnerable Swap Address:", vulnerableSwapAddress);
  console.log("Hardened Swap Address:", hardenedSwapAddress);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});