import AppKit

extension NSScreen {
    /// The screen under the mouse pointer, falling back to the main screen.
    static var underPointer: NSScreen? {
        let location = NSEvent.mouseLocation
        return screens.first { NSMouseInRect(location, $0.frame, false) } ?? main
    }
}
