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
            state.streak              = ws.streak
            state.stakedSBTC          = ws.stakedSBTC
            state.stakedUSDCx         = ws.stakedUSDCx
            state.pendingRewards      = ws.pendingRewards
            state.poolBalance         = ws.poolBalance
            state.challengeActive     = ws.challengeActive
            state.blocksUntilDeadline = ws.blocksUntilDeadline
            state.statusMessage       = ws.statusMessage
            // Auto-claim check
            if state.autoClaimEnabled && ws.pendingRewards > 0 && !ws.walletAddress.isEmpty && !state.claimInProgress {
                await triggerAutoClaim()
            }
        } catch {
            state.lastError = error.localizedDescription
        }
    }

    func joinChallenge(sBTCSats: Int, uSDCxMicro: Int) async {
        guard let state = appState else { return }
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            let res = try await api.joinChallenge(watchUserId: state.watchUserId, sBTCAmount: sBTCSats, uSDCxAmount: uSDCxMicro)
            state.txHash = res.txId
            state.statusMessage = "Joined! TX: \(res.txId?.prefix(8) ?? "pending")"
            await refresh()
        } catch {
            state.lastError = error.localizedDescription
        }
    }

    func submitWorkout() async {
        guard let state = appState else { return }
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            let res = try await api.submitWorkoutProof(watchUserId: state.watchUserId)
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
        do {
            _ = try await api.updateWalletAddress(watchUserId: state.watchUserId, walletAddress: address)
            state.walletAddress = address
            state.statusMessage = "Wallet saved ✓"
        } catch {
            // Save locally even if backend fails
            state.walletAddress = address
            state.statusMessage = "Saved locally"
        }
    }
}
