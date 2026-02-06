import { createPublicClient, createWalletClient, http } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { polygonAmoy } from "viem/chains";
import fs from "fs";
import dotenv from "dotenv";

dotenv.config();

const { AMOY_RPC, PRIVATE_KEY, CONTRACT_ADDRESS } = process.env;

if (!AMOY_RPC || !PRIVATE_KEY || !CONTRACT_ADDRESS) {
  throw new Error(
    "Missing AMOY_RPC, PRIVATE_KEY, or CONTRACT_ADDRESS in environment."
  );
}

const account = privateKeyToAccount(PRIVATE_KEY);

const abiPath = new URL("../abi/PharmaShield.json", import.meta.url);
const abiJson = JSON.parse(fs.readFileSync(abiPath, "utf8"));

export const publicClient = createPublicClient({
  chain: polygonAmoy,
  transport: http(AMOY_RPC),
});

export const walletClient = createWalletClient({
  chain: polygonAmoy,
  transport: http(AMOY_RPC),
  account,
});

export const contract = {
  address: CONTRACT_ADDRESS,
  abi: abiJson.abi,
};
