/// Actions the panel's SwiftUI view forwards to `PanelController`.
struct PanelActions {
    var copy: () -> Void
    var paste: () -> Void
    /// Opens Settings, optionally at a specific tab.
    var openSettings: (SettingsTab?) -> Void

    @MainActor static let none = PanelActions(copy: {}, paste: {}, openSettings: { _ in })
}
