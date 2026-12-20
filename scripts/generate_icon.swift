#!/usr/bin/env swift
import Foundation
import AppKit
import CoreGraphics

// Frame v2.0 — Apple HIG "Frosted Ceramic Light" macOS App Icon Generator
// Usage: generate_icon.swift <output.icns> [optional_preview.png]
let args = CommandLine.arguments
guard args.count >= 2 else {
    fputs("Usage: generate_icon.swift <output.icns> [preview.png]\n", stderr)
    exit(1)
}

let outputICNS = args[1]
let previewPNGPath: String? = args.count >= 3 ? args[2] : nil

let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("FrameIcon_\(UUID().uuidString)")
let iconsetDir = tempDir.appendingPathComponent("AppIcon.iconset")
try FileManager.default.createDirectory(at: iconsetDir, withIntermediateDirectories: true)

/// Authentic macOS continuous-curve icon squircle (matches Finder, Safari, Notes in the Dock)
func makeMacOSIconPath(in rect: CGRect) -> CGPath {
    // True Apple macOS icon silhouette: rounded rect with 22.37% corner radius and smooth continuous corners
    let r = rect.width * 0.2237
    let bezier = NSBezierPath(roundedRect: rect, xRadius: r, yRadius: r)
    let path = CGMutablePath()
    var pts = [NSPoint](repeating: .zero, count: 3)
    for i in 0..<bezier.elementCount {
        let kind = bezier.element(at: i, associatedPoints: &pts)
        switch kind {
        case .moveTo: path.move(to: pts[0])
        case .lineTo: path.addLine(to: pts[0])
        case .curveTo, .cubicCurveTo: path.addCurve(to: pts[2], control1: pts[0], control2: pts[1])
        case .quadraticCurveTo: path.addQuadCurve(to: pts[1], control: pts[0])
        case .closePath: path.closeSubpath()
        @unknown default: break
        }
    }
    return path
}

func renderFrameIcon(size px: Int) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px,
        pixelsHigh: px,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: px, height: px)

    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high

    let s = CGFloat(px)
    let space = CGColorSpaceCreateDeviceRGB()

    // Apple HIG macOS icon grid: 824/1024 active canvas
    let inset = s * 0.0976
    let rect = CGRect(x: inset, y: inset, width: s - inset * 2.0, height: s - inset * 2.0)
    let squircle = makeMacOSIconPath(in: rect)

    // 1. Soft studio Dock drop shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -s * 0.015),
        blur: s * 0.032,
        color: NSColor(calibratedRed: 0.04, green: 0.06, blue: 0.12, alpha: 0.22).cgColor
    )
    ctx.addPath(squircle)
    ctx.setFillColor(NSColor(calibratedRed: 0.96, green: 0.97, blue: 0.985, alpha: 1.0).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // 2. Frosted Ceramic Light surface clipped inside squircle
    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    let ceramicGrad = CGGradient(
        colorsSpace: space,
        colors: [
            NSColor(calibratedRed: 1.00, green: 1.00, blue: 1.00, alpha: 1.0).cgColor,
            NSColor(calibratedRed: 0.972, green: 0.977, blue: 0.988, alpha: 1.0).cgColor,
            NSColor(calibratedRed: 0.905, green: 0.918, blue: 0.945, alpha: 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )!
    ctx.drawLinearGradient(
        ceramicGrad,
        start: CGPoint(x: rect.midX, y: rect.maxY),
        end: CGPoint(x: rect.midX, y: rect.minY),
        options: []
    )

    // Subtle upper daylight highlight
    let sheenGrad = CGGradient(
        colorsSpace: space,
        colors: [
            NSColor.white.withAlphaComponent(0.9).cgColor,
            NSColor.white.withAlphaComponent(0.0).cgColor
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawRadialGradient(
        sheenGrad,
        startCenter: CGPoint(x: rect.minX + rect.width * 0.30, y: rect.maxY - rect.height * 0.14),
        startRadius: 0,
        endCenter: CGPoint(x: rect.minX + rect.width * 0.30, y: rect.maxY - rect.height * 0.14),
        endRadius: rect.width * 0.60,
        options: []
    )

    // 3. Centerpiece Sculpted Mark: Precision-Sliced Anodized Cinema Frame + Luminous Trim Blade
    let markW = rect.width * 0.615
    let markH = rect.height * 0.465
    let markRect = CGRect(
        x: rect.midX - markW / 2.0,
        y: rect.midY - markH / 2.0,
        width: markW,
        height: markH
    )
    let markCorner = markH * 0.255
    let strokeThick = markH * 0.168
    let innerRect = markRect.insetBy(dx: strokeThick, dy: strokeThick)
    let innerCorner = max(2.0, markCorner - strokeThick * 0.56)

    // Precision cut kerf location at 71% across the frame
    let bladeX = markRect.minX + markRect.width * 0.715
    let kerfHalf = s * 0.024

    // Subtle cool recessed glass bed inside the frame aperture
    let innerFramePath = CGPath(roundedRect: innerRect, cornerWidth: innerCorner, cornerHeight: innerCorner, transform: nil)
    ctx.saveGState()
    ctx.addPath(innerFramePath)
    ctx.clip()
    let cavityGrad = CGGradient(
        colorsSpace: space,
        colors: [
            NSColor(calibratedRed: 0.88, green: 0.915, blue: 0.965, alpha: 0.45).cgColor,
            NSColor(calibratedRed: 0.97, green: 0.98, blue: 0.995, alpha: 0.80).cgColor
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        cavityGrad,
        start: CGPoint(x: innerRect.midX, y: innerRect.maxY),
        end: CGPoint(x: innerRect.midX, y: innerRect.minY),
        options: []
    )
    ctx.restoreGState()

    // Helper to draw either the left or right physically sliced half of the anodized obsidian frame
    let outerFramePath = CGPath(roundedRect: markRect, cornerWidth: markCorner, cornerHeight: markCorner, transform: nil)
    let fullRing = CGMutablePath()
    fullRing.addPath(outerFramePath)
    fullRing.addPath(innerFramePath)

    func drawSlicedHalf(clipRect: CGRect, isDetachedRight: Bool) {
        ctx.saveGState()
        // Clip cleanly so the physical kerf gap is genuinely transparent with realistic separate shadows!
        ctx.clip(to: clipRect)

        // Cast physical shadow onto the porcelain ceramic base
        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: 0, height: -s * 0.015),
            blur: s * 0.026,
            color: NSColor(calibratedRed: 0.06, green: 0.09, blue: 0.16, alpha: isDetachedRight ? 0.16 : 0.22).cgColor
        )
        ctx.addPath(fullRing)
        ctx.setFillColor(NSColor(calibratedRed: 0.10, green: 0.11, blue: 0.15, alpha: 1.0).cgColor)
        ctx.fillPath(using: .evenOdd)
        ctx.restoreGState()

        // Fill ring with brushed anodized graphite / titanium sheen
        ctx.saveGState()
        ctx.addPath(fullRing)
        ctx.clip(using: .evenOdd)

        let topColor = isDetachedRight
            ? NSColor(calibratedRed: 0.34, green: 0.36, blue: 0.42, alpha: 1.0).cgColor
            : NSColor(calibratedRed: 0.23, green: 0.25, blue: 0.30, alpha: 1.0).cgColor
        let midColor = isDetachedRight
            ? NSColor(calibratedRed: 0.22, green: 0.24, blue: 0.29, alpha: 1.0).cgColor
            : NSColor(calibratedRed: 0.11, green: 0.12, blue: 0.16, alpha: 1.0).cgColor
        let botColor = isDetachedRight
            ? NSColor(calibratedRed: 0.15, green: 0.17, blue: 0.21, alpha: 1.0).cgColor
            : NSColor(calibratedRed: 0.06, green: 0.07, blue: 0.10, alpha: 1.0).cgColor

        let ringGrad = CGGradient(
            colorsSpace: space,
            colors: [topColor, midColor, botColor] as CFArray,
            locations: [0.0, 0.5, 1.0]
        )!
        ctx.drawLinearGradient(
            ringGrad,
            start: CGPoint(x: markRect.midX, y: markRect.maxY),
            end: CGPoint(x: markRect.midX, y: markRect.minY),
            options: []
        )

        // Delicate top metallic specular highlight
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.28).cgColor)
        ctx.setLineWidth(max(1.0, s * 0.005))
        ctx.addPath(outerFramePath)
        ctx.strokePath()
        ctx.restoreGState()

        ctx.restoreGState()
    }

    // Draw primary left frame (deep obsidian) & trimmed right end-cap (subtle graphite titanium)
    let leftClip = CGRect(x: rect.minX, y: rect.minY, width: (bladeX - kerfHalf) - rect.minX, height: rect.height)
    let rightClip = CGRect(x: bladeX + kerfHalf, y: rect.minY, width: rect.maxX - (bladeX + kerfHalf), height: rect.height)
    drawSlicedHalf(clipRect: leftClip, isDetachedRight: false)
    drawSlicedHalf(clipRect: rightClip, isDetachedRight: true)

    // 4. Minimalist Play Triangle optically centered inside the primary left aperture!
    let leftApertureMinX = innerRect.minX
    let leftApertureMaxX = bladeX - kerfHalf
    let apertureCenterX = (leftApertureMinX + leftApertureMaxX) / 2.0
    let apertureCenterY = innerRect.midY

    let triH = innerRect.height * 0.47
    let triW = triH * 0.84
    let triRadius = max(1.2, triH * 0.15)

    // Optical +4% rightward offset for visual triangle balance
    let tx = apertureCenterX + triW * 0.04
    let p1 = CGPoint(x: tx - triW * 0.45, y: apertureCenterY + triH * 0.50)
    let p2 = CGPoint(x: tx + triW * 0.55, y: apertureCenterY)
    let p3 = CGPoint(x: tx - triW * 0.45, y: apertureCenterY - triH * 0.50)

    let playPath = CGMutablePath()
    playPath.move(to: CGPoint(x: (p3.x + p1.x) / 2, y: (p3.y + p1.y) / 2))
    playPath.addArc(tangent1End: p1, tangent2End: p2, radius: triRadius)
    playPath.addArc(tangent1End: p2, tangent2End: p3, radius: triRadius)
    playPath.addArc(tangent1End: p3, tangent2End: p1, radius: triRadius)
    playPath.closeSubpath()

    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -s * 0.007),
        blur: s * 0.015,
        color: NSColor(calibratedRed: 0.06, green: 0.09, blue: 0.18, alpha: 0.16).cgColor
    )
    ctx.addPath(playPath)
    ctx.clip()
    let playGrad = CGGradient(
        colorsSpace: space,
        colors: [
            NSColor(calibratedRed: 0.21, green: 0.23, blue: 0.29, alpha: 1.0).cgColor,
            NSColor(calibratedRed: 0.08, green: 0.09, blue: 0.13, alpha: 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        playGrad,
        start: CGPoint(x: tx, y: apertureCenterY + triH / 2),
        end: CGPoint(x: tx, y: apertureCenterY - triH / 2),
        options: []
    )
    ctx.restoreGState()

    // 5. Sculpted Liquid-Glass Apple Blue Precision Trim Blade gliding through the physical kerf
    let bladeW = max(1.6, s * 0.025)
    let bladeH = markH * 1.24
    let bladeRect = CGRect(
        x: bladeX - bladeW / 2.0,
        y: rect.midY - bladeH / 2.0,
        width: bladeW,
        height: bladeH
    )
    let bladePath = CGPath(roundedRect: bladeRect, cornerWidth: bladeW / 2.0, cornerHeight: bladeW / 2.0, transform: nil)

    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -s * 0.009),
        blur: s * 0.022,
        color: NSColor(calibratedRed: 0.04, green: 0.48, blue: 1.0, alpha: 0.38).cgColor
    )
    ctx.addPath(bladePath)
    ctx.clip()
    let bladeGrad = CGGradient(
        colorsSpace: space,
        colors: [
            NSColor(calibratedRed: 0.30, green: 0.78, blue: 1.0, alpha: 1.0).cgColor,
            NSColor(calibratedRed: 0.04, green: 0.52, blue: 1.0, alpha: 1.0).cgColor,
            NSColor(calibratedRed: 0.00, green: 0.38, blue: 0.92, alpha: 1.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!
    ctx.drawLinearGradient(
        bladeGrad,
        start: CGPoint(x: bladeRect.midX, y: bladeRect.maxY),
        end: CGPoint(x: bladeRect.midX, y: bladeRect.minY),
        options: []
    )
    ctx.restoreGState()

    // Delicate inner glass specular catchlight along the blade
    let glintRect = CGRect(
        x: bladeRect.minX + bladeW * 0.20,
        y: bladeRect.minY + bladeW * 0.55,
        width: max(0.8, bladeW * 0.22),
        height: bladeRect.height - bladeW * 1.1
    )
    ctx.addPath(CGPath(roundedRect: glintRect, cornerWidth: glintRect.width / 2, cornerHeight: glintRect.width / 2, transform: nil))
    ctx.setFillColor(NSColor.white.withAlphaComponent(0.45).cgColor)
    ctx.fillPath()

    // 6. Satin ceramic inner rim highlight
    ctx.addPath(squircle)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.92).cgColor)
    ctx.setLineWidth(max(1.0, s * 0.006))
    ctx.strokePath()

    ctx.restoreGState()

    // Ultra-fine defining outer hairline for light wallpapers
    ctx.addPath(squircle)
    ctx.setStrokeColor(NSColor(calibratedRed: 0.05, green: 0.08, blue: 0.16, alpha: 0.085).cgColor)
    ctx.setLineWidth(max(0.75, s * 0.0024))
    ctx.strokePath()

    NSGraphicsContext.restoreGraphicsState()
    return rep
}

let entries: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (filename, size) in entries {
    let rep = renderFrameIcon(size: size)
    guard let png = rep.representation(using: .png, properties: [:]) else {
        fputs("Failed PNG export for \(filename)\n", stderr)
        exit(1)
    }
    try png.write(to: iconsetDir.appendingPathComponent(filename))
    if size == 512, let previewPNGPath, filename == "icon_512x512.png" {
        try png.write(to: URL(fileURLWithPath: previewPNGPath))
    }
}

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconsetDir.path, "-o", outputICNS]
try iconutil.run()
iconutil.waitUntilExit()

try? FileManager.default.removeItem(at: tempDir)

if iconutil.terminationStatus != 0 {
    fputs("iconutil failed with code \(iconutil.terminationStatus)\n", stderr)
    exit(iconutil.terminationStatus)
}

print("Generated Frame icon at \(outputICNS)")
