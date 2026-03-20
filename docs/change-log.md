# Change Log

## 2026-03-20
- Watch app now supports full error detail viewing:
  - Error toast can be tapped to open a scrollable detail sheet.
  - Server error JSON is parsed into `error: message` for clearer output.
- Fixed Clarity syntax in `fitsats-vault-v2` so testnet/mainnet deployments no longer fail with `unexpected ')'`.
- Added `fitsats-oracle-consumer` back to the deploy list so vault deployments don't abort on unresolved contract references.
- Added `scripts/deploy-one.js` to deploy a single contract in a controlled order.
- Fixed `get-vault-or-err` response typing in v1/v2 vault contracts to avoid deploy-time type errors.
- Reverted runtime defaults to v1 vault/reward pool:
  - Backend uses `FITSATS_VAULT` and `FITSATS_REWARD_POOL` only.
  - Deploy and interact scripts now target v1 contracts by default.
- Added paste/copy controls to the watch wallet edit sheet for faster address entry.

### What to test
- Join/submit/claim failures show readable error toast.
- Tapping the error toast opens the full error detail sheet.
- `clarinet check contracts/fitsats/fitsats-vault-v2.clar` passes and deploy succeeds.
- `npm run deploy` includes `fitsats-oracle-consumer` and vault deploys no longer fail with unresolved contract.
- `node scripts/deploy-one.js <name> <path>` deploys a single contract with the expected nonce and prints the tx id.
- Deploying `fitsats-vault` no longer fails with mixed response/tuple type error.
- `npm run deploy` and `npm run interact` operate against v1 contracts by default.
- Wallet edit sheet supports paste (system or clipboard fallback) and copy.

### How to test
1. Run backend and watch simulator.
2. Trigger a known error (e.g. invalid relayer or auth).
3. Confirm toast shows `relay_failed: ...` and tapping reveals full message.
4. `clarinet check contracts/fitsats/fitsats-vault-v2.clar`

## 2026-03-02
- Initialized FitSats scaffold with:
  - Jan-style deployment and interaction scripts
  - Contracts/backend/frontend directories
  - Stable pinned dependencies
  - Documentation governance guard (`scripts/verify-doc-updates.js`)
  - Living docs (`contracts.md`, `backend-routes.md`, `frontend-calls.md`, `dependency-policy.md`)
  - Required `llm.md` baseline

### What to test
- Root scripts run and docs guard executes.
- Contract files and script paths resolve.

### How to test
1. `npm run verify:docs`
2. `node scripts/deploy-all.js` (with env)
3. `node scripts/interact-all.js` (with env)

## 2026-03-02 (update)
- Switched backend to TypeScript Express (`backend/src/server.ts`, `tsconfig.json`, typed scripts).
- Switched app context from `frontend/` to `mobile/` TypeScript call layer.
- Updated docs guard to enforce docs updates for `mobile/` changes.

### What to test
- Backend TypeScript compile/typecheck and route behavior.
- Mobile call wrappers for backend + contract call surfaces.
- Docs guard coverage after `mobile/` edits.

### How to test
1. `cd backend && npm install && npm run typecheck && npm run build`
2. `cd backend && npm run dev` then call routes from `docs/backend-routes.md`
3. `cd mobile && npm install && npm run typecheck && npm run dev`
4. At root: `npm run verify:docs`

## 2026-03-02 (update 2)
- Added root automation scripts:
  - `npm run auto:dev` to run backend and mobile watchers together
  - `npm run auto:onchain` to run deploy then interact in sequence

### What to test
- Combined dev process starts both backend and mobile.
- On-chain automation executes deploy before interact.

### How to test
1. At root: `npm run auto:dev` and confirm both services start; stop with `Ctrl+C`.
2. At root with env configured: `npm run auto:onchain` and verify `interaction-report.json` is generated after deployment.

## 2026-03-02 (update 3)
- Added chainhooks sender setup documentation for:
  - direct Hiro Chainhooks -> backend webhook
  - thirdweb forwarder -> backend webhook
- Documented required `Authorization: Bearer <HOOK_SECRET>` behavior and curl validation steps.

### What to test
- Sender config includes authorization header.
- Unauthorized webhook calls fail and authorized calls succeed.

### How to test
1. Follow `docs/chainhooks-setup.md` verification checklist.
2. Confirm `POST /hooks/vault-events` returns 401 without header and 200 with `Bearer <HOOK_SECRET>`.

## 2026-03-02 (update 4)
- Reverted React Native mobile frontend scaffold.
- Switched app context to smartwatch TypeScript flow under `smartwatch/`.
- Updated automation and docs guard from `mobile/` to `smartwatch/`.
- Added smartwatch call matrix documentation.

### What to test
- Smartwatch project compiles with TypeScript.
- Smartwatch flow executes backend verification and contract call wrappers.
- `auto:dev` starts backend and smartwatch processes.

### How to test
1. `cd smartwatch && npm install && npm run typecheck && npm run dev`
2. In another terminal: `cd backend && npm run dev`
3. At root: `npm run auto:dev`
4. At root: `npm run verify:docs`

## 2026-03-03 (update 5)
- Fixed unavailable npm package pins causing `ETARGET` during install.
- Updated Stacks dependencies to locally verified published versions:
  - `@stacks/connect` -> `7.10.2`
  - `@stacks/transactions` -> `6.17.0`
  - `@stacks/network` -> `6.17.0`
  - `@stacks/blockchain-api-client` -> `7.14.1`

### What to test
- Root and smartwatch dependency installs complete without `ETARGET`.
- Smartwatch typecheck still passes with updated SDK versions.

### How to test
1. `cd /Users/bankat/Documents/projects/stacks/fitsats && npm install`
2. `cd smartwatch && npm install && npm run typecheck`
3. `cd .. && npm run verify:docs`

## 2026-03-03 (update 6)
- Fixed TypeScript contract-id typing for smartwatch `Pc.ft(...)` call.
- `SBTC_CONTRACT` is now explicitly typed as `` `${string}.${string}` `` in `smartwatch/src/config.ts`.

### What to test
- Smartwatch TypeScript compile succeeds without template-literal type errors.

### How to test
1. `cd /Users/bankat/Documents/projects/stacks/fitsats/smartwatch`
2. `npm run typecheck`

## 2026-03-03 (update 7)
- Fixed `window is not defined` crash in smartwatch headless dev mode.
- Added wallet-context guard around `@stacks/connect` calls.
- Smartwatch app now skips on-chain call when running under Node (`tsx watch`) and logs guidance.

### What to test
- `auto:dev` no longer crashes with `window is not defined`.
- Backend verification flow still runs in headless mode.
- Contract call still executes when wallet/browser context is available.

### How to test
1. `cd /Users/bankat/Documents/projects/stacks/fitsats && npm run auto:dev`
2. Confirm logs show headless skip message instead of stack trace.
3. In a browser/webview wallet runtime, run watch flow and verify `submitWorkoutProof` triggers wallet prompt.

## 2026-03-03 (update 8)
- Implemented backend-assisted watch flow with relayer signing model.
- Added backend relayer service (`backend/src/relayer.ts`) and new watch routes:
  - `POST /watch/verify-and-submit`
  - `POST /watch/join-challenge`
  - `POST /watch/claim-rewards`
  - `GET /watch/state/:watchUserId`
- Added watch session auth and relayer env config (`WATCH_SESSION_TOKEN`, `RELAYER_PRIVATE_KEY`, `RELAYER_ADDRESS`, `ORACLE_PROOF_HEX`).
- Refactored `smartwatch/` runner to backend-only calls (removed direct `@stacks/connect` signing).
- Added native watchOS SwiftUI scaffold under `watchos/FitSatsWatch/*` + setup guide.
- Extended docs guard scope to include `watchos/` code changes.

### What to test
- Backend watch routes validate input/auth and return expected status/tx IDs.
- Smartwatch runner completes join/verify/claim/state flow against backend.
- Native watchOS simulator app can invoke backend-assisted routes from UI buttons.

### How to test
1. Configure `.env` with `WATCH_SESSION_TOKEN`, `RELAYER_PRIVATE_KEY`, `RELAYER_ADDRESS`, `STACKS_NETWORK`, `ORACLE_PROOF_HEX`.
2. `cd backend && npm install && npm run typecheck && npm run dev`
3. In a second terminal: `cd smartwatch && npm install && npm run typecheck && npm run dev`
4. Verify console logs show join/verify/claim results and state payload.
5. Open Xcode and follow `watchos/README.md` to run on Apple Watch Simulator.
6. In simulator app, tap Join/Submit/Claim/Refresh and verify backend responses.

## 2026-03-03 (update 9)
- Moved native watch app source into existing Xcode project path:
  - `fitstats/fitstats Watch App`
- Replaced default watch app UI with backend-assisted FitSats views/viewmodel/network/models.
- Updated repository docs to treat `fitstats/` as the active simulator app location.
- Extended docs guard scope to include `fitstats/` changes.

### What to test
- Xcode project builds after adding new Swift files and replacing `ContentView`/app entry usage.
- Watch simulator can call backend-assisted `/watch/*` routes.

### How to test
1. Run backend: `cd backend && npm run dev`
2. Open `fitstats/fitstats.xcodeproj` in Xcode.
3. Ensure target `fitstats Watch App` includes new files under `Models/Networking/Views`.
4. Run simulator and tap Join/Submit/Claim/Refresh.

## 2026-03-03 (update 10)
- Fixed SwiftUI compile error: `WatchViewModel` conformance to `ObservableObject`.
- Added missing `import Combine` in `fitstats Watch App/Views/WatchViewModel.swift`.

### What to test
- Xcode compile no longer reports `WatchViewModel` non-conformance errors.

### How to test
1. Open `fitstats/fitstats.xcodeproj`.
2. Build target `fitstats Watch App`.
3. Confirm `ContentView.swift` and `fitstatsApp.swift` compile cleanly.

## 2026-03-03 (update 11)
- Improved watch API client diagnostics to expose real backend/network errors.
- Added typed `LocalizedError` messages for URL, HTTP status, decoding, and transport failures.

### What to test
- Join/Submit/Claim failures now show actionable text (e.g., HTTP 401/503, network message).

### How to test
1. Run watch app in simulator and tap Join.
2. Confirm status message includes concrete error (not generic `APIEr-ror error 0`).
3. Test with backend down and backend up to verify transport vs HTTP error paths.

## 2026-03-03 (update 12)
- Fixed initial watch state 404 during app bootstrap.
- `GET /watch/state/:watchUserId` now creates/returns default state when user is not yet initialized.

### What to test
- App launch no longer shows `HTTP 404: {"error":"watch_user_not_found"}` on initial refresh.

### How to test
1. Restart backend (`cd backend && npm run dev`).
2. Launch watch app simulator fresh.
3. Confirm initial state refresh returns 200 and app status does not show watch_user_not_found.

## 2026-03-15 (update 13)
- Aligned native Swift watch app networking with the backend-assisted watch routes:
  - default `API_BASE_URL` is now `http://localhost:3001`
  - uses `/watch/join-challenge`, `/watch/verify-and-submit`, `/watch/claim-rewards`
  - decodes `GET /watch/state/:watchUserId` wrapper `{ status, state }`
- Added optional `WATCH_SESSION_TOKEN` Info.plist support so the app can authenticate when backend token auth is enabled.

### What to test
- With backend running, watch app no longer logs connection errors to `:3000` and routes no longer 404.
- If backend has `WATCH_SESSION_TOKEN` set, watch app requests include `Authorization: Bearer ...` when Info.plist key is provided.

### How to test
1. `cd backend && npm run dev` (backend listens on `:3001` by default).
2. Open Xcode project `fitstats/fitstats.xcodeproj` and run the watch app target in simulator.
3. Tap Refresh and confirm `GET http://localhost:3001/watch/state/<watchUserId>` succeeds.

## 2026-03-03 (update 13)
- Fixed watch compile errors caused by mismatched `ContentView`/`WatchViewModel` patterns.
- Aligned `ContentView.swift` to existing app architecture (`AppState` + `WatchViewModel` via `EnvironmentObject`).
- Removed conflicting second app entry by converting `fitstatsApp.swift` to non-`@main` placeholder.

### What to test
- Watch target compiles without dynamic member / ObservableObject-related errors.
- App still launches via `FitSatsApp.swift` and tab-based flow remains functional.

### How to test
1. Open `fitstats/fitstats.xcodeproj`.
2. Clean build folder, then build `fitstats Watch App`.
3. Launch simulator and verify app enters splash -> wallet/main flow.
4. Tap refresh/join/submit/claim paths and confirm no compile/runtime binding errors.

## 2026-03-17 (update 14)
- Added oracle signing support and device signature verification for watch submissions.
- Added on-chain state refresh for watch `streak`, `lastSubmissionTs`, and `pendingRewards` when enabled.
- Updated watchOS and TS watch runner to emit HMAC device signatures when `DEVICE_SHARED_SECRET` is configured.

### What to test
- `/watch/verify-and-submit` rejects invalid device signatures when `REQUIRE_DEVICE_SIG=true`.
- Oracle proof is signed (not placeholder) and `secp256k1-verify` accepts it on-chain.
- `GET /watch/state/:watchUserId` reflects on-chain vault/pending reward data when configured.

### How to test
1. Set `.env` with `ORACLE_PRIVATE_KEY` (or `ORACLE_PRIVATE_KEY_PEM_PATH`), `ORACLE_PUBLIC_KEY`, `DEVICE_SHARED_SECRET`,
   `REQUIRE_DEVICE_SIG=true`, `FITSATS_VAULT`, `FITSATS_REWARD_POOL`.
2. Start backend: `cd backend && npm run dev`.
3. Run watch simulator or TS watch runner and submit a workout.
4. Confirm `deviceSigVerified` is true and streak/pending rewards reflect chain state.

## 2026-03-17 (update 15)
- Added v2 vault and reward pool contracts with SIP-010 token transfers.
- Added admin/cron slashing route that checks `last-proof-ts` before calling `check-and-slash`.
- Updated deploy and interact scripts for v2 contracts.

### What to test
- V2 `configure-tokens` succeeds and joins transfer sBTC/USDCx into the vault.
- `exit-early` and `check-and-slash` move penalties into reward pool v2.
- `/admin/slash-missed` skips users with recent proofs and slashes stale ones.

### How to test
1. Deploy v2 contracts with `npm run deploy` and note new contract identifiers.
2. Call `configure-tokens` on both v2 contracts with `SBTC_CONTRACT` and `USDCX_CONTRACT`.
3. Join v2 challenge and submit a workout; verify balances on-chain.
4. Set `ADMIN_BEARER_TOKEN`, `SLASH_INACTIVITY_SECONDS`, `FITSATS_VAULT_V2`, `FITSATS_VAULT_CONTRACT_NAME=fitsats-vault-v2`.
5. POST `/admin/slash-missed` with a user list and verify slashes only for stale `last-proof-ts`.

## 2026-03-17 (update 16)
- Added cron runner script to call `/admin/slash-missed` on an interval.

### What to test
- `npm run cron:slash` uses `SLASH_WATCHLIST` and schedules calls to `/admin/slash-missed`.

### How to test
1. Set `.env` with `SLASH_WATCHLIST`, `SLASH_INACTIVITY_SECONDS`, `CRON_INTERVAL_SECONDS`, `FITSATS_API_BASE`.
2. Start backend.
3. Run `npm run cron:slash` and observe periodic logs.
