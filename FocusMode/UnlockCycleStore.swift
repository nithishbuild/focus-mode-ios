import Foundation

/// Persistent state machine for FOCUS MODE's 10-minute wait / 5-minute access rule.
/// This stores state only; Screen Time extensions must apply/remove the actual shields.
final class UnlockCycleStore {
    static let waitDuration: TimeInterval = 10 * 60
    static let accessDuration: TimeInterval = 5 * 60

    private let defaults: UserDefaults
    private let storageKey = "focusMode.unlockCycles.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    /// Replace with the App Group enabled for the app and all relevant extensions.
    init(appGroupID: String = "group.com.nithishbuild.focusmode") {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupID) else {
            fatalError("Unable to open App Group UserDefaults. Configure the App Group entitlement first.")
        }
        defaults = sharedDefaults
    }

    /// Starts a 10-minute wait if no active cycle exists.
    /// Repeated attempts do not reset an active wait.
    @discardableResult
    func requestUnlock(for targetID: String, now: Date = Date()) -> UnlockCycleStatus {
        let current = status(for: targetID, now: now)
        switch current {
        case .waiting, .temporaryAccess:
            return current
        case .blocked:
            break
        }

        var cycles = loadCycles()
        let cycle = UnlockCycle(
            targetID: targetID,
            phase: .waiting,
            startedAt: now,
            endsAt: now.addingTimeInterval(Self.waitDuration),
            lastObservedSystemUptime: ProcessInfo.processInfo.systemUptime,
            lastObservedBootEstimate: currentBootEstimate(now: now)
        )
        cycles[targetID] = cycle
        save(cycles)
        return .waiting(remainingSeconds: Int(Self.waitDuration))
    }

    /// Reads state and advances elapsed phases. The caller must enforce the
    /// returned state using ManagedSettings and supported Screen Time extensions.
    func status(for targetID: String, now: Date = Date()) -> UnlockCycleStatus {
        var cycles = loadCycles()
        guard var cycle = cycles[targetID] else { return .blocked }

        let uptime = ProcessInfo.processInfo.systemUptime
        let bootEstimate = currentBootEstimate(now: now)

        if hasLikelyRebooted(cycle, uptime: uptime, bootEstimate: bootEstimate) {
            cycles.removeValue(forKey: targetID)
            save(cycles)
            return .blocked
        }

        cycle.lastObservedSystemUptime = uptime
        cycle.lastObservedBootEstimate = bootEstimate

        if cycle.endsAt <= now {
            switch cycle.phase {
            case .waiting:
                cycle.phase = .temporaryAccess
                cycle.startedAt = now
                cycle.endsAt = now.addingTimeInterval(Self.accessDuration)
                cycles[targetID] = cycle
                save(cycles)
                return .temporaryAccess(remainingSeconds: Int(Self.accessDuration))
            case .temporaryAccess:
                cycles.removeValue(forKey: targetID)
                save(cycles)
                return .blocked
            }
        }

        cycles[targetID] = cycle
        save(cycles)
        let remaining = Int(ceil(cycle.endsAt.timeIntervalSince(now)))
        switch cycle.phase {
        case .waiting:
            return .waiting(remainingSeconds: remaining)
        case .temporaryAccess:
            return .temporaryAccess(remainingSeconds: remaining)
        }
    }

    func reset(targetID: String) {
        var cycles = loadCycles()
        cycles.removeValue(forKey: targetID)
        save(cycles)
    }

    func resetAll() {
        save([:])
    }

    private func loadCycles() -> [String: UnlockCycle] {
        guard let data = defaults.data(forKey: storageKey),
              let decoded = try? decoder.decode([String: UnlockCycle].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func save(_ cycles: [String: UnlockCycle]) {
        guard let data = try? encoder.encode(cycles) else { return }
        defaults.set(data, forKey: storageKey)
    }

    /// Approximate boot epoch = wall clock minus monotonic uptime.
    /// Detection happens only when the app/extension next executes.
    private func currentBootEstimate(now: Date) -> Date {
        now.addingTimeInterval(-ProcessInfo.processInfo.systemUptime)
    }

    /// Best-effort reboot detection. Wall-clock changes can cause false
    /// positives/negatives; iOS exposes no unrestricted reboot callback.
    private func hasLikelyRebooted(
        _ cycle: UnlockCycle,
        uptime: TimeInterval,
        bootEstimate: Date
    ) -> Bool {
        abs(bootEstimate.timeIntervalSince(cycle.lastObservedBootEstimate)) > 120
            || uptime + 1 < cycle.lastObservedSystemUptime
    }
}
