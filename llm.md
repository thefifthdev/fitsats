# FitSats LLM Memory

This file is mandatory and must be updated whenever a new feature is added.

## Update Protocol
For every feature/change, append:
- Date
- Feature title
- Contracts changed
- Backend routes changed
- Mobile calls changed
- Docs updated
- Dependencies changed (if any)
- What to test
- How to test
- Follow-up tasks

## Baseline Entry
- Date: 2026-03-02
- Feature: Initial project scaffold
- Contracts: `fitsats-vault`, `fitsats-oracle-consumer`, `fitsats-reward-pool`
- Backend: `/verify-workout`, `/oracle-pubkey`, `/hooks/vault-events`
- Mobile: `verifyWorkout`, `getOraclePubkey`, `joinChallenge`, `submitWorkoutProof`, `claimRewards`
- Docs: `docs/contracts.md`, `docs/backend-routes.md`, `docs/mobile-calls.md`, `docs/dependency-policy.md`, `docs/change-log.md`
- Dependencies: pinned stable versions for Stacks SDK, dotenv, express, typescript toolchain
- What to test: contract function invocation paths, backend route validation/auth, mobile wrapper request flow
- How to test: run deploy/interact scripts, hit backend routes with curl, run mobile dev bootstrap and verify successful response handling
- Follow-up: wire real token transfers, wearable JWT validation, and Chainhooks persistence

## Feature Entry
- Date: 2026-03-02
- Feature: Backend TypeScript migration + mobile context switch
- Contracts: none
- Backend: migrated `backend/src/server.js` -> `backend/src/server.ts`; added strict request typing
- Mobile: migrated `frontend/*` to `mobile/*`; updated call matrix and env names
- Docs: updated README, dependency policy, backend routes, mobile calls, and docs guard policy
- Dependencies: added pinned `typescript`, `tsx`, `@types/node`, `@types/express` in backend/mobile
- What to test: backend TypeScript dev/build/typecheck scripts; mobile API/contract wrappers; docs guard on `mobile/` path
- How to test:
  1. `cd backend && npm install && npm run typecheck && npm run build && npm run dev`
  2. `cd mobile && npm install && npm run typecheck && npm run dev`
  3. from repo root: `npm run verify:docs`
  4. modify a file under `mobile/` without doc updates and confirm guard fails
- Follow-up: replace mobile placeholder bootstrap with React Native screen flow and wallet-connect UX

## Feature Entry
- Date: 2026-03-02
- Feature: Root automation commands (`auto:dev`, `auto:onchain`)
- Contracts: none
- Backend: no route changes
- Mobile: no API/contract interface changes
- Docs: updated README and changelog command/test sections
- Dependencies: none
- What to test: root commands orchestrate expected tasks
- How to test:
  1. `npm run auto:dev` starts backend and mobile processes simultaneously
  2. `Ctrl+C` cleanly stops both processes
  3. with env configured, `npm run auto:onchain` runs deploy then interact
- Follow-up: add health-check gate before running `auto:onchain` in CI

## Feature Entry
- Date: 2026-03-02
- Feature: Chainhooks sender setup guide (Hiro direct + thirdweb forwarder)
- Contracts: none
- Backend: no route signature changes; clarified `/hooks/vault-events` sender auth usage
- Mobile: none
- Docs: added `docs/chainhooks-setup.md`; updated README and changelog
- Dependencies: none
- What to test: sender authorization behavior and payload pass-through
- How to test:
  1. start backend `cd backend && npm run dev`
  2. send webhook without bearer token and confirm `401`
  3. send webhook with `authorization: Bearer <HOOK_SECRET>` and confirm `200` with expected `received` count
- Follow-up: add signature verification for webhook body in addition to bearer auth

## Feature Entry
- Date: 2026-03-02
- Feature: Mobile frontend setup (React Native TypeScript)
- Contracts: none
- Backend: no route changes
- Mobile: added UI shell, 4 screens, component library, service wiring
- Docs: updated README, mobile-calls matrix, dependency policy, changelog
- Dependencies: added pinned `react`, `react-native`, `buffer`, RN TypeScript/babel typings
- What to test: mobile compile, app boot, screen action routing to wrappers
- How to test:
  1. `cd mobile && npm install`
  2. `npm run typecheck`
  3. `npm run start`
  4. `npm run ios` or `npm run android`
  5. test buttons on Challenge/Workout/Rewards screens and confirm expected calls
- Follow-up: replace local tab state with stack/tab navigator and wallet-native auth flow

## Feature Entry
- Date: 2026-03-02
- Feature: Revert mobile UI scaffold and switch to smartwatch app context
- Contracts: none
- Backend: no route changes
- Smartwatch: added `smartwatch/` app flow and removed `mobile/` directory
- Docs: replaced mobile call matrix with smartwatch call matrix; updated README and docs guard scope
- Dependencies: removed React Native-specific dependency set from project scope
- What to test: smartwatch call flow, auto dev orchestration, docs guard coverage for `smartwatch/`
- How to test:
  1. `cd smartwatch && npm install && npm run typecheck && npm run dev`
  2. `cd backend && npm run dev`
  3. from root: `npm run auto:dev`
  4. from root: `npm run verify:docs`
- Follow-up: add platform-specific watch runtime packaging (watchOS/Wear OS) once UI framework is chosen

## Feature Entry
- Date: 2026-03-03
- Feature: Dependency pin repair for Stacks SDK packages
- Contracts: none
- Backend: none
- Smartwatch: dependency pin updates only
- Docs: updated `docs/dependency-policy.md` and `docs/change-log.md`
- Dependencies: switched to existing stable versions (`connect 7.10.2`, `transactions 6.17.0`, `network 6.17.0`, `blockchain-api-client 7.14.1`)
- What to test: install reliability and smartwatch typecheck compatibility
- How to test:
  1. `cd /Users/bankat/Documents/projects/stacks/fitsats && npm install`
  2. `cd smartwatch && npm install && npm run typecheck`
  3. `cd .. && npm run verify:docs`
- Follow-up: generate lockfiles after install and commit to freeze resolution

## Feature Entry
- Date: 2026-03-03
- Feature: Fix smartwatch `SBTC_CONTRACT` type for `Pc.ft` compatibility
- Contracts: none
- Backend: none
- Smartwatch: updated `smartwatch/src/config.ts` typing only
- Docs: updated `docs/change-log.md`
- Dependencies: none
- What to test: smartwatch typecheck error is resolved
- How to test:
  1. `cd /Users/bankat/Documents/projects/stacks/fitsats/smartwatch`
  2. `npm run typecheck`
- Follow-up: add runtime env validation for malformed contract identifiers

## Feature Entry
- Date: 2026-03-03
- Feature: Headless smartwatch runtime guard for `@stacks/connect`
- Contracts: none
- Backend: none
- Smartwatch: updated `app.ts` and `contractCalls.ts` to avoid Node `window` crash
- Docs: updated `docs/change-log.md`
- Dependencies: none
- What to test: headless watch flow stability and wallet-mode contract-call behavior
- How to test:
  1. `cd /Users/bankat/Documents/projects/stacks/fitsats && npm run auto:dev`
  2. verify no `window is not defined` error and observe headless skip log
  3. execute flow in browser/webview wallet context and verify wallet prompt
- Follow-up: split watch runner into explicit `--headless` and `--wallet` modes

## Feature Entry
- Date: 2026-03-03
- Feature: Backend-assisted watchOS flow with relayer signing
- Contracts: no interface changes; backend now relays `join-challenge`, `submit-workout-proof`, `claim-rewards`
- Backend: added `relayer.ts`; added `/watch/*` routes and watch state/idempotency handling
- Smartwatch: removed direct chain signing and switched to backend-assisted route calls
- WatchOS: added native SwiftUI source scaffold in `watchos/FitSatsWatch/`
- Docs: updated README, backend routes, smartwatch call matrix, and docs guard scope
- Dependencies: backend now includes pinned `@stacks/network` and `@stacks/transactions`
- What to test: relayer route behavior, auth checks, watch state updates, smartwatch runner flow, watchOS simulator UI calls
- How to test:
  1. set `.env` relayer + watch session values
  2. `cd backend && npm install && npm run typecheck && npm run dev`
  3. `cd smartwatch && npm install && npm run typecheck && npm run dev`
  4. run watchOS simulator using `watchos/README.md`
  5. verify each UI action returns tx/status and updates state endpoint
- Follow-up: replace in-memory watch state/idempotency with persistent store (PostgreSQL/Redis)

## Feature Entry
- Date: 2026-03-03
- Feature: Port SwiftUI watch source into existing `fitstats` Xcode project
- Contracts: none
- Backend: no route changes
- Smartwatch: no TS API changes
- WatchOS/fitstats: replaced default UI and added `Models`, `Networking`, `Views` source files in active target folder
- Docs: updated README, smartwatch call matrix, and docs guard scope
- Dependencies: none
- What to test: Xcode file inclusion/build + simulator route calls
- How to test:
  1. run backend dev server
  2. open `fitstats/fitstats.xcodeproj`
  3. verify new files compile in `fitstats Watch App` target
  4. run simulator and trigger all action buttons
- Follow-up: set ATS dev exception and environment-based API base URL via build settings

## Feature Entry
- Date: 2026-03-03
- Feature: Fix `WatchViewModel` ObservableObject conformance compile error
- Contracts: none
- Backend: none
- Smartwatch/fitstats: added `import Combine` in watch view model
- Docs: updated `docs/change-log.md`
- Dependencies: none
- What to test: watch target compiles without ObservableObject errors
- How to test:
  1. open `fitstats/fitstats.xcodeproj`
  2. build `fitstats Watch App`
  3. verify no conformance errors in `ContentView.swift` / `fitstatsApp.swift`

## Feature Entry
- Date: 2026-03-17
- Feature: Oracle-signed proofs + device signature verification + chain state refresh
- Contracts: none
- Backend: `/verify-workout`, `/oracle-pubkey`, `/watch/verify-and-submit`, `/watch/state/:watchUserId`
- Mobile calls: watch `verify-and-submit` now uses HMAC `deviceSig` when configured
- Docs: `docs/backend-routes.md`, `docs/smartwatch-calls.md`, `docs/change-log.md`, `.env.example`
- Dependencies: none
- What to test: oracle proof signing, device signature validation, on-chain state refresh
- How to test:
  1. set `.env` with `ORACLE_PRIVATE_KEY` (or `ORACLE_PRIVATE_KEY_PEM_PATH`), `ORACLE_PUBLIC_KEY`,
     `DEVICE_SHARED_SECRET`, `REQUIRE_DEVICE_SIG=true`, `FITSATS_VAULT`, `FITSATS_REWARD_POOL`
  2. `cd backend && npm run dev`
  3. run watch app or `cd smartwatch && npm run dev` and submit a workout
  4. confirm `deviceSigVerified` true and streak/pending rewards reflect chain state
- Follow-up: persist watch state and idempotency to a datastore; add GPS/multi-source checks for anti-spoofing

## Feature Entry
- Date: 2026-03-17
- Feature: V2 SIP-010 vault/reward pool + admin slashing flow
- Contracts: `fitsats-vault-v2`, `fitsats-reward-pool-v2`
- Backend: `/admin/slash-missed`, configurable vault contract name
- Mobile calls: none
- Docs: `docs/contracts.md`, `docs/backend-routes.md`, `docs/change-log.md`, `.env.example`
- Dependencies: none
- What to test: v2 token transfers, slashing transfers, admin slash route
- How to test:
  1. deploy v2 contracts and call `configure-tokens` on both contracts
  2. join v2 challenge and confirm SIP-010 balances move into vault
  3. call `/admin/slash-missed` with `cutoffTs` in the past and confirm slashing txs
- Follow-up: add persistent participant registry and cron runner for slashing

## Feature Entry
- Date: 2026-03-17
- Feature: Slash cron runner
- Contracts: none
- Backend: uses `/admin/slash-missed`
- Mobile calls: none
- Docs: `docs/backend-routes.md`, `docs/change-log.md`, `.env.example`
- Dependencies: none
- What to test: cron interval calls the admin slashing endpoint
- How to test:
  1. set `.env` with `SLASH_WATCHLIST`, `SLASH_INACTIVITY_SECONDS`, `CRON_INTERVAL_SECONDS`, `FITSATS_API_BASE`
  2. start backend
  3. run `npm run cron:slash` and confirm periodic slash logs
- Follow-up: add durable schedule runner (systemd/PM2/GCP Cloud Scheduler) for production
- Follow-up: add a minimal ViewModel unit test target for compile-time API smoke checks

## Feature Entry
- Date: 2026-03-03
- Feature: Watch API error diagnostics hardening
- Contracts: none
- Backend: none
- fitstats watch app: enhanced `APIClient` error handling and messages
- Docs: updated `docs/change-log.md`
- Dependencies: none
- What to test: simulator surfaces specific error cause for failed Join/Submit/Claim calls
- How to test:
  1. run backend off -> verify network transport message
  2. run backend with missing relayer/session -> verify HTTP status + body message
  3. run backend fully configured -> verify success path
- Follow-up: add in-app diagnostics panel with last request URL and status

## Feature Entry
- Date: 2026-03-03
- Feature: Bootstrap default watch state on first fetch
- Contracts: none
- Backend: `GET /watch/state/:watchUserId` now initializes missing state
- Smartwatch/fitstats: no client code changes required
- Docs: updated `docs/backend-routes.md` and `docs/change-log.md`
- Dependencies: none
- What to test: first app launch state refresh returns 200 instead of 404
- How to test:
  1. restart backend server
  2. launch watch simulator app without prior actions
  3. verify no `watch_user_not_found` error in status message
- Follow-up: persist watch state in DB instead of in-memory map

## Feature Entry
- Date: 2026-03-03
- Feature: Resolve `ContentView` and duplicate app-entry conflicts in fitstats watch target
- Contracts: none
- Backend: none
- fitstats watch app: switched `ContentView` to env-object model and disabled extra `@main`
- Docs: updated `docs/change-log.md`
- Dependencies: none
- What to test: clean compile and simulator launch of `fitstats Watch App`
- How to test:
  1. clean build folder in Xcode
  2. build/run `fitstats Watch App`
  3. verify no `dynamicMember`/`StringProtocol` errors in `ContentView.swift`
- Follow-up: delete legacy `ContentView.swift` if fully unused by production navigation

## Feature Entry
- Date: 2026-03-20
- Feature: Web3 Landing Page for FitSats App
- Contracts: none
- Backend: none
- Web/Landing: Scaffolded Next.js 14 landing page in `landing-page/` using Tailwind CSS and Framer Motion. Built to exactly match a minimalist, dark Fitbit-inspired aesthetic.
- Docs: updated `llm.md` project memory.
- Dependencies: React 18, Next 14.2.5, Tailwind CSS, Framer Motion, Lucide React
- What to test: Landing page visual rendering, font display, image positioning, and interactive animated toast notifications for app downloads.
- How to test:
  1. `cd landing-page`
  2. `npm install`
  3. `npm run dev`
  4. open `http://localhost:3000`
- Follow-up: Add deployment pipeline to Vercel/Cloudflare. Wire waitlist API to the download buttons.
