import Foundation
import Combine
import FamilyControls
import ManagedSettings

/// Handles Screen Time authorization and applies app/category/website shields.
/// This is the first functional integration layer; it does not implement
/// delayed unlocks, monitoring schedules, or permanent adult-content filtering.
@MainActor
final class ScreenTimeManager: ObservableObject {
    @Published private(set) var authorizationStatus: AuthorizationStatus
    @Published var selection = FamilyActivitySelection()
    @Published private(set) var isBlockingApplied = false
    @Published var lastError: String?

    private let focusStore = ManagedSettingsStore(named: .init("focus-mode"))

    init() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorizationStatus = AuthorizationCenter.shared.authorizationStatus
            lastError = nil
        } catch {
            authorizationStatus = AuthorizationCenter.shared.authorizationStatus
            lastError = error.localizedDescription
        }
    }

    func refreshAuthorizationStatus() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    }

    func applyBlocking() {
        guard authorizationStatus == .approved else {
            lastError = "Screen Time permission has not been approved."
            return
        }

        focusStore.shield.applications = selection.applicationTokens.isEmpty
            ? nil : selection.applicationTokens

        focusStore.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil : .specific(selection.categoryTokens)

        focusStore.shield.webDomains = selection.webDomainTokens.isEmpty
            ? nil : selection.webDomainTokens

        isBlockingApplied = true
        lastError = nil
    }

    /// Clears only FOCUS MODE's ordinary focus restrictions.
    /// Keep permanent protection in a separate ManagedSettingsStore so this
    /// method cannot accidentally remove it.
    func clearFocusBlocking() {
        focusStore.clearAllSettings()
        isBlockingApplied = false
        lastError = nil
    }
}
