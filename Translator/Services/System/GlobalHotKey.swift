import AppKit
import Carbon.HIToolbox

/// A single system-wide keyboard shortcut, registered with the Carbon hot key API.
///
/// macOS watches for the key press itself, so the app uses no CPU while idle and needs no
/// permission for the shortcut.
@MainActor
final class GlobalHotKey {
    static let shared = GlobalHotKey()

    var onPress: (() -> Void)?

    private static let identifier = EventHotKeyID(signature: OSType(0x5452_4E53), id: 1) // "TRNS"

    private var hotKeyRef: EventHotKeyRef?
    private var isHandlerInstalled = false

    private init() {}

    /// Registers the shortcut saved in preferences.
    @discardableResult
    func registerFromPreferences() -> Bool {
        register(Preferences.hotKey)
    }

    /// Replaces the current shortcut. Returns `false` if another app already uses it.
    @discardableResult
    func register(_ hotKey: HotKey) -> Bool {
        unregister()
        installHandlerIfNeeded()
        let status = RegisterEventHotKey(
            hotKey.keyCode, hotKey.modifiers, Self.identifier, GetApplicationEventTarget(), 0, &hotKeyRef
        )
        guard status == noErr else {
            Log.hotKey.error("Registering \(hotKey.label, privacy: .public) failed: \(status)")
            return false
        }
        return true
    }

    func unregister() {
        if let hotKeyRef { UnregisterEventHotKey(hotKeyRef) }
        hotKeyRef = nil
    }

    private func installHandlerIfNeeded() {
        guard !isHandlerInstalled else { return }
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let status = InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            Task { @MainActor in GlobalHotKey.shared.onPress?() }
            return noErr
        }, 1, &eventType, nil, nil)
        isHandlerInstalled = status == noErr
        if status != noErr { Log.hotKey.error("Installing the hot key handler failed: \(status)") }
    }
}
