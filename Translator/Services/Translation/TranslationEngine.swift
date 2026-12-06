/// What to translate. Engines read the languages they need from here.
struct TranslationRequest: Sendable, Equatable {
    let text: String
    /// Language picked by the user, or `nil` when the source is detected automatically.
    let source: Language.Code?
    /// Language detected on-device. Used by engines that need an explicit source.
    let detectedSource: Language.Code?
    let target: Language.Code
}

/// A translation backend. Engines that can't stream yield the whole result as a single chunk.
protocol TranslationEngine: Sendable {
    func translate(_ request: TranslationRequest) -> AsyncThrowingStream<String, any Error>
}

extension TranslationEngine {
    /// Collects the whole translation.
    func translation(of request: TranslationRequest) async throws -> String {
        var result = ""
        for try await chunk in translate(request) { result += chunk }
        return result.trimmed
    }
}

extension TranslationEngineKind {
    /// Creates an engine configured from the current preferences.
    @MainActor
    func makeEngine() -> any TranslationEngine {
        switch self {
        case .llm: OpenAICompatibleEngine(configuration: .current)
        case .apple: AppleTranslationEngine()
        }
    }
}
