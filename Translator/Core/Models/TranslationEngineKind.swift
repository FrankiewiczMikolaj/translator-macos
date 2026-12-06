/// The translation engines users can choose between in Settings and in the panel.
enum TranslationEngineKind: String, CaseIterable, Identifiable, Sendable {
    case llm
    case apple

    var id: String { rawValue }

    var title: String {
        switch self {
        case .llm: "AI Provider"
        case .apple: "On-Device"
        }
    }

    var symbolName: String {
        switch self {
        case .llm: "sparkles"
        case .apple: "laptopcomputer"
        }
    }
}
