import AppKit

/// State and behavior of the translator panel: input text, languages, the running translation,
/// errors, and speech.
@MainActor
final class TranslatorModel: ObservableObject {
    // MARK: Input

    @Published var sourceText = "" {
        didSet {
            guard !isApplyingState, sourceText != oldValue else { return }
            // Clearing resets the result at once; typing waits for a short pause.
            sourceText.isEmpty ? translateNow() : scheduleTranslation()
        }
    }

    @Published var sourceLanguage: Language.Code = Preferences.Default.sourceLanguage {
        didSet { if !isApplyingState && sourceLanguage != oldValue { translateNow() } }
    }

    @Published var targetLanguage: Language.Code = Preferences.Default.targetLanguage {
        didSet { if !isApplyingState && targetLanguage != oldValue { translateNow() } }
    }

    /// The language dropdown that's currently open, if any.
    @Published var openLanguagePicker: LanguagePickerSide? {
        didSet { if oldValue != nil && openLanguagePicker == nil { onLanguagePickerClosed?() } }
    }

    // MARK: Output

    @Published private(set) var translation = ""
    @Published private(set) var detectedLanguage: Language.Code?
    /// The language actually translated into. Differs from `targetLanguage` when two-way
    /// translation sends text that's already in the target language to the alternate language.
    @Published private(set) var effectiveTargetLanguage: Language.Code = Preferences.Default.targetLanguage
    @Published private(set) var isTranslating = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var didCopy = false
    @Published private(set) var previousAppName = "App"

    /// The app that was frontmost when the panel opened; "Paste" sends the translation there.
    var previousApp: NSRunningApplication? {
        didSet { previousAppName = previousApp?.localizedName ?? "App" }
    }

    var onLanguagePickerClosed: (() -> Void)?

    let speech = SpeechController()

    private static let typingDelay: Duration = .milliseconds(500)
    private static let copiedFeedbackDuration: Duration = .milliseconds(1_200)

    /// Set while several properties change together, so their observers don't each translate.
    private var isApplyingState = false
    private var translationTask: Task<Void, Never>?
    private var typingDelayTask: Task<Void, Never>?

    var hasTranslation: Bool { !translation.isEmpty && !isTranslating }

    /// Explains why the result isn't in the chosen target language.
    var alternateLanguageNote: String? {
        guard effectiveTargetLanguage != targetLanguage, let detectedLanguage else { return nil }
        return "Already in \(Language.name(for: detectedLanguage)), so → \(Language.name(for: effectiveTargetLanguage))"
    }

    // MARK: Lifecycle

    /// Prepares the panel for a new session, optionally prefilled with selected text.
    func reset(with text: String?) {
        cancel()
        applyingState {
            sourceLanguage = Preferences.sourceLanguage
            targetLanguage = Preferences.targetLanguage
            effectiveTargetLanguage = targetLanguage
            sourceText = text ?? ""
            translation = ""
            errorMessage = nil
            detectedLanguage = nil
            openLanguagePicker = nil
        }
        if !sourceText.isEmpty { translateNow() }
    }

    func cancel() {
        typingDelayTask?.cancel()
        translationTask?.cancel()
        isTranslating = false
        speech.stop()
    }

    // MARK: Languages

    func toggleLanguagePicker(_ side: LanguagePickerSide) {
        openLanguagePicker = openLanguagePicker == side ? nil : side
    }

    func chooseLanguage(_ code: Language.Code, for side: LanguagePickerSide) {
        openLanguagePicker = nil
        switch side {
        case .source: sourceLanguage = code
        case .target: targetLanguage = code
        }
    }

    func selectedLanguage(for side: LanguagePickerSide) -> Language.Code {
        switch side {
        case .source: sourceLanguage
        case .target: targetLanguage
        }
    }

    /// Title for a pane's language button, e.g. "English · detected".
    func languageTitle(for side: LanguagePickerSide) -> String {
        switch side {
        case .target:
            return Language.name(for: targetLanguage)
        case .source:
            guard sourceLanguage == Language.autoDetect else { return Language.name(for: sourceLanguage) }
            if let detectedLanguage { return "\(Language.name(for: detectedLanguage)) · detected" }
            return "Detect language"
        }
    }

    // MARK: Actions

    func swapLanguages() {
        let newSource = effectiveTargetLanguage
        let newTarget = sourceLanguage == Language.autoDetect
            ? (detectedLanguage ?? Preferences.alternateLanguage)
            : sourceLanguage
        let newText = translation
        applyingState {
            sourceLanguage = newSource
            targetLanguage = newTarget
            if !newText.isEmpty { sourceText = newText }
        }
        translateNow()
    }

    func toggleSourceSpeech() {
        let language = sourceLanguage == Language.autoDetect
            ? (detectedLanguage ?? Language.detect(in: sourceText))
            : sourceLanguage
        speech.toggle(sourceText, language: language, pane: .source)
    }

    func toggleTranslationSpeech() {
        guard hasTranslation else { return }
        speech.toggle(translation, language: effectiveTargetLanguage, pane: .translation)
    }

    /// Copies the translation but keeps the panel open, with brief visual feedback.
    func copyTranslationInPlace() {
        guard hasTranslation else { return }
        NSPasteboard.general.setText(translation)
        didCopy = true
        Task { [weak self] in
            try? await Task.sleep(for: Self.copiedFeedbackDuration)
            self?.didCopy = false
        }
    }

    // MARK: Translation

    func translateNow() {
        typingDelayTask?.cancel()
        translationTask?.cancel()
        speech.stop()
        errorMessage = nil

        let text = sourceText.trimmed
        guard !text.isEmpty else {
            translation = ""
            detectedLanguage = nil
            isTranslating = false
            return
        }

        let isAutoDetect = sourceLanguage == Language.autoDetect
        detectedLanguage = isAutoDetect ? Language.detect(in: text) : nil
        effectiveTargetLanguage = TargetLanguageResolver(
            target: targetLanguage,
            alternate: Preferences.alternateLanguage,
            translatesBothWays: Preferences.translatesBothWays
        ).resolve(detected: detectedLanguage)
        translation = ""
        isTranslating = true

        let request = TranslationRequest(
            text: text,
            source: isAutoDetect ? nil : sourceLanguage,
            detectedSource: detectedLanguage,
            target: effectiveTargetLanguage
        )
        let engine = Preferences.engine.makeEngine()

        translationTask = Task { [weak self] in
            do {
                for try await chunk in engine.translate(request) {
                    guard !Task.isCancelled, let self else { return }
                    self.translation += chunk
                }
                guard !Task.isCancelled, let self else { return }
                self.translation = self.translation.trimmed
                self.isTranslating = false
            } catch {
                guard !Task.isCancelled, let self else { return }
                Log.translation.error("Translation failed: \(error.localizedDescription, privacy: .public)")
                self.errorMessage = UserFacingError.message(for: error)
                self.isTranslating = false
            }
        }
    }

    private func scheduleTranslation() {
        typingDelayTask?.cancel()
        typingDelayTask = Task { [weak self] in
            try? await Task.sleep(for: Self.typingDelay)
            guard !Task.isCancelled else { return }
            self?.translateNow()
        }
    }

    private func applyingState(_ changes: () -> Void) {
        isApplyingState = true
        defer { isApplyingState = false }
        changes()
    }
}

#if DEBUG
extension TranslatorModel {
    /// A model frozen in one state, for SwiftUI previews.
    static func preview(
        source: String = "",
        translation: String = "",
        isTranslating: Bool = false,
        errorMessage: String? = nil,
        detectedLanguage: Language.Code? = nil,
        openLanguagePicker: LanguagePickerSide? = nil
    ) -> TranslatorModel {
        let model = TranslatorModel()
        model.applyingState {
            model.openLanguagePicker = openLanguagePicker
            model.sourceText = source
            model.translation = translation
            model.isTranslating = isTranslating
            model.errorMessage = errorMessage
            model.detectedLanguage = detectedLanguage
            model.previousAppName = "Mail"
        }
        return model
    }
}
#endif
