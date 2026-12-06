import Foundation

/// Presets for OpenAI-compatible providers, so users pick a name instead of typing a URL.
enum LLMProvider: String, CaseIterable, Identifiable, Sendable {
    case openRouter
    case openAI
    case ollama
    case lmStudio
    case custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .openRouter: "OpenRouter"
        case .openAI: "OpenAI"
        case .ollama: "Ollama (Local)"
        case .lmStudio: "LM Studio (Local)"
        case .custom: "Custom Endpoint"
        }
    }

    /// Name without the "(Local)" note, for tight spaces like the panel's engine menu.
    var shortTitle: String {
        switch self {
        case .openRouter: "OpenRouter"
        case .openAI: "OpenAI"
        case .ollama: "Ollama"
        case .lmStudio: "LM Studio"
        case .custom: "Custom"
        }
    }

    var summary: String {
        switch self {
        case .openRouter: "Hundreds of models, including Claude, GPT, and Gemini, through a single API key."
        case .openAI: "GPT models from OpenAI. Requires an OpenAI API key."
        case .ollama: "Open models running locally through Ollama. No API key required, and text stays on this Mac."
        case .lmStudio: "Open models served locally by LM Studio. Start its local server first. No API key required."
        case .custom: "Any service that implements the OpenAI Chat Completions API."
        }
    }

    /// `nil` for `.custom`, where the user enters the URL.
    var baseURL: String? {
        switch self {
        case .openRouter: "https://openrouter.ai/api/v1"
        case .openAI: "https://api.openai.com/v1"
        case .ollama: "http://localhost:11434/v1"
        case .lmStudio: "http://localhost:1234/v1"
        case .custom: nil
        }
    }

    /// A fast, low-cost model that translates well: the panel opens on a shortcut, so speed
    /// matters more than reasoning depth. Empty for local servers and custom endpoints, where
    /// only the user knows which models exist.
    var defaultModel: String {
        switch self {
        case .openRouter: "anthropic/claude-haiku-5.5"
        case .openAI: "gpt-6-luna"
        case .ollama, .lmStudio, .custom: ""
        }
    }

    /// Example shown in the empty model field.
    var modelPlaceholder: String {
        switch self {
        case .openRouter: "anthropic/claude-haiku-5.5"
        case .openAI: "gpt-6-luna"
        case .ollama: "e.g. gemma3"
        case .lmStudio: "Loaded model ID"
        case .custom: "Model ID"
        }
    }

    /// Shown under "Model" in Settings.
    var modelHint: String {
        switch self {
        case .openRouter, .openAI: "Fast models work best for translation."
        case .ollama: "Any model you’ve pulled with Ollama."
        case .lmStudio: "The model currently loaded in LM Studio."
        case .custom: "Model ID as expected by your endpoint."
        }
    }

    /// Whether `model` looks like an ID this provider uses: OpenRouter IDs have a vendor
    /// prefix ("anthropic/…"), OpenAI's don't. Catches a model left over from another provider.
    func accepts(model: String) -> Bool {
        switch self {
        case .openRouter: model.contains("/")
        case .openAI: !model.isEmpty && !model.contains("/")
        case .ollama, .lmStudio, .custom: true
        }
    }

    var isLocal: Bool { self == .ollama || self == .lmStudio }

    /// Where to create an API key, for providers that need one.
    var apiKeyPage: URL? {
        switch self {
        case .openRouter: URL(string: "https://openrouter.ai/keys")
        case .openAI: URL(string: "https://platform.openai.com/api-keys")
        case .ollama, .lmStudio, .custom: nil
        }
    }

    var apiKeyPlaceholder: String {
        switch self {
        case .openRouter: "sk-or-…"
        case .openAI: "sk-…"
        case .ollama, .lmStudio, .custom: "API key"
        }
    }

    /// The preset whose URL matches, or `.custom`.
    static func matching(baseURL: String) -> LLMProvider {
        let normalized = baseURL.trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return allCases.first { $0.baseURL == normalized } ?? .custom
    }
}
