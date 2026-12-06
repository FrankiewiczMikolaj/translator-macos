import SwiftUI

/// Text field look for Settings: a quiet border that turns to a thin accent outline with a soft
/// glow while editing. Replaces the system focus ring, whose thick animated halo felt heavy here.
private struct SettingsFieldModifier: ViewModifier {
    let trailingPadding: CGFloat
    @FocusState private var isFocused: Bool
    @State private var isHovering = false

    private let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)

    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .font(.system(size: 13))
            .focused($isFocused)
            .padding(.leading, 8)
            .padding(.trailing, trailingPadding)
            .frame(height: 24)
            .background(shape.fill(Color(nsColor: .textBackgroundColor).opacity(0.6)))
            .overlay(
                shape.strokeBorder(
                    isFocused ? Color.accentColor : Color.primary.opacity(isHovering ? 0.2 : 0.12),
                    lineWidth: 1
                )
            )
            .background(
                shape
                    .stroke(Color.accentColor.opacity(isFocused ? 0.25 : 0), lineWidth: 3)
                    .padding(-1)
            )
            .focusEffectDisabled()
            .contentShape(shape)
            .onTapGesture { isFocused = true }
            .onHover { isHovering = $0 }
            .animation(.easeOut(duration: 0.15), value: isFocused)
            .animation(.easeOut(duration: 0.1), value: isHovering)
    }
}

extension View {
    /// Styles a `TextField` or `SecureField` for the Settings window. `trailingPadding` makes
    /// room for a button overlaid at the field's trailing edge.
    func settingsField(trailingPadding: CGFloat = 8) -> some View {
        modifier(SettingsFieldModifier(trailingPadding: trailingPadding))
    }
}
