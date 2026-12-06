import Foundation
import NaturalLanguage

/// A language offered in the pickers, identified by a BCP 47 code such as `en`, `pl` or `zh-Hans`.
struct Language: Identifiable, Hashable, Sendable {
    typealias Code = String

    let code: Code
    let name: String

    var id: Code { code }

    /// Pseudo-code used by the source picker for automatic detection.
    static let autoDetect: Code = "auto"

    /// The language's name in that language, e.g. "polski" or "Deutsch". Used for search.
    var nativeName: String? {
        Locale(identifier: code).localizedString(forLanguageCode: code)
    }

    /// How well the language matches a search query, or `nil` for no match. Lower is better:
    /// name or code prefix first, then the start of any word, then anywhere in the name.
    func searchRank(for query: String) -> Int? {
        let query = query.trimmed.lowercased()
        guard !query.isEmpty else { return 0 }
        let names = [name.lowercased(), nativeName?.lowercased()].compactMap { $0 }

        if code.lowercased() == query || names.contains(where: { $0.hasPrefix(query) }) { return 0 }
        let words = names.flatMap { $0.split(whereSeparator: { !$0.isLetter }) }
        if words.contains(where: { $0.hasPrefix(query) }) { return 1 }
        if names.contains(where: { $0.contains(query) }) { return 2 }
        return nil
    }
}

// MARK: - Lookup and detection

extension Language {
    private static let namesByCode = Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0.name) })

    /// English display name for a code, e.g. `pl` → "Polish".
    static func name(for code: Code) -> String {
        namesByCode[code] ?? Locale(identifier: "en").localizedString(forLanguageCode: code) ?? code
    }

    /// Detects the dominant language of `text` on-device, mapped to a catalog code when possible.
    static func detect(in text: String) -> Code? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        guard let language = recognizer.dominantLanguage, language != .undetermined else { return nil }
        return normalize(language.rawValue)
    }

    /// Whether two codes refer to the same language. `pt` and `pt-BR` do; the two Chinese scripts don't.
    static func isSame(_ lhs: Code, _ rhs: Code) -> Bool {
        lhs == rhs || (baseCode(of: lhs) == baseCode(of: rhs) && !lhs.hasPrefix("zh"))
    }

    /// Maps a recognizer or system code to the closest catalog code.
    static func normalize(_ raw: Code) -> Code {
        if namesByCode[raw] != nil { return raw }
        if raw == "no" || raw == "nn" { return "nb" }
        let base = baseCode(of: raw)
        return all.first { baseCode(of: $0.code) == base }?.code ?? raw
    }

    /// The language subtag of a code: `pt-BR` → `pt`.
    static func baseCode(of code: Code) -> String {
        String(code.split(separator: "-").first ?? Substring(code))
    }
}
