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

### Request JSON
- `watchUserId` string
- `walletAddress` string
- `steps` number
- `timestamp` number
- `deviceSig` string

### Response 200
- `status` string
- `txId` string
- `workoutHash` string
- optional `idempotent` boolean

### Response Errors
- `400 invalid_request`
- `401 unauthorized_watch_session`
- `503 relayer_not_configured`
- `502 relay_failed`

### Contract Linkage
- Calls: `fitsats-vault.submit-workout-proof`

### `POST /watch/join-challenge`
Relays challenge enrollment transaction.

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

### Response Errors
- `401 unauthorized_watch_session`

## Test: What and How
- What: backend-assisted watch flow and relayer behavior.
- How:
  1. set `.env`: `WATCH_SESSION_TOKEN`, `RELAYER_PRIVATE_KEY`, `RELAYER_ADDRESS`, `STACKS_NETWORK`
  2. run backend: `cd backend && npm install && npm run dev`
  3. call join route:
     `curl -X POST http://localhost:3001/watch/join-challenge -H 'content-type: application/json' -H "authorization: Bearer $WATCH_SESSION_TOKEN" -d '{"watchUserId":"watch-user-001","walletAddress":"ST...","challengeId":1,"sbtcAmount":1000,"usdcxAmount":1000}'`
  4. call verify route similarly, then fetch state: `GET /watch/state/watch-user-001`
