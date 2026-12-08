import SwiftUI

@main
struct FocusModeApp: App {
    @StateObject private var appState = FocusModeState()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(appState)
                .preferredColorScheme(.dark)
        }
    }
}
