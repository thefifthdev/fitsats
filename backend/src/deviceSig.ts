import crypto from 'node:crypto';
import { normalizeHexInput } from './oracle.js';

export type DevicePayload = {
  watchUserId: string;
  walletAddress: string;
  steps: number;
  timestamp: number;
};

type DeviceVerification = {
  ok: boolean;
  verified: boolean;
  error?: string;
};

const DEVICE_SHARED_SECRET = process.env.DEVICE_SHARED_SECRET || '';
const REQUIRE_DEVICE_SIG = process.env.REQUIRE_DEVICE_SIG === 'true';
const MAX_SKEW_SECONDS = Number(process.env.MAX_TIMESTAMP_SKEW_SECONDS || 900);

export function buildDeviceMessage(payload: DevicePayload): string {
  return `${payload.watchUserId}:${payload.walletAddress}:${payload.steps}:${payload.timestamp}`;
}

function timingSafeEqualHex(a: string, b: string): boolean {
  const aBuf = Buffer.from(normalizeHexInput(a), 'hex');
  const bBuf = Buffer.from(normalizeHexInput(b), 'hex');
  if (aBuf.length !== bBuf.length) return false;
  return crypto.timingSafeEqual(aBuf, bBuf);
}

function validateTimestamp(ts: number): boolean {
  if (!Number.isFinite(ts) || ts <= 0) return false;
  const now = Math.floor(Date.now() / 1000);
  return Math.abs(now - ts) <= MAX_SKEW_SECONDS;
}

export function verifyDeviceSignature(payload: DevicePayload, deviceSig: string): DeviceVerification {
  if (!validateTimestamp(payload.timestamp)) {
    return { ok: false, verified: false, error: 'device_timestamp_out_of_range' };
  }

  if (!DEVICE_SHARED_SECRET) {
    if (REQUIRE_DEVICE_SIG) {
      return { ok: false, verified: false, error: 'device_sig_not_configured' };
    }
    return { ok: true, verified: false };
  }

  if (!deviceSig) {
    return { ok: false, verified: false, error: 'device_sig_missing' };
  }

  const message = buildDeviceMessage(payload);
  const expected = crypto.createHmac('sha256', DEVICE_SHARED_SECRET).update(message).digest('hex');

  if (!timingSafeEqualHex(expected, deviceSig)) {
    return { ok: false, verified: false, error: 'device_sig_invalid' };
  }

  return { ok: true, verified: true };
}
