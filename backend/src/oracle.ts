import fs from 'node:fs';
import path from 'node:path';
import { createPrivateKey } from 'node:crypto';
import {
  compressPublicKey,
  createStacksPrivateKey,
  getPublicKey,
  publicKeyToString,
  signMessageHashRsv,
  type StacksPrivateKey,
} from '@stacks/transactions';

type OracleKeys = {
  privateKeyHex?: string;
  publicKeyHex: string;
};

type OracleState = {
  keys?: OracleKeys;
  error?: string;
};

const cachedState: OracleState = {};

function normalizeHex(input: string): string {
  return input.replace(/^0x/i, '').replace(/[^a-f0-9]/gi, '').toLowerCase();
}

function base64UrlToBuffer(input: string): Buffer {
  const padded = input.replace(/-/g, '+').replace(/_/g, '/');
  const padLength = padded.length % 4 === 0 ? 0 : 4 - (padded.length % 4);
  return Buffer.from(padded + '='.repeat(padLength), 'base64');
}

type JwkKey = { d?: string };

function loadPrivateKeyFromPem(pemPath: string): string {
  const pem = fs.readFileSync(pemPath, 'utf8');
  const keyObj = createPrivateKey(pem);
  const jwk = keyObj.export({ format: 'jwk' }) as JwkKey;
  if (!jwk.d) {
    throw new Error('oracle_private_key_missing');
  }
  return Buffer.from(base64UrlToBuffer(jwk.d)).toString('hex');
}

function derivePublicKeyHex(privateKeyHex: string): string {
  const stacksPrivateKey: StacksPrivateKey = createStacksPrivateKey(privateKeyHex);
  const compressed = compressPublicKey(getPublicKey(stacksPrivateKey).data);
  return publicKeyToString(compressed);
}

export function getOracleKeys(): OracleState {
  if (cachedState.keys || cachedState.error) return cachedState;

  try {
    const envPrivateKey = normalizeHex(process.env.ORACLE_PRIVATE_KEY || '');
    const pemPathEnv = process.env.ORACLE_PRIVATE_KEY_PEM_PATH;
    const pemCandidates = [
      pemPathEnv,
      path.resolve(process.cwd(), 'oracle-private.pem'),
      path.resolve(process.cwd(), '..', 'oracle-private.pem'),
    ].filter((candidate): candidate is string => Boolean(candidate));

    let privateKeyHex = envPrivateKey;
    if (!privateKeyHex) {
      const existing = pemCandidates.find((candidate) => fs.existsSync(candidate));
      if (existing) {
        privateKeyHex = loadPrivateKeyFromPem(existing);
      }
    }

    let publicKeyHex = normalizeHex(process.env.ORACLE_PUBLIC_KEY || '');
    if (privateKeyHex) {
      const derived = normalizeHex(derivePublicKeyHex(privateKeyHex));
      if (!publicKeyHex) {
        publicKeyHex = derived;
      } else if (publicKeyHex !== derived) {
        throw new Error('oracle_public_key_mismatch');
      }
    }

    if (!publicKeyHex) {
      throw new Error('oracle_public_key_not_configured');
    }

    cachedState.keys = { privateKeyHex: privateKeyHex || undefined, publicKeyHex };
    return cachedState;
  } catch (error) {
    cachedState.error = error instanceof Error ? error.message : 'oracle_key_error';
    return cachedState;
  }
}

export function signOracleProof(messageHashHex: string, privateKeyHex: string): string {
  const stacksPrivateKey = createStacksPrivateKey(normalizeHex(privateKeyHex));
  const signature = signMessageHashRsv({
    messageHash: normalizeHex(messageHashHex),
    privateKey: stacksPrivateKey,
  });
  return signature.data;
}

export function normalizeHexInput(input: string): string {
  return normalizeHex(input);
}
