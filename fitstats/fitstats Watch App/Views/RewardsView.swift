// RewardsView.swift — Rewards & auto-claim management

import SwiftUI
#if os(iOS)
import UIKit
#endif

struct RewardsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var vm: WatchViewModel
    @State private var claimPressed = false
    @State private var showWalletEdit = false
    @State private var claimSuccess = false

    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)
    let stacksDark   = Color(red: 0.06, green: 0.06, blue: 0.10)
    let mintGreen    = Color(red: 0.2, green: 0.9, blue: 0.6)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.05, blue: 0.12), stacksDark],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 10) {

                    // Page title
                    HStack {
                        Image(systemName: "bitcoinsign.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(stacksOrange)
                        Text("Rewards")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 4)

                    // ── Rewards Hero ─────────────────────────────
                    ZStack {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                RadialGradient(
                                    colors: [stacksOrange.opacity(0.2), .clear],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 70
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .strokeBorder(
                                        LinearGradient(colors: [stacksOrange.opacity(0.5), stacksOrange.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                        lineWidth: 1
                                    )
                            )

                        VStack(spacing: 4) {
                            Text("Pending Rewards")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white.opacity(0.5))
                                .tracking(1)

                            Text(appState.rewardsDisplay)
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundStyle(
                                    appState.pendingRewards > 0
                                    ? LinearGradient(colors: [stacksOrange, Color(red: 1.0, green: 0.6, blue: 0.2)], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.white.opacity(0.3), .white.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                                )
                                .contentTransition(.numericText())

                            // Pool balance
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(mintGreen.opacity(0.7))
                                    .frame(width: 4, height: 4)
                                Text("Pool: \(Int(appState.poolBalance)) sats")
                                    .font(.system(size: 8, weight: .medium))
                                    .foregroundStyle(mintGreen.opacity(0.8))
                            }
                        }
                        .padding(.vertical, 14)
                    }
                    .padding(.horizontal, 6)

                    // ── Auto-Claim Toggle ────────────────────────
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Auto-Claim")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                            Text("Claims to your wallet automatically")
                                .font(.system(size: 8))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                        Spacer()
                        Toggle("", isOn: $appState.autoClaimEnabled)
                            .tint(stacksOrange)
                            .scaleEffect(0.8)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.white.opacity(0.06))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(
                                        appState.autoClaimEnabled ? stacksOrange.opacity(0.3) : .clear,
                                        lineWidth: 1
                                    )
                            )
                    )
                    .padding(.horizontal, 6)

                    // ── Wallet Address Display ───────────────────
                    Button { showWalletEdit = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "wallet.pass.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(stacksOrange)
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Claim Address")
                                    .font(.system(size: 8, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.4))
                                Text(appState.walletAddress.isEmpty
                                     ? "Tap to set address"
                                     : shortenAddress(appState.walletAddress))
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .foregroundStyle(appState.walletAddress.isEmpty ? stacksOrange : .white)
                            }
                            Spacer()
                            Image(systemName: "pencil")
                                .font(.system(size: 9))
                                .foregroundStyle(.white.opacity(0.3))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(.white.opacity(0.1), lineWidth: 0.5)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 6)

                    // ── Manual Claim Button ──────────────────────
                    if !appState.autoClaimEnabled {
                        Button {
                            guard appState.pendingRewards > 0 && !appState.isLoading else { return }
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { claimPressed = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { claimPressed = false }
                            Task {
                                await vm.claimRewards()
                                withAnimation { claimSuccess = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    withAnimation { claimSuccess = false }
                                }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                if appState.claimInProgress {
                                    ProgressView().progressViewStyle(.circular).scaleEffect(0.6).tint(.white)
                                } else if claimSuccess {
                                    Image(systemName: "checkmark.circle.fill").font(.system(size: 12))
                                } else {
                                    Image(systemName: "arrow.down.circle.fill").font(.system(size: 12))
                                }
                                Text(claimSuccess ? "Claimed!" : "Claim Now")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(
                                        appState.pendingRewards > 0
                                        ? LinearGradient(colors: [stacksOrange, Color(red: 1.0, green: 0.45, blue: 0.1)], startPoint: .leading, endPoint: .trailing)
                                        : LinearGradient(colors: [.white.opacity(0.1), .white.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
                                    )
                            )
                            .scaleEffect(claimPressed ? 0.95 : 1.0)
                        }
                        .buttonStyle(.plain)
                        .disabled(appState.pendingRewards <= 0 || appState.claimInProgress)
                        .padding(.horizontal, 6)
                    }

                    // ── Last Claim TX ────────────────────────────
                    if let lastTx = appState.lastClaimTx {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 8))
                                .foregroundStyle(mintGreen)
                            Text("Last: \(lastTx.prefix(12))...")
                                .font(.system(size: 8, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .sheet(isPresented: $showWalletEdit) {
            WalletEditSheet()
                .environmentObject(appState)
                .environmentObject(vm)
        }
    }

    private func shortenAddress(_ addr: String) -> String {
        guard addr.count > 12 else { return addr }
        return "\(addr.prefix(8))...\(addr.suffix(4))"
    }
}

struct WalletEditSheet: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var vm: WatchViewModel
    @Environment(\.dismiss) var dismiss
    @State private var input: String = ""
    @State private var saving = false
    @State private var clipboardNotice: String? = nil
    @FocusState private var focused: Bool
    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)

    var isValid: Bool { input.hasPrefix("SP") && input.count >= 33 }

    var body: some View {
        ZStack {
            Color(red: 0.06, green: 0.06, blue: 0.10).ignoresSafeArea()
            VStack(spacing: 10) {
                Text("Update Wallet")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                TextField("SP...", text: $input)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .focused($focused)
                    .textInputAutocapitalization(.characters)
                    .disableAutocorrection(true)
                    .padding(8)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(.white.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .strokeBorder(isValid ? stacksOrange : .white.opacity(0.2), lineWidth: isValid ? 1.5 : 0.5)
                            )
                    )

                #if os(iOS)
                HStack(spacing: 8) {
                    PasteButton(payloadType: String.self) { values in
                        guard let first = values.first else { return }
                        input = normalizeInput(first)
                        clipboardNotice = "Pasted"
                        focused = true
                    }
                    .buttonStyle(.bordered)
                    .tint(stacksOrange)

                    Button("Copy") {
                        let value = input.isEmpty ? appState.walletAddress : input
                        guard !value.isEmpty else { return }
                        writeClipboard(value)
                        clipboardNotice = "Copied"
                    }
                    .buttonStyle(.bordered)
                    .tint(.white.opacity(0.25))
                }

                if let notice = clipboardNotice {
                    Text(notice)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundStyle(.white.opacity(0.6))
                }
                #else
                Text("Paste is not available on watchOS. Use dictation or Scribble.")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                #endif

                Button {
                    saving = true
                    Task {
                        await vm.saveWalletAddress(input)
                        dismiss()
                    }
                } label: {
                    HStack(spacing: 6) {
                        if saving { ProgressView().progressViewStyle(.circular).scaleEffect(0.6).tint(.white) }
                        Text(saving ? "Saving..." : "Save")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isValid ? LinearGradient(colors: [stacksOrange, Color(red: 1.0, green: 0.45, blue: 0.1)], startPoint: .leading, endPoint: .trailing) : LinearGradient(colors: [.white.opacity(0.1), .white.opacity(0.1)], startPoint: .leading, endPoint: .trailing))
                    )
                }
                .buttonStyle(.plain)
                .disabled(!isValid || saving)
            }
            .padding(.horizontal, 8)
        }
        .onAppear {
            input = appState.walletAddress
            focused = true
        }
    }

    private func normalizeInput(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func readClipboard() -> String? {
        #if os(iOS)
        return UIPasteboard.general.string
        #else
        return nil
        #endif
    }

    private func writeClipboard(_ value: String) {
        #if os(iOS)
        UIPasteboard.general.string = value
        #endif
    }
}
