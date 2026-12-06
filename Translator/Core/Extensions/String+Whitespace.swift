import Foundation

extension String {
    /// The string without leading and trailing whitespace and newlines.
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Whether the string is empty or contains only whitespace and newlines.
    var isBlank: Bool { trimmed.isEmpty }
}
