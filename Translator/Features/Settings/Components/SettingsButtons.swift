import SwiftUI

/// A small borderless button that sits inside the trailing edge of a text field.
struct FieldAccessoryButton<Label: View>: View {
    let help: String
    let action: () -> Void
    @ViewBuilder var label: Label
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            label
                .padding(.horizontal, 5)
                .frame(minWidth: 20, minHeight: 18)
                .background(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Color.primary.opacity(isHovering ? 0.1 : 0))
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .onHover { isHovering = $0 }
        .help(help)
        .padding(.trailing, 3)
    }
}

/// A link to a web page: pointing-hand cursor and underline on hover, the URL as a tooltip,
/// and an arrow showing that it opens in the browser.
struct ExternalLink: View {
    private let title: String
    private let destination: URL
    @State private var isHovering = false

    init(_ title: String, destination: URL) {
        self.title = title
        self.destination = destination
    }

    var body: some View {
        Link(destination: destination) {
            HStack(spacing: 2) {
                Text(title).underline(isHovering)
                Image(systemName: "arrow.up.right").font(.system(size: 8, weight: .semibold))
            }
            .contentShape(Rectangle())
        }
        .font(.system(size: 11))
        .foregroundStyle(Color.accentColor.opacity(isHovering ? 0.8 : 1))
        .pointerStyle(.link)
        .onHover { isHovering = $0 }
        .help(destination.absoluteString)
        .accessibilityHint("Opens in your browser")
    }
}
