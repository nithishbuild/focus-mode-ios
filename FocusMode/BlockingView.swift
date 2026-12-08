import SwiftUI

struct BlockingView: View {
    @EnvironmentObject private var appState: FocusModeState
    @State private var showingTargetPicker = false
    @State private var showingScreenTimeSetup = false
    private let targets = ["Instagram", "YouTube", "Facebook", "Snapchat", "Reddit", "Games", "Other social media"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("TAKE CONTROL")
                            .font(.caption2.bold())
                            .tracking(1.2)
                            .foregroundStyle(FocusTheme.muted)
                        Text("Blocking")
                            .font(.largeTitle.bold())
                        Text("Choose what gets access to your attention.")
                            .font(.subheadline)
                            .foregroundStyle(FocusTheme.muted)
                    }

                    FocusCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Block Now", systemImage: "shield.lefthalf.filled")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text("Instantly apply restrictions to your selected targets.")
                                .font(.caption)
                                .foregroundStyle(FocusTheme.muted)
                            Button {
                                appState.isBlockingActive.toggle()
                            } label: {
                                Text(appState.isBlockingActive ? "STOP DEMO SESSION" : "START BLOCKING")
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(appState.isBlockingActive ? FocusTheme.danger : FocusTheme.accent)
                            Text("Prototype only: this button changes the interface state; it does not block iPhone apps yet.")
                                .font(.caption2)
                                .foregroundStyle(FocusTheme.warning)
                        }
                    }

                    actionCard(title: "Schedule Blocks", detail: "Restrict access at set times.", symbol: "calendar.badge.clock")
                    actionCard(title: "Daily Limits", detail: "Cap daily usage for apps, websites or categories.", symbol: "chart.bar.xaxis")
                    actionCard(title: "Session Limits", detail: "Set time limits for each focus session.", symbol: "hourglass")

                    FocusCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(title: "Choose what to block")
                            Text("Select apps, websites and categories for your blocking lists.")
                                .font(.caption)
                                .foregroundStyle(FocusTheme.muted)
                            Button {
                                showingTargetPicker = true
                            } label: {
                                Label("Choose targets", systemImage: "square.grid.2x2")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.bordered)
                            .tint(FocusTheme.accent)
                            Button {
                                showingScreenTimeSetup = true
                                } label: {
                                    Label("Set up Apple Screen Time", systemImage: "hourglass")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(FocusTheme.accent)
                            if !appState.selectedTargets.isEmpty {
                                Text("Selected: \(appState.selectedTargets.sorted().joined(separator: ", "))")
                                    .font(.caption)
                                    .foregroundStyle(FocusTheme.muted)
                            }
                        }
                    }

                    FocusCard {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "checkmark.shield.fill")
                                .font(.title2)
                                .foregroundStyle(FocusTheme.success)
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text("Adult Content Protection").font(.headline)
                                    Spacer()
                                    Text("ALWAYS ON")
                                        .font(.caption2.bold())
                                        .foregroundStyle(FocusTheme.success)
                                }
                                Text("Designed to remain separate from ordinary focus sessions and temporary unlocks. System-level enforcement still needs to be implemented and tested.")
                                    .font(.caption)
                                    .foregroundStyle(FocusTheme.muted)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(FocusTheme.background)
            .navigationBarHidden(true)
            .sheet(isPresented: $showingTargetPicker) {
                TargetSelectionView(targets: targets)
                    .environmentObject(appState)
            }
            .sheet(isPresented: $showingScreenTimeSetup) {
                ScreenTimeSetupView()
            }
        }

        .preferredColorScheme(.dark)
    }

    private func actionCard(title: String, detail: String, symbol: String) -> some View {
        FocusCard {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(FocusTheme.accent)
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(detail).font(.caption).foregroundStyle(FocusTheme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(FocusTheme.muted)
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
                Section("Apps and categories — prototype list") {
                    ForEach(targets, id: \.self) { target in
                        Button {
                            appState.toggleTarget(target)
                        } label: {
                            HStack {
                                Text(target)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if appState.selectedTargets.contains(target) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(FocusTheme.accent)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                Section {
                    Text("This is a temporary UI selector. The real Apple FamilyActivityPicker will replace it when Screen Time capabilities and entitlements are configured.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Select targets")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
