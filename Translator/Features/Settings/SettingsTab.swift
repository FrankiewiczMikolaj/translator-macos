import SwiftUI

/// The pages of the Settings window, in sidebar order.
enum SettingsTab: String, CaseIterable, Identifiable {
    case general
    case languages
    case translation
    case speech
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: "General"
        case .languages: "Languages"
        case .translation: "Translation"
        case .speech: "Speech"
        case .about: "About"
        }
    }

    var symbolName: String {
        switch self {
        case .general: "gearshape.fill"
        case .languages: "globe"
        case .translation: "translate"
        case .speech: "waveform"
        case .about: "info"
        }
    }

    /// Background of the sidebar icon, as in System Settings.
    var tint: Color {
        switch self {
        case .general: Color(white: 0.56)
        case .languages: .blue
        case .translation: .indigo
        case .speech: .pink
        case .about: Color(white: 0.56)
        }
    }

    /// Shown at the bottom of the sidebar, apart from the others.
    var isPinnedToBottom: Bool { self == .about }

    @MainActor @ViewBuilder
    var content: some View {
        switch self {
        case .general: GeneralSettingsView()
        case .languages: LanguagesSettingsView()
        case .translation: TranslationSettingsView()
        case .speech: SpeechSettingsView()
        case .about: AboutSettingsView()
        }
    }
}
