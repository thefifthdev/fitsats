import crypto from 'node:crypto';
import express, { type Request, type Response } from 'express';
import dotenv from 'dotenv';
import {
  buildClaimArgs,
  buildJoinArgs,
  buildPrincipalArg,
  buildVerifyAndSubmitArgs,
  submitRelayedContractCall,
  type RelayerConfig,
} from './relayer.js';
import { getOracleKeys, normalizeHexInput, signOracleProof } from './oracle.js';
import { verifyDeviceSignature } from './deviceSig.js';
import { fetchPendingRewards, fetchVaultStatus } from './onchain.js';

dotenv.config();

const app = express();
app.use(express.json({ limit: '1mb' }));

const PORT = Number(process.env.PORT || 3001);
const HOOK_SECRET = process.env.HOOK_SECRET || '';
const WATCH_SESSION_TOKEN = process.env.WATCH_SESSION_TOKEN || '';
const RELAYER_PRIVATE_KEY = process.env.RELAYER_PRIVATE_KEY || '';
const RELAYER_ADDRESS = process.env.RELAYER_ADDRESS || '';
const STACKS_NETWORK = process.env.STACKS_NETWORK === 'mainnet' ? 'mainnet' : 'testnet';
const ORACLE_PROOF_HEX = process.env.ORACLE_PROOF_HEX || '';
const FITSATS_VAULT = process.env.FITSATS_VAULT || '';
const FITSATS_REWARD_POOL = process.env.FITSATS_REWARD_POOL || '';
const FITSATS_VAULT_CONTRACT_NAME = process.env.FITSATS_VAULT_CONTRACT_NAME || 'fitsats-vault';
const ADMIN_BEARER_TOKEN = process.env.ADMIN_BEARER_TOKEN || '';
const SLASH_INACTIVITY_SECONDS = Number(process.env.SLASH_INACTIVITY_SECONDS || 86400);
const SLASH_WATCHLIST = (process.env.SLASH_WATCHLIST || '')
  .split(',')
  .map((entry) => entry.trim())
  .filter(Boolean);
const CHAIN_STATE_ENABLED = process.env.CHAIN_STATE_ENABLED !== 'false';

const relayerConfig: RelayerConfig = {
  privateKey: RELAYER_PRIVATE_KEY,
  contractAddress: RELAYER_ADDRESS,
  networkName: STACKS_NETWORK,
};

type VerifyWorkoutRequest = {
  walletAddress: string;
  workoutHash: string;
  timestamp: number;
  signature: string;
};

type WatchVerifyAndSubmitRequest = {
  watchUserId: string;
  walletAddress: string;
  steps: number;
  timestamp: number;
  deviceSig: string;
};

type WatchJoinRequest = {
  watchUserId: string;
  walletAddress: string;
  challengeId: number;
  sbtcAmount: number;
  usdcxAmount: number;
};

type WatchClaimRequest = {
  watchUserId: string;
  walletAddress: string;
};

type WatchState = {
  watchUserId: string;
  walletAddress: string;
  streak: number;
  lastWorkoutHash: string;
  lastSubmissionTs: number;
  lastTxId: string;
  pendingRewards: string;
  lastAction: 'verify-and-submit' | 'join-challenge' | 'claim-rewards' | 'none';
};

const watchStateStore = new Map<string, WatchState>();
const idempotencyStore = new Map<string, string>();

function validateVerifyWorkoutBody(body: Partial<VerifyWorkoutRequest>): body is VerifyWorkoutRequest {
  return (
    typeof body.walletAddress === 'string' &&
    typeof body.workoutHash === 'string' &&
    typeof body.timestamp === 'number' &&
    typeof body.signature === 'string'
  );
}

function validateWatchVerifyBody(body: Partial<WatchVerifyAndSubmitRequest>): body is WatchVerifyAndSubmitRequest {
  return (
    typeof body.watchUserId === 'string' &&
    typeof body.walletAddress === 'string' &&
    typeof body.steps === 'number' &&
    typeof body.timestamp === 'number' &&
    typeof body.deviceSig === 'string'
  );
}

function validateWatchJoinBody(body: Partial<WatchJoinRequest>): body is WatchJoinRequest {
  return (
    typeof body.watchUserId === 'string' &&
    typeof body.walletAddress === 'string' &&
    typeof body.challengeId === 'number' &&
    typeof body.sbtcAmount === 'number' &&
    typeof body.usdcxAmount === 'number'
  );
}

function validateWatchClaimBody(body: Partial<WatchClaimRequest>): body is WatchClaimRequest {
  return typeof body.watchUserId === 'string' && typeof body.walletAddress === 'string';
}

function requireWatchAuth(req: Request, res: Response): boolean {
  if (!WATCH_SESSION_TOKEN) return true;
  const auth = req.header('authorization') || '';
  if (auth !== `Bearer ${WATCH_SESSION_TOKEN}`) {
    res.status(401).json({ error: 'unauthorized_watch_session' });
    return false;
  }
  return true;
}

function ensureRelayerConfigured(res: Response): boolean {
  if (!RELAYER_PRIVATE_KEY || !RELAYER_ADDRESS) {
    res.status(503).json({ error: 'relayer_not_configured' });
    return false;
  }
  return true;
}

function requireAdminAuth(req: Request, res: Response): boolean {
  if (!ADMIN_BEARER_TOKEN) return true;
  const auth = req.header('authorization') || '';
  if (auth !== `Bearer ${ADMIN_BEARER_TOKEN}`) {
    res.status(401).json({ error: 'unauthorized_admin' });
    return false;
  }
  return true;
}

function createWorkoutHash(walletAddress: string, steps: number, timestamp: number): string {
  const value = `${walletAddress}:${steps}:${timestamp}`;
  return `0x${crypto.createHash('sha256').update(value).digest('hex')}`;
}

function getOrCreateWatchState(watchUserId: string, walletAddress: string): WatchState {
  const existing = watchStateStore.get(watchUserId);
  if (existing) return existing;

  const state: WatchState = {
    watchUserId,
    walletAddress,
    streak: 0,
    lastWorkoutHash: '',
    lastSubmissionTs: 0,
    lastTxId: '',
    pendingRewards: '0',
    lastAction: 'none',
  };
  watchStateStore.set(watchUserId, state);
  return state;
}

app.post('/verify-workout', async (req: Request, res: Response) => {
  if (!validateVerifyWorkoutBody(req.body)) {
    return res.status(400).json({
      error: 'invalid_request',
      message: 'walletAddress, workoutHash, timestamp, and signature are required',
    });
  }

  const oracle = getOracleKeys();
  if (!oracle.keys && oracle.error) {
    return res.status(503).json({ error: oracle.error });
  }

  const proofHex =
    oracle.keys?.privateKeyHex
      ? signOracleProof(req.body.workoutHash, oracle.keys.privateKeyHex)
      : normalizeHexInput(ORACLE_PROOF_HEX);

  if (!proofHex) {
    return res.status(503).json({ error: 'oracle_key_not_configured' });
  }

  return res.status(200).json({
    proof: `0x${proofHex}`,
    workoutHash: req.body.workoutHash,
    timestamp: req.body.timestamp,
    oraclePublicKey: oracle.keys?.publicKeyHex,
    verified: true,
  });
});

app.get('/oracle-pubkey', async (_req: Request, res: Response) => {
  const oracle = getOracleKeys();
  if (!oracle.keys) {
    return res.status(503).json({ error: oracle.error || 'oracle_key_not_configured' });
  }

  return res.status(200).json({ oraclePublicKey: oracle.keys.publicKeyHex });
});

app.post('/hooks/vault-events', async (req: Request, res: Response) => {
  const auth = req.header('authorization') || '';
  if (HOOK_SECRET && auth !== `Bearer ${HOOK_SECRET}`) {
    return res.status(401).json({ error: 'unauthorized' });
  }

  const received = Array.isArray(req.body?.apply) ? req.body.apply.length : 0;
  return res.status(200).json({ status: 'ok', received });
});

app.post('/watch/verify-and-submit', async (req: Request, res: Response) => {
  if (!requireWatchAuth(req, res)) return;
  if (!ensureRelayerConfigured(res)) return;
  if (!validateWatchVerifyBody(req.body)) {
    return res.status(400).json({ error: 'invalid_request' });
  }

  const { watchUserId, walletAddress, steps, timestamp } = req.body;
  const deviceSig = req.body.deviceSig || '';
  const deviceCheck = verifyDeviceSignature(
    { watchUserId, walletAddress, steps, timestamp },
    deviceSig
  );
  if (!deviceCheck.ok) {
    return res.status(401).json({ error: deviceCheck.error || 'device_sig_invalid' });
  }

  const idemKey = `${watchUserId}:${timestamp}:verify-and-submit`;
  const existingTx = idempotencyStore.get(idemKey);
  if (existingTx) {
    return res.status(200).json({ status: 'ok', txId: existingTx, idempotent: true });
  }

  const workoutHash = createWorkoutHash(walletAddress, steps, timestamp);
  const oracle = getOracleKeys();
  if (!oracle.keys && oracle.error) {
    return res.status(503).json({ error: oracle.error });
  }
  const proofHex =
    oracle.keys?.privateKeyHex
      ? signOracleProof(workoutHash, oracle.keys.privateKeyHex)
      : normalizeHexInput(ORACLE_PROOF_HEX);

  if (!proofHex) {
    return res.status(503).json({ error: 'oracle_key_not_configured' });
  }

  try {
    const txId = await submitRelayedContractCall(relayerConfig, {
      contractName: FITSATS_VAULT_CONTRACT_NAME,
      functionName: 'submit-workout-proof',
      functionArgs: buildVerifyAndSubmitArgs(`0x${proofHex}`, workoutHash, timestamp),
    });

    idempotencyStore.set(idemKey, txId);
    const state = getOrCreateWatchState(watchUserId, walletAddress);
    state.streak += 1;
    state.lastWorkoutHash = workoutHash;
    state.lastSubmissionTs = timestamp;
    state.lastTxId = txId;
    state.lastAction = 'verify-and-submit';

    return res.status(200).json({
      status: 'ok',
      txId,
      workoutHash,
      deviceSigVerified: deviceCheck.verified,
    });
  } catch (error) {
    return res.status(502).json({
      error: 'relay_failed',
      message: error instanceof Error ? error.message : 'unknown_error',
    });
  }
});

app.post('/watch/join-challenge', async (req: Request, res: Response) => {
  if (!requireWatchAuth(req, res)) return;
  if (!ensureRelayerConfigured(res)) return;
  if (!validateWatchJoinBody(req.body)) {
    return res.status(400).json({ error: 'invalid_request' });
  }

  const { watchUserId, walletAddress, challengeId, sbtcAmount, usdcxAmount } = req.body;
  const idemKey = `${watchUserId}:${challengeId}:${sbtcAmount}:${usdcxAmount}:join`;
  const existingTx = idempotencyStore.get(idemKey);
  if (existingTx) {
    return res.status(200).json({ status: 'ok', txId: existingTx, idempotent: true });
  }

  try {
    const txId = await submitRelayedContractCall(relayerConfig, {
      contractName: FITSATS_VAULT_CONTRACT_NAME,
      functionName: 'join-challenge',
      functionArgs: buildJoinArgs(challengeId, sbtcAmount, usdcxAmount),
    });

    idempotencyStore.set(idemKey, txId);
    const state = getOrCreateWatchState(watchUserId, walletAddress);
    state.lastTxId = txId;
    state.lastAction = 'join-challenge';

    return res.status(200).json({ status: 'ok', txId });
  } catch (error) {
    return res.status(502).json({
      error: 'relay_failed',
      message: error instanceof Error ? error.message : 'unknown_error',
    });
  }
});

app.post('/watch/claim-rewards', async (req: Request, res: Response) => {
  if (!requireWatchAuth(req, res)) return;
  if (!ensureRelayerConfigured(res)) return;
  if (!validateWatchClaimBody(req.body)) {
    return res.status(400).json({ error: 'invalid_request' });
  }

  const { watchUserId, walletAddress } = req.body;
  const idemKey = `${watchUserId}:claim-rewards`;
  const existingTx = idempotencyStore.get(idemKey);
  if (existingTx) {
    return res.status(200).json({ status: 'ok', txId: existingTx, idempotent: true });
  }

  try {
    const txId = await submitRelayedContractCall(relayerConfig, {
      contractName: FITSATS_VAULT_CONTRACT_NAME,
      functionName: 'claim-rewards',
      functionArgs: buildClaimArgs(),
    });

    idempotencyStore.set(idemKey, txId);
    const state = getOrCreateWatchState(watchUserId, walletAddress);
    state.lastTxId = txId;
    state.lastAction = 'claim-rewards';

    return res.status(200).json({ status: 'ok', txId });
  } catch (error) {
    return res.status(502).json({
      error: 'relay_failed',
      message: error instanceof Error ? error.message : 'unknown_error',
    });
  }
});

app.get('/watch/state/:watchUserId', async (req: Request, res: Response) => {
  if (!requireWatchAuth(req, res)) return;
  const watchUserId = req.params.watchUserId;
  const state =
    watchStateStore.get(watchUserId) ??
    getOrCreateWatchState(watchUserId, 'unlinked-wallet');

  if (CHAIN_STATE_ENABLED && state.walletAddress && state.walletAddress !== 'unlinked-wallet') {
    try {
      if (FITSATS_VAULT) {
        const vault = await fetchVaultStatus(FITSATS_VAULT, state.walletAddress);
        if (vault) {
          state.streak = vault.streak;
          state.lastSubmissionTs = vault.lastProofTs;
        }
      }
      if (FITSATS_REWARD_POOL) {
        const pending = await fetchPendingRewards(FITSATS_REWARD_POOL, state.walletAddress);
        state.pendingRewards = pending;
      }
    } catch (_) {
      // Fall back to in-memory state when chain data is unavailable.
    }
  }

  return res.status(200).json({ status: 'ok', state });
});

app.post('/admin/slash-missed', async (req: Request, res: Response) => {
  if (!requireAdminAuth(req, res)) return;
  if (!ensureRelayerConfigured(res)) return;

  const users: string[] = Array.isArray(req.body?.users) ? req.body.users : SLASH_WATCHLIST;
  const cutoffTs =
    typeof req.body?.cutoffTs === 'number'
      ? req.body.cutoffTs
      : Math.floor(Date.now() / 1000) - SLASH_INACTIVITY_SECONDS;

  if (!users.length) {
    return res.status(400).json({ error: 'no_users_provided' });
  }
  if (!FITSATS_VAULT) {
    return res.status(503).json({ error: 'vault_not_configured' });
  }

  const slashed: string[] = [];
  const skipped: string[] = [];
  const errors: Array<{ user: string; error: string }> = [];

  for (const user of users) {
    try {
      const vault = await fetchVaultStatus(FITSATS_VAULT, user);
      if (!vault || vault.lastProofTs === 0 || vault.lastProofTs >= cutoffTs) {
        skipped.push(user);
        continue;
      }

      const txId = await submitRelayedContractCall(relayerConfig, {
        contractName: FITSATS_VAULT_CONTRACT_NAME,
        functionName: 'check-and-slash',
        functionArgs: [buildPrincipalArg(user)],
      });

      slashed.push(user);
      idempotencyStore.set(`${user}:slash:${cutoffTs}`, txId);
    } catch (error) {
      errors.push({
        user,
        error: error instanceof Error ? error.message : 'slash_failed',
      });
    }
  }

  return res.status(200).json({
    status: 'ok',
    cutoffTs,
    evaluated: users.length,
    slashed,
    skipped,
    errors,
  });
});

app.listen(PORT, () => {
  console.log(`FitSats backend listening on :${PORT}`);
});
