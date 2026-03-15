// WorkoutView.swift — Workout logging + Join Challenge

import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var vm: WatchViewModel
    @State private var showJoinSheet = false
    @State private var submitPressed = false
    @State private var successPop = false

    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)
    let stacksDark   = Color(red: 0.06, green: 0.06, blue: 0.10)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.08, blue: 0.05), stacksDark],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 10) {
                    // Page title
                    HStack {
                        Image(systemName: "figure.run.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(Color(red: 0.2, green: 0.9, blue: 0.6))
                        Text("Workout")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 4)

                    // ── Submit Workout Button ────────────────────
                    Button {
                        guard !appState.isLoading else { return }
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                            submitPressed = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            submitPressed = false
                        }
                        Task {
                            await vm.submitWorkout()
                            withAnimation(.spring()) { successPop = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation { successPop = false }
                            }
                        }
                    } label: {
                        ZStack {
                            // Glow
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.2, green: 0.9, blue: 0.6).opacity(0.2))
                                .blur(radius: 8)
                                .offset(y: 4)

                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.15, green: 0.75, blue: 0.5),
                                            Color(red: 0.1, green: 0.6, blue: 0.4)
                                        ],
                                        startPoint: .topLeading, endPoint: .bottomTrailing
                                    )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .strokeBorder(.white.opacity(0.15), lineWidth: 0.5)
                                )

                            VStack(spacing: 4) {
                                if appState.isLoading {
                                    ProgressView()
                                        .progressViewStyle(.circular)
                                        .scaleEffect(0.7)
                                        .tint(.white)
                                } else if successPop {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundStyle(.white)
                                        .scaleEffect(successPop ? 1.2 : 1.0)
                                } else {
                                    Image(systemName: "figure.run")
                                        .font(.system(size: 26, weight: .bold))
                                        .foregroundStyle(.white)
                                    Text("Log Workout")
                                        .font(.system(size: 11, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)
                                }
                            }
                            .padding(.vertical, 16)
                        }
                        .frame(maxWidth: .infinity)
                        .scaleEffect(submitPressed ? 0.94 : 1.0)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 6)
                    .disabled(appState.isLoading || !appState.challengeActive)
                    .opacity(appState.challengeActive ? 1.0 : 0.4)

                    if !appState.challengeActive {
                        Text("Join a challenge first")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.white.opacity(0.4))
                    }

                    // ── Join Challenge Button ────────────────────
                    if !appState.challengeActive {
                        Button { showJoinSheet = true } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 12))
                                Text("Join Challenge")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                            }
                            .foregroundStyle(stacksOrange)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(stacksOrange.opacity(0.1))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .strokeBorder(stacksOrange.opacity(0.4), lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 6)
                    }

                    // ── Challenge info if active ─────────────────
                    if appState.challengeActive {
                        VStack(spacing: 6) {
                            InfoRow(label: "Staked sBTC", value: appState.sBTCDisplay, icon: "bitcoinsign.circle.fill", color: stacksOrange)
                            InfoRow(label: "Pool", value: "\(Int(appState.poolBalance)) sats", icon: "chart.bar.fill", color: .yellow)
                            InfoRow(label: "Deadline", value: "\(appState.blocksUntilDeadline) blocks", icon: "timer", color: appState.deadlineUrgency.color)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(.white.opacity(0.05))
                        )
                        .padding(.horizontal, 6)
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .sheet(isPresented: $showJoinSheet) {
            JoinChallengeSheet()
                .environmentObject(appState)
                .environmentObject(vm)
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundStyle(color)
                .frame(width: 14)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
            Spacer()
            Text(value)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}

struct JoinChallengeSheet: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var vm: WatchViewModel
    @Environment(\.dismiss) var dismiss
    @State private var sBTCSats: Double = 10000
    @State private var joining = false

    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)

    var body: some View {
        ZStack {
            Color(red: 0.06, green: 0.06, blue: 0.10).ignoresSafeArea()
            VStack(spacing: 10) {
                Text("Join Challenge")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                // sBTC amount stepper
                VStack(spacing: 3) {
                    Text("Stake sBTC")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                    HStack(spacing: 12) {
                        Button { sBTCSats = max(1000, sBTCSats - 1000) } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(stacksOrange.opacity(0.7))
                        }.buttonStyle(.plain)

                        Text("\(Int(sBTCSats)) sats")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundStyle(stacksOrange)
                            .frame(minWidth: 70)

                        Button { sBTCSats += 1000 } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(stacksOrange.opacity(0.7))
                        }.buttonStyle(.plain)
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(.white.opacity(0.07)))

                Button {
                    joining = true
                    Task {
                        await vm.joinChallenge(sBTCSats: Int(sBTCSats), uSDCxMicro: 0)
                        dismiss()
                    }
                } label: {
                    HStack(spacing: 6) {
                        if joining {
                            ProgressView().progressViewStyle(.circular).scaleEffect(0.6).tint(.white)
                        }
                        Text(joining ? "Joining..." : "Stake & Join")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(LinearGradient(colors: [stacksOrange, Color(red: 1.0, green: 0.45, blue: 0.1)], startPoint: .leading, endPoint: .trailing))
                    )
                }
                .buttonStyle(.plain)
                .disabled(joining)
            }
            .padding(.horizontal, 8)
        }
    }
}
