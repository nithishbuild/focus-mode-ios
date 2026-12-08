import SwiftUI

@MainActor
final class FocusModeState: ObservableObject {
    @Published var selectedTab: AppTab = .home
    @Published var isBlockingActive = false
    @Published var selectedTargets: Set<String> = []
    @Published var weeklyFocusPoints = 0
    @Published var lifetimeXP = 0

    // UI prototype state only. Real Screen Time data and enforcement
    // will be connected in a later implementation phase.
    let sampleUsage: [UsageItem] = [
        UsageItem(name: "Instagram", duration: "1h 10m", fraction: 0.75),
        UsageItem(name: "YouTube", duration: "45m", fraction: 0.48),
        UsageItem(name: "Reddit", duration: "30m", fraction: 0.32)
    ]

    let sampleWeeklyUsage: [Double] = [0.42, 0.65, 0.35, 0.78, 0.50, 0.90, 0.60]

    var weeklyRank: FocusRank {
        switch weeklyFocusPoints {
        case 0..<500: return .bronze
        case 500..<1000: return .silver
        case 1000..<1500: return .gold
        case 1500..<2000: return .platinum
        case 2000..<2500: return .diamond
        case 2500..<3000: return .master
        default: return .grandmaster
        }
    }

    func toggleTarget(_ target: String) {
        if selectedTargets.contains(target) {
            selectedTargets.remove(target)
        } else {
            selectedTargets.insert(target)
        }
    }
}

enum AppTab: String, CaseIterable {
    case home = "Home"
    case blocking = "Blocking"
    case settings = "Settings"

    var symbol: String {
        switch self {
        case .home: return "house"
        case .blocking: return "shield.lefthalf.filled"
        case .settings: return "gearshape"
        }
    }
}

struct UsageItem: Identifiable {
    let id = UUID()
    let name: String
    let duration: String
    let fraction: Double
}

enum FocusRank: String {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold = "Gold"
    case platinum = "Platinum"
    case diamond = "Diamond"
    case master = "Master"
    case grandmaster = "Grandmaster"
}
