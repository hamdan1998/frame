import SwiftUI
import AppKit

struct MenuBarPopoverView: View {
    @Bindable var studio: StudioViewModel
    @Bindable var downloadManager: DownloadManager
    @Bindable var settings: AppSettings
    let onOpenMainWindow: () -> Void

    @ViewState private var quickURL: String = ""
    @ViewState private var useQuickCut: Bool = false
    @ViewState private var cutStart: String = "00:00"
    @ViewState private var cutEnd: String = "00:30"
    @ViewState private var preset: DownloadPreset = .editingMP4
    @ViewState private var maxRes: MaxResolution = .unlimited
    @ViewState private var feedback: String? = nil

    private var lang: AppLanguage { settings.appLanguage }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Serene Frame header
            HStack(spacing: 8) {
                FrameBrandMedallion(size: 22)
                Text(L10n.t(.appName, language: lang))
                    .font(.system(size: 13.5, weight: .semibold))
                Spacer()
                Button(L10n.t(.menuBarOpenWindow, language: lang)) {
                    onOpenMainWindow()
                }
                .buttonStyle(.plain)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(FramePalette.accent)
            }

            // Glass pill URL field
            HStack(spacing: 6) {
                TextField(L10n.t(.menuBarLinkPlaceholder, language: lang), text: $quickURL)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .onSubmit { startQuickDownload() }

                if !quickURL.isEmpty {
                    Button { quickURL = ""; feedback = nil } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                    .help(L10n.t(.omnibarClearLink, language: lang))
                    .accessibilityLabel(L10n.t(.omnibarClearLink, language: lang))
                } else {
                    Button(L10n.t(.paste, language: lang)) {
                        if let s = NSPasteboard.general.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
                           !s.isEmpty {
                            quickURL = s
                            feedback = nil
                        } else {
                            feedback = L10n.t(.errorEnterValidLinkFirst, language: lang)
                        }
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(FramePalette.hairline, lineWidth: 0.6))

            // Preset, Quality & Trim toggle
            HStack(spacing: 7) {
                Picker(L10n.t(.presetLabel, language: lang), selection: $preset) {
                    ForEach(DownloadPreset.allCases) { p in
                        Text(p.displayName(in: lang)).tag(p)
                    }
                }
                .labelsHidden()
                .controlSize(.small)

                if !preset.isAudioOnly && preset != .animatedGIF {
                    Picker(L10n.t(.qualityLabel, language: lang), selection: $maxRes) {
                        ForEach(MaxResolution.allCases) { r in
                            Text(r.shortLabel(in: lang)).tag(r)
                        }
                    }
                    .labelsHidden()
                    .controlSize(.small)
                    .frame(width: 68)
                }

                Spacer()

                Toggle(L10n.t(.modeTrim, language: lang), isOn: $useQuickCut)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 11.5))
            }

            if useQuickCut {
                HStack(spacing: 7) {
                    Text(L10n.t(.trimIn, language: lang))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                    TextField("00:00", text: $cutStart)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 11.5, design: .monospaced))
                        .frame(width: 72)
                    Text(L10n.t(.trimOut, language: lang))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                    TextField("00:30", text: $cutEnd)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 11.5, design: .monospaced))
                        .frame(width: 72)
                    Spacer()
                }
                .environment(\.layoutDirection, .leftToRight)
            }

            // Primary actions
            HStack(spacing: 8) {
                Button {
                    startQuickDownload()
                } label: {
                    Text(useQuickCut
                         ? L10n.downloadClips(count: 1, language: lang)
                         : L10n.t(.download, language: lang))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(FramePrimaryPillStyle(isDisabled: quickURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
                .disabled(quickURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Button(L10n.t(.menuBarTrimInFrame, language: lang)) {
                    let target = quickURL.trimmingCharacters(in: .whitespacesAndNewlines)
                    onOpenMainWindow()
                    if !target.isEmpty {
                        studio.loadAndInspect(url: target)
                    }
                }
                .buttonStyle(FrameGlassPillButtonStyle())
                .disabled(quickURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if let feedback {
                Text(feedback)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Divider()

            // Mini recent downloads
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(L10n.t(downloadManager.activeCount > 0 ? .filterActive : .menuBarRecent, language: lang))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(L10n.t(.menuBarOpenFolder, language: lang)) {
                        settings.ensureOutputDirectoryExists()
                        NSWorkspace.shared.open(settings.outputDirectoryURL)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                }

                if downloadManager.jobs.isEmpty {
                    Text(L10n.t(.menuBarReadyForLinks, language: lang))
                        .font(.system(size: 11.5))
                        .foregroundStyle(.tertiary)
                        .padding(.vertical, 4)
                } else {
                    ForEach(downloadManager.jobs.prefix(4)) { job in
                        miniRow(job)
                    }
                }
            }

            Divider()

            HStack {
                Button {
                    settings.noWatermark.toggle()
                    studio.noWatermark = settings.noWatermark
                } label: {
                    HStack(spacing: 5) {
                        Circle()
                            .fill(settings.noWatermark ? FramePalette.cleanGreen : Color.primary.opacity(0.2))
                            .frame(width: 6, height: 6)
                        Text(L10n.t(.noWatermark, language: lang))
                            .font(.system(size: 10.5))
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
                .help(L10n.t(.noWatermarkHelp, language: lang))

                Spacer()
                Button(L10n.t(.menuBarQuitFrame, language: lang)) {
                    NSApp.terminate(nil)
                }
                .buttonStyle(.plain)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(width: 344)
        .environment(\.layoutDirection, lang.resolved.layoutDirection)
        .environment(\.locale, lang.locale)
        .onAppear {
            preset = settings.defaultPreset
            maxRes = settings.defaultMaxResolution
            if quickURL.isEmpty,
               let clip = NSPasteboard.general.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
               let sanitized = YTDLPService.sanitizeURL(clip),
               (clip.lowercased().hasPrefix("http://") || clip.lowercased().hasPrefix("https://") || StudioViewModel.isLikelyVideoLink(sanitized)) {
                quickURL = sanitized
            }
        }
    }

    private func miniRow(_ job: DownloadJob) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(job.title)
                    .font(.system(size: 11.5))
                    .lineLimit(1)
                Spacer()
                if job.status == .completed {
                    Button {
                        downloadManager.revealInFinder(job: job)
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 10.5))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help(L10n.t(.actionShowInFinder, language: lang))
                    .accessibilityLabel(L10n.t(.actionShowInFinder, language: lang))
                } else if job.status.isActive {
                    Text("\(Int((job.progress * 100).rounded()))%")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(FramePalette.accent)
                } else if case .failed = job.status {
                    Circle().fill(FramePalette.errorRed).frame(width: 6, height: 6)
                } else {
                    Circle().fill(Color.secondary.opacity(0.45)).frame(width: 6, height: 6)
                }
            }
            if job.status.isActive {
                ProgressView(value: job.progress, total: 1.0)
                    .progressViewStyle(.linear)
                    .tint(FramePalette.accent)
                    .scaleEffect(x: 1, y: 0.72, anchor: .center)
            }
        }
        .padding(.vertical, 2)
    }

    private func startQuickDownload() {
        var cut: CutSegment? = nil
        if useQuickCut {
            guard let s = Timecode.parse(cutStart),
                  let e = Timecode.parse(cutEnd),
                  e > s else {
                feedback = L10n.t(.menuBarInvalidTimestamps, language: lang)
                return
            }
            cut = CutSegment(label: L10n.t(.clipDefaultSingle, language: lang), startTime: s, endTime: e)
        }

        if downloadManager.enqueueQuickURL(quickURL, cut: cut, preset: preset, maxResolution: maxRes) {
            feedback = L10n.t(.menuBarDownloadingBackground, language: lang)
            quickURL = ""
        } else {
            feedback = L10n.t(.menuBarInvalidURL, language: lang)
        }
    }
}
