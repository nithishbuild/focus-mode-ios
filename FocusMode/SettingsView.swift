import SwiftUI

struct SettingsView: View {
    @State private var notificationsEnabled = true
    @State private var strictModeEnabled = true
    @State private var appearance = "Dark"

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 42))
                            .foregroundStyle(FocusTheme.accent)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Guest profile").font(.headline)
                            Text("Sign in to sync your profile and progress.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)

                    Button {
                        // Authentication integration is a later phase.
                    } label: {
                        Label("Continue with Google", systemImage: "person.crop.circle")
                    }
                    Button {
                        // Sign in with Apple integration is a later phase.
                    } label: {
                        Label("Continue with Apple", systemImage: "apple.logo")
                    }
                } header: {
                    Text("Account")
                }

                Section("Blocking preferences") {
                    Toggle("Strict mode", isOn: $strictModeEnabled)
                    LabeledContent("Unlock delay", value: "10 minutes")
                    LabeledContent("Temporary access", value: "5 minutes")
                    LabeledContent("Adult content protection") {
                        Text("Always ON")
                            .foregroundStyle(FocusTheme.success)
                    }
                }

                Section("General") {
                    Toggle("Notifications", isOn: $notificationsEnabled)
                    Picker("Appearance", selection: $appearance) {
                        Text("Dark").tag("Dark")
                        Text("Light").tag("Light")
                        Text("System").tag("System")
                    }
                }

                Section("Privacy & support") {
                    NavigationLink("Privacy and permissions") {
                        PlaceholderDetailView(title: "Privacy and permissions")
                    }
                    NavigationLink("Data management") {
                        PlaceholderDetailView(title: "Data management")
                    }
                    NavigationLink("Help and support") {
                        PlaceholderDetailView(title: "Help and support")
                    }
                    LabeledContent("Version", value: "1.0 prototype")
                }

                Section {
                    Text("FOCUS MODE is a prototype. Screen Time restrictions, authentication, analytics and cloud sync are not connected yet.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(FocusTheme.background)
            .navigationTitle("Settings")
        }
        .preferredColorScheme(.dark)
    }
}

private struct PlaceholderDetailView: View {
    let title: String
    var body: some View {
        Text("\(title) will be implemented in a later development phase.")
            .foregroundStyle(.secondary)
            .padding()
            .navigationTitle(title)
    }
}
