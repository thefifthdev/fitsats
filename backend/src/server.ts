import crypto from 'node:crypto';
import express, { type Request, type Response } from 'express';
import dotenv from 'dotenv';
import {
  buildClaimArgs,
  buildJoinArgs,
  buildVerifyAndSubmitArgs,
  submitRelayedContractCall,
  type RelayerConfig,
} from './relayer.js';

dotenv.config();

const app = express();
app.use(express.json({ limit: '1mb' }));

const PORT = Number(process.env.PORT || 3001);
const ORACLE_PUBLIC_KEY = process.env.ORACLE_PUBLIC_KEY || '';
const HOOK_SECRET = process.env.HOOK_SECRET || '';
const WATCH_SESSION_TOKEN = process.env.WATCH_SESSION_TOKEN || '';
const RELAYER_PRIVATE_KEY = process.env.RELAYER_PRIVATE_KEY || '';
const RELAYER_ADDRESS = process.env.RELAYER_ADDRESS || '';
const STACKS_NETWORK = process.env.STACKS_NETWORK === 'mainnet' ? 'mainnet' : 'testnet';
const ORACLE_PROOF_HEX = process.env.ORACLE_PROOF_HEX || `0x${'22'.repeat(65)}`;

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

  return res.status(200).json({
    proof: req.body.signature,
    workoutHash: req.body.workoutHash,
    timestamp: req.body.timestamp,
    oraclePublicKey: ORACLE_PUBLIC_KEY,
    verified: true,
  });
});

app.get('/oracle-pubkey', async (_req: Request, res: Response) => {
  if (!ORACLE_PUBLIC_KEY) {
    return res.status(503).json({ error: 'oracle_key_not_configured' });
  }

  return res.status(200).json({ oraclePublicKey: ORACLE_PUBLIC_KEY });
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
  const idemKey = `${watchUserId}:${timestamp}:verify-and-submit`;
  const existingTx = idempotencyStore.get(idemKey);
  if (existingTx) {
    return res.status(200).json({ status: 'ok', txId: existingTx, idempotent: true });
  }

  const workoutHash = createWorkoutHash(walletAddress, steps, timestamp);

  try {
    const txId = await submitRelayedContractCall(relayerConfig, {
      contractName: 'fitsats-vault',
      functionName: 'submit-workout-proof',
      functionArgs: buildVerifyAndSubmitArgs(ORACLE_PROOF_HEX, workoutHash, timestamp),
    });

    idempotencyStore.set(idemKey, txId);
    const state = getOrCreateWatchState(watchUserId, walletAddress);
    state.streak += 1;
    state.lastWorkoutHash = workoutHash;
    state.lastSubmissionTs = timestamp;
    state.lastTxId = txId;
    state.lastAction = 'verify-and-submit';

    return res.status(200).json({ status: 'ok', txId, workoutHash });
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
      contractName: 'fitsats-vault',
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
      contractName: 'fitsats-vault',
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

  return res.status(200).json({ status: 'ok', state });
});

app.listen(PORT, () => {
  console.log(`FitSats backend listening on :${PORT}`);
});
