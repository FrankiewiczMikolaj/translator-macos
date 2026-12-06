import AppKit

/// Composition root: creates the app's controllers and connects them.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let panelController = PanelController()
    private let settingsController = SettingsWindowController()
    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        SingleInstance.terminateOtherInstances()
        LegacyMigration.runIfNeeded()
        Preferences.registerDefaults()
        NSApp.mainMenu = MainMenu.make()

        statusItemController = StatusItemController(
            openTranslator: { [weak self] in self?.panelController.toggle() },
            openSettings: { [weak self] in self?.settingsController.show() }
        )
        panelController.onOpenSettings = { [weak self] tab in self?.settingsController.show(tab: tab) }

        GlobalHotKey.shared.onPress = { [weak self] in self?.panelController.toggle() }
        GlobalHotKey.shared.registerFromPreferences()

        #if DEBUG
        if DebugLaunchOptions.apply(panel: panelController, settings: settingsController) { return }
        #endif

        AccessibilityPermission.request()
        if needsInitialSetup {
            settingsController.show(tab: .translation)
        }
    }

    /// The LLM engine can't work until an API key is saved, except with a local server.
    private var needsInitialSetup: Bool {
        Preferences.engine == .llm && !APIKeyStore.hasKey && !LLMConfiguration.current.isLocalEndpoint
    }
}
