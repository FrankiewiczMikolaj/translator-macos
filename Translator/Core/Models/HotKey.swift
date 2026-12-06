import AppKit
import Carbon.HIToolbox

/// A global keyboard shortcut: a virtual key code, Carbon modifier flags, and a display label
/// such as "⌥⌘T". The label is captured when the shortcut is recorded, because turning a key
/// code back into a character depends on the keyboard layout.
struct HotKey: Equatable, Sendable {
    let keyCode: UInt32
    let modifiers: UInt32
    let label: String

    static let `default` = HotKey(
        keyCode: UInt32(kVK_ANSI_T),
        modifiers: UInt32(cmdKey | optionKey),
        label: "⌥⌘T"
    )

    /// The label split into keys for display: "⌥⌘F14" → ["⌥", "⌘", "F14"].
    var displayKeys: [String] {
        let modifierKeys = label.prefix { Self.modifierSymbols.contains($0) }.map(String.init)
        let key = String(label.drop { Self.modifierSymbols.contains($0) })
        return modifierKeys + (key.isEmpty ? [] : [key])
    }
}

// MARK: - Recording

extension HotKey {
    enum RecordingError: Error, Equatable {
        /// A plain key would fire while typing anywhere, so it needs a modifier.
        case missingModifier
    }

    /// Builds a shortcut from a key press. Function keys may be used alone; other keys need a modifier.
    init(keyCode: UInt16, modifierFlags: NSEvent.ModifierFlags, characters: String?) throws(RecordingError) {
        let modifiers = Self.carbonModifiers(from: modifierFlags)
        let isFunctionKey = Self.functionKeyNames[keyCode] != nil
        guard modifiers != 0 || isFunctionKey else { throw .missingModifier }

        self.init(
            keyCode: UInt32(keyCode),
            modifiers: modifiers,
            label: Self.modifierLabel(for: modifierFlags) + Self.keyName(for: keyCode, characters: characters)
        )
    }

    init(event: NSEvent) throws(RecordingError) {
        try self.init(keyCode: event.keyCode, modifierFlags: event.modifierFlags, characters: event.charactersIgnoringModifiers)
    }

    static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var modifiers: UInt32 = 0
        if flags.contains(.command) { modifiers |= UInt32(cmdKey) }
        if flags.contains(.option) { modifiers |= UInt32(optionKey) }
        if flags.contains(.control) { modifiers |= UInt32(controlKey) }
        if flags.contains(.shift) { modifiers |= UInt32(shiftKey) }
        return modifiers
    }

    private static let modifierSymbols: Set<Character> = ["⌃", "⌥", "⇧", "⌘"]

    private static let functionKeyNames: [UInt16: String] = [
        UInt16(kVK_F1): "F1", UInt16(kVK_F2): "F2", UInt16(kVK_F3): "F3", UInt16(kVK_F4): "F4",
        UInt16(kVK_F5): "F5", UInt16(kVK_F6): "F6", UInt16(kVK_F7): "F7", UInt16(kVK_F8): "F8",
        UInt16(kVK_F9): "F9", UInt16(kVK_F10): "F10", UInt16(kVK_F11): "F11", UInt16(kVK_F12): "F12",
        UInt16(kVK_F13): "F13", UInt16(kVK_F14): "F14", UInt16(kVK_F15): "F15", UInt16(kVK_F16): "F16",
        UInt16(kVK_F17): "F17", UInt16(kVK_F18): "F18", UInt16(kVK_F19): "F19", UInt16(kVK_F20): "F20",
    ]

    private static let namedKeys: [UInt16: String] = [
        UInt16(kVK_Space): "Space", UInt16(kVK_Return): "↩", UInt16(kVK_Tab): "⇥", UInt16(kVK_Delete): "⌫",
        UInt16(kVK_LeftArrow): "←", UInt16(kVK_RightArrow): "→", UInt16(kVK_DownArrow): "↓", UInt16(kVK_UpArrow): "↑",
    ]

    private static func modifierLabel(for flags: NSEvent.ModifierFlags) -> String {
        var label = ""
        if flags.contains(.control) { label += "⌃" }
        if flags.contains(.option) { label += "⌥" }
        if flags.contains(.shift) { label += "⇧" }
        if flags.contains(.command) { label += "⌘" }
        return label
    }

    private static func keyName(for keyCode: UInt16, characters: String?) -> String {
        functionKeyNames[keyCode] ?? namedKeys[keyCode] ?? (characters ?? "?").uppercased()
    }
}
