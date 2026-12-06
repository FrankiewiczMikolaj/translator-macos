import AppKit
import Carbon.HIToolbox
import Testing
@testable import Translator

struct PanelCommandTests {
    private func command(_ keyCode: Int, _ modifiers: NSEvent.ModifierFlags = [], pickerOpen: Bool = false) -> PanelCommand? {
        PanelCommand(keyCode: keyCode, modifierFlags: modifiers, isLanguagePickerOpen: pickerOpen)
    }

    @Test func escapeClosesPickerBeforePanel() {
        #expect(command(kVK_Escape, pickerOpen: true) == .closeLanguagePicker)
        #expect(command(kVK_Escape) == .close)
    }

    @Test func mapsPanelShortcuts() {
        #expect(command(kVK_Return, .command) == .copyAndClose)
        #expect(command(kVK_ANSI_KeypadEnter, [.command, .option]) == .pasteIntoPreviousApp)
        #expect(command(kVK_ANSI_S, .command) == .swapLanguages)
        #expect(command(kVK_ANSI_P, [.command, .option]) == .speakTranslation)
        #expect(command(kVK_ANSI_Comma, .command) == .openSettings)
        #expect(command(kVK_ANSI_W, .command) == .close)
    }

    @Test func mapsEditingShortcuts() {
        #expect(command(kVK_ANSI_C, .command) == .edit(#selector(NSText.copy(_:))))
        #expect(command(kVK_ANSI_Z, [.command, .shift]) == .edit(Selector(("redo:"))))
    }

    @Test func ignoresDeviceDependentFlags() {
        #expect(command(kVK_ANSI_S, [.command, .capsLock, .numericPad]) == .swapLanguages)
    }

    @Test func ignoresUnhandledKeys() {
        #expect(command(kVK_ANSI_S) == nil)
        #expect(command(kVK_ANSI_Q, .command) == nil)
    }
}

struct TextStatisticsTests {
    @Test func countsWordsAndCharacters() {
        let statistics = TextStatistics("Hello, world!")
        #expect(statistics.words == 2)
        #expect(statistics.characters == 13)
        #expect(statistics.summary == "2 words · 13 characters")
    }

    @Test func usesSingularForms() {
        #expect(TextStatistics("A").summary == "1 word · 1 character")
    }

    @Test func handlesEmptyText() {
        #expect(TextStatistics("").summary == "0 words · 0 characters")
    }
}
