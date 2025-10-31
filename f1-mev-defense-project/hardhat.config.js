require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config(); // Add this line

const SEPOLIA_RPC_URL = process.env.SEPOLIA_RPC_URL || "https://eth-sepolia.g.alchemy.com/v2/Z0WFyce98O8zM-o60-ydT"; // Fallback for safety
const PRIVATE_KEY = process.env.PRIVATE_KEY || "2582eaf54ba7b7b0c00ab6035a462af88e581f51408f9911923a02b4f5ae9103"; // Fallback for safety

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: "0.8.24", // Use a specific version for consistency
  networks: {
    sepolia: {
      url: SEPOLIA_RPC_URL,
      accounts: [PRIVATE_KEY],
    },
  },
};