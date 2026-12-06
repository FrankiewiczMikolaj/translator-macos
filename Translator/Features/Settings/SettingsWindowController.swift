import AppKit
import SwiftUI

/// The Settings window: a sidebar of pages on the left, the selected page on the right under
/// its title. Every page has the same window size; longer pages scroll. Opens centered on the
/// screen with the pointer.
@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private static let windowSize = NSSize(width: SettingsMetrics.windowWidth, height: SettingsMetrics.windowHeight)
    /// Space kept free above and below the window on short screens.
    private static let screenMargin: CGFloat = 60

    private let navigation = SettingsNavigation()
    private let model = SettingsModel()
    private var window: NSWindow?
    private var clickMonitor: Any?

    func show(tab: SettingsTab? = nil) {
        if let tab { navigation.selectedTab = tab }
        let window = window ?? makeWindow()
        self.window = window

        if window.isMiniaturized {
            window.deminiaturize(nil)
        }
        let wasVisible = window.isVisible || window.isMiniaturized
        if !wasVisible {
            fitToScreen(window)
            center(window)
        }
        NSApp.unhide(nil)
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        // Since macOS 14, activation is cooperative and can land a moment late. Without this,
        // the window may stay behind the frontmost app until Settings is opened a second time.
        window.orderFrontRegardless()
        // Otherwise the first text field takes focus and selects its text, e.g. the model name.
        if !wasVisible { window.makeFirstResponder(nil) }
    }

    var visibleWindow: NSWindow? { window?.isVisible == true ? window : nil }

    // MARK: NSWindowDelegate

    /// Translator has no other windows, so when Settings closes, hand focus back to the app
    /// you were using instead of leaving Translator active with nothing on screen.
    func windowWillClose(_ notification: Notification) {
        Task { @MainActor in
            // Hiding the app would also hide the translator panel, if it's open.
            let panelIsOpen = NSApp.windows.contains { $0 is TranslatorPanel && $0.isVisible }
            if !panelIsOpen { NSApp.hide(nil) }
        }
    }

    // MARK: Window

    private func makeWindow() -> NSWindow {
        let hostingView = NSHostingView(rootView: SettingsRootView(navigation: navigation).environmentObject(model))
        hostingView.sizingOptions = []

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.windowSize),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Translator Settings" // used by Mission Control and VoiceOver
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        // An empty toolbar makes the title bar taller, so the window buttons line up with the
        // page title, as in System Settings.
        window.toolbar = NSToolbar()
        window.toolbarStyle = .unified
        window.titlebarSeparatorStyle = .none
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.contentView = hostingView
        window.delegate = self
        // The window has a fixed size, so the zoom button would just be greyed out.
        window.standardWindowButton(.zoomButton)?.isHidden = true
        installClickToEndEditing(in: window)
        return window
    }

    /// AppKit only moves focus when you click another control that accepts it, so clicking a
    /// row, a label, or empty space left the text field focused. Any click outside a text field
    /// now ends editing, as in System Settings. The click itself still goes through.
    private func installClickToEndEditing(in window: NSWindow) {
        clickMonitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak window] event in
            MainActor.assumeIsolated {
                guard let window, event.window === window,
                      window.firstResponder is NSText, // a field is being edited
                      let contentView = window.contentView
                else { return }
                let point = contentView.superview?.convert(event.locationInWindow, from: nil) ?? event.locationInWindow
                if !Self.isTextInput(contentView.hitTest(point)) {
                    window.makeFirstResponder(nil)
                }
            }
            return event
        }
    }

    /// Whether the clicked view is a text field or inside one, e.g. its field editor.
    private static func isTextInput(_ view: NSView?) -> Bool {
        var current = view
        while let candidate = current {
            if candidate is NSTextField || candidate is NSText { return true }
            current = candidate.superview
        }
        return false
    }

    /// Shortens the window on screens too small for the full height; the page then scrolls.
    private func fitToScreen(_ window: NSWindow) {
        guard let visible = NSScreen.underPointer?.visibleFrame else { return }
        let maxContentHeight = window.contentRect(forFrameRect: visible).height - Self.screenMargin
        let height = min(Self.windowSize.height, maxContentHeight)
        window.setContentSize(NSSize(width: Self.windowSize.width, height: height))
    }

    /// Centers the window on the screen with the pointer, slightly above the middle.
    private func center(_ window: NSWindow) {
        guard let visible = NSScreen.underPointer?.visibleFrame else {
            window.center()
            return
        }
        let size = window.frame.size
        window.setFrameOrigin(NSPoint(
            x: (visible.midX - size.width / 2).rounded(),
            y: (visible.midY - size.height / 2 + visible.height * 0.05).rounded()
        ))
    }
}
