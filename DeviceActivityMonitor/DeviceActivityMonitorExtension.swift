import DeviceActivity
import Foundation
import ManagedSettings

/// Entry point for the Screen Time DeviceActivity monitor extension.
///
/// This is an integration scaffold: callbacks record lifecycle events in the
/// shared App Group container. A later coordinator must map each event to the
/// correct target token and apply/remove that target's shield.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let sharedDefaults = UserDefaults(suiteName: "group.com.nithishbuild.focusmode")

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        record("interval_started", activity: activity.rawValue)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        record("interval_ended", activity: activity.rawValue)
    }

    override func intervalWillStartWarning(for activity: DeviceActivityName) {
        super.intervalWillStartWarning(for: activity)
        record("interval_will_start", activity: activity.rawValue)
    }

    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        record("interval_will_end", activity: activity.rawValue)
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)
        record("event_threshold_reached:\(event.rawValue)", activity: activity.rawValue)
    }

    override func eventWillReachThresholdWarning(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventWillReachThresholdWarning(event, activity: activity)
        record("event_threshold_warning:\(event.rawValue)", activity: activity.rawValue)
    }

    private func record(_ event: String, activity: String) {
        guard let sharedDefaults else { return }
        let record: [String: String] = [
            "event": event,
            "activity": activity,
            "recordedAt": ISO8601DateFormatter().string(from: Date())
        ]
        sharedDefaults.set(record, forKey: "focusMode.deviceActivity.lastEvent")
    }
}
