import AVFoundation
import SwiftUI
import Translation

/// State and actions of the Settings window beyond plain preferences: the API key, model list,
/// connection test, login item, permissions, language downloads, and voice previews.
@MainActor
final class SettingsModel: ObservableObject {
    /// Result of an action, shown next to the control that started it.
    struct Status: Equatable {
        let text: String
        let isError: Bool
    }

    private static let connectionTestRequest = TranslationRequest(
        text: "Good morning!", source: "en", detectedSource: "en", target: "pl"
    )

    // MARK: AI provider

    @Published var apiKeyDraft = ""
    @Published private(set) var hasAPIKey = APIKeyStore.hasKey
    @Published private(set) var apiKeyStatus: Status?
    @Published private(set) var availableModels: [String] = []
    @Published private(set) var isLoadingModels = false
    @Published private(set) var modelsError: String?
    @Published private(set) var isTestingConnection = false
    @Published private(set) var connectionStatus: Status?

    // MARK: System

    @Published private(set) var launchAtLogin = LoginItem.isEnabled
    @Published private(set) var launchAtLoginError: String?
    @Published private(set) var hasAccessibilityAccess = AccessibilityPermission.isGranted

    // MARK: On-device translation

    @Published private(set) var appleAvailability: LanguageAvailability.Status?
    @Published private(set) var downloadError: String?
    /// Setting this makes the view's `.translationTask` show the system download prompt.
    @Published private(set) var languageDownload: TranslationSession.Configuration?

    private let previewSynthesizer = AVSpeechSynthesizer()

    // MARK: API key

    func saveAPIKey() {
        let key = apiKeyDraft.trimmed
        guard !key.isEmpty else { return }
        hasAPIKey = APIKeyStore.save(key)
        apiKeyDraft = ""
        apiKeyStatus = hasAPIKey ? nil : Status(text: "The key couldn’t be saved to your Keychain.", isError: true)
        connectionStatus = nil
    }

    func removeAPIKey() {
        APIKeyStore.delete()
        hasAPIKey = false
        apiKeyStatus = nil
        connectionStatus = nil
    }

    // MARK: Provider and model

    /// The model to use after switching providers. Each provider keeps its own model: the
    /// outgoing one is saved, and the incoming one is restored, or its default on first use.
    func model(afterSwitchingFrom old: LLMProvider?, to new: LLMProvider, currentModel: String) -> String {
        if let old { Preferences.saveModel(currentModel, for: old) }
        availableModels = []
        modelsError = nil
        connectionStatus = nil
        let saved = Preferences.savedModel(for: new)
        return saved.flatMap { new.accepts(model: $0) ? $0 : nil } ?? new.defaultModel
    }

    func loadModels() {
        guard !isLoadingModels else { return }
        isLoadingModels = true
        modelsError = nil
        let engine = OpenAICompatibleEngine(configuration: .current)
        Task {
            do {
                availableModels = try await engine.availableModels()
            } catch {
                modelsError = UserFacingError.message(for: error)
            }
            isLoadingModels = false
        }
    }

    func testConnection() {
        isTestingConnection = true
        connectionStatus = nil
        let engine = OpenAICompatibleEngine(configuration: .current)
        Task {
            do {
                let sample = try await engine.translation(of: Self.connectionTestRequest)
                connectionStatus = Status(text: "Connected. “\(Self.connectionTestRequest.text)” → “\(sample)”", isError: false)
            } catch {
                connectionStatus = Status(text: UserFacingError.message(for: error), isError: true)
            }
            isTestingConnection = false
        }
    }

    // MARK: System

    func setLaunchAtLogin(_ enabled: Bool) {
        launchAtLoginError = nil
        do {
            try LoginItem.setEnabled(enabled)
        } catch {
            launchAtLoginError = error.localizedDescription
        }
        launchAtLogin = LoginItem.isEnabled
    }

    func refreshAccessibilityStatus() {
        let granted = AccessibilityPermission.isGranted
        if granted != hasAccessibilityAccess { hasAccessibilityAccess = granted }
    }

    func requestAccessibilityAccess() {
        AccessibilityPermission.request()
        SystemSettings.open(.accessibilityPrivacy)
    }

    // MARK: On-device translation

    func refreshAppleAvailability(_ first: Language.Code, _ second: Language.Code) {
        Task {
            appleAvailability = await AppleTranslationEngine.availability(from: first, to: second)
        }
    }

    func requestLanguageDownload(_ first: Language.Code, _ second: Language.Code) {
        downloadError = nil
        let configuration = TranslationSession.Configuration(
            source: Locale.Language(identifier: first),
            target: Locale.Language(identifier: second)
        )
        if languageDownload?.source == configuration.source && languageDownload?.target == configuration.target {
            languageDownload?.invalidate() // asks again for the same pair
        } else {
            languageDownload = configuration
        }
    }

    func languageDownloadDidFinish(_ first: Language.Code, _ second: Language.Code, error: (any Error)?) {
        downloadError = error.map { "Download failed: \($0.localizedDescription)" }
        refreshAppleAvailability(first, second)
    }

    // MARK: Voices

    func previewVoice(for language: Language.Code, rate: Double) {
        previewSynthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: VoiceSample.text(for: language))
        utterance.voice = VoiceCatalog.bestVoice(for: language)
        utterance.rate = Float(rate)
        previewSynthesizer.speak(utterance)
    }
}
