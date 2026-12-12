import Foundation
import Combine
import FamilyControls
import ManagedSettings

@MainActor
final class ScreenTimeManager: ObservableObject {
    @Published private(set) var authorizationStatus: AuthorizationStatus
    @Published var selection: FamilyActivitySelection { didSet { persistSelection() } }
    @Published private(set) var isBlockingApplied = false
    @Published var lastError: String?

    private let focusStore = ManagedSettingsStore(named: .init("focus-mode"))
    private let defaults = UserDefaults(suiteName: "group.com.nithishbuild.focusmode")
    private let selectionKey = "focusMode.familyActivitySelection"

    init() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        if let data = defaults?.data(forKey: selectionKey),
           let saved = try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data) {
            selection = saved
        } else {
            selection = FamilyActivitySelection()
        }
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            refreshAuthorizationStatus()
            lastError = nil
        } catch {
            refreshAuthorizationStatus()
            lastError = error.localizedDescription
        }
    }

    func refreshAuthorizationStatus() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    }

    func applyBlocking() {
        refreshAuthorizationStatus()
        guard authorizationStatus == .approved else {
            lastError = "Screen Time permission has not been approved."
            return
        }
        let hasTargets = !selection.applicationTokens.isEmpty ||
            !selection.categoryTokens.isEmpty || !selection.webDomainTokens.isEmpty
        guard hasTargets else {
            lastError = "Choose at least one app, category or website before blocking."
            return
        }

        focusStore.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        focusStore.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
        focusStore.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        isBlockingApplied = true
        lastError = nil
    }

    func clearFocusBlocking() {
        focusStore.clearAllSettings()
        isBlockingApplied = false
        lastError = nil
    }

    private func persistSelection() {
        do {
            defaults?.set(try PropertyListEncoder().encode(selection), forKey: selectionKey)
        } catch {
            lastError = "Could not save selected targets: \\(error.localizedDescription)"
        }
    }
}
