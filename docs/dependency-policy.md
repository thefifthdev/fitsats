# Dependency Policy

## Rules
- Use only established, well-known packages for Stacks and Node workflows.
- Pin exact versions in all `package.json` files.
- Do not use prerelease tags (`alpha`, `beta`, `rc`, `canary`, `next`).
- New dependencies must be documented in:
  - `docs/change-log.md`
  - `llm.md`
- For each feature, include test instructions: what to test and how to test.

## Approved Core Versions
- `@stacks/connect`: `7.10.2`
- `@stacks/transactions`: `6.17.0`
- `@stacks/network`: `6.17.0`
- `@stacks/blockchain-api-client`: `7.14.1`
- `dotenv`: `16.4.5`
- `express`: `4.21.2`
- `typescript`: `5.6.3`
- `tsx`: `4.19.2`
- `@types/node`: `20.17.19`
- `@types/express`: `4.17.21`

## Upgrade Process
1. Validate package maturity and ecosystem usage.
2. Pin exact target version.
3. Update docs and `llm.md` with rationale and compatibility impact.
4. Run smoke checks for contracts, backend routes, and smartwatch call layer.
