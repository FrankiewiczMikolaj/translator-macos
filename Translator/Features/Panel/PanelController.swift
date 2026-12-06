import AppKit
import SwiftUI

/// Owns the floating translator panel: showing and hiding it, reading the selection, and the
/// keyboard shortcuts that work inside it.
@MainActor
final class PanelController {
    let model = TranslatorModel()
    var onOpenSettings: ((SettingsTab?) -> Void)?

    private static let panelSize = NSSize(width: 820, height: 460)
    private static let fadeInDuration: TimeInterval = 0.12
    /// Time for the previous app to become active before the paste shortcut is sent.
    private static let pasteDelay: Duration = .milliseconds(120)

    private lazy var panel: TranslatorPanel = makePanel()
    private var keyMonitor: Any?
    private var isOpening = false
    /// Ordering the panel out resigns key, which calls `hide()` again.
    private var isHiding = false

    init() {
        model.onLanguagePickerClosed = { [weak self] in
            Task { @MainActor in self?.focusSourceText() }
        }
    }

    // MARK: Show and hide

    /// Opens the panel, prefilled with the current selection, or closes it if it's open.
    func toggle() {
        if panel.isVisible {
            hide()
            return
        }
        guard !isOpening else { return }
        isOpening = true

        let frontmost = NSWorkspace.shared.frontmostApplication
        if frontmost != .current {
            model.previousApp = frontmost
        }

        Task {
            let selection = Preferences.useSelection ? await SelectionReader.read() : nil
            show(text: selection)
            isOpening = false
        }
    }

    func hide() {
        guard panel.isVisible, !isHiding else { return }
        isHiding = true
        defer { isHiding = false }
        model.cancel()
        panel.orderOut(nil)
    }

    /// Opens the panel with the given text.
    func show(text: String?) {
        model.reset(with: text)
        centerOnActiveScreen()
        panel.alphaValue = 0
        panel.makeKeyAndOrderFront(nil)
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Self.fadeInDuration
            panel.animator().alphaValue = 1
        }
        Task { @MainActor in focusSourceText() }
    }

    private func centerOnActiveScreen() {
        guard let visible = NSScreen.underPointer?.visibleFrame else { return }
        let size = panel.frame.size
        panel.setFrameOrigin(NSPoint(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2))
    }

    private func focusSourceText() {
        guard let textView = panel.contentView?.firstEditableTextView() else { return }
        panel.makeFirstResponder(textView)
        textView.setSelectedRange(NSRange(location: (textView.string as NSString).length, length: 0))
    }

    // MARK: Actions

    private func copyAndClose() {
        guard model.hasTranslation else { return }
        NSPasteboard.general.setText(model.translation)
        hide()
    }

    /// Replaces the selection in the previous app with the translation.
    private func pasteIntoPreviousApp() {
        guard model.hasTranslation else { return }
        NSPasteboard.general.setText(model.translation)
        hide()
        model.previousApp?.activate()
        Task {
            try? await Task.sleep(for: Self.pasteDelay)
            SyntheticKeyboard.pressPaste()
        }
    }

    private func openSettings(_ tab: SettingsTab? = nil) {
        hide()
        onOpenSettings?(tab)
    }

    // MARK: Window

    private func makePanel() -> TranslatorPanel {
        let actions = PanelActions(
            copy: { [weak self] in self?.copyAndClose() },
            paste: { [weak self] in self?.pasteIntoPreviousApp() },
            openSettings: { [weak self] tab in self?.openSettings(tab) }
        )
        let hostingView = NSHostingView(rootView: TranslatorView(model: model, speech: model.speech, actions: actions))
        hostingView.sizingOptions = []
        hostingView.translatesAutoresizingMaskIntoConstraints = false

        let background = NSVisualEffectView()
        background.material = .hudWindow
        background.blendingMode = .behindWindow
        background.state = .active
        background.maskImage = .roundedMask(radius: PanelTheme.cornerRadius)
        background.addSubview(hostingView)
        NSLayoutConstraint.activate([
            hostingView.leadingAnchor.constraint(equalTo: background.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: background.trailingAnchor),
            hostingView.topAnchor.constraint(equalTo: background.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: background.bottomAnchor),
        ])

        let panel = TranslatorPanel(size: Self.panelSize)
        panel.contentView = background
        panel.onResignKey = { [weak self] in self?.hide() }
        installKeyMonitor(for: panel)
        return panel
    }

    // MARK: Keyboard

    private func installKeyMonitor(for panel: TranslatorPanel) {
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self, weak panel] event in
            guard let self, let panel, panel.isKeyWindow else { return event }
            return MainActor.assumeIsolated { self.handle(event) } ? nil : event
        }
    }

    /// Returns `true` when the event was handled.
    private func handle(_ event: NSEvent) -> Bool {
        guard let command = PanelCommand(
            keyCode: Int(event.keyCode),
            modifierFlags: event.modifierFlags,
            isLanguagePickerOpen: model.openLanguagePicker != nil
        ) else { return false }

        switch command {
        case .closeLanguagePicker: model.openLanguagePicker = nil
        case .close: hide()
        case .copyAndClose: copyAndClose()
        case .pasteIntoPreviousApp: pasteIntoPreviousApp()
        case .swapLanguages: model.swapLanguages()
        case .speakTranslation: model.toggleTranslationSpeech()
        case .openSettings: openSettings()
        case .edit(let action): NSApp.sendAction(action, to: nil, from: nil)
        }
        return true
    }
}

#if DEBUG
extension PanelController {
    /// The panel's content view, for snapshots. `nil` until the panel has been shown.
    var contentView: NSView? { panel.isVisible ? panel.contentView : nil }
}
#endif

private extension NSView {
    func firstEditableTextView() -> NSTextView? {
        if let textView = self as? NSTextView, textView.isEditable { return textView }
        for subview in subviews {
            if let found = subview.firstEditableTextView() { return found }
        }
        return nil
    }
}
