import AVFoundation
import SwiftUI

/// Speaking rate and voices.
struct SpeechSettingsView: View {
    @AppStorage(Preferences.Key.speechRate) private var speechRate = Preferences.Default.speechRate
    @AppStorage(Preferences.Key.targetLanguage) private var targetLanguage = Preferences.Default.targetLanguage
    @AppStorage(Preferences.Key.alternateLanguage) private var alternateLanguage = Preferences.Default.alternateLanguage

    @EnvironmentObject private var settings: SettingsModel

    var body: some View {
        SettingsPage {
            SettingsSection("Playback") {
                SettingsGroup {
                    SettingsRow("Speaking rate") {
                        SpeechRateSlider(rate: $speechRate)
                    }
                }
            }

            SettingsSection(
                "Voices",
                footer: "Translator uses the highest-quality system voice installed for each language."
            ) {
                SettingsGroup {
                    VoiceRow(language: targetLanguage) { settings.previewVoice(for: targetLanguage, rate: speechRate) }
                    if !Language.isSame(alternateLanguage, targetLanguage) {
                        VoiceRow(language: alternateLanguage) { settings.previewVoice(for: alternateLanguage, rate: speechRate) }
                    }
                    SettingsRow(
                        "Additional voices",
                        subtitle: "Enhanced and Premium voices sound more natural."
                    ) {
                        Button("Manage Voices…") { SystemSettings.open(.spokenContent) }
                    }
                }
            }
        }
    }
}

/// Tortoise–hare slider. Dragging only updates local state, and the rate is saved when the
/// drag ends: saving on every step redrew the whole page and made the slider stutter.
private struct SpeechRateSlider: View {
    @Binding var rate: Double
    @State private var draft: Double?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "tortoise.fill")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            SolidSlider(
                value: Binding(get: { draft ?? rate }, set: { draft = $0 }),
                range: Preferences.Default.speechRateRange
            ) { isEditing in
                if !isEditing, let draft {
                    rate = draft
                    self.draft = nil
                }
            }
            .frame(width: SettingsMetrics.controlWidth - 52)
            .accessibilityLabel("Speaking rate")
            Image(systemName: "hare.fill")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .font(.system(size: 12))
    }
}

/// The voice used for one language, its quality, and a preview button.
private struct VoiceRow: View {
    let language: Language.Code
    let preview: () -> Void

    /// Looked up once per language: listing the system's voices is slow.
    @State private var voice: AVSpeechSynthesisVoice?

    var body: some View {
        SettingsRow(Language.name(for: language), subtitle: voice.map(\.name) ?? "No voice installed") {
            HStack(spacing: 12) {
                if let voice { qualityTag(for: voice) }
                CircleIconButton(systemImage: "play.fill", help: "Play Sample", action: preview)
                    .disabled(voice == nil)
            }
        }
        // Looked up outside Swift concurrency: listing voices from a `.task` makes the speech
        // framework log "unsafeForcedSync called from Swift Concurrent context". The `.task`
        // ran on the main actor anyway, so this costs nothing extra.
        .onAppear { voice = VoiceCatalog.bestVoice(for: language) }
        .onChange(of: language) { _, newValue in voice = VoiceCatalog.bestVoice(for: newValue) }
    }

    @ViewBuilder
    private func qualityTag(for voice: AVSpeechSynthesisVoice) -> some View {
        switch voice.quality {
        case .premium: TagLabel(text: "Premium", tint: .green)
        case .enhanced: TagLabel(text: "Enhanced", tint: .blue)
        default: TagLabel(text: "Basic", tint: .secondary)
        }
    }
}
