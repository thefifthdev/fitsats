# Chainhooks Sender Setup

This project expects webhook events at:
- `POST /hooks/vault-events`

Receiver file:
- `backend/src/server.ts`

Auth requirement:
- `Authorization: Bearer <HOOK_SECRET>`

`HOOK_SECRET` is configured in `.env`.

## Option A: Direct Hiro Chainhooks -> FitSats Backend

Use an `http_post` action with `authorization_header` set.

Example registration payload shape:

```json
{
  "uuid": "fitsats-vault-events",
  "name": "FitSats Vault Events",
  "version": 1,
  "chain": "stacks",
  "networks": {
    "testnet": {
      "start_block": 0,
      "predicate": {
        "scope": "contract_call",
        "contract_identifier": "<DEPLOYER>.fitsats-vault",
        "method": "submit-workout-proof"
      },
      "then_that": {
        "http_post": {
          "url": "https://<your-domain>/hooks/vault-events",
          "authorization_header": "Bearer <HOOK_SECRET>"
        }
      }
    }
  }
}
```

Notes:
- Add additional hooks (or predicates) for `check-and-slash` and `claim-rewards` if you want all vault lifecycle events.
- Use your deployed contract identifier and real public HTTPS endpoint.

## Option B: Thirdweb Forwarder -> FitSats Backend

If thirdweb is your provider/orchestration layer, use thirdweb to receive chain events and forward to your backend.

Forwarder requirements:
- Endpoint: `POST https://<your-domain>/hooks/vault-events`
- Headers:
  - `content-type: application/json`
  - `authorization: Bearer <HOOK_SECRET>`
- Body: pass through event payload (or normalized payload containing `apply` array)

Minimal Node forwarder example:

```ts
const HOOK_SECRET = process.env.HOOK_SECRET!;

async function forwardToFitsats(payload: unknown) {
  const res = await fetch('https://<your-domain>/hooks/vault-events', {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      'authorization': `Bearer ${HOOK_SECRET}`
    },
    body: JSON.stringify(payload)
  });

  if (!res.ok) {
    throw new Error(`Forward failed: ${res.status}`);
  }
}
```

## Environment Values

In `.env`:

```env
HOOK_SECRET=<random-hex>
ORACLE_PUBLIC_KEY=<compressed-secp256k1-pubkey-hex>
```

Generate `HOOK_SECRET`:

```bash
openssl rand -hex 32
```

## Verification Checklist

### What to test
- Unauthorized webhook calls are rejected.
- Authorized calls return 200.
- `received` count reflects payload `apply` array length.

### How to test

1. Start backend:
```bash
cd backend
npm run dev
```

2. Unauthorized call (expect `401`):
```bash
curl -i -X POST http://localhost:3001/hooks/vault-events \
  -H 'content-type: application/json' \
  -d '{"apply":[{},{}]}'
```

3. Authorized call (expect `200` and `received: 2`):
```bash
curl -i -X POST http://localhost:3001/hooks/vault-events \
  -H 'content-type: application/json' \
  -H "authorization: Bearer $HOOK_SECRET" \
  -d '{"apply":[{},{}]}'
```
