import SwiftUI

/// Direct alias to SwiftUI's native `@propertyWrapper struct State<Value>` so builds succeed
/// cleanly with Apple Command Line Tools without requiring Xcode's external `SwiftUIMacros` plugin.
public typealias ViewState = SwiftUI.State

/// Frame v2.0 — Apple Liquid Glass Design System
public enum FramePalette {
    public static let accent = Color(red: 0.04, green: 0.52, blue: 1.0)     // Apple System Blue
    public static let accentLight = Color(red: 0.30, green: 0.76, blue: 1.0)
    public static let cleanGreen = Color(red: 0.19, green: 0.82, blue: 0.35) // Apple System Green
    public static let warnAmber = Color(red: 1.0, green: 0.62, blue: 0.04)   // Apple System Orange
    public static let errorRed = Color(red: 1.0, green: 0.27, blue: 0.23)    // Apple System Red

    public static let hairline = Color.primary.opacity(0.08)
    public static let hairlineStrong = Color.primary.opacity(0.15)
    public static let glassHighlight = LinearGradient(
        colors: [Color.white.opacity(0.32), Color.white.opacity(0.06), Color.clear],
        startPoint: .top,
        endPoint: .bottom
    )
}

/// Sculpted vector replica of the Frosted Ceramic Light Frame app mark for Empty State & Settings
public struct FrameBrandMedallion: View {
    public var size: CGFloat = 68

    public var body: some View {
        ZStack {
            // Frosted ceramic squircle base
            RoundedRectangle(cornerRadius: size * 0.224, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,
                            Color(red: 0.96, green: 0.97, blue: 0.985),
                            Color(red: 0.90, green: 0.915, blue: 0.945)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.224, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.08), lineWidth: 0.75)
                )
                .shadow(color: .black.opacity(0.14), radius: size * 0.18, y: size * 0.08)

            // Precision-sliced anodized cinema frame + play triangle + luminous blue blade
            Canvas { ctx, sz in
                let w = sz.width
                let h = sz.height
                let markW = w * 0.60
                let markH = h * 0.45
                let markRect = CGRect(x: (w - markW) / 2, y: (h - markH) / 2, width: markW, height: markH)
                let thick = markH * 0.175
                let innerRect = markRect.insetBy(dx: thick, dy: thick)
                let bladeX = markRect.minX + markRect.width * 0.715
                let kerf = w * 0.032

                let outerPath = Path(roundedRect: markRect, cornerRadius: markH * 0.25, style: .continuous)
                let innerPath = Path(roundedRect: innerRect, cornerRadius: max(1.5, markH * 0.13), style: .continuous)

                var ring = Path()
                ring.addPath(outerPath)
                ring.addPath(innerPath)

                // Left dark obsidian half
                ctx.drawLayer { layer in
                    layer.clip(to: Path(CGRect(x: 0, y: 0, width: bladeX - kerf, height: h)))
                    layer.fill(
                        ring,
                        with: .linearGradient(
                            Gradient(colors: [
                                Color(red: 0.22, green: 0.24, blue: 0.30),
                                Color(red: 0.08, green: 0.09, blue: 0.13)
                            ]),
                            startPoint: CGPoint(x: w / 2, y: markRect.minY),
                            endPoint: CGPoint(x: w / 2, y: markRect.maxY)
                        ),
                        style: FillStyle(eoFill: true)
                    )
                }

                // Right trimmed brushed-titanium half
                ctx.drawLayer { layer in
                    layer.clip(to: Path(CGRect(x: bladeX + kerf, y: 0, width: w - (bladeX + kerf), height: h)))
                    layer.fill(
                        ring,
                        with: .linearGradient(
                            Gradient(colors: [
                                Color(red: 0.34, green: 0.36, blue: 0.42),
                                Color(red: 0.18, green: 0.20, blue: 0.25)
                            ]),
                            startPoint: CGPoint(x: w / 2, y: markRect.minY),
                            endPoint: CGPoint(x: w / 2, y: markRect.maxY)
                        ),
                        style: FillStyle(eoFill: true)
                    )
                }

                // Play prism inside left aperture
                let apCX = (innerRect.minX + (bladeX - kerf)) / 2 + w * 0.01
                let apCY = innerRect.midY
                let th = innerRect.height * 0.48
                let tw = th * 0.82
                var tri = Path()
                tri.move(to: CGPoint(x: apCX - tw * 0.45, y: apCY - th * 0.5))
                tri.addLine(to: CGPoint(x: apCX + tw * 0.55, y: apCY))
                tri.addLine(to: CGPoint(x: apCX - tw * 0.45, y: apCY + th * 0.5))
                tri.closeSubpath()
                ctx.fill(tri, with: .color(Color(red: 0.11, green: 0.12, blue: 0.16)))

                // Luminous Apple Blue precision trim blade
                let bw = max(2.2, w * 0.032)
                let bh = markH * 1.24
                let bladeRect = CGRect(x: bladeX - bw / 2, y: h / 2 - bh / 2, width: bw, height: bh)
                ctx.fill(
                    Path(roundedRect: bladeRect, cornerRadius: bw / 2),
                    with: .linearGradient(
                        Gradient(colors: [FramePalette.accentLight, FramePalette.accent]),
                        startPoint: CGPoint(x: bladeX, y: bladeRect.minY),
                        endPoint: CGPoint(x: bladeX, y: bladeRect.maxY)
                    )
                )
            }
        }
        .frame(width: size, height: size)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Safari-inspired circular Downloads progress ring toolbar button
public struct DownloadsRingButton: View {
    public let activeCount: Int
    public let progress: Double
    public let isOpen: Bool
    public var helpText: String? = nil
    public let action: () -> Void

    @ViewState private var isHovering = false

    private var resolvedHelp: String {
        helpText ?? (isOpen ? "Hide Downloads" : "Show Downloads")
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.primary.opacity(isHovering ? 0.08 : 0.0))
                    .frame(width: 28, height: 28)

                Circle()
                    .strokeBorder(Color.primary.opacity(activeCount > 0 ? 0.14 : 0.0), lineWidth: 2)
                    .frame(width: 24, height: 24)

                if activeCount > 0 {
                    Circle()
                        .trim(from: 0, to: max(0.08, progress))
                        .stroke(
                            FramePalette.accent,
                            style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 24, height: 24)
                        .animation(.linear(duration: 0.2), value: progress)
                }

                Image(systemName: activeCount > 0 ? "arrow.down" : "arrow.down.circle")
                    .font(.system(size: activeCount > 0 ? 10.5 : 14, weight: .semibold))
                    .foregroundStyle(isOpen || activeCount > 0 ? FramePalette.accent : Color.primary.opacity(0.75))
            }
            .frame(width: 28, height: 28)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(resolvedHelp)
        .accessibilityLabel(resolvedHelp)
        .accessibilityValue(activeCount > 0 ? "\(Int((progress * 100).rounded()))%" : "")
    }
}

/// Liquid Glass floating dock modifier
public struct LiquidGlassModifier: ViewModifier {
    public var cornerRadius: CGFloat = 16
    @Environment(\.colorScheme) private var colorScheme

    public func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: colorScheme == .dark
                                ? [Color.white.opacity(0.24), Color.white.opacity(0.06), Color.clear]
                                : [Color.white.opacity(0.65), Color.white.opacity(0.18), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        colorScheme == .dark ? Color.white.opacity(0.10) : Color.black.opacity(0.08),
                        lineWidth: 0.5
                    )
            )
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.28 : 0.10), radius: 16, y: 6)
    }
}

public extension View {
    func liquidGlass(cornerRadius: CGFloat = 16) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius))
    }
}

/// Crisp Apple-native pill CTA button (clean System Blue with delicate top rim, subtle hover & legible disabled state)
public struct FramePrimaryPillStyle: ButtonStyle {
    public var isDisabled: Bool = false

    public func makeBody(configuration: Configuration) -> some View {
        PrimaryPillBody(configuration: configuration, isDisabled: isDisabled)
    }

    private struct PrimaryPillBody: View {
        let configuration: Configuration
        let isDisabled: Bool
        @ViewState private var isHovering = false

        var body: some View {
            configuration.label
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isDisabled ? Color.secondary : Color.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule(style: .continuous)
                        .fill(isDisabled ? Color.primary.opacity(0.10) : FramePalette.accent)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(!isDisabled && isHovering ? 0.10 : 0.0))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(
                            isDisabled ? FramePalette.hairline : Color.white.opacity(0.24),
                            lineWidth: 0.75
                        )
                )
                .opacity(configuration.isPressed ? 0.86 : 1.0)
                .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
                .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
                .animation(.easeOut(duration: 0.12), value: isHovering)
                .onHover { isHovering = $0 }
        }
    }
}

public struct FrameGlassPillButtonStyle: ButtonStyle {
    public func makeBody(configuration: Configuration) -> some View {
        GlassPillBody(configuration: configuration)
    }

    private struct GlassPillBody: View {
        let configuration: Configuration
        @ViewState private var isHovering = false

        var body: some View {
            configuration.label
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7.5)
                .background(.regularMaterial, in: Capsule(style: .continuous))
                .overlay(
                    Capsule(style: .continuous)
                        .fill(Color.primary.opacity(isHovering ? 0.045 : 0.0))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(FramePalette.hairlineStrong, lineWidth: 0.75)
                )
                .opacity(configuration.isPressed ? 0.78 : 1.0)
                .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
                .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
                .animation(.easeOut(duration: 0.12), value: isHovering)
                .onHover { isHovering = $0 }
        }
    }
}
