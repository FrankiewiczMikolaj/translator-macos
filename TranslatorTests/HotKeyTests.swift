import AppKit
import Carbon.HIToolbox
import Testing
@testable import Translator

struct HotKeyTests {
    @Test func recordsShortcutWithModifiers() throws {
        let hotKey = try HotKey(keyCode: UInt16(kVK_ANSI_T), modifierFlags: [.command, .option], characters: "t")
        #expect(hotKey == .default)
    }

    @Test func ordersModifiersLikeMacOS() throws {
        let hotKey = try HotKey(keyCode: UInt16(kVK_ANSI_K), modifierFlags: [.command, .shift, .control, .option], characters: "k")
        #expect(hotKey.label == "⌃⌥⇧⌘K")
    }

    @Test func allowsBareFunctionKeys() throws {
        let hotKey = try HotKey(keyCode: UInt16(kVK_F14), modifierFlags: [], characters: nil)
        #expect(hotKey.label == "F14")
        #expect(hotKey.modifiers == 0)
    }

    @Test func rejectsBareLetters() {
        #expect(throws: HotKey.RecordingError.missingModifier) {
            try HotKey(keyCode: UInt16(kVK_ANSI_T), modifierFlags: [], characters: "t")
        }
    }

    @Test func namesSpecialKeys() throws {
        let hotKey = try HotKey(keyCode: UInt16(kVK_Space), modifierFlags: [.option], characters: " ")
        #expect(hotKey.label == "⌥Space")
    }

    @Test func splitsLabelIntoDisplayKeys() {
        #expect(HotKey(keyCode: 0, modifiers: 0, label: "⌥⌘F14").displayKeys == ["⌥", "⌘", "F14"])
        #expect(HotKey(keyCode: 0, modifiers: 0, label: "").displayKeys == [])
    }
}
