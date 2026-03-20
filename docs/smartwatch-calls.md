# Smartwatch Call Matrix

## Runtime Split
- `smartwatch/` (TypeScript): backend-assisted flow runner for local/dev integration.
- `fitstats/fitstats Watch App` (SwiftUI): active native app source for Apple Watch Simulator.

## TypeScript Watch Runner Sources
- `smartwatch/src/app.ts`
- `smartwatch/src/backendClient.ts`
- `smartwatch/src/services/workoutHash.ts`

## Native SwiftUI Sources (Active)
- `fitstats/fitstats Watch App/fitstatsApp.swift`
- `fitstats/fitstats Watch App/ContentView.swift`
- `fitstats/fitstats Watch App/Views/WatchViewModel.swift`
- `fitstats/fitstats Watch App/Networking/APIClient.swift`
- `fitstats/fitstats Watch App/Models/WatchModels.swift`

## Backend-Assisted Flow
1. Watch app sends intent to backend `/watch/*` endpoints.
2. Backend validates watch session and relays transaction using relayer key.
3. Watch app receives `txId` and refreshes `/watch/state/:watchUserId`.

## Watch Route Mappings
- Join challenge -> `POST /watch/join-challenge`
- Submit workout -> `POST /watch/verify-and-submit`
- Claim rewards -> `POST /watch/claim-rewards`
- Refresh state -> `GET /watch/state/:watchUserId`

## Swift Watch App Config
- The native SwiftUI watch app defaults to `http://localhost:3001` unless `API_BASE_URL` is set in the app's Info.plist.
- If backend `WATCH_SESSION_TOKEN` is set, also set `WATCH_SESSION_TOKEN` in Info.plist so the app includes `Authorization: Bearer ...`.
- To enable device signature verification, set `DEVICE_SHARED_SECRET` in Info.plist. The watch app HMACs
  `watchUserId:walletAddress:steps:timestamp` with SHA-256 and sends the hex digest as `deviceSig`.

## Test: What and How
- What: watch client can complete full backend-assisted flow.
- How:
  1. start backend `cd backend && npm run dev`
  2. run TS watch flow `cd smartwatch && npm install && npm run typecheck && npm run dev`
  3. open `fitstats/fitstats.xcodeproj` and run watch simulator target
  4. verify join/submit/claim actions return `txId` and state endpoint reflects last action

Any API schema or watch flow update must update this file and `llm.md`.
