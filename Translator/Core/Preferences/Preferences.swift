import Foundation

/// User preferences stored in `UserDefaults`. The API key is kept separately in the Keychain
/// (see `APIKeyStore`).
///
/// `Key` and `Default` are also used by `@AppStorage` in SwiftUI views, so every preference has
/// exactly one key and one default value.
enum Preferences {
    /// UserDefaults keys. The raw strings are persisted: changing one resets that preference.
    enum Key {
        static let engine = "engine"
        static let llmProvider = "llmProvider"
        static let baseURL = "baseURL"
        static let model = "model"
        static let sourceLanguage = "sourceLang"
        static let targetLanguage = "targetLang"
        static let alternateLanguage = "fallbackLang"
        static let translatesBothWays = "translatesBothWays"
        static let useSelection = "useSelection"
        static let hotKeyCode = "hotKeyCode"
        static let hotKeyModifiers = "hotKeyMods"
        static let hotKeyLabel = "hotKeyLabel"
        static let speechRate = "speechRate"
        static let didMigrateLegacyData = "didMigrateLegacyData"

        /// Every stored preference, for migrations.
        static var all: [String] {
            [engine, llmProvider, baseURL, model, sourceLanguage, targetLanguage, alternateLanguage,
             translatesBothWays, useSelection, hotKeyCode, hotKeyModifiers, hotKeyLabel, speechRate]
                + LLMProvider.allCases.map(model(for:))
        }

        /// The model last used with a provider, restored when switching back to it.
        static func model(for provider: LLMProvider) -> String { "model.\(provider.rawValue)" }
    }

    enum Default {
        static let engine = TranslationEngineKind.apple
        static let llmProvider = LLMProvider.openRouter
        static let baseURL = llmProvider.baseURL ?? ""
        static let model = llmProvider.defaultModel
        static let sourceLanguage = Language.autoDetect
        static let targetLanguage: Language.Code = "pl"
        static let alternateLanguage: Language.Code = "en"
        static let translatesBothWays = true
        static let useSelection = true
        static let hotKey = HotKey.default
        static let speechRate = 0.5
        static let speechRateRange = 0.3...0.6
    }

    private static var defaults: UserDefaults { .standard }

    static func registerDefaults() {
        defaults.register(defaults: [
            Key.engine: Default.engine.rawValue,
            // Installs from before provider presets existed only stored a base URL.
            Key.llmProvider: LLMProvider.matching(baseURL: baseURL).rawValue,
            Key.baseURL: Default.baseURL,
            Key.model: Default.model,
            Key.sourceLanguage: Default.sourceLanguage,
            Key.targetLanguage: Default.targetLanguage,
            Key.alternateLanguage: Default.alternateLanguage,
            Key.translatesBothWays: Default.translatesBothWays,
            Key.useSelection: Default.useSelection,
            Key.hotKeyCode: Int(Default.hotKey.keyCode),
            Key.hotKeyModifiers: Int(Default.hotKey.modifiers),
            Key.hotKeyLabel: Default.hotKey.label,
            Key.speechRate: Default.speechRate,
        ])
    }

    /// Copies preferences saved under another bundle identifier. Keys already set here win.
    static func importValues(fromDomain legacyDomain: String) {
        guard let legacy = defaults.persistentDomain(forName: legacyDomain) else { return }
        let current = defaults.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "") ?? [:]
        for key in Key.all where current[key] == nil {
            if let value = legacy[key] { defaults.set(value, forKey: key) }
        }
    }

    // MARK: Engine

    static var engine: TranslationEngineKind {
        TranslationEngineKind(rawValue: defaults.string(forKey: Key.engine) ?? "") ?? Default.engine
    }

    static var llmProvider: LLMProvider {
        LLMProvider(rawValue: defaults.string(forKey: Key.llmProvider) ?? "") ?? .custom
    }

    static var baseURL: String { defaults.string(forKey: Key.baseURL) ?? Default.baseURL }
    static var model: String { defaults.string(forKey: Key.model) ?? Default.model }

    static func savedModel(for provider: LLMProvider) -> String? {
        defaults.string(forKey: Key.model(for: provider))
    }

    static func saveModel(_ model: String, for provider: LLMProvider) {
        defaults.set(model, forKey: Key.model(for: provider))
    }

    // MARK: Languages

    static var sourceLanguage: Language.Code { defaults.string(forKey: Key.sourceLanguage) ?? Default.sourceLanguage }
    static var targetLanguage: Language.Code { defaults.string(forKey: Key.targetLanguage) ?? Default.targetLanguage }
    static var alternateLanguage: Language.Code { defaults.string(forKey: Key.alternateLanguage) ?? Default.alternateLanguage }
    static var translatesBothWays: Bool { defaults.bool(forKey: Key.translatesBothWays) }

    // MARK: Behavior

    static var useSelection: Bool { defaults.bool(forKey: Key.useSelection) }
    static var speechRate: Double { defaults.double(forKey: Key.speechRate) }

    // MARK: Shortcut

    static var hotKey: HotKey {
        get {
            HotKey(
                keyCode: UInt32(defaults.integer(forKey: Key.hotKeyCode)),
                modifiers: UInt32(defaults.integer(forKey: Key.hotKeyModifiers)),
                label: defaults.string(forKey: Key.hotKeyLabel) ?? Default.hotKey.label
            )
        }
        set {
            defaults.set(Int(newValue.keyCode), forKey: Key.hotKeyCode)
            defaults.set(Int(newValue.modifiers), forKey: Key.hotKeyModifiers)
            defaults.set(newValue.label, forKey: Key.hotKeyLabel)
        }
    }
}
