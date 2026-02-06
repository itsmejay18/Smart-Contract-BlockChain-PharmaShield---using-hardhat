import { publicClient, contract } from "../services/blockchain.js";

const [batchId, hashValue] = process.argv.slice(2);

if (!batchId || !hashValue) {
  console.error("Usage: node scripts/verifyBatch.js <batchId> <hashValue>");
  process.exit(1);
}

const isValid = await publicClient.readContract({
  ...contract,
  functionName: "verifyBatch",
  args: [batchId, hashValue],
});

console.log(isValid ? "VALID" : "FAKE");
