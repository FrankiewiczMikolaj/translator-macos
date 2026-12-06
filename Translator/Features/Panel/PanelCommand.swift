import AppKit
import Carbon.HIToolbox

/// A keyboard command handled while the panel is focused.
enum PanelCommand: Equatable {
    case closeLanguagePicker
    case close
    case copyAndClose
    case pasteIntoPreviousApp
    case swapLanguages
    case speakTranslation
    case openSettings
    /// A standard editing action. The app is never active, so the menu bar can't deliver these.
    case edit(Selector)

    /// The command for a key press, or `nil` if the panel doesn't handle it.
    init?(keyCode: Int, modifierFlags: NSEvent.ModifierFlags, isLanguagePickerOpen: Bool) {
        let modifiers = modifierFlags.intersection([.command, .option, .shift, .control])

        switch (keyCode, modifiers) {
        case (kVK_Escape, []) where isLanguagePickerOpen: self = .closeLanguagePicker
        case (kVK_Escape, []), (kVK_ANSI_W, [.command]): self = .close
        case (kVK_Return, [.command]), (kVK_ANSI_KeypadEnter, [.command]): self = .copyAndClose
        case (kVK_Return, [.command, .option]), (kVK_ANSI_KeypadEnter, [.command, .option]): self = .pasteIntoPreviousApp
        case (kVK_ANSI_S, [.command]): self = .swapLanguages
        case (kVK_ANSI_P, [.command, .option]): self = .speakTranslation
        case (kVK_ANSI_Comma, [.command]): self = .openSettings
        case (kVK_ANSI_A, [.command]): self = .edit(#selector(NSText.selectAll(_:)))
        case (kVK_ANSI_C, [.command]): self = .edit(#selector(NSText.copy(_:)))
        case (kVK_ANSI_V, [.command]): self = .edit(#selector(NSText.paste(_:)))
        case (kVK_ANSI_X, [.command]): self = .edit(#selector(NSText.cut(_:)))
        case (kVK_ANSI_Z, [.command]): self = .edit(Selector(("undo:")))
        case (kVK_ANSI_Z, [.command, .shift]): self = .edit(Selector(("redo:")))
        default: return nil
        }
    }
}
