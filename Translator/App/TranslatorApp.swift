import AppKit

/// Entry point. Translator is a menu-bar app with no Dock icon, driven by `AppDelegate`.
@main
enum TranslatorApp {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        // Unit tests run inside the app; they need the process, not the UI.
        guard !isRunningTests else {
            app.run()
            return
        }
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    private static var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }
}
