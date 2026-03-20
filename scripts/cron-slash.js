#!/usr/bin/env node
const dotenv = require('dotenv');

dotenv.config();

const API_BASE = process.env.FITSATS_API_BASE || 'http://localhost:3001';
const ADMIN_BEARER_TOKEN = process.env.ADMIN_BEARER_TOKEN || '';
const SLASH_WATCHLIST = (process.env.SLASH_WATCHLIST || '')
  .split(',')
  .map((entry) => entry.trim())
  .filter(Boolean);
const SLASH_INACTIVITY_SECONDS = Number(process.env.SLASH_INACTIVITY_SECONDS || 86400);
const CRON_INTERVAL_SECONDS = Number(process.env.CRON_INTERVAL_SECONDS || 3600);

if (!SLASH_WATCHLIST.length) {
  console.error('SLASH_WATCHLIST is empty. Provide comma-separated principals.');
  process.exit(1);
}

async function runOnce() {
  const cutoffTs = Math.floor(Date.now() / 1000) - SLASH_INACTIVITY_SECONDS;
  const res = await fetch(`${API_BASE}/admin/slash-missed`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      ...(ADMIN_BEARER_TOKEN ? { authorization: `Bearer ${ADMIN_BEARER_TOKEN}` } : {}),
    },
    body: JSON.stringify({ users: SLASH_WATCHLIST, cutoffTs }),
  });

  if (!res.ok) {
    const msg = await res.text().catch(() => '');
    throw new Error(`slash_failed:${res.status}:${msg}`);
  }

  return res.json();
}

let timer;

async function tick() {
  try {
    const result = await runOnce();
    console.log(`[slash] ok cutoff=${result.cutoffTs} slashed=${result.slashed?.length || 0}`);
  } catch (error) {
    console.error('[slash] err', error instanceof Error ? error.message : error);
  }
}

function start() {
  console.log(`Slash cron running every ${CRON_INTERVAL_SECONDS}s against ${API_BASE}`);
  tick();
  timer = setInterval(tick, CRON_INTERVAL_SECONDS * 1000);
}

function shutdown() {
  if (timer) clearInterval(timer);
  process.exit(0);
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

start();
