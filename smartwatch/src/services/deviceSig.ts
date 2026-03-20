import crypto from 'node:crypto';
import { DEVICE_SHARED_SECRET } from '../config.js';

export function buildDeviceMessage(
  watchUserId: string,
  walletAddress: string,
  steps: number,
  timestamp: number
): string {
  return `${watchUserId}:${walletAddress}:${steps}:${timestamp}`;
}

export function signDevicePayload(
  watchUserId: string,
  walletAddress: string,
  steps: number,
  timestamp: number
): string {
  if (!DEVICE_SHARED_SECRET) return 'simulator';
  const message = buildDeviceMessage(watchUserId, walletAddress, steps, timestamp);
  return crypto.createHmac('sha256', DEVICE_SHARED_SECRET).update(message).digest('hex');
}
