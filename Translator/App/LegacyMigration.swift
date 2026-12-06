import Foundation

/// One-time import of data saved by builds that used an earlier bundle identifier.
///
/// macOS also ties the Accessibility permission and the login item to the bundle identifier;
/// those can't be carried over and are granted again on first launch.
@MainActor
enum LegacyMigration {
    /// Earlier bundle identifiers, newest first. Values from newer ones take precedence.
    static let legacyBundleIdentifiers = ["dev.translator.app", "dev.translator.mvp"]

    static func runIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Preferences.Key.didMigrateLegacyData) else { return }
        for identifier in legacyBundleIdentifiers {
            Preferences.importValues(fromDomain: identifier)
            APIKeyStore.importKey(fromService: identifier)
        }
        defaults.set(true, forKey: Preferences.Key.didMigrateLegacyData)
    }
}
