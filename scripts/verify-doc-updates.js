#!/usr/bin/env node
const { execSync } = require('child_process');

const CODE_PREFIXES = ['contracts/', 'backend/', 'smartwatch/', 'watchos/', 'fitstats/'];
const REQUIRED_DOC_FILES = new Set([
  'docs/contracts.md',
  'docs/backend-routes.md',
  'docs/smartwatch-calls.md',
  'docs/change-log.md',
  'llm.md',
]);

function getChangedFiles(cmd) {
  try {
    const out = execSync(cmd, { stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim();
    if (!out) return [];
    return out.split('\n').map((f) => f.trim()).filter(Boolean);
  } catch (_) {
    return [];
  }
}

let changedFiles = getChangedFiles('git diff --cached --name-only');
if (changedFiles.length === 0) changedFiles = getChangedFiles('git diff --name-only HEAD');
if (changedFiles.length === 0) {
  console.log('No git diff detected; skipping docs guard.');
  process.exit(0);
}

const codeChanged = changedFiles.some((file) => CODE_PREFIXES.some((prefix) => file.startsWith(prefix)));
if (!codeChanged) {
  console.log('No code changes in contracts/backend/smartwatch/watchos/fitstats; docs guard passed.');
  process.exit(0);
}

const docsTouched = changedFiles.some((file) => REQUIRED_DOC_FILES.has(file));
if (!docsTouched) {
  console.error('Code changed but required docs were not updated.');
  console.error('Update at least one of:');
  for (const doc of REQUIRED_DOC_FILES) console.error(`- ${doc}`);
  process.exit(1);
}

console.log('Docs guard passed.');
