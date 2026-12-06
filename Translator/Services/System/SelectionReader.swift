import AppKit
import ApplicationServices

/// Reads the text selected in the frontmost app.
///
/// 1. Accessibility API: clean, and leaves the clipboard untouched.
/// 2. ⌘C fallback: for apps that don't expose their selection (Electron apps, some browsers,
///    terminals). The previous clipboard contents are restored afterwards.
@MainActor
enum SelectionReader {
    /// How long to wait for the frontmost app to copy the selection.
    private static let copyTimeout: Duration = .milliseconds(250)
    private static let pollInterval: Duration = .milliseconds(10)

    /// The selected text, or `nil` when nothing is selected or access isn't granted.
    static func read() async -> String? {
        guard AccessibilityPermission.isGranted else { return nil }
        if let text = readWithAccessibility(), !text.isBlank { return text }
        if let text = await readByCopying(), !text.isBlank { return text }
        return nil
    }

    private static func readWithAccessibility() -> String? {
        let systemWide = AXUIElementCreateSystemWide()
        var focused: CFTypeRef?
        guard AXUIElementCopyAttributeValue(systemWide, kAXFocusedUIElementAttribute as CFString, &focused) == .success,
              let focused, CFGetTypeID(focused) == AXUIElementGetTypeID()
        else { return nil }

        var selected: CFTypeRef?
        let element = unsafeDowncast(focused, to: AXUIElement.self)
        guard AXUIElementCopyAttributeValue(element, kAXSelectedTextAttribute as CFString, &selected) == .success else {
            return nil
        }
        return selected as? String
    }

    private static func readByCopying() async -> String? {
        let pasteboard = NSPasteboard.general
        let snapshot = PasteboardSnapshot(of: pasteboard)
        let initialChangeCount = pasteboard.changeCount

        SyntheticKeyboard.pressCopy()

        let deadline = ContinuousClock.now + copyTimeout
        while pasteboard.changeCount == initialChangeCount, ContinuousClock.now < deadline {
            try? await Task.sleep(for: pollInterval)
        }
        // Nothing was copied, so nothing was selected.
        guard pasteboard.changeCount != initialChangeCount else { return nil }

        let text = pasteboard.string(forType: .string)
        snapshot.restore(to: pasteboard)
        return text
    }
}
