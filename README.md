<div align="center">
  <img src="fitsats.png" alt="FitSats Logo" width="120" />
  <h1>FitSats Protocol</h1>
  <p><strong>Fitness powered by Web3. Stake to commit. Earn real yield.</strong></p>
</div>

---

**FitSats** is a decentralized health and fitness application built on the **Stacks blockchain**. By integrating deeply with smartwatch hardware and utilizing cryptographically secured activity proofs, FitSats transforms personal health routines into trustless on-chain accountability contracts. 

Users commit to their fitness goals by staking **STX** or **sBTC**. If you succeed, you earn yield. If you miss your workout, your stake is slashed and distributed to those who kept their streaks alive.

## 🏗 System Architecture

FitSats is a comprehensive, multi-layered protocol consisting of four primary implementations:

- **`contracts/` (The Protocol):** Clarity smart contracts (`fitsats-vault-v2`, `fitsats-reward-pool-v2`) handling SIP-010 staking, epoch tracking, and trustless slashing/yield distribution.
- **`backend/` (The Relayer & Oracle):** TypeScript Express API that acts as an Oracle for off-chain metrics, manages watch idempotency states, and runs the automated cron slasher.
- **`smartwatch/` & `fitstats/` (The Client):** Native iOS/watchOS SwiftUI application utilizing the Stacks SDK for hardware-signed (`deviceSig`) cryptographically proven workout logs.
- **`landing-page/` (The Hub):** A sleek, dark-themed Next.js 14 web environment functioning as the primary user onboarding portal and iOS/Android app distribution center.

---

## ⚙️ How It Works

1. **Stake to Commit**: Users join a challenge epoch by locking up a defined amount of STX or sBTC into the `fitsats-vault-v2` Clarity contract directly from their connected wallet.
2. **Track Activity**: The native watchOS application logs biometric and activity data locally.
3. **Secure Proofs**: Workouts are cryptographically signed on-device (HMAC) or authenticated via the backend Oracle to prevent GPS/activity spoofing.
4. **Earn Real Yield**: At the end of the epoch, the `cron:slash` backend routine evaluates streaks. Slashed funds from inactive users are pooled into the `fitsats-reward-pool-v2` and claimable by successful participants.

---

## 🚀 Quick Start

### Prerequisites
- [Node.js 20.x](https://nodejs.org/) (Strictly enforced via `.nvmrc`)
- [Clarinet](https://github.com/hirosystems/clarinet)
- Xcode (for native Apple Watch simulator)

### 1. Environment Setup
```bash
# Clone the repository and setup environments
git clone https://github.com/thefifthdev/fitsats.git
cd fitsats

# Copy environment variables
cp .env.example .env
```
*Note: Ensure `ORACLE_PRIVATE_KEY`, `DEVICE_SHARED_SECRET`, and `FITSATS_VAULT` are populated in your `.env` for full operations.*

### 2. Install Dependencies
FitSats utilizes a strict dependency policy (pinned exact versions).
```bash
# Install root orchestration tools
npm install

# Install service dependencies
cd backend && npm install
cd ../smartwatch && npm install
cd ../landing-page && npm install
```

### 3. Running the Stack
FitSats provides automated orchestration scripts to boot the entire stack natively:

```bash
# Start the Backend Server and the Smartwatch Dev Runner simultaneously
npm run auto:dev

# Deploy the Clarity contracts to Devnet and run simulation interactions
npm run auto:onchain

# Run the Web3 Landing Page
cd landing-page && npm run dev
```
To run the native watch interface, open `fitstats/fitstats.xcodeproj` in Xcode and launch the *fitstats Watch App* target.

---

## 📜 Commands Reference

| Command | Description |
| :--- | :--- |
| `npm run deploy` | Deploys Clarity contracts using `@stacks/transactions` scripts. |
| `npm run interact` | Fires test transactions, joins challenges, and tests Oracle endpoints. |
| `npm run auto:dev` | Instantiated PM2/concurrently runner for backend + watch interfaces. |
| `npm run auto:onchain`| End-to-end contract compilation, deployment, and test invocation. |
| `npm run cron:slash` | Triggers the administrative slash endpoint `/admin/slash-missed`. |
| `npm run verify:docs` | Governance script enforcing living documentation compliance. |

---

## 📖 Governance & Living Documentation

FitSats enforces a **strict living documentation policy**. No major feature or architectural shift can be merged without corresponding updates to the project's internal memory. 

When code changes in `contracts/`, `backend/`, `smartwatch/`, `landing-page/`, or `fitstats/`, you **must** update at least one of the following:

- [`docs/contracts.md`](docs/contracts.md) - Smart contract interface schemas.
- [`docs/backend-routes.md`](docs/backend-routes.md) - API route documentation.
- [`docs/smartwatch-calls.md`](docs/smartwatch-calls.md) - Hardware API bridge matrix.
- [`docs/chainhooks-setup.md`](docs/chainhooks-setup.md) - Hiro direct & Thirdweb configurations.
- [`docs/change-log.md`](docs/change-log.md) - Linear history of updates.
- [`llm.md`](llm.md) - Primary AI assistant context window mechanism.

*Failing the `npm run verify:docs` guard will fail the PR.*
