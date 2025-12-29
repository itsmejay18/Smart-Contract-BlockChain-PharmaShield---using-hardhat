import hardhatToolboxViemPlugin from "@nomicfoundation/hardhat-toolbox-viem";
import hardhatViemPlugin from "@nomicfoundation/hardhat-viem";
import hardhatEthersPlugin from "@nomicfoundation/hardhat-ethers";
import { defineConfig } from "hardhat/config";
import * as dotenv from "dotenv";
dotenv.config();

export default defineConfig({
  plugins: [hardhatToolboxViemPlugin, hardhatViemPlugin, hardhatEthersPlugin],
  solidity: "0.8.28",
  networks: {
    amoy: {
      type: "http",
      url: process.env.ALCHEMY_URL!,
      accounts: [process.env.PRIVATE_KEY!],
    },
  },
});
