import SwiftUI
import FamilyControls

/// Native Apple Screen Time setup and target-selection test screen.
struct ScreenTimeSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var screenTime = ScreenTimeManager()
    @State private var showingPicker = false

    private var hasSelection: Bool {
        !screenTime.selection.applicationTokens.isEmpty ||
        !screenTime.selection.categoryTokens.isEmpty ||
        !screenTime.selection.webDomainTokens.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Screen Time permission") {
                    LabeledContent("Status", value: statusText)

                    Button("Request Screen Time Access") {
                        Task {
                            await screenTime.requestAuthorization()
                        }
                    }
                    .disabled(screenTime.authorizationStatus == .approved)
                }

                Section("Choose what to block") {
                    Button {
                        showingPicker = true
                    } label: {
                        Label("Choose Apps, Websites & Categories",
                              systemImage: "square.grid.2x2")
                    }
                    .disabled(screenTime.authorizationStatus != .approved)

                    LabeledContent(
                        "Apps selected",
                        value: "\(screenTime.selection.applicationTokens.count)"
                    )
                    LabeledContent(
                        "Categories selected",
                        value: "\(screenTime.selection.categoryTokens.count)"
                    )
                    LabeledContent(
                        "Websites selected",
                        value: "\(screenTime.selection.webDomainTokens.count)"
                    )

                    Button("Apply Shields") {
                        screenTime.applyBlocking()
                    }
                    .disabled(
                        screenTime.authorizationStatus != .approved ||
                        !hasSelection
                    )

                    Button("Clear Focus Shields", role: .destructive) {
                        screenTime.clearFocusBlocking()
                    }
                    .disabled(!screenTime.isBlockingApplied)

                    LabeledContent(
                        "Blocking status",
                        value: screenTime.isBlockingApplied ? "Applied" : "Not applied"
                    )
                }

                Section {
                    Text("This test applies Apple Screen Time shields to the selected apps, categories and websites. It does not yet implement schedules or the 10-minute delayed-unlock system.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if let error = screenTime.lastError {
                    Section("Message") {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Screen Time Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .familyActivityPicker(
                isPresented: $showingPicker,
                selection: $screenTime.selection
            )
            .onAppear {
                screenTime.refreshAuthorizationStatus()
            }
        }
    }

    private var statusText: String {
        switch screenTime.authorizationStatus {
        case .notDetermined: return "Not requested"
        case .denied: return "Denied"
        case .approved: return "Approved"
        @unknown default: return "Unknown"
        }
    }
}
