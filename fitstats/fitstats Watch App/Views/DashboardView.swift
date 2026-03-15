// DashboardView.swift — Main dashboard with streak, vault, deadline

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var vm: WatchViewModel
    @State private var streakPulse = false
    @State private var refreshRotation: Double = 0

    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)
    let stacksDark   = Color(red: 0.06, green: 0.06, blue: 0.10)

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [stacksDark, Color(red: 0.08, green: 0.06, blue: 0.14)],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 8) {

                    // ── Header ──────────────────────────────────
                    HStack {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("FitSats")
                                .font(.system(size: 16, weight: .black, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, stacksOrange],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                            Text("on Stacks")
                                .font(.system(size: 8, weight: .bold, design: .monospaced))
                                .foregroundStyle(stacksOrange.opacity(0.8))
                                .tracking(1.5)
                        }
                        Spacer()
                        Button {
                            withAnimation(.linear(duration: 0.5)) { refreshRotation += 360 }
                            Task { await vm.refresh() }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.6))
                                .rotationEffect(.degrees(refreshRotation))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 4)

                    // ── Streak Hero Card ─────────────────────────
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        stacksOrange.opacity(0.25),
                                        stacksOrange.opacity(0.08)
                                    ],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(stacksOrange.opacity(0.3), lineWidth: 1)
                            )

                        VStack(spacing: 4) {
                            // Streak number with pulse
                            ZStack {
                                // Pulse rings (only when streak > 0)
                                if appState.streak > 0 {
                                    ForEach(0..<2) { i in
                                        Circle()
                                            .strokeBorder(stacksOrange.opacity(streakPulse ? 0 : 0.3), lineWidth: 1)
                                            .frame(width: 52, height: 52)
                                            .scaleEffect(streakPulse ? 1.6 + CGFloat(i) * 0.3 : 1.0)
                                            .animation(
                                                .easeOut(duration: 1.2)
                                                .repeatForever(autoreverses: false)
                                                .delay(Double(i) * 0.4),
                                                value: streakPulse
                                            )
                                    }
                                }

                                VStack(spacing: 0) {
                                    Text("\(appState.streak)")
                                        .font(.system(size: 34, weight: .black, design: .rounded))
                                        .foregroundStyle(
                                            appState.streak > 0 ? stacksOrange : .white.opacity(0.3)
                                        )
                                        .contentTransition(.numericText())
                                    Text("day streak")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundStyle(.white.opacity(0.5))
                                        .tracking(1)
                                }
                            }

                            // Streak fire emoji row
                            if appState.streak > 0 {
                                HStack(spacing: 3) {
                                    ForEach(0..<min(appState.streak, 7), id: \.self) { _ in
                                        Text("🔥")
                                            .font(.system(size: 8))
                                    }
                                    if appState.streak > 7 {
                                        Text("+\(appState.streak - 7)")
                                            .font(.system(size: 8, weight: .bold))
                                            .foregroundStyle(stacksOrange)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 12)
                    }
                    .padding(.horizontal, 6)

                    // ── Stats Row ────────────────────────────────
                    HStack(spacing: 6) {
                        StatMiniCard(
                            icon: "bitcoinsign.circle.fill",
                            label: "Staked",
                            value: appState.sBTCDisplay,
                            color: stacksOrange
                        )
                        StatMiniCard(
                            icon: "clock.badge.fill",
                            label: "Deadline",
                            value: "\(appState.blocksUntilDeadline)b",
                            color: appState.deadlineUrgency.color
                        )
                    }
                    .padding(.horizontal, 6)

                    // ── Status Bar ───────────────────────────────
                    HStack(spacing: 6) {
                        Circle()
                            .fill(appState.challengeActive ? Color(red: 0.2, green: 0.9, blue: 0.6) : .white.opacity(0.3))
                            .frame(width: 5, height: 5)
                        Text(appState.challengeActive ? appState.statusMessage : "No active challenge")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.white.opacity(0.6))
                            .lineLimit(1)
                        Spacer()
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.white.opacity(0.05))
                    )
                    .padding(.horizontal, 6)

                    // ── Deadline urgency pill ────────────────────
                    if appState.challengeActive {
                        HStack(spacing: 5) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 9))
                            Text(appState.deadlineUrgency.label)
                                .font(.system(size: 10, weight: .bold))
                        }
                        .foregroundStyle(appState.deadlineUrgency.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(appState.deadlineUrgency.color.opacity(0.15))
                                .overlay(Capsule().strokeBorder(appState.deadlineUrgency.color.opacity(0.3), lineWidth: 0.5))
                        )
                    }

                    // ── Loading indicator ────────────────────────
                    if appState.isLoading {
                        HStack(spacing: 6) {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .scaleEffect(0.6)
                                .tint(stacksOrange)
                            Text("Syncing...")
                                .font(.system(size: 9))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                        .padding(.bottom, 4)
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .onAppear {
            streakPulse = true
        }
    }
}

struct StatMiniCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(color)
                Text(label)
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.white.opacity(0.5))
            }
            Text(value)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(color.opacity(0.2), lineWidth: 0.5)
                )
        )
    }
}
