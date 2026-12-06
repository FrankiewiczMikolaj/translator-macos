import AppKit

/// The menu bar icon and its menu.
@MainActor
final class StatusItemController: NSObject {
    private let statusItem: NSStatusItem
    private let openTranslator: () -> Void
    private let openSettings: () -> Void

    init(openTranslator: @escaping () -> Void, openSettings: @escaping () -> Void) {
        self.openTranslator = openTranslator
        self.openSettings = openSettings
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()

        statusItem.button?.image = NSImage(systemSymbolName: "character.bubble", accessibilityDescription: "Translator")
        statusItem.menu = makeMenu()
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(withTitle: "Open Translator", action: #selector(didSelectOpenTranslator), keyEquivalent: "").target = self
        menu.addItem(withTitle: "Settings…", action: #selector(didSelectSettings), keyEquivalent: ",").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Translator", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        return menu
    }

    @objc private func didSelectOpenTranslator() { openTranslator() }
    @objc private func didSelectSettings() { openSettings() }
}
