import SwiftUI

/// Rounded background that appears while the pointer is over the content, or while `isActive`.
struct HoverHighlight<Content: View>: View {
    var isActive = false
    @ViewBuilder var content: Content
    @State private var isHovering = false

    var body: some View {
        content
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: PanelTheme.controlCornerRadius, style: .continuous)
                    .fill(isHovering || isActive ? PanelTheme.hover : .clear)
            )
            .contentShape(Rectangle())
            .onHover { isHovering = $0 }
            .animation(.easeOut(duration: 0.12), value: isHovering)
    }
}

/// Small square icon button with a hover background and tooltip.
struct IconButton: View {
    let systemImage: String
    let help: String
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .contentTransition(.symbolEffect(.replace))
                .foregroundStyle(PanelTheme.primary.opacity(isHovering ? 0.95 : 0.6))
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: PanelTheme.controlCornerRadius, style: .continuous)
                        .fill(isHovering ? PanelTheme.hover : .clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.12), value: isHovering)
        .help(help)
    }
}

/// Speaker button that turns into a stop button while reading.
struct SpeakButton: View {
    let isSpeaking: Bool
    let help: String
    let action: () -> Void

    var body: some View {
        IconButton(systemImage: isSpeaking ? "stop.fill" : "speaker.wave.2", help: isSpeaking ? "Stop" : help, action: action)
    }
}

/// Round button between the panes that swaps languages (and text).
struct SwapButton: View {
    let action: () -> Void
    @State private var isHovering = false
    @State private var halfTurns = 0.0

    var body: some View {
        Button {
            withAnimation(.spring(duration: 0.35)) { halfTurns += 1 }
            action()
        } label: {
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(PanelTheme.primary.opacity(0.9))
                .rotationEffect(.degrees(halfTurns * 180))
                .frame(width: 40, height: 40)
                .background(Circle().fill(PanelTheme.swapButtonFill))
                .overlay(Circle().strokeBorder(Color.white.opacity(isHovering ? 0.28 : 0.14), lineWidth: 0.5))
                .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
                .scaleEffect(isHovering ? 1.06 : 1)
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovering)
        .help("Swap languages (⌘S)")
    }
}

/// Bottom-bar action with its keyboard shortcut shown as keycaps.
struct ActionButton: View {
    let title: String
    let keys: [String]
    let isEnabled: Bool
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Text(title).font(.system(size: 13, weight: .medium)).lineLimit(1)
                HStack(spacing: 3) {
                    ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                        Keycap(symbol: key)
                    }
                }
            }
            .foregroundStyle(PanelTheme.primary.opacity(isEnabled ? 0.92 : 0.32))
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: PanelTheme.controlCornerRadius, style: .continuous)
                    .fill(isHovering && isEnabled ? PanelTheme.hover : .clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.12), value: isHovering)
    }
}

/// Compact pill button used inside cards.
struct PillButton: View {
    let title: String
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(PanelTheme.primary.opacity(0.9))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.white.opacity(isHovering ? 0.16 : 0.10)))
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}

struct Keycap: View {
    let symbol: String

    var body: some View {
        Text(symbol)
            .font(.system(size: 11, weight: .medium))
            .frame(minWidth: 18, minHeight: 18)
            .background(RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.08)))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Color.white.opacity(0.16), lineWidth: 0.5))
    }
}
