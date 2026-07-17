#!/usr/bin/env swift
// Regenerates Resources/AppIcon.icns from scratch (macOS-style rounded-square icon,
// orange clock face matching the docs/index.html nav logo).
// Usage: swift scripts/generate_icon.swift

import AppKit

let canvasSize: CGFloat = 1024
let scriptURL = URL(fileURLWithPath: #filePath)
let repoRoot = scriptURL.deletingLastPathComponent().deletingLastPathComponent()
let resourcesDir = repoRoot.appendingPathComponent("Resources")
let iconsetDir = resourcesDir.appendingPathComponent("AppIcon.iconset")

try? FileManager.default.removeItem(at: iconsetDir)
try FileManager.default.createDirectory(at: iconsetDir, withIntermediateDirectories: true)

func drawIcon() -> NSImage {
    let image = NSImage(size: NSSize(width: canvasSize, height: canvasSize))
    image.lockFocus()
    let ctx = NSGraphicsContext.current!.cgContext

    let rect = CGRect(x: 0, y: 0, width: canvasSize, height: canvasSize)
    let cornerRadius = canvasSize * 0.224
    let bgPath = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)

    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.992, green: 0.729, blue: 0.451, alpha: 1), // #fdba74
        NSColor(calibratedRed: 0.961, green: 0.651, blue: 0.137, alpha: 1), // #f5a623
    ])
    ctx.saveGState()
    bgPath.addClip()
    gradient?.draw(in: bgPath, angle: -90)
    ctx.restoreGState()

    let center = CGPoint(x: canvasSize / 2, y: canvasSize / 2)
    let faceRadius = canvasSize * 0.32

    // clock face
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -canvasSize * 0.02), blur: canvasSize * 0.03,
                  color: NSColor.black.withAlphaComponent(0.25).cgColor)
    ctx.setFillColor(NSColor.white.cgColor)
    ctx.fillEllipse(in: CGRect(x: center.x - faceRadius, y: center.y - faceRadius,
                                width: faceRadius * 2, height: faceRadius * 2))
    ctx.restoreGState()

    // tick marks
    let tickColor = NSColor(calibratedRed: 0.961, green: 0.651, blue: 0.137, alpha: 1)
    ctx.setStrokeColor(tickColor.cgColor)
    ctx.setLineCap(.round)
    for i in 0..<12 {
        let angle = CGFloat(i) / 12 * 2 * .pi
        let outer = CGPoint(x: center.x + cos(angle) * faceRadius * 0.9,
                             y: center.y + sin(angle) * faceRadius * 0.9)
        let inner = CGPoint(x: center.x + cos(angle) * faceRadius * 0.78,
                             y: center.y + sin(angle) * faceRadius * 0.78)
        ctx.setLineWidth(canvasSize * 0.012)
        ctx.move(to: outer)
        ctx.addLine(to: inner)
        ctx.strokePath()
    }

    // hour hand (up, dark)
    ctx.setStrokeColor(NSColor(calibratedRed: 0.2, green: 0.16, blue: 0.1, alpha: 1).cgColor)
    ctx.setLineWidth(canvasSize * 0.032)
    ctx.setLineCap(.round)
    ctx.move(to: center)
    ctx.addLine(to: CGPoint(x: center.x, y: center.y + faceRadius * 0.62))
    ctx.strokePath()

    // minute hand (diagonal, orange)
    ctx.setStrokeColor(NSColor(calibratedRed: 0.984, green: 0.573, blue: 0.235, alpha: 1).cgColor)
    ctx.setLineWidth(canvasSize * 0.032)
    ctx.move(to: center)
    ctx.addLine(to: CGPoint(x: center.x + faceRadius * 0.5, y: center.y + faceRadius * 0.36))
    ctx.strokePath()

    // center dot
    ctx.setFillColor(NSColor(calibratedRed: 0.2, green: 0.16, blue: 0.1, alpha: 1).cgColor)
    let dotRadius = canvasSize * 0.022
    ctx.fillEllipse(in: CGRect(x: center.x - dotRadius, y: center.y - dotRadius,
                                width: dotRadius * 2, height: dotRadius * 2))

    image.unlockFocus()
    return image
}

func pngData(from image: NSImage, size: CGFloat) -> Data {
    let resized = NSImage(size: NSSize(width: size, height: size))
    resized.lockFocus()
    image.draw(in: NSRect(x: 0, y: 0, width: size, height: size),
               from: NSRect(x: 0, y: 0, width: image.size.width, height: image.size.height),
               operation: .copy, fraction: 1.0)
    resized.unlockFocus()

    let rep = NSBitmapImageRep(data: resized.tiffRepresentation!)!
    return rep.representation(using: .png, properties: [:])!
}

let master = drawIcon()

let sizes: [(name: String, points: CGFloat, scale: CGFloat)] = [
    ("icon_16x16", 16, 1), ("icon_16x16@2x", 16, 2),
    ("icon_32x32", 32, 1), ("icon_32x32@2x", 32, 2),
    ("icon_128x128", 128, 1), ("icon_128x128@2x", 128, 2),
    ("icon_256x256", 256, 1), ("icon_256x256@2x", 256, 2),
    ("icon_512x512", 512, 1), ("icon_512x512@2x", 512, 2),
]

for entry in sizes {
    let pixelSize = entry.points * entry.scale
    let data = pngData(from: master, size: pixelSize)
    let url = iconsetDir.appendingPathComponent("\(entry.name).png")
    try data.write(to: url)
}

print("Wrote iconset to \(iconsetDir.path)")
