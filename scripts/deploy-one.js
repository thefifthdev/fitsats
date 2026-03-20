#!/usr/bin/env node
const {
  makeContractDeploy,
  broadcastTransaction,
  AnchorMode,
  PostConditionMode,
  getAddressFromPrivateKey,
  TransactionVersion,
} = require('@stacks/transactions');
const { StacksMainnet, StacksTestnet } = require('@stacks/network');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

const [, , contractName, contractPath, ...rest] = process.argv;
const args = new Set(rest);

if (!contractName || !contractPath) {
  console.error('Usage: node scripts/deploy-one.js <contract-name> <contract-path> [--nonce=N]');
  process.exit(1);
}

const NETWORK = process.env.STACKS_NETWORK === 'mainnet' ? new StacksMainnet() : new StacksTestnet();
const PRIVATE_KEY = process.env.STACKS_PRIVATE_KEY;
const GAS_BUFFER = 1.1;

if (!PRIVATE_KEY) {
  console.error('Missing STACKS_PRIVATE_KEY in environment.');
  process.exit(1);
}

function estimateGasFee(codeBody) {
  const baselineFee = 5000;
  const bytesMultiplier = 10;
  const contractSize = Buffer.from(codeBody).length;
  return Math.ceil((baselineFee + contractSize * bytesMultiplier) * GAS_BUFFER);
}

async function getCurrentNonce(address) {
  try {
    const response = await fetch(`${NETWORK.coreApiUrl}/v2/accounts/${address}?proof=0`);
    const data = await response.json();
    return Number(data.nonce || 0);
  } catch (_) {
    return 0;
  }
}

async function main() {
  const resolvedPath = path.resolve(process.cwd(), contractPath);
  const codeBody = fs.readFileSync(resolvedPath, 'utf8');

  const deployerAddress = getAddressFromPrivateKey(
    PRIVATE_KEY,
    NETWORK.version === TransactionVersion.Mainnet ? TransactionVersion.Mainnet : TransactionVersion.Testnet
  );

  let nonce = await getCurrentNonce(deployerAddress);
  for (const arg of args) {
    if (arg.startsWith('--nonce=')) {
      const override = Number(arg.split('=')[1]);
      if (!Number.isNaN(override)) nonce = override;
    }
  }

  console.log(`Deploying ${contractName} from ${deployerAddress} on ${process.env.STACKS_NETWORK || 'testnet'}`);
  console.log(`  file: ${resolvedPath}`);
  console.log(`  nonce: ${nonce}`);

  const txOptions = {
    contractName,
    codeBody,
    senderKey: PRIVATE_KEY,
    network: NETWORK,
    anchorMode: AnchorMode.Any,
    postConditionMode: PostConditionMode.Deny,
    fee: estimateGasFee(codeBody),
    nonce,
  };

  const transaction = await makeContractDeploy(txOptions);
  const response = await broadcastTransaction(transaction, NETWORK);

  if (response.error) {
    throw new Error(response.reason || response.error);
  }

  console.log(`  [ok] ${deployerAddress}.${contractName} -> ${response.txid}`);
}

main().catch((error) => {
  console.error(`[err] ${contractName} -> ${error.message}`);
  process.exit(1);
});

