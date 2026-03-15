import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var vm: WatchViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("FitSats Watch")
                    .font(.headline)

                Text(appState.statusMessage)
                    .font(.footnote)
                    .foregroundColor(.gray)

                Group {
                    Text("Streak: \(appState.streak)")
                    Text("Last Tx: \(appState.txHash ?? appState.lastClaimTx ?? "n/a")")
                    Text("Wallet: \(appState.walletAddress.isEmpty ? "not set" : String(appState.walletAddress.prefix(10)) + "...")")
                }
                .font(.caption2)

                Button("Join Challenge") {
                    Task { await vm.joinChallenge(sBTCSats: 1000, uSDCxMicro: 1000) }
                }

                Button("Submit Workout") {
                    Task { await vm.submitWorkout() }
                }

                Button("Claim Rewards") {
                    Task { await vm.claimRewards() }
                }

                Button("Refresh State") {
                    Task { await vm.refresh() }
                }
            }
        }
        .padding()
        .task {
            vm.appState = appState
            await vm.refresh()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(WatchViewModel())
}
