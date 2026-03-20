// AppState.swift — FitSats Watch App Global State

import SwiftUI
import Combine

class AppState: ObservableObject {
    @AppStorage("walletAddress") var walletAddress: String = ""
    @AppStorage("watchUserId") var watchUserId: String = UUID().uuidString
    @Published var streak: Int = 0
    @Published var stakedSBTC: Double = 0.0
    @Published var stakedUSDCx: Double = 0.0
    @Published var pendingRewards: Double = 0.0
    @Published var poolBalance: Double = 0.0
    @Published var challengeActive: Bool = false
    @Published var blocksUntilDeadline: Int = 144
    @Published var statusMessage: String = "Ready"
    @Published var isLoading: Bool = false
    @Published var lastError: String? = nil
    @Published var showErrorDetails: Bool = false
    @Published var txHash: String? = nil
    @Published var autoClaimEnabled: Bool = true
    @Published var claimInProgress: Bool = false
    @Published var lastClaimTx: String? = nil

    var sBTCDisplay: String {
        let sats = stakedSBTC
        if sats >= 100_000_000 { return String(format: "%.4f BTC", sats / 100_000_000) }
        return String(format: "%.0f sats", sats)
    }

    var rewardsDisplay: String {
        pendingRewards <= 0 ? "0 sats" : String(format: "%.0f sats", pendingRewards)
    }

    var deadlineUrgency: DeadlineUrgency {
        switch blocksUntilDeadline {
        case 0..<50:   return .critical
        case 50..<100: return .warning
        default:       return .safe
        }
    }

    func clearError() {
        withAnimation {
            lastError = nil
            showErrorDetails = false
        }
    }
}

enum DeadlineUrgency {
    case safe, warning, critical
    var color: Color {
        switch self {
        case .safe:     return Color(red: 0.2, green: 0.9, blue: 0.6)
        case .warning:  return .yellow
        case .critical: return Color(red: 1.0, green: 0.3, blue: 0.3)
        }
    }
    var label: String {
        switch self {
        case .safe: return "On track"
        case .warning: return "Log soon"
        case .critical: return "Log NOW"
        }
    }
}
