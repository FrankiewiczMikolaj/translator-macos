import SwiftUI

/// Layout metrics and colors of the Settings window, styled after System Settings.
enum SettingsMetrics {
    static let sidebarWidth: CGFloat = 200
    static let windowWidth: CGFloat = 740
    /// The same for every page. Fits the longest page (Translation with an online provider)
    /// without scrolling.
    static let windowHeight: CGFloat = 580
    /// Height of the title bar area, where the page title sits.
    static let headerHeight: CGFloat = 52
    static let pagePadding = EdgeInsets(top: 4, leading: 24, bottom: 24, trailing: 24)
    static let sectionSpacing: CGFloat = 22
    /// Between a section title, its group, and its footer.
    static let sectionInnerSpacing: CGFloat = 7
    static let rowPadding = EdgeInsets(top: 9, leading: 14, bottom: 9, trailing: 14)
    static let rowMinHeight: CGFloat = 44
    /// Between a row's title and its subtitle.
    static let rowTextSpacing: CGFloat = 2
    static let groupCornerRadius: CGFloat = 10
    /// Width of menus and text fields in the control column, so they line up on every page.
    static let controlWidth: CGFloat = 220
}

/// Colors for grouped content, matching System Settings: a faint tint over the window
/// background in both appearances.
enum SettingsColors {
    static let groupFill = adaptive(darkWhite: 0.045, lightBlack: 0.035)
    static let groupHoverFill = adaptive(darkWhite: 0.075, lightBlack: 0.055)
    /// Hairline between rows in a group: quieter than the system divider.
    static let separator = adaptive(darkWhite: 0.06, lightBlack: 0.07)
    static let groupBorder = adaptive(darkWhite: 0.07, lightBlack: 0.07)

    /// White at `darkWhite` opacity in Dark Mode, black at `lightBlack` opacity in Light Mode.
    private static func adaptive(darkWhite: CGFloat, lightBlack: CGFloat) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor.white.withAlphaComponent(darkWhite)
                : NSColor.black.withAlphaComponent(lightBlack)
        })
    }
}
