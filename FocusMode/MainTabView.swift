import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appState: FocusModeState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house") }
                .tag(AppTab.home)

            BlockingView()
                .tabItem { Label("Blocking", systemImage: "shield.lefthalf.filled") }
                .tag(AppTab.blocking)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(AppTab.settings)
        }
        .tint(FocusTheme.accent)
    }
}
