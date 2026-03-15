import { API_BASE_URL, WATCH_SESSION_TOKEN } from './config.js';

export type WatchVerifyRequest = {
  watchUserId: string;
  walletAddress: string;
  steps: number;
  timestamp: number;
  deviceSig: string;
};

export type WatchJoinRequest = {
  watchUserId: string;
  walletAddress: string;
  challengeId: number;
  sbtcAmount: number;
  usdcxAmount: number;
};

function watchHeaders() {
  const headers: Record<string, string> = { 'content-type': 'application/json' };
  if (WATCH_SESSION_TOKEN) {
    headers.authorization = `Bearer ${WATCH_SESSION_TOKEN}`;
  }
  return headers;
}

export async function verifyAndSubmitFromWatch(payload: WatchVerifyRequest) {
  const response = await fetch(`${API_BASE_URL}/watch/verify-and-submit`, {
    method: 'POST',
    headers: watchHeaders(),
    body: JSON.stringify(payload),
  });

  if (!response.ok) throw new Error(`watch verify-and-submit failed: ${response.status}`);
  return response.json();
}

export async function joinChallengeFromWatch(payload: WatchJoinRequest) {
  const response = await fetch(`${API_BASE_URL}/watch/join-challenge`, {
    method: 'POST',
    headers: watchHeaders(),
    body: JSON.stringify(payload),
  });

  if (!response.ok) throw new Error(`watch join-challenge failed: ${response.status}`);
  return response.json();
}

export async function claimRewardsFromWatch(watchUserId: string, walletAddress: string) {
  const response = await fetch(`${API_BASE_URL}/watch/claim-rewards`, {
    method: 'POST',
    headers: watchHeaders(),
    body: JSON.stringify({ watchUserId, walletAddress }),
  });

  if (!response.ok) throw new Error(`watch claim-rewards failed: ${response.status}`);
  return response.json();
}

export async function getWatchState(watchUserId: string) {
  const response = await fetch(`${API_BASE_URL}/watch/state/${watchUserId}`, {
    headers: watchHeaders(),
  });

  if (!response.ok) throw new Error(`watch state failed: ${response.status}`);
  return response.json();
}
