import { walletClient, contract } from "../services/blockchain.js";

const [batchId] = process.argv.slice(2);

if (!batchId) {
  console.error("Usage: node scripts/reportFake.js <batchId>");
  process.exit(1);
}

const tx = await walletClient.writeContract({
  ...contract,
  functionName: "reportFake",
  args: [batchId],
});

console.log(tx);
