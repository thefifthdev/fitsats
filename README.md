# FitSats

FitSats project scaffold with three implementation tracks:
- `contracts/` Clarity contracts
- `backend/` TypeScript Express API/oracle relayer service
- `smartwatch/` TypeScript backend-assisted watch flow runner
- `fitstats/` native SwiftUI watch app project for Apple Watch Simulator

This repository enforces living documentation updates on code changes.

## Runtime Baseline
- Node.js: `20.x` (see `.nvmrc`)
- Network default: `testnet`

## Stable Dependency Policy
- Only pinned exact versions are allowed.
- No beta/rc/canary/nightly dependencies.
- See [`docs/dependency-policy.md`](docs/dependency-policy.md).

## Quick Start
1. Copy env: `cp .env.example .env`
2. Install root deps: `npm install`
3. Install backend deps: `cd backend && npm install`
4. Install smartwatch deps: `cd ../smartwatch && npm install`
5. Run docs guard manually: `cd .. && npm run verify:docs`

## Commands
- Deploy contracts: `npm run deploy`
- Run sample interactions: `npm run interact`
- Start backend + smartwatch together: `npm run auto:dev`
- Run deploy then interact: `npm run auto:onchain`
- Verify docs governance: `npm run verify:docs`
- Install git pre-commit hook: `npm run prepare-hooks`
- Backend dev: `cd backend && npm run dev`
- Smartwatch dev runner: `cd smartwatch && npm run dev`
- Native watchOS simulator: open `fitstats/fitstats.xcodeproj`

## Documentation Contract
When code changes in `contracts/`, `backend/`, `smartwatch/`, `watchos/`, or `fitstats/`, update at least one:
- [`docs/contracts.md`](docs/contracts.md)
- [`docs/backend-routes.md`](docs/backend-routes.md)
- [`docs/smartwatch-calls.md`](docs/smartwatch-calls.md)
- [`docs/chainhooks-setup.md`](docs/chainhooks-setup.md)
- [`docs/change-log.md`](docs/change-log.md)
- [`llm.md`](llm.md)

For every feature, include explicit test instructions: what to test and how to test it.
