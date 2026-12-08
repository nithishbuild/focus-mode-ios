import Foundation
import FamilyControls
import ManagedSettings
import CryptoKit

/// Entry point for the Managed Settings Shield Action extension.
///
/// Add this file, UnlockCycleModels.swift, and UnlockCycleStore.swift
/// to the Shield Action extension target in Xcode.
/// The App Group must match the one configured in UnlockCycleStore.
final class FocusModeShieldActionDelegate: ShieldActionDelegate {

    private let cycleStore = UnlockCycleStore()

    override func handle(
        action: ShieldAction,
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        handleAction(
            action,
            targetID: StableTargetID.make(prefix: "app", token: application),
            completionHandler: completionHandler
        )
    }

    override func handle(
        action: ShieldAction,
        for webDomain: WebDomainToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        handleAction(
            action,
            targetID: StableTargetID.make(prefix: "web", token: webDomain),
            completionHandler: completionHandler
        )
    }

    override func handle(
        action: ShieldAction,
        for category: ActivityCategoryToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        handleAction(
            action,
            targetID: StableTargetID.make(prefix: "category", token: category),
            completionHandler: completionHandler
        )
    }

    private func handleAction(
        _ action: ShieldAction,
        targetID: String,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        guard action == .primaryButtonPressed else {
            completionHandler(.close)
            return
        }

        // A primary-button press starts a 10-minute wait, or reports the
        // existing wait/access state without resetting an active cycle.
        _ = cycleStore.requestUnlock(for: targetID)

        // Keep the shield in place. This extension does not grant access.
        // A DeviceActivity-based coordinator must later enforce the 10/5
        // transitions and update the matching ManagedSettingsStore.
        completionHandler(.defer)
    }
}

/// Produces a deterministic identifier from the opaque Family Controls token.
/// Apple intentionally does not reveal the app/site name to Shield Action
/// extensions. The token itself is encoded locally and never sent anywhere.
private enum StableTargetID {
    static func make<T: Encodable>(prefix: String, token: T) -> String {
        do {
            let data = try JSONEncoder().encode(token)
            let digest = SHA256.hash(data: data)
            let hex = digest.map { String(format: "%02x", $0) }.joined()
            return "\(prefix):\(hex)"
        } catch {
            // Fail closed: a unique fallback prevents accidentally sharing a
            // cycle across different targets, but won't persist across attempts.
            return "\(prefix):encoding-error:\(UUID().uuidString)"
        }
    }
}
