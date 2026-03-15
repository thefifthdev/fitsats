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

const NETWORK = process.env.STACKS_NETWORK === 'mainnet' ? new StacksMainnet() : new StacksTestnet();
const PRIVATE_KEY = process.env.STACKS_PRIVATE_KEY;
const DEPLOY_DELAY = 30000;
const GAS_BUFFER = 1.1;

const CONTRACT_SETS = {
  fitsats: [
    { name: 'fitsats-oracle-consumer', file: 'fitsats-oracle-consumer.clar' },
    { name: 'fitsats-reward-pool', file: 'fitsats-reward-pool.clar' },
    { name: 'fitsats-vault', file: 'fitsats-vault.clar' },
  ],
};

if (!PRIVATE_KEY) {
  console.error('Missing STACKS_PRIVATE_KEY in environment.');
  process.exit(1);
}

const deploymentState = {
  deployedContracts: [],
  failedDeployments: [],
  totalFees: 0,
};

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

function estimateGasFee(codeBody) {
  const baselineFee = 5000;
  const bytesMultiplier = 10;
  const contractSize = Buffer.from(codeBody).length;
  return Math.ceil((baselineFee + contractSize * bytesMultiplier) * GAS_BUFFER);
}

async function deployContract(contractName, codeBody, nonce) {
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

  return { txId: response.txid, fee: txOptions.fee };
}

async function main() {
  const deployerAddress = getAddressFromPrivateKey(
    PRIVATE_KEY,
    NETWORK.version === TransactionVersion.Mainnet ? TransactionVersion.Mainnet : TransactionVersion.Testnet
  );
  let nonce = await getCurrentNonce(deployerAddress);

  console.log(`Deploying from ${deployerAddress} on ${process.env.STACKS_NETWORK || 'testnet'}`);

  for (const [setName, contracts] of Object.entries(CONTRACT_SETS)) {
    console.log(`\n== ${setName} ==`);
    for (const contract of contracts) {
      const filePath = path.join(__dirname, '..', 'contracts', setName, contract.file);
      const codeBody = fs.readFileSync(filePath, 'utf8');

      try {
        const result = await deployContract(contract.name, codeBody, nonce);
        deploymentState.deployedContracts.push({
          contract: `${deployerAddress}.${contract.name}`,
          txId: result.txId,
          fee: result.fee,
        });
        deploymentState.totalFees += result.fee;
        console.log(`  [ok] ${contract.name} -> ${result.txId}`);
        nonce += 1;
        await sleep(DEPLOY_DELAY);
      } catch (error) {
        deploymentState.failedDeployments.push({
          contract: contract.name,
          error: error.message,
        });
        console.log(`  [err] ${contract.name} -> ${error.message}`);
      }
    }
  }

  fs.writeFileSync(
    path.join(__dirname, '..', 'deployment-report.json'),
    JSON.stringify(deploymentState, null, 2)
  );

  if (deploymentState.failedDeployments.length > 0) process.exit(1);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
