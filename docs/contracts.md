# Contracts Interface Reference

## `fitsats-oracle-consumer.clar`
Purpose: verify workout proofs and prevent replay.

### Data
- `contract-owner` (`principal`)
- `oracle-pubkey` (`buff 33`)
- `used-proofs` map `{ user, timestamp } -> bool`

### Public Functions
- `verify-workout-proof(proof buff65, user principal, hash buff32, ts uint) -> (response bool uint)`
- `update-oracle-pubkey(new-pubkey buff33) -> (response bool uint)`

### Read-only Functions
- `get-oracle-pubkey() -> buff33`
- `is-proof-used(user principal, timestamp uint) -> bool`

### Error Codes
- `u100` unauthorized
- `u101` replay
- `u102` invalid signature

## `fitsats-reward-pool.clar`
Purpose: collect slash penalties, calculate winner share, and track pending rewards.

### Data
- `pool-balance` (`uint`)
- `pending-rewards` map `principal -> uint`

### Public Functions
- `receive-slash(amount uint, sender principal) -> (response {amount:uint,sender:principal} uint)`
- `sponsor-deposit(amount uint) -> (response bool uint)`
- `distribute-rewards(winners list200 principal) -> (response uint uint)`
- `claim-pending() -> (response uint uint)`

### Read-only Functions
- `get-pool-balance() -> uint`
- `calculate-winner-share(winner-count uint) -> (response uint uint)`

### Error Codes
- `u100` invalid amount
- `u101` no winners
- `u102` nothing to claim

## `fitsats-vault.clar`
Purpose: challenge join, proof submission, slash handling, reward claims, early exit.

### Data
- `vaults` map `principal -> {challenge-id,sbtc-staked,usdcx-staked,streak,last-proof-ts,slash-total}`

### Public Functions
- `join-challenge(challenge-id uint, sbtc-amount uint, usdcx-amount uint) -> (response bool uint)`
- `submit-workout-proof(proof buff65, workout-hash buff32, timestamp uint) -> (response bool uint)`
- `check-and-slash(user principal) -> (response uint uint)`
- `claim-rewards() -> (response uint uint)`
- `exit-early() -> (response {returned-sbtc:uint,returned-usdcx:uint,penalty:uint} uint)`

### Read-only Functions
- `get-vault-status(user principal) -> (optional tuple)`
- `calculate-slash-amount(user principal) -> uint`

### Error Codes
- `u100` invalid amount
- `u101` missing vault
- `u102` already joined
- `u103` oracle rejected
- `u104` nothing staked

## `fitsats-reward-pool-v2.clar`
Purpose: SIP-010 aware reward pool with per-token balances and pending rewards.

### Data
- `contract-owner` (`principal`)
- `sbtc-token` / `usdcx-token` (`optional principal`)
- `pool-sbtc` / `pool-usdcx` (`uint`)
- `pending-rewards` map `principal -> {sbtc:uint,usdcx:uint}`

### Public Functions
- `configure-tokens(new-sbtc principal, new-usdcx principal) -> (response bool uint)`
- `receive-slash(token principal, amount uint, sender principal) -> (response {amount:uint,sender:principal} uint)`
- `sponsor-deposit(token principal, amount uint) -> (response bool uint)`
- `distribute-rewards(token principal, winners list200 principal) -> (response uint uint)`
- `claim-pending() -> (response {sbtc:uint,usdcx:uint} uint)`

### Read-only Functions
- `get-pool-balances() -> {sbtc:uint,usdcx:uint}`
- `calculate-winner-share(token principal, winner-count uint) -> (response uint uint)`

### Error Codes
- `u100` invalid amount
- `u101` no winners
- `u102` nothing to claim
- `u103` unauthorized
- `u104` token not configured
- `u105` unknown token

## `fitsats-vault-v2.clar`
Purpose: challenge join, proof submission, slashing, rewards, and SIP-010 token transfers.

### Data
- `contract-owner` (`principal`)
- `sbtc-token` / `usdcx-token` (`optional principal`)
- `vaults` map `principal -> {challenge-id,sbtc-staked,usdcx-staked,streak,last-proof-ts,slash-total}`

### Public Functions
- `configure-tokens(new-sbtc principal, new-usdcx principal) -> (response bool uint)`
- `join-challenge(challenge-id uint, sbtc-amount uint, usdcx-amount uint) -> (response bool uint)`
- `submit-workout-proof(proof buff65, workout-hash buff32, timestamp uint) -> (response bool uint)`
- `check-and-slash(user principal) -> (response {slash-sbtc:uint,slash-usdcx:uint} uint)`
- `claim-rewards() -> (response {sbtc:uint,usdcx:uint} uint)`
- `exit-early() -> (response {returned-sbtc:uint,returned-usdcx:uint,penalty-sbtc:uint,penalty-usdcx:uint} uint)`

### Read-only Functions
- `get-vault-status(user principal) -> (optional tuple)`
- `get-token-config() -> {sbtc:(optional principal),usdcx:(optional principal)}`
- `calculate-slash-amounts(user principal) -> {sbtc:uint,usdcx:uint}`

### Error Codes
- `u100` invalid amount
- `u101` missing vault
- `u102` already joined
- `u103` oracle rejected
- `u104` nothing staked
- `u105` token not configured
- `u106` unauthorized

## Cross-Contract Calls
- Vault -> Oracle Consumer: `verify-workout-proof`
- Vault -> Reward Pool: `receive-slash`, `claim-pending`
- Vault v2 -> Reward Pool v2: `receive-slash`, `claim-pending`

## Integration Notes
- Token transfer wiring for sBTC/USDCx is marked TODO in v1 scaffold.
- V2 contracts require `configure-tokens` to be called after deploy with SIP-010 token principals.
- Any function signature or error-code change must update this file and `llm.md`.

## Backend-Assisted Route Mapping
- `POST /watch/join-challenge` -> `fitsats-vault.join-challenge`
- `POST /watch/verify-and-submit` -> `fitsats-vault.submit-workout-proof`
- `POST /watch/claim-rewards` -> `fitsats-vault.claim-rewards`

### Test: What and How
- What: each backend-assisted route invokes expected contract function.
- How: run backend with relayer env values and inspect route responses (`txId`) plus chain explorer tx method names.
