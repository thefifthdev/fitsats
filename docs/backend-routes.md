# Backend Routes Reference

Base: `backend/src/server.ts` (TypeScript Express)

## Legacy Compatibility Route

### `POST /verify-workout`
Validates payload and returns oracle proof envelope.

### Request JSON
- `walletAddress` string
- `workoutHash` string (hex)
- `timestamp` number
- `signature` string (hex placeholder in v1)

### Response 200
- `proof` string
- `workoutHash` string
- `timestamp` number
- `oraclePublicKey` string
- `verified` boolean
> `proof` is now a real oracle signature when `ORACLE_PRIVATE_KEY` (or PEM path) is configured.

### Test: What and How
- What: request validation and response schema.
- How: `curl -X POST http://localhost:3001/verify-workout -H 'content-type: application/json' -d '{"walletAddress":"ST...","workoutHash":"0x...","timestamp":123,"signature":"0x..."}'`.

## Oracle Metadata

### `GET /oracle-pubkey`
Returns configured oracle pubkey.

### Response 200
- `oraclePublicKey` string

### Response Errors
- `503 oracle_key_not_configured`
- `503 oracle_public_key_not_configured`
- `503 oracle_public_key_mismatch`

## Chainhooks Receiver

### `POST /hooks/vault-events`
Consumes Chainhooks payload.

### Auth
- Optional `Authorization: Bearer <HOOK_SECRET>`

### Response 200
- `status` string
- `received` number

### Response Errors
- `401 unauthorized`

## Backend-Assisted Watch Routes

All `/watch/*` routes require bearer token when `WATCH_SESSION_TOKEN` is set.

### `POST /watch/verify-and-submit`
Verifies watch workout payload and relays `submit-workout-proof` on-chain.
Uses `FITSATS_VAULT_CONTRACT_NAME` (default `fitsats-vault`) for the on-chain call.

### Request JSON
- `watchUserId` string
- `walletAddress` string
- `steps` number
- `timestamp` number
- `deviceSig` string
  - HMAC-SHA256 of `watchUserId:walletAddress:steps:timestamp` using `DEVICE_SHARED_SECRET` when signature validation is enabled.

### Response 200
- `status` string
- `txId` string
- `workoutHash` string
- optional `idempotent` boolean
- optional `deviceSigVerified` boolean

### Response Errors
- `400 invalid_request`
- `401 unauthorized_watch_session`
- `401 device_sig_invalid`
- `401 device_timestamp_out_of_range`
- `503 relayer_not_configured`
- `503 oracle_key_not_configured`
- `503 oracle_public_key_mismatch`
- `502 relay_failed`

### Contract Linkage
- Calls: `fitsats-vault.submit-workout-proof`

### `POST /watch/join-challenge`
Relays challenge enrollment transaction.
Uses `FITSATS_VAULT_CONTRACT_NAME` (default `fitsats-vault`) for the on-chain call.

### Request JSON
- `watchUserId` string
- `walletAddress` string
- `challengeId` number
- `sbtcAmount` number
- `usdcxAmount` number

### Response 200
- `status` string
- `txId` string
- optional `idempotent` boolean

### Contract Linkage
- Calls: `fitsats-vault.join-challenge`

### `POST /watch/claim-rewards`
Relays reward claim transaction.
Uses `FITSATS_VAULT_CONTRACT_NAME` (default `fitsats-vault`) for the on-chain call.

### Request JSON
- `watchUserId` string
- `walletAddress` string

### Response 200
- `status` string
- `txId` string
- optional `idempotent` boolean

### Contract Linkage
- Calls: `fitsats-vault.claim-rewards`

### `GET /watch/state/:watchUserId`
Returns backend-stored watch snapshot.

### Response 200
- `status` string
- `state` object

### Behavior
- If no prior state exists, backend bootstraps a default state and returns 200.
- When `CHAIN_STATE_ENABLED` is true and `FITSATS_VAULT` / `FITSATS_REWARD_POOL` are set,
  the backend refreshes `streak`, `lastSubmissionTs`, and `pendingRewards` from on-chain maps.

### Response Errors
- `401 unauthorized_watch_session`

## Admin / Cron Routes

### `POST /admin/slash-missed`
Checks `last-proof-ts` for each user and relays `check-and-slash` when stale.
Uses `FITSATS_VAULT_CONTRACT_NAME` (default `fitsats-vault`) for the on-chain call.

### Cron Runner
Run `npm run cron:slash` to poll on an interval. It uses:
- `SLASH_WATCHLIST` (comma-separated principals)
- `SLASH_INACTIVITY_SECONDS`
- `CRON_INTERVAL_SECONDS`
- `FITSATS_API_BASE`
- optional `ADMIN_BEARER_TOKEN`

### Auth
- Optional `Authorization: Bearer <ADMIN_BEARER_TOKEN>`

### Request JSON
- optional `users` array of principals (defaults to `SLASH_WATCHLIST`)
- optional `cutoffTs` number (defaults to `now - SLASH_INACTIVITY_SECONDS`)

### Response 200
- `status` string
- `cutoffTs` number
- `evaluated` number
- `slashed` array
- `skipped` array
- `errors` array

### Response Errors
- `400 no_users_provided`
- `401 unauthorized_admin`
- `503 relayer_not_configured`
- `503 vault_not_configured`

## Test: What and How
- What: backend-assisted watch flow and relayer behavior.
- How:
  1. set `.env`: `WATCH_SESSION_TOKEN`, `RELAYER_PRIVATE_KEY`, `RELAYER_ADDRESS`, `STACKS_NETWORK`
  2. set `DEVICE_SHARED_SECRET` (and optionally `REQUIRE_DEVICE_SIG=true`) so device signatures validate
  3. configure `ORACLE_PRIVATE_KEY` or `ORACLE_PRIVATE_KEY_PEM_PATH` so proofs can be signed
  4. run backend: `cd backend && npm install && npm run dev`
  5. call join route:
     `curl -X POST http://localhost:3001/watch/join-challenge -H 'content-type: application/json' -H "authorization: Bearer $WATCH_SESSION_TOKEN" -d '{"watchUserId":"watch-user-001","walletAddress":"ST...","challengeId":1,"sbtcAmount":1000,"usdcxAmount":1000}'`
  6. call verify route similarly, then fetch state: `GET /watch/state/watch-user-001`
  7. run slashing check:
     `curl -X POST http://localhost:3001/admin/slash-missed -H 'content-type: application/json' -H "authorization: Bearer $ADMIN_BEARER_TOKEN" -d '{"users":["ST..."]}'`
