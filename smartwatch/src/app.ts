import {
  claimRewardsFromWatch,
  getWatchState,
  joinChallengeFromWatch,
  verifyAndSubmitFromWatch,
} from './backendClient.js';
import { signDevicePayload } from './services/deviceSig.js';

async function runWatchFlow() {
  const watchUserId = 'watch-user-001';
  const walletAddress = 'STTESTADDRESS';
  const timestamp = Math.floor(Date.now() / 1000);

  console.log('FitSats backend-assisted smartwatch flow booting...');

  const joinResult = await joinChallengeFromWatch({
    watchUserId,
    walletAddress,
    challengeId: 1,
    sbtcAmount: 1000,
    usdcxAmount: 1000,
  }).catch((error) => ({ error: error instanceof Error ? error.message : 'join_failed' }));

  console.log('Join result:', joinResult);

  const verifyResult = await verifyAndSubmitFromWatch({
    watchUserId,
    walletAddress,
    steps: 7500,
    timestamp,
    deviceSig: signDevicePayload(watchUserId, walletAddress, 7500, timestamp),
  }).catch((error) => ({ error: error instanceof Error ? error.message : 'verify_failed' }));

  console.log('Verify result:', verifyResult);

  const claimResult = await claimRewardsFromWatch(watchUserId, walletAddress).catch((error) => ({
    error: error instanceof Error ? error.message : 'claim_failed',
  }));

  console.log('Claim result:', claimResult);

  const state = await getWatchState(watchUserId).catch((error) => ({
    error: error instanceof Error ? error.message : 'state_failed',
  }));

  console.log('Watch state:', state);
}

runWatchFlow().catch((error) => {
  console.error(error);
  process.exit(1);
});
