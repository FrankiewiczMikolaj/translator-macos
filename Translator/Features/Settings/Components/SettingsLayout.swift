import SwiftUI

// Building blocks for Settings pages. A custom layout instead of a grouped `Form` gives
// precise spacing, and every page sizes to its content.

/// One tab's content: sections stacked vertically at a fixed width and natural height.
struct SettingsPage<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: SettingsMetrics.sectionSpacing) {
            content
        }
        .padding(SettingsMetrics.pagePadding)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// A titled block with optional explanatory text underneath.
struct SettingsSection<Content: View>: View {
    private let title: String?
    private let footer: String?
    private let content: Content

    init(_ title: String? = nil, footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SettingsMetrics.sectionInnerSpacing) {
            if let title {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .padding(.horizontal, 4)
                    .accessibilityAddTraits(.isHeader)
            }
            content
            if let footer {
                Text(footer)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineSpacing(1.5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
            }
        }
    }
}

/// A rounded card of rows, separated by hairlines.
struct SettingsGroup<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    if index > 0 {
                        Rectangle()
                            .fill(SettingsColors.separator)
                            .frame(height: 1)
                            .padding(.leading, SettingsMetrics.rowPadding.leading)
                    }
                    row
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: SettingsMetrics.groupCornerRadius, style: .continuous)
                .fill(SettingsColors.groupFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: SettingsMetrics.groupCornerRadius, style: .continuous)
                .strokeBorder(SettingsColors.groupBorder, lineWidth: 0.5)
        )
    }
}

/// A row's title and optional description.
private struct SettingsRowLabel: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: SettingsMetrics.rowTextSpacing) {
            Text(title).font(.system(size: 13))
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineSpacing(1)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// A setting: title and description on the left, its control on the right.
struct SettingsRow<Control: View>: View {
    private let title: String
    private let subtitle: String?
    private let control: Control

    init(_ title: String, subtitle: String? = nil, @ViewBuilder control: () -> Control) {
        self.title = title
        self.subtitle = subtitle
        self.control = control()
    }

    var body: some View {
        HStack(alignment: .center, spacing: 24) {
            SettingsRowLabel(title: title, subtitle: subtitle)
                .frame(maxWidth: .infinity, alignment: .leading)

            control.fixedSize()
        }
        .padding(SettingsMetrics.rowPadding)
        .frame(minHeight: SettingsMetrics.rowMinHeight)
    }
}
