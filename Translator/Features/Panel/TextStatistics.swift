import Foundation

/// Word and character counts for the counter under the source text.
struct TextStatistics: Equatable {
    let words: Int
    let characters: Int

    init(_ text: String) {
        var words = 0
        text.enumerateSubstrings(in: text.startIndex..., options: [.byWords, .substringNotRequired]) { _, _, _, _ in
            words += 1
        }
        self.words = words
        characters = text.count
    }

    /// "2 words · 5 characters"
    var summary: String {
        "\(words) \(words == 1 ? "word" : "words") · \(characters) \(characters == 1 ? "character" : "characters")"
    }
}
