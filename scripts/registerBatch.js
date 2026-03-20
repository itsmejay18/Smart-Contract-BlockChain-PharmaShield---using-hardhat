#!/usr/bin/env node
import { ethers } from "ethers";
import fs from "fs";
import dotenv from "dotenv";

dotenv.config();

const { AMOY_RPC, PRIVATE_KEY, CONTRACT_ADDRESS } = process.env;

if (!AMOY_RPC || !PRIVATE_KEY || !CONTRACT_ADDRESS) {
  console.error("Missing AMOY_RPC, PRIVATE_KEY, or CONTRACT_ADDRESS in environment.");
  process.exit(1);
}

const [batchId, hashValue, metadataHash, manufactureDate, expirationDate, dispatchLocation, manufacturerId] =
  process.argv.slice(2);

if (!batchId || !hashValue || !metadataHash || !manufactureDate || !expirationDate || !dispatchLocation || !manufacturerId) {
  console.error(
    "Usage: node scripts/registerBatch.js <batchId> <hashValue> <metadataHash> <manufactureDate> <expirationDate> <dispatchLocation> <manufacturerId>"
  );
  process.exit(1);
}

// Load ABI
const abiPath = new URL("../abi/PharmaShield.json", import.meta.url);
const abiJson = JSON.parse(fs.readFileSync(abiPath, "utf8"));

async function main() {
  const provider = new ethers.JsonRpcProvider(AMOY_RPC);
  const wallet = new ethers.Wallet(PRIVATE_KEY, provider);
  const contract = new ethers.Contract(CONTRACT_ADDRESS, abiJson.abi, wallet);

  const registeredWallet = await contract.manufacturerWallets(manufacturerId);
  if (registeredWallet === ethers.ZeroAddress) {
    const owner = await contract.owner();
    if (owner.toLowerCase() === wallet.address.toLowerCase()) {
      const regTx = await contract.registerManufacturer(manufacturerId, wallet.address);
      await regTx.wait();
    } else {
      console.error("Manufacturer not registered for this wallet.");
      process.exit(1);
    }
  } else if (registeredWallet.toLowerCase() !== wallet.address.toLowerCase()) {
    console.error("Wallet is not authorized for this manufacturer.");
    process.exit(1);
  }

  const tx = await contract.registerBatch(
    batchId,
    hashValue,
    metadataHash,
    BigInt(manufactureDate),
    BigInt(expirationDate),
    dispatchLocation,
    manufacturerId
  );
  const receipt = await tx.wait();

  // Output ONLY the tx hash so the caller can capture it
  console.log(receipt?.hash || tx?.hash);
}

main().catch((err) => {
  console.error(err?.message || err);
  process.exit(1);
});
