import SwiftUI
import AVFoundation

struct BorderlessAVPlayerView: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> PlayerLayerNSView {
        let view = PlayerLayerNSView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        return view
    }

    func updateNSView(_ nsView: PlayerLayerNSView, context: Context) {
        if nsView.playerLayer.player !== player {
            nsView.playerLayer.player = player
        }
    }
}

final class PlayerLayerNSView: NSView {
    let playerLayer = AVPlayerLayer()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        playerLayer.backgroundColor = NSColor.clear.cgColor
        layer?.addSublayer(playerLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        playerLayer.frame = bounds
        CATransaction.commit()
    }
}

struct VideoPreviewView: View {
    @Bindable var studio: StudioViewModel
    let media: InspectedMedia

    @ViewState private var isHovering = false

    private var lang: AppLanguage { studio.language }

    private var shouldShowHUD: Bool {
        !studio.isPlaying || isHovering || studio.playerState != .ready
    }

    var body: some View {
        ZStack {
            // Pure obsidian cinema backing with bounded poster overlay so `.fill` never inflates ZStack height
            Color(red: 0.05, green: 0.055, blue: 0.07)
                .overlay {
                    if let thumbURL = media.thumbnailURL {
                        AsyncImage(url: thumbURL) { phase in
                            switch phase {
                            case .success(let img):
                                img
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .blur(radius: media.isVertical ? 40 : 0)
                                    .scaleEffect(media.isVertical ? 1.08 : 1.0)
                                    .opacity(studio.playerState == .ready ? (media.isVertical ? 0.34 : 0.0) : 0.92)
                            case .failure:
                                if studio.playerState != .ready {
                                    missingPosterPlaceholder
                                }
                            default:
                                EmptyView()
                            }
                        }
                        .allowsHitTesting(false)
                    } else if studio.playerState != .ready {
                        missingPosterPlaceholder
                    }
                }
                .clipped()

            // Native AVPlayer cinema surface
            if let player = studio.player, studio.playerState == .ready {
                BorderlessAVPlayerView(player: player)
                    .transition(.opacity)
            }

            // Click anywhere on video to play/pause
            if studio.playerState == .ready {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        studio.togglePlayPause()
                    }
            }

            // Subtle loading pill
            if studio.playerState == .loading {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                    Text(L10n.t(.previewLoading, language: lang))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)
            }

            // QuickTime Player X style auto-hiding frosted HUD
            VStack {
                // Top minimal metadata bar
                HStack(spacing: 7) {
                    HStack(spacing: 6) {
                        Image(systemName: media.platform.symbolName)
                            .font(.system(size: 10.5, weight: .semibold))
                        Text(media.specsSummary(in: lang))
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 0.5))

                    if studio.noWatermark && (media.platform.supportsWatermarkRemoval || media.hasWatermarkedVariants) {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(FramePalette.cleanGreen)
                                .frame(width: 6, height: 6)
                            Text(L10n.t(.noWatermark, language: lang))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.white.opacity(0.92))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 0.5))
                    }

                    Spacer()

                    if studio.downloadMode == .cuts, let cut = studio.activeCut {
                        HStack(spacing: 5) {
                            Image(systemName: "scissors")
                                .font(.system(size: 10, weight: .semibold))
                            Text(cut.formattedRange)
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .environment(\.layoutDirection, .leftToRight)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(FramePalette.accent.opacity(0.82), in: Capsule())
                        .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 0.5))
                    }
                }
                .padding(12)

                Spacer()

                // QuickTime-inspired floating glass transport pill at bottom center (always LTR per Apple Media HIG)
                if studio.playerState == .ready {
                    HStack(spacing: 12) {
                        Button { studio.step(by: -5) } label: {
                            Image(systemName: "gobackward.5")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.white.opacity(0.9))
                                .frame(width: 22, height: 22)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help(L10n.t(.previewBack5s, language: lang))
                        .accessibilityLabel(L10n.t(.previewBack5s, language: lang))

                        Button { studio.togglePlayPause() } label: {
                            Image(systemName: studio.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help(L10n.t(.previewPlayPauseHelp, language: lang))
                        .accessibilityLabel(L10n.t(studio.isPlaying ? .pause : .play, language: lang))

                        Button { studio.step(by: 5) } label: {
                            Image(systemName: "goforward.5")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.white.opacity(0.9))
                                .frame(width: 22, height: 22)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help(L10n.t(.previewForward5s, language: lang))
                        .accessibilityLabel(L10n.t(.previewForward5s, language: lang))

                        Rectangle()
                            .fill(.white.opacity(0.2))
                            .frame(width: 0.75, height: 14)

                        if studio.isLiveMedia || studio.effectiveDuration <= 0 {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(FramePalette.errorRed)
                                    .frame(width: 6, height: 6)
                                Text(studio.isLiveMedia
                                     ? L10n.t(.liveStream, language: lang).uppercased()
                                     : Timecode.format(studio.currentTime, includeTenths: true))
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.92))
                            }
                        } else {
                            Text("\(Timecode.format(studio.currentTime, includeTenths: true))  /  \(Timecode.format(studio.effectiveDuration))")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.92))
                                .monospacedDigit()
                        }

                        Rectangle()
                            .fill(.white.opacity(0.2))
                            .frame(width: 0.75, height: 14)

                        Button { studio.cyclePlaybackRate() } label: {
                            Text(studio.playbackRateLabel)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundStyle(studio.playbackRate == 1.0 ? .white.opacity(0.85) : FramePalette.accentLight)
                                .frame(minWidth: 26, minHeight: 22)
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .help(L10n.t(.previewPlaybackSpeedHelp, language: lang))
                        .accessibilityLabel(L10n.t(.previewPlaybackSpeedHelp, language: lang))
                        .accessibilityValue(studio.playbackRateLabel)

                        Button { studio.captureCurrentFrame() } label: {
                            Image(systemName: "camera")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(.white.opacity(studio.isCapturingFrame ? 0.45 : 0.9))
                                .frame(width: 22, height: 22)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(studio.isCapturingFrame)
                        .help(L10n.t(.previewCaptureFrameHelp, language: lang))
                        .accessibilityLabel(L10n.t(.previewCaptureFrameHelp, language: lang))

                        Button { studio.toggleMute() } label: {
                            Image(systemName: studio.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.9))
                                .frame(width: 22, height: 22)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help(L10n.t(studio.isMuted ? .previewUnmute : .previewMute, language: lang))
                        .accessibilityLabel(L10n.t(studio.isMuted ? .previewUnmute : .previewMute, language: lang))
                    }
                    .environment(\.layoutDirection, .leftToRight)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule(style: .continuous))
                    .overlay(Capsule().strokeBorder(.white.opacity(0.20), lineWidth: 0.6))
                    .shadow(color: .black.opacity(0.32), radius: 14, y: 5)
                    .padding(.bottom, 12)
                } else if studio.playerState == .fallbackThumbnail {
                    Text(L10n.t(.previewFallbackThumbnail, language: lang))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.88))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, 12)
                }
            }
            .environment(\.colorScheme, .dark)
            .opacity(shouldShowHUD ? 1.0 : 0.0)
            .animation(.easeInOut(duration: 0.22), value: shouldShowHUD)
        }
        .frame(height: studio.downloadMode == .cuts ? 272 : 304)
        .animation(.spring(response: 0.28, dampingFraction: 0.88), value: studio.downloadMode)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(FramePalette.hairlineStrong, lineWidth: 0.75)
        )
        .shadow(color: .black.opacity(0.14), radius: 18, y: 8)
        .onHover { hovering in
            isHovering = hovering
        }
    }

    private var missingPosterPlaceholder: some View {
        VStack(spacing: 10) {
            Image(systemName: media.platform.symbolName)
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(.white.opacity(0.38))
            Text(media.resolutionBadge)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.35))
        }
        .allowsHitTesting(false)
    }
}
