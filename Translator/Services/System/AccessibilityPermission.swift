import ApplicationServices

/// Accessibility access lets the app read the selected text in other apps and send ⌘C / ⌘V to them.
enum AccessibilityPermission {
    static var isGranted: Bool {
        AXIsProcessTrustedWithOptions(nil)
    }

    /// Shows the system prompt that points to System Settings. Does nothing once access is granted.
    static func request() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }
}
