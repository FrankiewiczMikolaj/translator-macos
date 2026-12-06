import Carbon.HIToolbox
import SwiftUI

/// Records a new global shortcut: click it, then press the keys. Esc cancels.
/// The current shortcut is shown as keycaps, e.g. ⌘ F14.
struct ShortcutRecorder: View {
    @State private var isRecording = false
    @State private var hotKey = Preferences.hotKey
    @State private var keyMonitor: Any?
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 6) {
            if !isRecording && hotKey != Preferences.Default.hotKey {
                FieldAccessoryButton(help: "Restore \(Preferences.Default.hotKey.label)", action: resetToDefault) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Restore default shortcut")
            }
            recorderButton
        }
    }

    private var recorderButton: some View {
        Button {
            isRecording ? stopRecording() : startRecording()
        } label: {
            Group {
                if isRecording {
                    Text("Press keys…")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                } else if hotKey.label.isEmpty {
                    Text("Record shortcut")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                } else {
                    // "⇧ ⌘ 4": spaced out so each key reads on its own.
                    Text(hotKey.displayKeys.joined(separator: " "))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.primary)
                }
            }
            .frame(width: 140, height: 26)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(isRecording ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isRecording ? 1.5 : 0.5)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.12), value: isHovering)
        .help(isRecording ? "Press the new shortcut, or Esc to cancel" : "Click to change the shortcut")
        .accessibilityLabel(isRecording ? "Recording shortcut" : "Shortcut \(hotKey.label)")
    }

    /// A set shortcut gets a bright key-like fill, so it stands out from empty or recording states.
    private var fill: Color {
        if isRecording { return Color.accentColor.opacity(0.1) }
        if hotKey.label.isEmpty { return Color.primary.opacity(isHovering ? 0.08 : 0.05) }
        return Color.primary.opacity(isHovering ? 0.26 : 0.2)
    }

    private func resetToDefault() {
        save(Preferences.Default.hotKey)
    }

    private func startRecording() {
        isRecording = true
        GlobalHotKey.shared.unregister() // so pressing the current shortcut doesn't open the panel
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            MainActor.assumeIsolated { record(event) }
            return nil
        }
    }

    private func record(_ event: NSEvent) {
        if Int(event.keyCode) == kVK_Escape {
            stopRecording()
            return
        }
        do {
            save(try HotKey(event: event))
            stopRecording()
        } catch {
            NSSound.beep()
        }
    }

    private func stopRecording() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        isRecording = false
        GlobalHotKey.shared.registerFromPreferences()
    }

    private func save(_ newHotKey: HotKey) {
        Preferences.hotKey = newHotKey
        hotKey = newHotKey
        GlobalHotKey.shared.registerFromPreferences()
    }
}
