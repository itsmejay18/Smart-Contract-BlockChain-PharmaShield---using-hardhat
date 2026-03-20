import { publicClient, contract } from "../services/blockchain.js";

const [batchId] = process.argv.slice(2);

if (!batchId) {
  console.error("Usage: node scripts/getBatchStatus.js <batchId>");
  process.exit(1);
}

const status = await publicClient.readContract({
  ...contract,
  functionName: "getBatchStatus",
  args: [batchId],
});

const [
  exists,
  isValid,
  hashValue,
  metadataHash,
  manufactureDate,
  expirationDate,
  dispatchLocation,
  manufacturerId,
  manufacturer,
  createdAt,
] = status;

const payload = {
  exists,
  isValid,
  hashValue,
  metadataHash,
  manufactureDate: manufactureDate?.toString?.() ?? String(manufactureDate),
  expirationDate: expirationDate?.toString?.() ?? String(expirationDate),
  dispatchLocation,
  manufacturerId: manufacturerId?.toString?.() ?? String(manufacturerId),
  manufacturer,
  createdAt: createdAt?.toString?.() ?? String(createdAt),
};

console.log(JSON.stringify(payload));
