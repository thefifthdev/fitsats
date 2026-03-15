// MainTabView.swift — Tab container for all main screens

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = WatchViewModel()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .environmentObject(appState)
                .environmentObject(vm)
                .tag(0)

            WorkoutView()
                .environmentObject(appState)
                .environmentObject(vm)
                .tag(1)

            RewardsView()
                .environmentObject(appState)
                .environmentObject(vm)
                .tag(2)

            SettingsView()
                .environmentObject(appState)
                .environmentObject(vm)
                .tag(3)
        }
        .onAppear {
            vm.appState = appState
            Task { await vm.refresh() }
        }
        .overlay(alignment: .top) {
            if let error = appState.lastError {
                ErrorToast(message: error) {
                    appState.clearError()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .overlay(alignment: .top) {
            if let txHash = appState.txHash {
                TxToast(hash: txHash) {
                    appState.txHash = nil
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}
