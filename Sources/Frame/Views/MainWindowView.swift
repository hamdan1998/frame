import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct MainWindowView: View {
    @Bindable var studio: StudioViewModel
    @Bindable var downloadManager: DownloadManager
    @Bindable var settings: AppSettings

    @ViewState private var isDropTargeted = false
    @FocusState private var isOmnibarFocused: Bool

    private var lang: AppLanguage { settings.appLanguage }

    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                // Primary Cinema & Trim Studio Canvas
                studioCanvas
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Smoothly collapsible translucent Downloads Sidebar
                if studio.isDownloadsSidebarOpen {
                    Divider()
                    DownloadSidebarView(
                        downloadManager: downloadManager,
                        settings: settings,
                        studio: studio
                    )
                    .frame(width: 304)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.30, dampingFraction: 0.88), value: studio.isDownloadsSidebarOpen)

            // Subtle floating glass toast notification
            if let toast = studio.toastMessage {
                HStack(spacing: 7) {
                    Circle()
                        .fill(FramePalette.cleanGreen)
                        .frame(width: 6.5, height: 6.5)
                    Text(toast)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7.5)
                .background(.ultraThickMaterial, in: Capsule(style: .continuous))
                .overlay(Capsule().strokeBorder(FramePalette.hairlineStrong, lineWidth: 0.6))
                .shadow(color: .black.opacity(0.14), radius: 14, y: 5)
                .padding(.bottom, studio.media != nil ? 78 : 22)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.85), value: studio.toastMessage)
        .frame(minWidth: 780, minHeight: 580)
        .background(Color(nsColor: .windowBackgroundColor))
        .toolbar {
            ToolbarItem(placement: .navigation) {
                if studio.media != nil {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            studio.clearWorkspace()
                        }
                    } label: {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .help(L10n.t(.toolbarNewLink, language: lang))
                    .accessibilityLabel(L10n.t(.toolbarNewLink, language: lang))
                }
            }

            // Safari-style Liquid Glass URL Omnibar centered in unified native toolbar
            ToolbarItem(placement: .principal) {
                safariStyleOmnibar
            }

            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    studio.quickDownloadCurrentURL()
                } label: {
                    Image(systemName: "bolt")
                        .font(.system(size: 13, weight: .medium))
                }
                .disabled(studio.urlInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .help(L10n.t(.toolbarInstantDownloadHelp, language: lang))
                .accessibilityLabel(L10n.t(.toolbarInstantDownloadHelp, language: lang))

                DownloadsRingButton(
                    activeCount: downloadManager.activeCount,
                    progress: downloadManager.aggregateProgress,
                    isOpen: studio.isDownloadsSidebarOpen,
                    helpText: L10n.t(
                        studio.isDownloadsSidebarOpen ? .toolbarHideDownloads : .toolbarShowDownloads,
                        language: lang
                    )
                ) {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.88)) {
                        studio.isDownloadsSidebarOpen.toggle()
                    }
                }

                Button {
                    studio.isSettingsOpen = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 13, weight: .medium))
                }
                .help("\(L10n.t(.settings, language: lang)) (⌘,)")
                .accessibilityLabel(L10n.t(.settings, language: lang))
            }
        }
        .overlay {
            if isDropTargeted {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(FramePalette.accent, style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                    .background(FramePalette.accent.opacity(0.05))
                    .overlay {
                        VStack(spacing: 10) {
                            FrameBrandMedallion(size: 46)
                            Text(L10n.t(.dropLinkToInspect, language: lang))
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .padding(.horizontal, 26)
                        .padding(.vertical, 20)
                        .liquidGlass(cornerRadius: 16)
                    }
                    .padding(12)
                    .allowsHitTesting(false)
            }
        }
        .onDrop(of: [.url, .plainText], isTargeted: $isDropTargeted) { providers in
            handleDroppedProviders(providers)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            studio.checkClipboard()
        }
        .onAppear {
            studio.checkClipboard()
        }
        .onChange(of: studio.omnibarFocusToken) { _, _ in
            isOmnibarFocused = true
        }
        .sheet(isPresented: $studio.isSettingsOpen) {
            SettingsView(settings: settings)
        }
        .environment(\.layoutDirection, lang.resolved.layoutDirection)
        .environment(\.locale, lang.locale)
    }

    // MARK: - Safari-style Unified Toolbar Omnibar

    private var safariStyleOmnibar: some View {
        HStack(spacing: 7) {
            if let platform = studio.detectedInputPlatform {
                Image(systemName: platform.symbolName)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .transition(.opacity)
            } else {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.tertiary)
            }

            TextField(L10n.t(.omnibarPlaceholder, language: lang), text: $studio.urlInput)
                .textFieldStyle(.plain)
                .focusEffectDisabled()
                .focused($isOmnibarFocused)
                .font(.system(size: 12.5))
                .onSubmit {
                    studio.inspectCurrentURL()
                }

            if studio.isInspecting {
                ProgressView()
                    .controlSize(.small)
                    .scaleEffect(0.75)
            } else if !studio.urlInput.isEmpty {
                Button {
                    studio.urlInput = ""
                    studio.inspectError = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .help(L10n.t(.omnibarClearLink, language: lang))
                .accessibilityLabel(L10n.t(.omnibarClearLink, language: lang))

                Button {
                    studio.inspectCurrentURL()
                } label: {
                    Image(systemName: "arrow.forward.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(FramePalette.accent)
                }
                .buttonStyle(.plain)
                .help(L10n.t(.omnibarInspectHelp, language: lang))
                .accessibilityLabel(L10n.t(.omnibarInspectHelp, language: lang))
            } else {
                Button(L10n.t(.paste, language: lang)) {
                    studio.pasteAndInspectFromClipboard()
                }
                .buttonStyle(.plain)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 7)
                .padding(.vertical, 2.5)
                .background(Color.primary.opacity(0.06), in: Capsule())
                .help(L10n.t(.omnibarPasteHelp, language: lang))
            }
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 5.5)
        .frame(minWidth: 260, idealWidth: 440, maxWidth: 540)
        .background(
            Color.primary.opacity(isOmnibarFocused ? 0.075 : 0.055),
            in: Capsule(style: .continuous)
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(
                    isOmnibarFocused ? FramePalette.accent.opacity(0.65) : FramePalette.hairline,
                    lineWidth: isOmnibarFocused ? 1.4 : 0.75
                )
        )
        .animation(.easeOut(duration: 0.14), value: isOmnibarFocused)
        .environment(\.layoutDirection, lang.resolved.layoutDirection)
    }

    // MARK: - Main Studio Canvas

    private var studioCanvas: some View {
        VStack(spacing: 0) {
            if let error = studio.inspectError {
                HStack(spacing: 9) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(FramePalette.errorRed)
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    Spacer()
                    Button(L10n.t(.settings, language: lang)) { studio.isSettingsOpen = true }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(FramePalette.accent)
                    Button {
                        studio.inspectError = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help(L10n.t(.dismiss, language: lang))
                    .accessibilityLabel(L10n.t(.dismiss, language: lang))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(FramePalette.errorRed.opacity(0.08))
                .overlay(alignment: .bottom) { Divider() }
            }

            if let media = studio.media {
                ZStack(alignment: .bottom) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            // Hero QuickTime-style Cinema Preview Stage
                            VideoPreviewView(studio: studio, media: media)

                            // Title + Clean Mode Switcher Row
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(media.title)
                                        .font(.system(size: 16, weight: .semibold))
                                        .lineLimit(2)
                                        .truncationMode(.tail)
                                        .textSelection(.enabled)
                                        .help(media.title)

                                    HStack(spacing: 6) {
                                        if !media.uploader.isEmpty {
                                            Text(media.uploader)
                                                .foregroundStyle(.secondary)
                                                .lineLimit(1)
                                        }
                                        if !media.uploader.isEmpty && !media.availableResolutions.isEmpty {
                                            Text("·")
                                                .foregroundStyle(.tertiary)
                                        }
                                        if !media.availableResolutions.isEmpty {
                                            let topRes = media.availableResolutions.prefix(3).map { "\($0)p" }.joined(separator: " / ")
                                            Text(L10n.upToResolution(badge: media.resolutionBadge, list: topRes, language: lang))
                                                .foregroundStyle(.tertiary)
                                                .lineLimit(1)
                                        }
                                    }
                                    .font(.system(size: 12))
                                }

                                Spacer(minLength: 10)

                                if let webURL = URL(string: media.webpageURL) {
                                    Button {
                                        NSWorkspace.shared.open(webURL)
                                    } label: {
                                        Image(systemName: "arrow.up.right")
                                            .flipsForRightToLeftLayoutDirection(true)
                                            .font(.system(size: 11.5, weight: .medium))
                                            .foregroundStyle(.secondary)
                                            .frame(width: 26, height: 26)
                                            .background(Color.primary.opacity(0.05), in: Circle())
                                    }
                                    .buttonStyle(.plain)
                                    .help(L10n.t(.openOriginalWebpage, language: lang))
                                    .accessibilityLabel(L10n.t(.openOriginalWebpage, language: lang))
                                }
                            }

                            // QuickTime Trim-inspired Timeline & Multi-Cut Controls
                            CutControlsView(studio: studio, media: media)
                        }
                        .padding(.horizontal, 26)
                        .padding(.top, 18)
                        .padding(.bottom, 92) // Breathing room above floating Liquid Glass dock
                    }

                    // Floating Liquid Glass Action Dock
                    floatingActionDock
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)
                }
            } else {
                calmEmptyState
            }
        }
    }

    // MARK: - Floating Liquid Glass Action Dock

    private var floatingActionDock: some View {
        ViewThatFits(in: .horizontal) {
            dockContent(compact: false)
            dockContent(compact: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(maxWidth: 680)
        .liquidGlass(cornerRadius: 999)
    }

    private func dockContent(compact: Bool) -> some View {
        HStack(spacing: compact ? 6 : 10) {
            // Format Preset Menu
            Menu {
                ForEach(DownloadPreset.allCases) { preset in
                    Button {
                        studio.selectedPreset = preset
                    } label: {
                        HStack {
                            Text(preset.displayName(in: lang))
                            if studio.selectedPreset == preset {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 5) {
                    Text(compact ? studio.selectedPreset.shortLabel(in: lang) : studio.selectedPreset.displayName(in: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal, compact ? 8 : 10)
                .padding(.vertical, 6)
                .background(Color.primary.opacity(0.05), in: Capsule())
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .help(studio.selectedPreset.subtitle(in: lang))

            // Resolution Cap Menu (hidden for audio-only & GIF presets)
            if !studio.selectedPreset.isAudioOnly && studio.selectedPreset != .animatedGIF {
                Divider()
                    .frame(height: 18)

                Menu {
                    ForEach(MaxResolution.allCases) { res in
                        Button {
                            studio.selectedMaxResolution = res
                        } label: {
                            HStack {
                                Text(res.label(in: lang))
                                if studio.selectedMaxResolution == res {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(compact ? studio.selectedMaxResolution.shortLabel(in: lang) : studio.selectedMaxResolution.label(in: lang))
                            .font(.system(size: 12.5, weight: .medium))
                            .lineLimit(1)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, compact ? 7 : 9)
                    .padding(.vertical, 6)
                    .background(Color.primary.opacity(0.05), in: Capsule())
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }

            Divider()
                .frame(height: 18)

            // Restrained Watermark-Free Indicator Toggle
            Button {
                studio.noWatermark.toggle()
            } label: {
                HStack(spacing: 6) {
                    Circle()
                        .fill(studio.noWatermark ? FramePalette.cleanGreen : Color.primary.opacity(0.22))
                        .frame(width: 7, height: 7)
                    if !compact {
                        Text(L10n.t(.noWatermark, language: lang))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(studio.noWatermark ? .primary : .secondary)
                            .lineLimit(1)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(studio.noWatermark ? .primary : .secondary)
                    }
                }
                .padding(.horizontal, compact ? 8 : 10)
                .padding(.vertical, 6)
                .background(Color.primary.opacity(studio.noWatermark ? 0.055 : 0.025), in: Capsule())
            }
            .buttonStyle(.plain)
            .fixedSize()
            .help(L10n.t(.noWatermarkHelp, language: lang))
            .accessibilityLabel(L10n.t(.noWatermark, language: lang))

            Spacer(minLength: 6)

            // Primary Apple Pill Download Button
            Button {
                studio.startDownload()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: studio.downloadMode == .cuts ? "scissors" : "arrow.down")
                        .font(.system(size: 11.5, weight: .bold))
                    Text(downloadButtonLabel)
                        .lineLimit(1)
                }
            }
            .buttonStyle(FramePrimaryPillStyle())
            .fixedSize()
            .keyboardShortcut(.return, modifiers: .command)
            .help("\(downloadButtonLabel) (⌘↩)")
        }
    }

    private var downloadButtonLabel: String {
        if studio.downloadMode == .cuts {
            return L10n.downloadClips(count: studio.cuts.count, language: lang)
        }
        return L10n.t(studio.selectedPreset.isAudioOnly ? .downloadAudio : .download, language: lang)
    }

    // MARK: - Calm Apple-Minimalist Empty State

    private var calmEmptyState: some View {
        VStack(spacing: 22) {
            Spacer()

            FrameBrandMedallion(size: 72)
                .scaleEffect(studio.isInspecting ? 0.96 : 1.0)
                .opacity(studio.isInspecting ? 0.85 : 1.0)
                .animation(
                    studio.isInspecting
                        ? .easeInOut(duration: 0.7).repeatForever(autoreverses: true)
                        : .easeOut(duration: 0.2),
                    value: studio.isInspecting
                )

            VStack(spacing: 7) {
                Text(L10n.t(studio.isInspecting ? .emptyInspecting : .emptyHeadline, language: lang))
                    .font(.system(size: 22, weight: .semibold, design: .default))
                    .tracking(-0.3)

                Text(L10n.t(.emptySubtitle, language: lang))
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            if !studio.isInspecting {
                VStack(spacing: 10) {
                    if let clipURL = studio.clipboardDetectedURL {
                        let plat = VideoPlatform.detect(from: clipURL)
                        Button {
                            studio.loadAndInspect(url: clipURL)
                        } label: {
                            HStack(spacing: 7) {
                                Image(systemName: plat.symbolName)
                                    .font(.system(size: 12, weight: .semibold))
                                Text(L10n.inspectCopiedLink(platform: plat.localizedName(in: lang), language: lang))
                            }
                        }
                        .buttonStyle(FramePrimaryPillStyle())

                        HStack(spacing: 6) {
                            Text(clipURL)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .frame(maxWidth: 340)
                                .environment(\.layoutDirection, .leftToRight)

                            Button {
                                withAnimation(.easeOut(duration: 0.16)) {
                                    studio.dismissClipboardBanner()
                                }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 11.5))
                                    .foregroundStyle(.tertiary)
                            }
                            .buttonStyle(.plain)
                            .help(L10n.t(.dismiss, language: lang))
                            .accessibilityLabel(L10n.t(.dismiss, language: lang))
                        }
                    } else {
                        Button {
                            studio.pasteAndInspectFromClipboard()
                        } label: {
                            HStack(spacing: 7) {
                                Image(systemName: "doc.on.clipboard")
                                    .font(.system(size: 12))
                                Text(L10n.t(.pasteFromClipboard, language: lang))
                                Text("⌘⇧V")
                                    .font(.system(size: 10.5, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(FrameGlassPillButtonStyle())
                    }
                }
                .padding(.top, 4)
            }

            Spacer()

            // Whisper-quiet footer hint
            HStack(spacing: 16) {
                Label(L10n.t(.emptyFooterDropHint, language: lang), systemImage: "arrow.down.doc")
                Text("·")
                Label(L10n.t(.emptyFooterMenuBarActive, language: lang), systemImage: "menubar.rectangle")
            }
            .font(.system(size: 11))
            .foregroundStyle(.tertiary)
            .padding(.bottom, 18)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func handleDroppedProviders(_ providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            if provider.canLoadObject(ofClass: URL.self) {
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    guard let urlString = url?.absoluteString else { return }
                    Task { @MainActor in
                        studio.loadAndInspect(url: urlString)
                    }
                }
                return true
            }
            if provider.canLoadObject(ofClass: NSString.self) {
                _ = provider.loadObject(ofClass: NSString.self) { item, _ in
                    guard let str = item as? String else { return }
                    Task { @MainActor in
                        studio.loadAndInspect(url: str)
                    }
                }
                return true
            }
        }
        return false
    }
}
