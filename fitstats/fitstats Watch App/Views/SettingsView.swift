// SettingsView.swift — Settings, wallet management, about

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var vm: WatchViewModel
    @State private var showWalletEdit = false
    @State private var showClearConfirm = false

    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)
    let stacksDark   = Color(red: 0.06, green: 0.06, blue: 0.10)

    var body: some View {
        ZStack {
            stacksDark.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 8) {
                    // Title
                    HStack {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.6))
                        Text("Settings")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 4)

                    // ── Wallet Section ───────────────────────────
                    SettingsGroup(title: "Wallet") {
                        SettingsRow(
                            icon: "wallet.pass.fill",
                            label: "Stacks Address",
                            color: stacksOrange,
                            detail: appState.walletAddress.isEmpty ? "Not set" : shortenAddress(appState.walletAddress)
                        ) {
                            showWalletEdit = true
                        }

                        Divider().background(.white.opacity(0.1))

                        SettingsToggleRow(
                            icon: "arrow.clockwise.circle.fill",
                            label: "Auto-Claim",
                            color: Color(red: 0.2, green: 0.9, blue: 0.6),
                            isOn: $appState.autoClaimEnabled
                        )
                    }

                    // ── About Section ────────────────────────────
                    SettingsGroup(title: "About") {
                        InfoSettingsRow(icon: "bitcoinsign.circle.fill", label: "Network", value: "Stacks Testnet", color: stacksOrange)
                        Divider().background(.white.opacity(0.1))
                        InfoSettingsRow(icon: "tag.fill", label: "Version", value: "1.1.0", color: .white.opacity(0.4))
                        Divider().background(.white.opacity(0.1))
                        InfoSettingsRow(icon: "person.fill", label: "Watch ID", value: String(appState.watchUserId.prefix(8)) + "...", color: .white.opacity(0.3))
                    }

                    // ── Stacks Brand Footer ──────────────────────
                    VStack(spacing: 4) {
                        HStack(spacing: 6) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(stacksOrange)
                            Text("Powered by Stacks")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(stacksOrange.opacity(0.8))
                        }
                        Text("Bitcoin L2 · Clarity Smart Contracts")
                            .font(.system(size: 7, weight: .medium))
                            .foregroundStyle(.white.opacity(0.25))
                            .tracking(0.5)
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 8)
                }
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
        return "\(addr.prefix(6))...\(addr.suffix(4))"
    }
}

struct SettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title.uppercased())
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(.white.opacity(0.35))
                .tracking(1.5)
                .padding(.horizontal, 12)
                .padding(.bottom, 4)

            VStack(spacing: 0) {
                content()
            }
            .background(RoundedRectangle(cornerRadius: 13).fill(.white.opacity(0.06)))
        }
        .padding(.horizontal, 6)
    }
}

struct SettingsRow: View {
    let icon: String
    let label: String
    let color: Color
    let detail: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 16)
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white)
                Spacer()
                Text(detail)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.4))
                    .lineLimit(1)
                Image(systemName: "chevron.right")
                    .font(.system(size: 8))
                    .foregroundStyle(.white.opacity(0.2))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
        }
        .buttonStyle(.plain)
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let label: String
    let color: Color
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 16)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white)
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(color)
                .scaleEffect(0.75)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
    }
}

struct InfoSettingsRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 16)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white)
            Spacer()
            Text(value)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
    }
}
