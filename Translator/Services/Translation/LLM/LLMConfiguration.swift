import Foundation

/// Connection details for an OpenAI-compatible API, captured when an engine is created.
struct LLMConfiguration: Sendable, Equatable {
    var baseURL: String
    var model: String
    var apiKey: String?

    /// The configuration in Settings.
    @MainActor
    static var current: LLMConfiguration {
        LLMConfiguration(baseURL: Preferences.baseURL, model: Preferences.model, apiKey: APIKeyStore.load())
    }

    /// Local servers such as Ollama and LM Studio don't need an API key.
    var isLocalEndpoint: Bool {
        guard let host = URL(string: baseURL.trimmed)?.host() else { return false }
        return ["localhost", "127.0.0.1", "::1"].contains(host)
    }

    /// The URL of an API endpoint, e.g. `chat/completions`, or `nil` if the base URL is invalid.
    func url(for path: String) -> URL? {
        var base = baseURL.trimmed
        while base.hasSuffix("/") { base.removeLast() }
        guard let url = URL(string: "\(base)/\(path)"),
              let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              url.host() != nil
        else { return nil }
        return url
    }
}
