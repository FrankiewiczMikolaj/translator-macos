#!/usr/bin/env swift
//
// Renders the app icon: a white speech bubble on a purple-to-blue gradient, drawn on the
// macOS icon grid (an 824 pt tile on a 1024 pt canvas).
//
// Usage: scripts/render-app-icon.swift <output.png>
//
// To update the icon, render it, then resize it into the asset catalog:
//   for s in 16 32 64 128 256 512 1024; do
//     sips -z $s $s icon.png --out Translator/Resources/Assets.xcassets/AppIcon.appiconset/icon_$s.png
//   done
import AppKit

guard CommandLine.arguments.count == 2 else {
    print("Usage: scripts/render-app-icon.swift <output.png>")
    exit(64)
}
let output = CommandLine.arguments[1]
let canvas: CGFloat = 1024
let tileSize: CGFloat = 824
let tile = NSRect(x: (canvas - tileSize) / 2, y: (canvas - tileSize) / 2, width: tileSize, height: tileSize)
let radius: CGFloat = 185

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(canvas), pixelsHigh: Int(canvas),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: canvas, height: canvas)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let shape = NSBezierPath(roundedRect: tile, xRadius: radius, yRadius: radius)

// Drop shadow under the tile, as on the macOS icon grid.
NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
shadow.shadowOffset = NSSize(width: 0, height: -10)
shadow.shadowBlurRadius = 20
shadow.set()
NSColor.black.setFill()
shape.fill()
NSGraphicsContext.restoreGraphicsState()

let gradient = NSGradient(colors: [
    NSColor(srgbRed: 0.42, green: 0.30, blue: 0.85, alpha: 1),
    NSColor(srgbRed: 0.16, green: 0.30, blue: 0.80, alpha: 1),
])!
gradient.draw(in: shape, angle: -45)

// Soft top highlight for depth.
let highlight = NSGradient(colors: [NSColor.white.withAlphaComponent(0.18), NSColor.white.withAlphaComponent(0)])!
highlight.draw(in: shape, angle: -90)

let config = NSImage.SymbolConfiguration(pointSize: tileSize * 0.46, weight: .medium)
let template = NSImage(systemSymbolName: "character.bubble.fill", accessibilityDescription: nil)!
    .withSymbolConfiguration(config)!
// Tint in monochrome, keeping the letters cut out of the bubble.
let symbol = NSImage(size: template.size, flipped: false) { rect in
    template.draw(in: rect)
    NSColor.white.set()
    rect.fill(using: .sourceAtop)
    return true
}
let symbolSize = symbol.size
let symbolRect = NSRect(x: tile.midX - symbolSize.width / 2, y: tile.midY - symbolSize.height / 2 - tileSize * 0.01,
                        width: symbolSize.width, height: symbolSize.height)
NSGraphicsContext.saveGraphicsState()
let symbolShadow = NSShadow()
symbolShadow.shadowColor = NSColor.black.withAlphaComponent(0.18)
symbolShadow.shadowOffset = NSSize(width: 0, height: -tileSize * 0.012)
symbolShadow.shadowBlurRadius = tileSize * 0.03
symbolShadow.set()
symbol.draw(in: symbolRect)
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: output))
