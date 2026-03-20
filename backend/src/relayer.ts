import {
  AnchorMode,
  PostConditionMode,
  makeContractCall,
  broadcastTransaction,
  uintCV,
  bufferCV,
  standardPrincipalCV,
  type ClarityValue,
} from '@stacks/transactions';
import { StacksMainnet, StacksTestnet } from '@stacks/network';

export type RelayerConfig = {
  privateKey: string;
  contractAddress: string;
  networkName: 'testnet' | 'mainnet';
};

export type RelayerCall = {
  contractName: string;
  functionName: string;
  functionArgs: ClarityValue[];
};

const MIN_FEE = 3000;
const RETRY_LIMIT = 2;

function getNetwork(networkName: 'testnet' | 'mainnet') {
  return networkName === 'mainnet' ? new StacksMainnet() : new StacksTestnet();
}

async function getNonce(coreApiUrl: string, address: string): Promise<number> {
  const response = await fetch(`${coreApiUrl}/v2/accounts/${address}?proof=0`);
  if (!response.ok) throw new Error(`nonce_fetch_failed:${response.status}`);
  const data = (await response.json()) as { nonce?: number };
  return Number(data.nonce ?? 0);
}

export async function submitRelayedContractCall(config: RelayerConfig, call: RelayerCall): Promise<string> {
  const network = getNetwork(config.networkName);
  let nonce = await getNonce(network.coreApiUrl, config.contractAddress);
  console.log("CONFIG", call, call.contractName)

  for (let attempt = 0; attempt < RETRY_LIMIT; attempt += 1) {
    try {
      const tx = await makeContractCall({
        contractAddress: config.contractAddress,
        contractName: call.contractName,
        functionName: call.functionName,
        functionArgs: call.functionArgs,
        senderKey: config.privateKey,
        network,
        anchorMode: AnchorMode.Any,
        postConditionMode: PostConditionMode.Deny,
        fee: MIN_FEE,
        nonce,
      });

      const response = await broadcastTransaction(tx, network);
      if ('error' in response) {
        console.log(response)
        throw new Error(response.reason || response.error || 'broadcast_failed');
      }

      return response.txid;
    } catch (error) {
      if (attempt === RETRY_LIMIT - 1) throw error;
      nonce += 1;
    }
  }

  throw new Error('relayer_failed');
}

export function buildVerifyAndSubmitArgs(proofHex: string, workoutHashHex: string, timestamp: number): ClarityValue[] {
  const proof = proofHex.replace(/^0x/, '');
  const hash = workoutHashHex.replace(/^0x/, '');
  return [bufferCV(Buffer.from(proof, 'hex')), bufferCV(Buffer.from(hash, 'hex')), uintCV(timestamp)];
}

export function buildJoinArgs(challengeId: number, sbtcAmount: number, usdcxAmount: number): ClarityValue[] {
  return [uintCV(challengeId), uintCV(sbtcAmount), uintCV(usdcxAmount)];
}

export function buildClaimArgs(): ClarityValue[] {
  return [];
}

export function buildPrincipalArg(address: string): ClarityValue {
  return standardPrincipalCV(address);
}
