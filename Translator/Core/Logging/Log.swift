import OSLog

/// Unified logging categories. View with Console.app, filtered by the app's bundle identifier.
enum Log {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "Translator"

    static let app = Logger(subsystem: subsystem, category: "App")
    static let hotKey = Logger(subsystem: subsystem, category: "HotKey")
    static let keychain = Logger(subsystem: subsystem, category: "Keychain")
    static let translation = Logger(subsystem: subsystem, category: "Translation")
}
