import SwiftUI

/// Compact switch, as in System Settings.
struct SettingsToggle: View {
    @Binding var isOn: Bool

    var body: some View {
        Toggle("", isOn: $isOn)
            .labelsHidden()
            .toggleStyle(SettingsSwitchStyle())
    }
}

/// A switch that stays in the accent color when on. The system switch turns grey whenever the
/// window isn't focused, which made switches that are on look off.
struct SettingsSwitchStyle: ToggleStyle {
    private static let size = CGSize(width: 32, height: 18)
    private static let knobInset: CGFloat = 1.5

    func makeBody(configuration: Configuration) -> some View {
        let knob = Self.size.height - Self.knobInset * 2
        ZStack(alignment: configuration.isOn ? .trailing : .leading) {
            Capsule()
                .fill(configuration.isOn ? Color.accentColor : Color.primary.opacity(0.16))
                .overlay(Capsule().strokeBorder(Color.black.opacity(configuration.isOn ? 0 : 0.06), lineWidth: 0.5))
            Circle()
                .fill(.white)
                .shadow(color: .black.opacity(0.25), radius: 1, y: 0.5)
                .frame(width: knob, height: knob)
                .padding(Self.knobInset)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .contentShape(Capsule())
        .onTapGesture {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) { configuration.isOn.toggle() }
        }
        .accessibilityElement()
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(Text("Switch"))
        .accessibilityValue(Text(configuration.isOn ? "On" : "Off"))
        .accessibilityAction { configuration.isOn.toggle() }
    }
}

/// A short inline result: a green check or an orange warning with text.
struct StatusLabel: View {
    let text: String
    let isError: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? .orange : .green)
            Text(text)
                .foregroundStyle(isError ? .primary : .secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.system(size: 12))
    }
}

/// A full-width row inside a group that shows the result of an action, e.g. a failed test.
struct SettingsStatusRow: View {
    let text: String
    let isError: Bool

    var body: some View {
        StatusLabel(text: text, isError: isError)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(SettingsMetrics.rowPadding)
    }
}

/// Small capsule tag, e.g. a voice quality.
struct TagLabel: View {
    let text: String
    var tint: Color = .secondary

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 2.5)
            .background(Capsule().fill(tint.opacity(0.14)))
    }
}

/// Round icon button, e.g. a voice preview.
struct CircleIconButton: View {
    let systemImage: String
    let help: String
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(isHovering ? Color.white : Color.accentColor)
                .frame(width: 26, height: 26)
                .background(Circle().fill(isHovering ? Color.accentColor : Color.accentColor.opacity(0.14)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.12), value: isHovering)
        .help(help)
    }
}
