import AppKit

extension NSPasteboard {
    /// Replaces the pasteboard contents with plain text.
    func setText(_ text: String) {
        clearContents()
        setString(text, forType: .string)
    }
}
