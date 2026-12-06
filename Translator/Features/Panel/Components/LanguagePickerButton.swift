import SwiftUI

/// Publishes where each language button is, so the dropdown can be placed under it.
struct LanguagePickerAnchorKey: PreferenceKey {
    static let defaultValue: [LanguagePickerSide: Anchor<CGRect>] = [:]

    static func reduce(value: inout [LanguagePickerSide: Anchor<CGRect>], nextValue: () -> [LanguagePickerSide: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// The language name above a pane. Clicking it opens the searchable dropdown.
struct LanguagePickerButton: View {
    let side: LanguagePickerSide
    let title: String
    let isOpen: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HoverHighlight(isActive: isOpen) {
                HStack(spacing: 6) {
                    Text(title).font(.system(size: 15, weight: .semibold))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(PanelTheme.secondary)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .foregroundStyle(PanelTheme.primary.opacity(0.92))
            }
        }
        .buttonStyle(.plain)
        .fixedSize()
        .anchorPreference(key: LanguagePickerAnchorKey.self, value: .bounds) { [side: $0] }
    }
}
