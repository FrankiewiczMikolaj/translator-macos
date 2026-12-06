import SwiftUI

/// Default languages and two-way translation.
struct LanguagesSettingsView: View {
    @AppStorage(Preferences.Key.sourceLanguage) private var sourceLanguage = Preferences.Default.sourceLanguage
    @AppStorage(Preferences.Key.targetLanguage) private var targetLanguage = Preferences.Default.targetLanguage
    @AppStorage(Preferences.Key.alternateLanguage) private var alternateLanguage = Preferences.Default.alternateLanguage
    @AppStorage(Preferences.Key.translatesBothWays) private var translatesBothWays = Preferences.Default.translatesBothWays

    private var targetName: String { Language.name(for: targetLanguage) }
    private var alternateName: String { Language.name(for: alternateLanguage) }
    private var detectsSource: Bool { sourceLanguage == Language.autoDetect }
    private var alternateMatchesTarget: Bool { Language.isSame(alternateLanguage, targetLanguage) }

    var body: some View {
        SettingsPage {
            SettingsSection("Default languages", footer: "You can still change languages for a single translation in the panel.") {
                SettingsGroup {
                    SettingsRow("Source language") {
                        LanguageMenuPicker(selection: $sourceLanguage, includesAutoDetect: true)
                    }
                    SettingsRow("Target language") {
                        LanguageMenuPicker(selection: $targetLanguage)
                    }
                }
            }

            SettingsSection("Two-way translation", footer: twoWayFooter) {
                SettingsGroup {
                    SettingsRow("Translate in both directions") {
                        SettingsToggle(isOn: $translatesBothWays.animation(.easeOut(duration: 0.15)))
                    }
                    if translatesBothWays {
                        SettingsRow("Alternate language", subtitle: "Used when the text is already in \(targetName).") {
                            LanguageMenuPicker(selection: $alternateLanguage)
                        }
                        if alternateMatchesTarget {
                            SettingsStatusRow(text: "Choose a language other than \(targetName).", isError: true)
                        } else if !detectsSource {
                            HStack(spacing: 12) {
                                StatusLabel(text: "Requires the source language to be detected automatically.", isError: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Button("Detect Automatically") { sourceLanguage = Language.autoDetect }
                            }
                            .padding(SettingsMetrics.rowPadding)
                        }
                    }
                }
            }
        }
    }

    private var twoWayFooter: String? {
        guard translatesBothWays, detectsSource, !alternateMatchesTarget else { return nil }
        return "\(targetName) text is translated into \(alternateName). Everything else is translated into \(targetName)."
    }
}
