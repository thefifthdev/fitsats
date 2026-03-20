// WatchViewModel.swift — FitSats action dispatcher

import SwiftUI
import Combine

@MainActor
class WatchViewModel: ObservableObject {
    private let api = APIClient.shared
    weak var appState: AppState?

    func refresh() async {
        guard let state = appState else { return }
        guard !state.watchUserId.isEmpty else { return }
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            let ws = try await api.fetchState(watchUserId: state.watchUserId)
            state.streak = ws.streak
            state.pendingRewards = Double(ws.pendingRewards) ?? 0.0
            state.txHash = ws.lastTxId.isEmpty ? nil : ws.lastTxId

            // Don't clobber a locally configured wallet with backend placeholder.
            if state.walletAddress.isEmpty && ws.walletAddress != "unlinked-wallet" {
                state.walletAddress = ws.walletAddress
            }

            // Backend doesn't currently expose pool/deadline, keep local defaults.
            state.challengeActive = ws.lastAction != "none"
            state.statusMessage = statusMessageFromBackend(ws.lastAction)

            // Auto-claim check
            if state.autoClaimEnabled && state.pendingRewards > 0 && !state.walletAddress.isEmpty && !state.claimInProgress {
                await triggerAutoClaim()
            }
        } catch {
            state.lastError = error.localizedDescription
        }
    }

    func joinChallenge(sBTCSats: Int, uSDCxMicro: Int) async {
        guard let state = appState else { return }
        guard !state.walletAddress.isEmpty else {
            state.lastError = "Set your wallet address first"
            return
        }
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            let res = try await api.joinChallenge(
                watchUserId: state.watchUserId,
                walletAddress: state.walletAddress,
                challengeId: 1,
                sbtcAmount: sBTCSats,
                usdcxAmount: uSDCxMicro
            )
            state.txHash = res.txId
            state.challengeActive = true
            state.stakedSBTC = Double(sBTCSats)
            state.stakedUSDCx = Double(uSDCxMicro)
            state.statusMessage = "Joined! TX: \(res.txId?.prefix(8) ?? "pending")"
            await refresh()
        } catch {
            state.lastError = error.localizedDescription
        }
    }

    func submitWorkout() async {
        guard let state = appState else { return }
        guard state.challengeActive else { return }
        guard !state.walletAddress.isEmpty else {
            state.lastError = "Set your wallet address first"
            return
        }
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            // Placeholder payload for simulator; real device should use HealthKit-backed steps and device signing.
            let steps = 1000
            let timestamp = Int(Date().timeIntervalSince1970)
            let deviceSig = DeviceSigner.signature(
                watchUserId: state.watchUserId,
                walletAddress: state.walletAddress,
                steps: steps,
                timestamp: timestamp
            ) ?? "simulator"
            let res = try await api.verifyAndSubmit(
                watchUserId: state.watchUserId,
                walletAddress: state.walletAddress,
                steps: steps,
                timestamp: timestamp,
                deviceSig: deviceSig
            )
            state.txHash = res.txId
            state.statusMessage = "Workout logged ✓"
            await refresh()
        } catch {
            state.lastError = error.localizedDescription
        }
    }

    func claimRewards() async {
        guard let state = appState else { return }
        guard !state.walletAddress.isEmpty else {
            state.lastError = "Set your wallet address first"
            return
        }
        await triggerAutoClaim()
    }

    private func triggerAutoClaim() async {
        guard let state = appState else { return }
        guard !state.claimInProgress else { return }
        state.claimInProgress = true
        defer { state.claimInProgress = false }
        do {
            let res = try await api.claimRewards(watchUserId: state.watchUserId, walletAddress: state.walletAddress)
            state.lastClaimTx = res.txId
            state.statusMessage = "Claimed → \(state.walletAddress.prefix(8))..."
            await refresh()
        } catch {
            state.lastError = error.localizedDescription
        }
    }

    func saveWalletAddress(_ address: String) async {
        guard let state = appState else { return }
        state.isLoading = true
        defer { state.isLoading = false }
        // Wallet is stored locally via @AppStorage; backend endpoints always require walletAddress in payload.
        state.walletAddress = address
        state.statusMessage = "Wallet saved ✓"
    }

    private func statusMessageFromBackend(_ lastAction: String) -> String {
        switch lastAction {
        case "join-challenge": return "Challenge joined"
        case "verify-and-submit": return "Workout submitted"
        case "claim-rewards": return "Rewards claimed"
        default: return "Ready"
        }
    }
}
