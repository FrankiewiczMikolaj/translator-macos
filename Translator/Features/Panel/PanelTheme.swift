import SwiftUI

/// Colors, sizes and typography of the translator panel. The panel is always dark.
enum PanelTheme {
    // MARK: Text

    static let primary = Color.white
    static let secondary = Color.white.opacity(0.6)
    static let tertiary = Color.white.opacity(0.32)

    // MARK: Surfaces

    static let hover = Color.white.opacity(0.09)
    static let card = Color.white.opacity(0.055)
    static let hairline = Color.white.opacity(0.10)
    static let border = Color.white.opacity(0.14)
    static let selection = Color.white.opacity(0.12)
    static let dropdownFill = Color(red: 0.13, green: 0.13, blue: 0.145)
    static let swapButtonFill = Color(red: 0.16, green: 0.16, blue: 0.175)
    static let bottomBar = Color.black.opacity(0.14)
    /// Dark neutral gray, slightly translucent so the blurred desktop shows through a little.
    static let backgroundTint = LinearGradient(
        colors: [Color(red: 0.115, green: 0.115, blue: 0.125).opacity(0.78),
                 Color(red: 0.075, green: 0.075, blue: 0.085).opacity(0.82)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Accents

    static let warning = Color(red: 1.0, green: 0.76, blue: 0.42)
    static let spokenWordHighlight = Color.white.opacity(0.22)

    // MARK: Metrics

    static let cornerRadius: CGFloat = 22
    static let cardCornerRadius: CGFloat = 16
    static let controlCornerRadius: CGFloat = 7
    static let placeholderFontSize: CGFloat = 22

    /// Shrinks the text as it gets longer, so more fits without scrolling.
    static func fontSize(for text: String) -> CGFloat {
        switch text.count {
        case ..<140: 22
        case ..<420: 18
        default: 15
        }
    }
}
