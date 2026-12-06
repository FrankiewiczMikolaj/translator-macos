import Carbon.HIToolbox
import CoreGraphics

/// Sends keyboard shortcuts to the frontmost app. Requires Accessibility access.
enum SyntheticKeyboard {
    static func pressCopy() { pressCommand(CGKeyCode(kVK_ANSI_C)) }
    static func pressPaste() { pressCommand(CGKeyCode(kVK_ANSI_V)) }

    private static func pressCommand(_ key: CGKeyCode) {
        let source = CGEventSource(stateID: .hidSystemState)
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: false)
        // Explicit flags, so modifiers still held from the app's own shortcut don't leak in.
        keyDown?.flags = .maskCommand
        keyUp?.flags = .maskCommand
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}
