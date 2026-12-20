#!/usr/bin/env swift
import Foundation
import AppKit
import CoreGraphics
import CoreText

// Frame v2.2 — Apple Keynote Brand & Screenshot Studio Asset Generator
//
// Usage:
//   swift scripts/generate_assets.swift brand <assets_dir>
//   swift scripts/generate_assets.swift frame <input.png> <output.png> [--theme light|dark] [--width 1600] [--height 1080] [--radius 28]
//   swift scripts/generate_assets.swift side-by-side <left.png> <right.png> <output.png> [--theme light|dark] [--width 1600] [--height 1040]

// MARK: - Continuous macOS Squircle Path

func makeSquirclePath(in rect: CGRect, cornerFraction: CGFloat = 0.2237) -> CGPath {
    let r = min(rect.width, rect.height) * cornerFraction
    return makeContinuousRoundedRect(in: rect, radius: r)
}

func makeContinuousRoundedRect(in rect: CGRect, radius: CGFloat) -> CGPath {
    let r = min(radius, min(rect.width, rect.height) / 2.0)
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

// MARK: - Frosted Ceramic Light Frame Icon (Vector-Native)

/// Draws the Frosted Ceramic Light Frame squircle directly into `squircleRect` (in Y-up CGContext coordinates).
func drawFrostedCeramicIcon(in ctx: CGContext, squircleRect rect: CGRect, withStudioShadow: Bool = true) {
    let s = rect.width / 0.8048 // Equivalent full 1024-grid scale
    let space = CGColorSpaceCreateDeviceRGB()
    let squircle = makeSquirclePath(in: rect)

    if withStudioShadow {
        // Broad luminous studio ambient shadow
        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: 0, height: -s * 0.036),
            blur: s * 0.085,
            color: NSColor(calibratedRed: 0.05, green: 0.08, blue: 0.16, alpha: 0.15).cgColor
        )
        ctx.addPath(squircle)
        ctx.setFillColor(NSColor(calibratedRed: 0.96, green: 0.97, blue: 0.985, alpha: 1.0).cgColor)
        ctx.fillPath()
        ctx.restoreGState()

        // Tight tactile contact shadow
        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: 0, height: -s * 0.012),
            blur: s * 0.024,
            color: NSColor(calibratedRed: 0.04, green: 0.06, blue: 0.14, alpha: 0.16).cgColor
        )
        ctx.addPath(squircle)
        ctx.setFillColor(NSColor(calibratedRed: 0.96, green: 0.97, blue: 0.985, alpha: 1.0).cgColor)
        ctx.fillPath()
        ctx.restoreGState()
    }

    // 1. Frosted Ceramic Light surface clipped inside squircle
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

    // Subtle upper daylight sheen
    let sheenGrad = CGGradient(
        colorsSpace: space,
        colors: [
            NSColor.white.withAlphaComponent(0.92).cgColor,
            NSColor.white.withAlphaComponent(0.0).cgColor
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawRadialGradient(
        sheenGrad,
        startCenter: CGPoint(x: rect.minX + rect.width * 0.30, y: rect.maxY - rect.height * 0.14),
        startRadius: 0,
        endCenter: CGPoint(x: rect.minX + rect.width * 0.30, y: rect.maxY - rect.height * 0.14),
        endRadius: rect.width * 0.62,
        options: []
    )

    // 2. Sculpted Cinema Frame + Physical Kerf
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

    let bladeX = markRect.minX + markRect.width * 0.715
    let kerfHalf = s * 0.024

    // Cool recessed glass bed inside aperture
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

    let outerFramePath = CGPath(roundedRect: markRect, cornerWidth: markCorner, cornerHeight: markCorner, transform: nil)
    let fullRing = CGMutablePath()
    fullRing.addPath(outerFramePath)
    fullRing.addPath(innerFramePath)

    func drawSlicedHalf(clipRect: CGRect, isDetachedRight: Bool) {
        ctx.saveGState()
        ctx.clip(to: clipRect)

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

        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.28).cgColor)
        ctx.setLineWidth(max(1.0, s * 0.005))
        ctx.addPath(outerFramePath)
        ctx.strokePath()
        ctx.restoreGState()

        ctx.restoreGState()
    }

    let leftClip = CGRect(x: rect.minX, y: rect.minY, width: (bladeX - kerfHalf) - rect.minX, height: rect.height)
    let rightClip = CGRect(x: bladeX + kerfHalf, y: rect.minY, width: rect.maxX - (bladeX + kerfHalf), height: rect.height)
    drawSlicedHalf(clipRect: leftClip, isDetachedRight: false)
    drawSlicedHalf(clipRect: rightClip, isDetachedRight: true)

    // 3. Minimalist Play Triangle
    let leftApertureMinX = innerRect.minX
    let leftApertureMaxX = bladeX - kerfHalf
    let apertureCenterX = (leftApertureMinX + leftApertureMaxX) / 2.0
    let apertureCenterY = innerRect.midY

    let triH = innerRect.height * 0.47
    let triW = triH * 0.84
    let triRadius = max(1.2, triH * 0.15)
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

    // 4. Luminous Apple Blue Precision Trim Blade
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

    let glintRect = CGRect(
        x: bladeRect.minX + bladeW * 0.20,
        y: bladeRect.minY + bladeW * 0.55,
        width: max(0.8, bladeW * 0.22),
        height: bladeRect.height - bladeW * 1.1
    )
    ctx.addPath(CGPath(roundedRect: glintRect, cornerWidth: glintRect.width / 2, cornerHeight: glintRect.width / 2, transform: nil))
    ctx.setFillColor(NSColor.white.withAlphaComponent(0.45).cgColor)
    ctx.fillPath()

    // Satin ceramic inner rim highlight
    ctx.addPath(squircle)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.92).cgColor)
    ctx.setLineWidth(max(1.0, s * 0.006))
    ctx.strokePath()

    ctx.restoreGState()

    // Ultra-fine defining outer hairline
    ctx.addPath(squircle)
    ctx.setStrokeColor(NSColor(calibratedRed: 0.05, green: 0.08, blue: 0.16, alpha: 0.095).cgColor)
    ctx.setLineWidth(max(0.75, s * 0.0028))
    ctx.strokePath()
}

// MARK: - Bitmap Canvas Helpers

func makeBitmap(width: Int, height: Int) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: width,
        pixelsHigh: height,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: width, height: height)
    return rep
}

func savePNG(_ rep: NSBitmapImageRep, to path: String) throws {
    let url = URL(fileURLWithPath: path)
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    guard let data = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "FrameAssets", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
    }
    try data.write(to: url)
}

// MARK: - Studio Backdrops

enum StudioTheme: String {
    case light
    case dark
}

func drawStudioBackdrop(in ctx: CGContext, size: CGSize, theme: StudioTheme, auraCenterYRatio: CGFloat = 0.64) {
    let space = CGColorSpaceCreateDeviceRGB()
    let rect = CGRect(origin: .zero, size: size)

    switch theme {
    case .light:
        // Luminous Frosted Silver-Pearl Studio Sweep (sculpted contrast for Frosted Ceramic Light)
        let baseGrad = CGGradient(
            colorsSpace: space,
            colors: [
                NSColor(calibratedRed: 0.952, green: 0.962, blue: 0.980, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.916, green: 0.931, blue: 0.958, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.864, green: 0.886, blue: 0.924, alpha: 1.0).cgColor
            ] as CFArray,
            locations: [0.0, 0.54, 1.0]
        )!
        ctx.drawLinearGradient(
            baseGrad,
            start: CGPoint(x: rect.midX, y: rect.maxY),
            end: CGPoint(x: rect.midX, y: rect.minY),
            options: []
        )

        // Controlled overhead architectural softbox illumination (keeps satin ceramic rim popping)
        let softboxGrad = CGGradient(
            colorsSpace: space,
            colors: [
                NSColor(calibratedRed: 0.992, green: 0.995, blue: 1.0, alpha: 0.72).cgColor,
                NSColor(calibratedRed: 0.992, green: 0.995, blue: 1.0, alpha: 0.24).cgColor,
                NSColor(calibratedRed: 1.0, green: 1.0, blue: 1.0, alpha: 0.0).cgColor
            ] as CFArray,
            locations: [0.0, 0.48, 1.0]
        )!
        let lightCenter = CGPoint(x: size.width * 0.50, y: size.height * 0.82)
        ctx.drawRadialGradient(
            softboxGrad,
            startCenter: lightCenter,
            startRadius: 0,
            endCenter: lightCenter,
            endRadius: size.width * 0.54,
            options: []
        )

        // Whisper-delicate Apple Blue Liquid Glass optical refraction halo behind focal subject
        let blueAura = CGGradient(
            colorsSpace: space,
            colors: [
                NSColor(calibratedRed: 0.04, green: 0.52, blue: 1.0, alpha: 0.13).cgColor,
                NSColor(calibratedRed: 0.30, green: 0.78, blue: 1.0, alpha: 0.05).cgColor,
                NSColor(calibratedRed: 0.30, green: 0.78, blue: 1.0, alpha: 0.0).cgColor
            ] as CFArray,
            locations: [0.0, 0.48, 1.0]
        )!
        let auraPoint = CGPoint(x: size.width * 0.522, y: size.height * auraCenterYRatio)
        ctx.drawRadialGradient(
            blueAura,
            startCenter: auraPoint,
            startRadius: 0,
            endCenter: auraPoint,
            endRadius: size.height * 0.50,
            options: []
        )

        // Ultra-subtle architectural edge hairline for gallery-print crispness on GitHub light & dark
        let edgeInsetRect = rect.insetBy(dx: 0.5, dy: 0.5)
        ctx.setStrokeColor(NSColor(calibratedRed: 0.07, green: 0.11, blue: 0.20, alpha: 0.095).cgColor)
        ctx.setLineWidth(1.0)
        ctx.stroke(edgeInsetRect)

        // Top 1px daylight specular edge
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.70).cgColor)
        ctx.setLineWidth(1.0)
        ctx.move(to: CGPoint(x: 1, y: size.height - 1.5))
        ctx.addLine(to: CGPoint(x: size.width - 1, y: size.height - 1.5))
        ctx.strokePath()

    case .dark:
        // Anodized Obsidian Studio Surface (Apple Pro Display dark stage)
        let baseGrad = CGGradient(
            colorsSpace: space,
            colors: [
                NSColor(calibratedRed: 0.082, green: 0.094, blue: 0.125, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.055, green: 0.064, blue: 0.088, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.038, green: 0.044, blue: 0.062, alpha: 1.0).cgColor
            ] as CFArray,
            locations: [0.0, 0.55, 1.0]
        )!
        ctx.drawLinearGradient(
            baseGrad,
            start: CGPoint(x: rect.midX, y: rect.maxY),
            end: CGPoint(x: rect.midX, y: rect.minY),
            options: []
        )

        // Cool zenith studio ambient light
        let topGlow = CGGradient(
            colorsSpace: space,
            colors: [
                NSColor(calibratedRed: 0.14, green: 0.42, blue: 0.88, alpha: 0.18).cgColor,
                NSColor(calibratedRed: 0.10, green: 0.22, blue: 0.45, alpha: 0.06).cgColor,
                NSColor(calibratedRed: 0.0, green: 0.0, blue: 0.0, alpha: 0.0).cgColor
            ] as CFArray,
            locations: [0.0, 0.50, 1.0]
        )!
        let topPoint = CGPoint(x: size.width * 0.50, y: size.height * 0.86)
        ctx.drawRadialGradient(
            topGlow,
            startCenter: topPoint,
            startRadius: 0,
            endCenter: topPoint,
            endRadius: size.width * 0.55,
            options: []
        )

        // Subtle cool silver rim
        let edgeInsetRect = rect.insetBy(dx: 0.5, dy: 0.5)
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.09).cgColor)
        ctx.setLineWidth(1.0)
        ctx.stroke(edgeInsetRect)
    }
}

// MARK: - SF Symbol + Liquid Glass Pill Rendering

struct FeaturePill {
    let symbol: String
    let label: String
}

func renderTintedSymbol(name: String, pointSize: CGFloat, weight: NSFont.Weight, color: NSColor) -> NSImage? {
    guard let base = NSImage(systemSymbolName: name, accessibilityDescription: nil) else { return nil }
    let config = NSImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
    guard let configured = base.withSymbolConfiguration(config) else { return nil }

    let sz = configured.size
    let out = NSImage(size: sz)
    out.lockFocus()
    let rect = NSRect(origin: .zero, size: sz)
    configured.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1.0)
    color.set()
    rect.fill(using: .sourceAtop)
    out.unlockFocus()
    return out
}

func drawLiquidGlassPillRow(
    in ctx: CGContext,
    pills: [FeaturePill],
    centerX: CGFloat,
    centerY: CGFloat,
    pillHeight: CGFloat,
    fontSize: CGFloat,
    symbolSize: CGFloat,
    horizontalPad: CGFloat,
    spacing: CGFloat
) {
    let space = CGColorSpaceCreateDeviceRGB()
    let textColor = NSColor(calibratedRed: 0.115, green: 0.135, blue: 0.180, alpha: 1.0)
    let symbolColor = NSColor(calibratedRed: 0.02, green: 0.48, blue: 1.0, alpha: 1.0)
    let font = NSFont.systemFont(ofSize: fontSize, weight: .medium)
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: textColor,
        .kern: -0.18
    ]

    struct MeasuredPill {
        let pill: FeaturePill
        let symbolImg: NSImage?
        let textStr: NSAttributedString
        let textSize: CGSize
        let width: CGFloat
    }

    let symGap: CGFloat = 8.0
    var measured: [MeasuredPill] = []
    var totalWidth: CGFloat = 0

    for pill in pills {
        let img = renderTintedSymbol(name: pill.symbol, pointSize: symbolSize, weight: .semibold, color: symbolColor)
        let attrStr = NSAttributedString(string: pill.label, attributes: attrs)
        let line = CTLineCreateWithAttributedString(attrStr)
        var ascent: CGFloat = 0
        var descent: CGFloat = 0
        var leading: CGFloat = 0
        let textW = ceil(CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading)))
        let symW = img?.size.width ?? 0
        let w = horizontalPad * 2 + symW + (symW > 0 ? symGap : 0) + textW
        measured.append(MeasuredPill(
            pill: pill,
            symbolImg: img,
            textStr: attrStr,
            textSize: CGSize(width: textW, height: ascent + descent),
            width: w
        ))
        totalWidth += w
    }
    totalWidth += spacing * CGFloat(max(0, measured.count - 1))

    var cursorX = floor(centerX - totalWidth / 2.0)
    let pillY = floor(centerY - pillHeight / 2.0)

    for item in measured {
        let pillRect = CGRect(x: cursorX, y: pillY, width: item.width, height: pillHeight)
        let capsulePath = CGPath(roundedRect: pillRect, cornerWidth: pillHeight / 2.0, cornerHeight: pillHeight / 2.0, transform: nil)

        // Soft studio elevation shadow
        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: 0, height: -4),
            blur: 14,
            color: NSColor(calibratedRed: 0.06, green: 0.10, blue: 0.20, alpha: 0.075).cgColor
        )
        ctx.addPath(capsulePath)
        ctx.setFillColor(NSColor.white.withAlphaComponent(0.84).cgColor)
        ctx.fillPath()
        ctx.restoreGState()

        // Frosted ceramic Liquid Glass fill
        ctx.saveGState()
        ctx.addPath(capsulePath)
        ctx.clip()
        let fillGrad = CGGradient(
            colorsSpace: space,
            colors: [
                NSColor(calibratedRed: 1.00, green: 1.00, blue: 1.00, alpha: 0.92).cgColor,
                NSColor(calibratedRed: 0.965, green: 0.974, blue: 0.990, alpha: 0.78).cgColor
            ] as CFArray,
            locations: [0.0, 1.0]
        )!
        ctx.drawLinearGradient(
            fillGrad,
            start: CGPoint(x: pillRect.midX, y: pillRect.maxY),
            end: CGPoint(x: pillRect.midX, y: pillRect.minY),
            options: []
        )
        ctx.restoreGState()

        // Inner top white specular rim
        ctx.saveGState()
        let innerRect = pillRect.insetBy(dx: 0.8, dy: 0.8)
        ctx.addPath(CGPath(roundedRect: innerRect, cornerWidth: innerRect.height / 2.0, cornerHeight: innerRect.height / 2.0, transform: nil))
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.90).cgColor)
        ctx.setLineWidth(1.0)
        ctx.strokePath()
        ctx.restoreGState()

        // Defining outer hairline
        ctx.saveGState()
        ctx.addPath(capsulePath)
        ctx.setStrokeColor(NSColor(calibratedRed: 0.08, green: 0.12, blue: 0.22, alpha: 0.10).cgColor)
        ctx.setLineWidth(0.9)
        ctx.strokePath()
        ctx.restoreGState()

        // Draw SF Symbol
        var contentX = pillRect.minX + horizontalPad
        if let sym = item.symbolImg {
            let symY = pillRect.midY - sym.size.height / 2.0
            let symRect = NSRect(x: contentX, y: symY, width: sym.size.width, height: sym.size.height)
            sym.draw(in: symRect, from: .zero, operation: .sourceOver, fraction: 1.0)
            contentX += sym.size.width + symGap
        }

        // Draw crisp SF Pro label via CoreText vertically centered on cap-height
        let line = CTLineCreateWithAttributedString(item.textStr)
        let capH = font.capHeight
        let baselineY = pillRect.midY - capH / 2.0
        ctx.saveGState()
        ctx.textMatrix = .identity
        ctx.textPosition = CGPoint(x: contentX, y: baselineY)
        CTLineDraw(line, ctx)
        ctx.restoreGState()

        cursorX += item.width + spacing
    }
}

// MARK: - Centered Text Helper (CoreText Y-up)

@discardableResult
func drawCenteredText(
    in ctx: CGContext,
    text: String,
    font: NSFont,
    color: NSColor,
    kern: CGFloat,
    centerX: CGFloat,
    baselineY: CGFloat
) -> CGFloat {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .kern: kern
    ]
    let attrStr = NSAttributedString(string: text, attributes: attrs)
    let line = CTLineCreateWithAttributedString(attrStr)
    var ascent: CGFloat = 0
    var descent: CGFloat = 0
    var leading: CGFloat = 0
    let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))

    ctx.saveGState()
    ctx.setAllowsFontSmoothing(true)
    ctx.setShouldSmoothFonts(true)
    ctx.setAllowsFontSubpixelPositioning(true)
    ctx.setShouldSubpixelPositionFonts(true)
    ctx.textMatrix = .identity
    ctx.textPosition = CGPoint(x: round(centerX - width / 2.0), y: round(baselineY))
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return width
}

// MARK: - Brand Visuals (Hero Banner 1600x720 + Social Preview 1280x640)

struct BrandBannerSpec {
    let width: Int
    let height: Int
    let squircleSize: CGFloat
    let squircleTopOffset: CGFloat
    let titleFontSize: CGFloat
    let titleKern: CGFloat
    let gapIconToTitle: CGFloat
    let taglineFontSize: CGFloat
    let taglineKern: CGFloat
    let gapTitleToTagline: CGFloat
    let gapTaglineToPills: CGFloat
    let pillHeight: CGFloat
    let pillFontSize: CGFloat
    let pillSymbolSize: CGFloat
    let pillHorizontalPad: CGFloat
    let pillSpacing: CGFloat
}

func renderBrandBanner(spec: BrandBannerSpec) -> NSBitmapImageRep {
    let rep = makeBitmap(width: spec.width, height: spec.height)
    let w = CGFloat(spec.width)
    let h = CGFloat(spec.height)

    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high

    // Compute icon center Y ratio in Y-up coordinates for optical blue halo placement
    let squircleMinY = h - spec.squircleTopOffset - spec.squircleSize
    let squircleCenterY = squircleMinY + spec.squircleSize / 2.0
    drawStudioBackdrop(in: ctx, size: CGSize(width: w, height: h), theme: .light, auraCenterYRatio: squircleCenterY / h)

    // 1. Sculpted Frosted Ceramic Frame Icon
    let squircleRect = CGRect(
        x: round((w - spec.squircleSize) / 2.0),
        y: round(squircleMinY),
        width: spec.squircleSize,
        height: spec.squircleSize
    )
    drawFrostedCeramicIcon(in: ctx, squircleRect: squircleRect, withStudioShadow: true)

    // 2. Crisp SF Pro Display "Frame" Wordmark
    let titleFont = NSFont.systemFont(ofSize: spec.titleFontSize, weight: .bold)
    let titleInk = NSColor(calibratedRed: 0.068, green: 0.078, blue: 0.105, alpha: 1.0)
    let titleCapTopY = squircleRect.minY - spec.gapIconToTitle
    let titleBaselineY = titleCapTopY - titleFont.capHeight
    drawCenteredText(
        in: ctx,
        text: "Frame",
        font: titleFont,
        color: titleInk,
        kern: spec.titleKern,
        centerX: w / 2.0,
        baselineY: titleBaselineY
    )

    // 3. Concise Apple Tagline
    let taglineFont = NSFont.systemFont(ofSize: spec.taglineFontSize, weight: .regular)
    let taglineInk = NSColor(calibratedRed: 0.285, green: 0.318, blue: 0.388, alpha: 1.0)
    let taglineCapTopY = titleBaselineY - spec.gapTitleToTagline
    let taglineBaselineY = taglineCapTopY - taglineFont.capHeight
    drawCenteredText(
        in: ctx,
        text: "Download, trim, and capture video — natively on Mac.",
        font: taglineFont,
        color: taglineInk,
        kern: spec.taglineKern,
        centerX: w / 2.0,
        baselineY: taglineBaselineY
    )

    // 4. Minimal Liquid Glass Feature Pills
    let pills: [FeaturePill] = [
        FeaturePill(symbol: "scissors", label: "Visual Trim"),
        FeaturePill(symbol: "sparkles", label: "Watermark-Free"),
        FeaturePill(symbol: "bolt.fill", label: "Apple Silicon"),
        FeaturePill(symbol: "globe", label: "8 Languages · RTL")
    ]
    let pillCenterY = taglineBaselineY - spec.gapTaglineToPills - spec.pillHeight / 2.0
    drawLiquidGlassPillRow(
        in: ctx,
        pills: pills,
        centerX: w / 2.0,
        centerY: pillCenterY,
        pillHeight: spec.pillHeight,
        fontSize: spec.pillFontSize,
        symbolSize: spec.pillSymbolSize,
        horizontalPad: spec.pillHorizontalPad,
        spacing: spec.pillSpacing
    )

    NSGraphicsContext.restoreGraphicsState()
    return rep
}

// MARK: - Studio Screenshot Framing Composer

func loadCGImage(path: String) -> CGImage? {
    guard let img = NSImage(contentsOfFile: path) else { return nil }
    var proposed = NSRect(origin: .zero, size: img.size)
    // Prefer full pixel representation over logical point size
    if let bestRep = img.representations.max(by: { $0.pixelsWide < $1.pixelsWide }),
       bestRep.pixelsWide > 0, bestRep.pixelsHigh > 0 {
        proposed = NSRect(x: 0, y: 0, width: bestRep.pixelsWide, height: bestRep.pixelsHigh)
    }
    return img.cgImage(forProposedRect: &proposed, context: nil, hints: nil)
}

func drawFramedWindow(
    in ctx: CGContext,
    image: CGImage,
    targetRect: CGRect,
    cornerRadius: CGFloat,
    theme: StudioTheme
) {
    let windowPath = makeContinuousRoundedRect(in: targetRect, radius: cornerRadius)

    // Broad ambient studio drop shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -24),
        blur: 64,
        color: theme == .light
            ? NSColor(calibratedRed: 0.04, green: 0.07, blue: 0.16, alpha: 0.22).cgColor
            : NSColor(calibratedRed: 0.0, green: 0.0, blue: 0.0, alpha: 0.62).cgColor
    )
    ctx.addPath(windowPath)
    ctx.setFillColor(theme == .light ? NSColor.white.cgColor : NSColor(calibratedRed: 0.11, green: 0.12, blue: 0.14, alpha: 1.0).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // Tight crisp contact shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -6),
        blur: 18,
        color: theme == .light
            ? NSColor(calibratedRed: 0.04, green: 0.07, blue: 0.16, alpha: 0.14).cgColor
            : NSColor(calibratedRed: 0.0, green: 0.0, blue: 0.0, alpha: 0.45).cgColor
    )
    ctx.addPath(windowPath)
    ctx.setFillColor(theme == .light ? NSColor.white.cgColor : NSColor(calibratedRed: 0.11, green: 0.12, blue: 0.14, alpha: 1.0).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // Clipped high-res screenshot
    ctx.saveGState()
    ctx.addPath(windowPath)
    ctx.clip()
    ctx.interpolationQuality = .high
    ctx.draw(image, in: targetRect)

    // Delicate inner glass specular rim
    let innerRect = targetRect.insetBy(dx: 0.75, dy: 0.75)
    let innerPath = makeContinuousRoundedRect(in: innerRect, radius: max(1, cornerRadius - 0.75))
    ctx.addPath(innerPath)
    ctx.setStrokeColor(
        theme == .light
            ? NSColor.white.withAlphaComponent(0.65).cgColor
            : NSColor.white.withAlphaComponent(0.14).cgColor
    )
    ctx.setLineWidth(1.25)
    ctx.strokePath()
    ctx.restoreGState()

    // Crisp outer defining hairline
    ctx.saveGState()
    ctx.addPath(windowPath)
    ctx.setStrokeColor(
        theme == .light
            ? NSColor(calibratedRed: 0.06, green: 0.09, blue: 0.16, alpha: 0.13).cgColor
            : NSColor.white.withAlphaComponent(0.16).cgColor
    )
    ctx.setLineWidth(1.0)
    ctx.strokePath()
    ctx.restoreGState()
}

func renderFramedScreenshot(
    inputPath: String,
    outputPath: String,
    theme: StudioTheme,
    canvasWidth: Int,
    canvasHeight: Int,
    cornerRadius: CGFloat,
    paddingX: CGFloat,
    paddingY: CGFloat
) throws {
    guard let cgImg = loadCGImage(path: inputPath) else {
        throw NSError(domain: "FrameAssets", code: 2, userInfo: [NSLocalizedDescriptionKey: "Could not load image at \(inputPath)"])
    }

    let rep = makeBitmap(width: canvasWidth, height: canvasHeight)
    let cw = CGFloat(canvasWidth)
    let ch = CGFloat(canvasHeight)

    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high

    drawStudioBackdrop(in: ctx, size: CGSize(width: cw, height: ch), theme: theme, auraCenterYRatio: 0.56)

    let maxW = cw - paddingX * 2.0
    let maxH = ch - paddingY * 2.0
    let imgW = CGFloat(cgImg.width)
    let imgH = CGFloat(cgImg.height)
    let scale = min(maxW / imgW, maxH / imgH)
    let drawW = round(imgW * scale)
    let drawH = round(imgH * scale)
    let targetRect = CGRect(
        x: round((cw - drawW) / 2.0),
        y: round((ch - drawH) / 2.0) + 4.0, // Slight optical lift
        width: drawW,
        height: drawH
    )

    drawFramedWindow(in: ctx, image: cgImg, targetRect: targetRect, cornerRadius: cornerRadius, theme: theme)
    NSGraphicsContext.restoreGraphicsState()

    try savePNG(rep, to: outputPath)
}

func renderSideBySideScreenshots(
    leftPath: String,
    rightPath: String,
    outputPath: String,
    theme: StudioTheme,
    canvasWidth: Int,
    canvasHeight: Int,
    cornerRadius: CGFloat
) throws {
    guard let leftImg = loadCGImage(path: leftPath),
          let rightImg = loadCGImage(path: rightPath) else {
        throw NSError(domain: "FrameAssets", code: 3, userInfo: [NSLocalizedDescriptionKey: "Could not load side-by-side images"])
    }

    let rep = makeBitmap(width: canvasWidth, height: canvasHeight)
    let cw = CGFloat(canvasWidth)
    let ch = CGFloat(canvasHeight)

    NSGraphicsContext.saveGraphicsState()
    let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high

    drawStudioBackdrop(in: ctx, size: CGSize(width: cw, height: ch), theme: theme, auraCenterYRatio: 0.56)

    let padX: CGFloat = 84
    let padY: CGFloat = 72
    let gap: CGFloat = 52
    let availW = cw - padX * 2 - gap
    let availH = ch - padY * 2

    // Preserve authentic 1:1 native macOS point scale across both UI cards
    let lw0 = CGFloat(leftImg.width)
    let lh0 = CGFloat(leftImg.height)
    let rw0 = CGFloat(rightImg.width)
    let rh0 = CGFloat(rightImg.height)

    let scale = min(availW / (lw0 + rw0), availH / max(lh0, rh0))
    let lW = round(lw0 * scale)
    let lH = round(lh0 * scale)
    let rW = round(rw0 * scale)
    let rH = round(rh0 * scale)

    let totalW = lW + gap + rW
    let startX = round((cw - totalW) / 2.0)
    let centerY = ch / 2.0 + 4.0

    let leftRect = CGRect(x: startX, y: round(centerY - lH / 2.0), width: lW, height: lH)
    let rightRect = CGRect(x: startX + lW + gap, y: round(centerY - rH / 2.0), width: rW, height: rH)

    drawFramedWindow(in: ctx, image: leftImg, targetRect: leftRect, cornerRadius: cornerRadius, theme: theme)
    drawFramedWindow(in: ctx, image: rightImg, targetRect: rightRect, cornerRadius: cornerRadius, theme: theme)

    NSGraphicsContext.restoreGraphicsState()
    try savePNG(rep, to: outputPath)
}

// MARK: - CLI Entrypoint

func flagValue(_ args: [String], _ flag: String) -> String? {
    guard let idx = args.firstIndex(of: flag), idx + 1 < args.count else { return nil }
    return args[idx + 1]
}

let args = CommandLine.arguments
guard args.count >= 2 else {
    fputs("""
    Usage:
      generate_assets.swift brand <assets_dir>
      generate_assets.swift frame <input.png> <output.png> [--theme light|dark] [--width 1600] [--height 1080] [--radius 26] [--pad-x 88] [--pad-y 76]
      generate_assets.swift side-by-side <left.png> <right.png> <output.png> [--theme light|dark] [--width 1600] [--height 1040] [--radius 22]
    \n
    """, stderr)
    exit(1)
}

let mode = args[1]

do {
    switch mode {
    case "brand":
        let outDir = args.count >= 3 ? args[2] : "assets"

        // 1. Hero Banner (1600x720) — Optically centered Apple Keynote lockup
        let heroSpec = BrandBannerSpec(
            width: 1600,
            height: 720,
            squircleSize: 186,
            squircleTopOffset: 142,
            titleFontSize: 84,
            titleKern: -1.9,
            gapIconToTitle: 36,
            taglineFontSize: 28,
            taglineKern: -0.30,
            gapTitleToTagline: 24,
            gapTaglineToPills: 44,
            pillHeight: 48,
            pillFontSize: 15.5,
            pillSymbolSize: 15.0,
            pillHorizontalPad: 21,
            pillSpacing: 15
        )
        let heroRep = renderBrandBanner(spec: heroSpec)
        let heroPath = URL(fileURLWithPath: outDir).appendingPathComponent("hero-banner.png").path
        try savePNG(heroRep, to: heroPath)
        print("Generated \(heroPath) (\(heroSpec.width)x\(heroSpec.height))")

        // 2. GitHub Social Preview / OpenGraph (1280x640) — Crisp safe-zone lockup
        let socialSpec = BrandBannerSpec(
            width: 1280,
            height: 640,
            squircleSize: 168,
            squircleTopOffset: 124,
            titleFontSize: 76,
            titleKern: -1.7,
            gapIconToTitle: 32,
            taglineFontSize: 25,
            taglineKern: -0.25,
            gapTitleToTagline: 22,
            gapTaglineToPills: 40,
            pillHeight: 44,
            pillFontSize: 14.5,
            pillSymbolSize: 14.0,
            pillHorizontalPad: 19,
            pillSpacing: 13
        )
        let socialRep = renderBrandBanner(spec: socialSpec)
        let socialPath = URL(fileURLWithPath: outDir).appendingPathComponent("social-preview.png").path
        try savePNG(socialRep, to: socialPath)
        print("Generated \(socialPath) (\(socialSpec.width)x\(socialSpec.height))")

    case "frame":
        guard args.count >= 4 else {
            fputs("Usage: generate_assets.swift frame <input.png> <output.png> [--theme light|dark]\n", stderr)
            exit(1)
        }
        let inputPath = args[2]
        let outputPath = args[3]
        let theme = StudioTheme(rawValue: flagValue(args, "--theme") ?? "light") ?? .light
        let width = Int(flagValue(args, "--width") ?? "1600") ?? 1600
        let height = Int(flagValue(args, "--height") ?? "1080") ?? 1080
        let radius = CGFloat(Double(flagValue(args, "--radius") ?? "24") ?? 24)
        let padX = CGFloat(Double(flagValue(args, "--pad-x") ?? "88") ?? 88)
        let padY = CGFloat(Double(flagValue(args, "--pad-y") ?? "76") ?? 76)
        try renderFramedScreenshot(
            inputPath: inputPath,
            outputPath: outputPath,
            theme: theme,
            canvasWidth: width,
            canvasHeight: height,
            cornerRadius: radius,
            paddingX: padX,
            paddingY: padY
        )
        print("Generated framed screenshot \(outputPath) (\(width)x\(height), theme=\(theme.rawValue))")

    case "side-by-side":
        guard args.count >= 5 else {
            fputs("Usage: generate_assets.swift side-by-side <left.png> <right.png> <output.png> [--theme light|dark]\n", stderr)
            exit(1)
        }
        let leftPath = args[2]
        let rightPath = args[3]
        let outputPath = args[4]
        let theme = StudioTheme(rawValue: flagValue(args, "--theme") ?? "light") ?? .light
        let width = Int(flagValue(args, "--width") ?? "1600") ?? 1600
        let height = Int(flagValue(args, "--height") ?? "1000") ?? 1000
        let radius = CGFloat(Double(flagValue(args, "--radius") ?? "22") ?? 22)
        try renderSideBySideScreenshots(
            leftPath: leftPath,
            rightPath: rightPath,
            outputPath: outputPath,
            theme: theme,
            canvasWidth: width,
            canvasHeight: height,
            cornerRadius: radius
        )
        print("Generated side-by-side screenshot \(outputPath) (\(width)x\(height), theme=\(theme.rawValue))")

    default:
        fputs("Unknown mode: \(mode)\n", stderr)
        exit(1)
    }
} catch {
    fputs("Error: \(error.localizedDescription)\n", stderr)
    exit(1)
}
