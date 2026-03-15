// WalletSetupView.swift — Wallet address onboarding screen

import SwiftUI

struct WalletSetupView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = WatchViewModel()
    @State private var inputAddress: String = ""
    @State private var isSaving = false
    @State private var showSuccess = false
    @State private var shake = false
    @FocusState private var fieldFocused: Bool

    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)
    let stacksDark   = Color(red: 0.06, green: 0.06, blue: 0.10)

    var isValidAddress: Bool {
        inputAddress.hasPrefix("SP") && inputAddress.count >= 33
    }

    var body: some View {
        ZStack {
            stacksDark.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 10) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(stacksOrange.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: "wallet.pass.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(stacksOrange)
                    }
                    .padding(.top, 8)

                    Text("Your Stacks\nWallet")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)

                    Text("Rewards auto-claim to this address")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 4)

                    // Input field
                    VStack(spacing: 6) {
                        TextField("SP...", text: $inputAddress)
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .focused($fieldFocused)
                            .submitLabel(.done)
                            .onSubmit { saveAddress() }
                            .padding(8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(.white.opacity(0.08))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(
                                                isValidAddress ? stacksOrange : .white.opacity(0.2),
                                                lineWidth: isValidAddress ? 1.5 : 0.5
                                            )
                                    )
                            )
                            .offset(x: shake ? -4 : 0)
                            .animation(
                                shake ? .default.repeatCount(4, autoreverses: true).speed(8) : .default,
                                value: shake
                            )

                        // Validation hint
                        HStack(spacing: 4) {
                            Circle()
                                .fill(isValidAddress ? stacksOrange : .white.opacity(0.2))
                                .frame(width: 4, height: 4)
                            Text(isValidAddress ? "Valid Stacks address" : "Must start with SP...")
                                .font(.system(size: 8, weight: .medium))
                                .foregroundStyle(isValidAddress ? stacksOrange : .white.opacity(0.4))
                        }
                    }
                    .padding(.horizontal, 4)

                    // Save button
                    Button(action: saveAddress) {
                        HStack(spacing: 6) {
                            if isSaving {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .scaleEffect(0.6)
                                    .tint(.white)
                            } else if showSuccess {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .bold))
                            } else {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 11, weight: .bold))
                            }
                            Text(showSuccess ? "Saved!" : "Connect")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                        }
                        .foregroundStyle(isValidAddress ? .white : .white.opacity(0.3))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    isValidAddress
                                    ? LinearGradient(colors: [stacksOrange, Color(red: 1.0, green: 0.45, blue: 0.1)], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.white.opacity(0.1), .white.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
                                )
                                .shadow(color: isValidAddress ? stacksOrange.opacity(0.5) : .clear, radius: 8, y: 3)
                        )
                    }
                    .disabled(!isValidAddress || isSaving)
                    .padding(.horizontal, 4)

                    // Skip hint
                    Text("You can update this anytime in Settings")
                        .font(.system(size: 8))
                        .foregroundStyle(.white.opacity(0.3))
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 4)
                }
                .padding(.horizontal, 6)
            }
        }
        .onAppear {
            vm.appState = appState
            fieldFocused = true
        }
    }

    private func saveAddress() {
        guard isValidAddress else {
            withAnimation { shake = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { shake = false }
            return
        }
        isSaving = true
        Task {
            await vm.saveWalletAddress(inputAddress)
            await MainActor.run {
                isSaving = false
                showSuccess = true
            }
        }
    }
}
