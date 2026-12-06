#if DEBUG
import AppKit

/// Launch arguments for development, available in Debug builds only:
///
/// - `--demo ["text"]`: opens the panel with the given text instead of the selection.
/// - `--picker source|target`: with `--demo`, also opens that language dropdown.
/// - `--settings <tab>`: opens Settings at a tab (`general`, `languages`, `translation`, `speech`, `about`).
/// - `--appearance light|dark`: overrides the system appearance.
/// - `--snapshot <path.png>`: saves an image of the open panel or Settings window after 3 seconds, then quits.
///
/// In Xcode: Product → Scheme → Edit Scheme → Run → Arguments.
@MainActor
enum DebugLaunchOptions {
    private static let defaultDemoText = "Could you send me the report by Friday?"

    /// Returns `true` when a debug option took over the launch.
    static func apply(panel: PanelController, settings: SettingsWindowController) -> Bool {
        let arguments = LaunchArguments(CommandLine.arguments)
        var tookOver = false

        if let appearance = arguments.value(for: "--appearance") {
            NSApp.appearance = NSAppearance(named: appearance == "light" ? .aqua : .darkAqua)
        }

        if arguments.contains("--demo") {
            let text = arguments.value(for: "--demo") ?? defaultDemoText
            schedule(after: .milliseconds(300)) { panel.show(text: text) }
            tookOver = true

            if let side = arguments.value(for: "--picker") {
                schedule(after: .milliseconds(1_500)) {
                    panel.model.openLanguagePicker = side == "source" ? .source : .target
                }
            }
        }

        if arguments.contains("--settings") {
            let tab = arguments.value(for: "--settings").flatMap(SettingsTab.init(rawValue:)) ?? .general
            schedule(after: .milliseconds(300)) { settings.show(tab: tab) }
            tookOver = true
        }

        if let path = arguments.value(for: "--snapshot") {
            schedule(after: .seconds(3)) {
                let url = URL(fileURLWithPath: path)
                if let frameView = settings.visibleWindow?.contentView?.superview {
                    frameView.writePNG(to: url) // includes the title bar
                } else {
                    panel.contentView?.writePNG(to: url)
                }
                NSApp.terminate(nil)
            }
        }
        return tookOver
    }

    private static func schedule(after delay: Duration, _ action: @escaping @MainActor () -> Void) {
        Task {
            try? await Task.sleep(for: delay)
            action()
        }
    }
}

/// Command-line arguments in `--name [value]` form.
private struct LaunchArguments {
    private let arguments: [String]

    init(_ arguments: [String]) {
        self.arguments = arguments
    }

    func contains(_ name: String) -> Bool {
        arguments.contains(name)
    }

    /// The argument after `name`, unless it's another option.
    func value(for name: String) -> String? {
        guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
        let value = arguments[index + 1]
        return value.hasPrefix("--") ? nil : value
    }
}

private extension NSView {
    /// Renders the view to a PNG file at Retina resolution, whatever the current display.
    /// Window blur from behind the view isn't included.
    func writePNG(to url: URL, scale: CGFloat = 2) {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(bounds.width * scale),
            pixelsHigh: Int(bounds.height * scale),
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return }
        bitmap.size = bounds.size
        cacheDisplay(in: bounds, to: bitmap)
        try? bitmap.representation(using: .png, properties: [:])?.write(to: url)
    }
}
#endif
