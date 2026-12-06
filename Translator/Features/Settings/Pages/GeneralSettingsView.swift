import Combine
import SwiftUI

/// Shortcut, startup, and permissions.
struct GeneralSettingsView: View {
    @AppStorage(Preferences.Key.useSelection) private var useSelection = Preferences.Default.useSelection
    @EnvironmentObject private var settings: SettingsModel

    /// Accessibility can be granted in System Settings at any time, so its status is polled.
    private let accessibilityTimer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()

    private var launchAtLogin: Binding<Bool> {
        Binding(get: { settings.launchAtLogin }, set: { settings.setLaunchAtLogin($0) })
    }

    var body: some View {
        SettingsPage {
            SettingsSection("Activation") {
                SettingsGroup {
                    SettingsRow("Keyboard shortcut", subtitle: "Opens Translator from any app.") {
                        ShortcutRecorder()
                    }
                    SettingsRow("Translate selection", subtitle: "Starts with the text selected in the active app.") {
                        SettingsToggle(isOn: $useSelection)
                    }
                }
            }

            SettingsSection("Startup") {
                SettingsGroup {
                    SettingsRow("Launch at login", subtitle: "Keeps the shortcut available after you restart.") {
                        SettingsToggle(isOn: launchAtLogin)
                    }
                    if let error = settings.launchAtLoginError {
                        SettingsStatusRow(text: error, isError: true)
                    }
                }
            }

            SettingsSection(
                "Permissions",
                footer: settings.hasAccessibilityAccess
                    ? nil
                    : "Turn on Translator in System Settings › Privacy & Security › Accessibility."
            ) {
                SettingsGroup {
                    SettingsRow("Accessibility", subtitle: "Required to read selected text and paste translations.") {
                        if settings.hasAccessibilityAccess {
                            StatusLabel(text: "Granted", isError: false)
                        } else {
                            Button("Grant Access…", action: settings.requestAccessibilityAccess)
                        }
                    }
                }
            }
        }
        .onReceive(accessibilityTimer) { _ in settings.refreshAccessibilityStatus() }
    }
}
