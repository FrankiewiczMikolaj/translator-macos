import SwiftUI

/// App badge at the left of the bottom bar. Clicking it opens the app menu.
struct AppMenu: View {
    let openSettings: () -> Void
    @State private var isHovering = false

    var body: some View {
        Menu {
            Button("Settings…", action: openSettings)
                .keyboardShortcut(",", modifiers: .command)
            Divider()
            Button("Quit Translator") { NSApp.terminate(nil) }
                .keyboardShortcut("q", modifiers: .command)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "character.bubble.fill")
                Text("Translator").font(.system(size: 13, weight: .semibold))
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(PanelTheme.secondary)
            }
            .foregroundStyle(PanelTheme.primary.opacity(0.9))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.white.opacity(isHovering ? 0.14 : 0.09)))
            .contentShape(Capsule())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.12), value: isHovering)
        .help("Translator menu")
    }
}
