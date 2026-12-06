import AppKit

/// Deep links into System Settings.
enum SystemSettings {
    enum Pane: String {
        case accessibilityPrivacy = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        case spokenContent = "x-apple.systempreferences:com.apple.preference.universalaccess?SpokenContent"
    }

    static func open(_ pane: Pane) {
        guard let url = URL(string: pane.rawValue) else { return }
        NSWorkspace.shared.open(url)
    }
}
