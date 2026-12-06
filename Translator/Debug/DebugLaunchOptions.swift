#if DEBUG
import AppKit
import SwiftUI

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
    /// The corner radius macOS 26 draws on standard windows.
    private static let windowCornerRadius: CGFloat = 16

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
                    // Includes the title bar, with the window's rounded corners.
                    frameView.writePNG(to: url, cornerRadius: windowCornerRadius)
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
    /// Renders the view to a PNG file at Retina resolution, whatever the current display,
    /// optionally clipped to rounded corners. Window blur from behind the view isn't included.
    func writePNG(to url: URL, scale: CGFloat = 2, cornerRadius: CGFloat = 0) {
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

        let output = cornerRadius > 0 ? bitmap.clipped(cornerRadius: cornerRadius * scale) : bitmap
        try? output.representation(using: .png, properties: [:])?.write(to: url)
    }
}

private extension NSBitmapImageRep {
    /// A copy with transparent corners, using the same continuous curve as window corners.
    func clipped(cornerRadius: CGFloat) -> NSBitmapImageRep {
        let rect = CGRect(x: 0, y: 0, width: pixelsWide, height: pixelsHigh)
        guard
            let image = cgImage,
            let context = CGContext(
                data: nil,
                width: pixelsWide,
                height: pixelsHigh,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        else { return self }

        context.addPath(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).path(in: rect).cgPath)
        context.clip()
        context.draw(image, in: rect)
        guard let clipped = context.makeImage() else { return self }
        let result = NSBitmapImageRep(cgImage: clipped)
        result.size = size
        return result
    }
}
#endif
