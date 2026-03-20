#!/usr/bin/env node
const {
  makeContractCall,
  broadcastTransaction,
  AnchorMode,
  PostConditionMode,
  uintCV,
  bufferCV,
  standardPrincipalCV,
  contractPrincipalCV,
} = require('@stacks/transactions');
const { StacksMainnet, StacksTestnet } = require('@stacks/network');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

const NETWORK = process.env.STACKS_NETWORK === 'mainnet' ? new StacksMainnet() : new StacksTestnet();
const PRIVATE_KEY = process.env.STACKS_PRIVATE_KEY;
const DEPLOYER_ADDRESS = process.env.DEPLOYER_ADDRESS;
const MIN_GAS_FEE = 2000;
const INTERACTION_DELAY = 15000;

if (!PRIVATE_KEY || !DEPLOYER_ADDRESS) {
  console.error('Missing STACKS_PRIVATE_KEY or DEPLOYER_ADDRESS in environment.');
  process.exit(1);
}

const interactions = [
  {
    contractName: 'fitsats-vault',
    functionName: 'join-challenge',
    functionArgs: [uintCV(1), uintCV(1000), uintCV(1000)],
    description: 'Join challenge with placeholder stake amounts',
  },
  {
    contractName: 'fitsats-oracle-consumer',
    functionName: 'is-proof-used',
    functionArgs: [standardPrincipalCV(DEPLOYER_ADDRESS), uintCV(1)],
    description: 'Probe replay-protection key for deployer',
  },
  {
    contractName: 'fitsats-reward-pool',
    functionName: 'sponsor-deposit',
    functionArgs: [uintCV(100)],
    description: 'Seed reward pool with placeholder sponsor amount',
  },
];

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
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

async function executeInteraction(entry, nonce) {
  const txOptions = {
    contractAddress: DEPLOYER_ADDRESS,
    contractName: entry.contractName,
    functionName: entry.functionName,
    functionArgs: entry.functionArgs,
    senderKey: PRIVATE_KEY,
    network: NETWORK,
    anchorMode: AnchorMode.Any,
    postConditionMode: PostConditionMode.Allow,
    fee: MIN_GAS_FEE,
    nonce,
  };

  const transaction = await makeContractCall(txOptions);
  const response = await broadcastTransaction(transaction, NETWORK);
  if (response.error) throw new Error(response.reason || response.error);
  return response.txid;
}

async function main() {
  let nonce = await getCurrentNonce(DEPLOYER_ADDRESS);
  const result = { successfulInteractions: [], failedInteractions: [] };

  for (const entry of interactions) {
    try {
      const txId = await executeInteraction(entry, nonce);
      result.successfulInteractions.push({ ...entry, txId });
      console.log(`[ok] ${entry.description} -> ${txId}`);
      nonce += 1;
      await sleep(INTERACTION_DELAY);
    } catch (error) {
      result.failedInteractions.push({ ...entry, error: error.message });
      console.log(`[err] ${entry.description} -> ${error.message}`);
    }
  }

  fs.writeFileSync(path.join(__dirname, '..', 'interaction-report.json'), JSON.stringify(result, null, 2));
  if (result.failedInteractions.length > 0) process.exit(1);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
