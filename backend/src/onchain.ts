import {
  ClarityType,
  getContractMapEntry,
  standardPrincipalCV,
  type ClarityValue,
  type TupleCV,
  type UIntCV,
} from '@stacks/transactions';
import { StacksMainnet, StacksTestnet } from '@stacks/network';

export type VaultStatus = {
  challengeId: string;
  sbtcStaked: string;
  usdcxStaked: string;
  streak: number;
  lastProofTs: number;
  slashTotal: string;
};

type ContractId = {
  contractAddress: string;
  contractName: string;
};

function parseContractId(id: string): ContractId | null {
  if (!id) return null;
  const [contractAddress, contractName] = id.split('.');
  if (!contractAddress || !contractName) return null;
  return { contractAddress, contractName };
}

function getNetwork() {
  const url = process.env.HIRO_API_BASE_URL;
  const mainnet = process.env.STACKS_NETWORK === 'mainnet';
  return mainnet ? new StacksMainnet(url ? { url } : undefined) : new StacksTestnet(url ? { url } : undefined);
}

function uintToString(value: UIntCV): string {
  return value.value.toString();
}

function uintToNumber(value: UIntCV): number {
  return Number(value.value);
}

export async function fetchVaultStatus(contractId: string, userPrincipal: string): Promise<VaultStatus | null> {
  const parsed = parseContractId(contractId);
  if (!parsed) return null;

  const mapKey = standardPrincipalCV(userPrincipal);
  const cv = await getContractMapEntry<ClarityValue>({
    contractAddress: parsed.contractAddress,
    contractName: parsed.contractName,
    mapName: 'vaults',
    mapKey,
    network: getNetwork(),
  });

  if (cv.type === ClarityType.OptionalNone) return null;
  if (cv.type !== ClarityType.Tuple) return null;

  const tuple = cv as TupleCV;
  return {
    challengeId: uintToString(tuple.data['challenge-id'] as UIntCV),
    sbtcStaked: uintToString(tuple.data['sbtc-staked'] as UIntCV),
    usdcxStaked: uintToString(tuple.data['usdcx-staked'] as UIntCV),
    streak: uintToNumber(tuple.data['streak'] as UIntCV),
    lastProofTs: uintToNumber(tuple.data['last-proof-ts'] as UIntCV),
    slashTotal: uintToString(tuple.data['slash-total'] as UIntCV),
  };
}

export async function fetchPendingRewards(contractId: string, userPrincipal: string): Promise<string> {
  const parsed = parseContractId(contractId);
  if (!parsed) return '0';

  const mapKey = standardPrincipalCV(userPrincipal);
  const cv = await getContractMapEntry<ClarityValue>({
    contractAddress: parsed.contractAddress,
    contractName: parsed.contractName,
    mapName: 'pending-rewards',
    mapKey,
    network: getNetwork(),
  });

  if (cv.type === ClarityType.OptionalNone) return '0';
  if (cv.type !== ClarityType.UInt) return '0';
  return uintToString(cv as UIntCV);
}
