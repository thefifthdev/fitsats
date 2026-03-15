export function createWorkoutHash(walletAddress: string, steps: number, timestamp: number): string {
  const raw = `${walletAddress}:${steps}:${timestamp}`;
  let hash = 0;

  for (let i = 0; i < raw.length; i += 1) {
    hash = (hash << 5) - hash + raw.charCodeAt(i);
    hash |= 0;
  }

  const normalized = Math.abs(hash).toString(16).padStart(64, '0').slice(0, 64);
  return `0x${normalized}`;
}
