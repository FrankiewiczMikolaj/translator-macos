/// Decides which language a text is translated into.
///
/// With two-way translation on, text already in the target language goes to the alternate
/// language instead, so a single shortcut covers both directions (e.g. Polish ↔ English).
struct TargetLanguageResolver: Sendable {
    let target: Language.Code
    let alternate: Language.Code
    let translatesBothWays: Bool

    func resolve(detected: Language.Code?) -> Language.Code {
        guard translatesBothWays,
              let detected,
              Language.isSame(detected, target),
              !Language.isSame(alternate, target)
        else { return target }
        return alternate
    }
}
