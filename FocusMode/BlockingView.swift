import SwiftUI

struct BlockingView: View {
    @EnvironmentObject private var appState: FocusModeState
    @StateObject private var screenTime = ScreenTimeManager()
    @State private var showingTargetPicker = false
    @State private var showingScreenTimeSetup = false
    private let targets = ["Instagram", "YouTube", "Facebook", "Snapchat", "Reddit", "Games", "Other social media"]

    private var hasSelection: Bool {
        !screenTime.selection.applicationTokens.isEmpty ||
        !screenTime.selection.categoryTokens.isEmpty ||
        !screenTime.selection.webDomainTokens.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("TAKE CONTROL").font(.caption2.bold()).tracking(1.2).foregroundStyle(FocusTheme.muted)
                        Text("Blocking").font(.largeTitle.bold())
                        Text("Choose what gets access to your attention.").font(.subheadline).foregroundStyle(FocusTheme.muted)
                    }
                    FocusCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Block Now", systemImage: "shield.lefthalf.filled").font(.headline).foregroundStyle(.white)
                            Text("Instantly apply restrictions to your selected targets.").font(.caption).foregroundStyle(FocusTheme.muted)
                            Button {
                                screenTime.refreshAuthorizationStatus()
                                if screenTime.authorizationStatus != .approved || !hasSelection {
                                    showingScreenTimeSetup = true
                                } else if screenTime.isBlockingApplied {
                                    screenTime.clearFocusBlocking()
                                } else {
                                    screenTime.applyBlocking()
                                }
                            } label: {
                                Text(screenTime.isBlockingApplied ? "STOP BLOCKING" : "START BLOCKING")
                                    .font(.subheadline.bold()).frame(maxWidth: .infinity).padding(.vertical, 14)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(screenTime.isBlockingApplied ? FocusTheme.danger : FocusTheme.accent)
                            Text(screenTime.isBlockingApplied ? "Screen Time shields are applied." : "Choose targets and approve Screen Time access to enable blocking.")
                                .font(.caption2).foregroundStyle(screenTime.isBlockingApplied ? FocusTheme.success : FocusTheme.warning)
                            if let error = screenTime.lastError {
                                Text(error).font(.caption).foregroundStyle(FocusTheme.warning)
                            }
                        }
                    }
                    actionCard(title: "Schedule Blocks", detail: "Restrict access at set times.", symbol: "calendar.badge.clock")
                    actionCard(title: "Daily Limits", detail: "Cap daily usage for apps, websites or categories.", symbol: "chart.bar.xaxis")
                    actionCard(title: "Session Limits", detail: "Set time limits for each focus session.", symbol: "hourglass")
                    FocusCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(title: "Choose what to block")
                            Text("Use Apple's native picker to select actual apps, websites and categories.")
                                .font(.caption).foregroundStyle(FocusTheme.muted)
                            Button { showingTargetPicker = true } label: {
                                Label("Choose demo labels", systemImage: "square.grid.2x2")
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                            }
                            .buttonStyle(.bordered).tint(FocusTheme.accent)
                            Button { showingScreenTimeSetup = true } label: {
                                Label("Set up Apple Screen Time", systemImage: "hourglass")
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                            }
                            .buttonStyle(.borderedProminent).tint(FocusTheme.accent)
                            Text("Apple selection: \\(screenTime.selection.applicationTokens.count) apps, \\(screenTime.selection.categoryTokens.count) categories, \\(screenTime.selection.webDomainTokens.count) websites")
                                .font(.caption).foregroundStyle(FocusTheme.muted)
                            if !appState.selectedTargets.isEmpty {
                                Text("Demo labels: \\(appState.selectedTargets.sorted().joined(separator: ", "))")
                                    .font(.caption2).foregroundStyle(FocusTheme.muted)
                            }
                        }
                    }
                    FocusCard {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "checkmark.shield.fill").font(.title2).foregroundStyle(FocusTheme.warning)
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text("Adult Content Protection").font(.headline)
                                    Spacer()
                                    Text("PLANNED").font(.caption2.bold()).foregroundStyle(FocusTheme.warning)
                                }
                                Text("Permanent adult-content protection is not implemented yet. Website coverage and enforcement need separate design and testing.")
                                    .font(.caption).foregroundStyle(FocusTheme.muted)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(FocusTheme.background)
            .navigationBarHidden(true)
            .sheet(isPresented: $showingTargetPicker) {
                TargetSelectionView(targets: targets).environmentObject(appState)
            }
            .sheet(isPresented: $showingScreenTimeSetup) {
                ScreenTimeSetupView(screenTime: screenTime)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func actionCard(title: String, detail: String, symbol: String) -> some View {
        FocusCard {
            HStack(spacing: 12) {
                Image(systemName: symbol).font(.title2).foregroundStyle(FocusTheme.accent).frame(width: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(detail).font(.caption).foregroundStyle(FocusTheme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(FocusTheme.muted)
            }
        }
    }
}

private struct TargetSelectionView: View {
    @EnvironmentObject private var appState: FocusModeState
    @Environment(\.dismiss) private var dismiss
    let targets: [String]

    var body: some View {
        NavigationStack {
            List {
                Section("Demo labels — not actual app tokens") {
                    ForEach(targets, id: \.self) { target in
                        Button { appState.toggleTarget(target) } label: {
                            HStack {
                                Text(target).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: appState.selectedTargets.contains(target) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(appState.selectedTargets.contains(target) ? FocusTheme.accent : .secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Demo labels")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
