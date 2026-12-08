import SwiftUI
import FamilyControls

/// Temporary setup screen for testing the native Apple app/category/site picker.
/// Present this view from the Blocking tab while integrating ScreenTimeManager.
struct ScreenTimeSetupView: View {
    @StateObject private var screenTime = ScreenTimeManager()
    @State private var showingPicker = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Screen Time permission") {
                    LabeledContent("Status", value: statusText)
                    Button("Request Screen Time Access") {
                        Task { await screenTime.requestAuthorization() }
                    }
                    .disabled(screenTime.authorizationStatus == .approved)
                }

                Section("Targets") {
                    Button("Apply shields") {
                        screenTime.applyBlocking()
                    }
                    .disabled(
                        screenTime.authorizationStatus != .approved ||
                        (
                            screenTime.selection.applicationTokens.isEmpty &&
                             screenTime.selection.categoryTokens.isEmpty &&
                            screenTime.selection.webDomainTokens.isEmpty
                        )
                    )
                    .disabled(screenTime.authorizationStatus != .approved)

                    LabeledContent("Apps", value: "\(screenTime.selection.applicationTokens.count)")
                    LabeledContent("Categories", value: "\(screenTime.selection.categoryTokens.count)")
                    LabeledContent("Websites", value: "\(screenTime.selection.webDomainTokens.count)")
                }

                Section("Blocking test") {
                    Button("Apply shields") {
                        screenTime.applyBlocking()
                    }
                    .disabled(screenTime.authorizationStatus != .approved)

                    Button("Clear focus shields", role: .destructive) {
                        screenTime.clearFocusBlocking()
                    }

                    LabeledContent("State", value: screenTime.isBlockingApplied ? "Applied" : "Not applied")
                }

                if let error = screenTime.lastError {
                    Section("Message") {
                        Text(error).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Screen Time Setup")
            .familyActivityPicker(isPresented: $showingPicker, selection: $screenTime.selection)
            .onAppear { screenTime.refreshAuthorizationStatus() }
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
