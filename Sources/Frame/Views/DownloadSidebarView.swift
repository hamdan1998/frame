import SwiftUI
import AppKit

enum SidebarQueueFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case active = "Active"
    case done = "Done"
    var id: String { rawValue }

    func localizedLabel(in language: AppLanguage) -> String {
        switch self {
        case .all: return L10n.t(.filterAll, language: language)
        case .active: return L10n.t(.filterActive, language: language)
        case .done: return L10n.t(.filterDone, language: language)
        }
    }
}

struct DownloadSidebarView: View {
    @Bindable var downloadManager: DownloadManager
    @Bindable var settings: AppSettings
    @Bindable var studio: StudioViewModel

    @ViewState private var filter: SidebarQueueFilter = .all
    @ViewState private var showBatchSheet = false
    @ViewState private var batchInput = ""

    private var lang: AppLanguage { settings.appLanguage }

    private var filteredJobs: [DownloadJob] {
        switch filter {
        case .all: return downloadManager.jobs
        case .active: return downloadManager.activeJobs
        case .done: return downloadManager.completedJobs
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Minimal translucent sidebar header
            HStack(spacing: 8) {
                Text(L10n.t(.downloadsTitle, language: lang))
                    .font(.system(size: 13, weight: .semibold))
                if downloadManager.activeCount > 0 {
                    Text("\(downloadManager.activeCount)")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(FramePalette.accent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1.5)
                        .background(FramePalette.accent.opacity(0.12), in: Capsule())
                }

                Spacer()

                Button {
                    showBatchSheet = true
                } label: {
                    Image(systemName: "text.badge.plus")
                        .font(.system(size: 12.5))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(L10n.t(.batchPasteHelp, language: lang))
                .accessibilityLabel(L10n.t(.batchTitle, language: lang))

                if downloadManager.jobs.contains(where: { $0.status.isTerminal }) {
                    Button(L10n.t(.clear, language: lang)) {
                        downloadManager.clearFinished()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Picker(L10n.t(.filterPickerLabel, language: lang), selection: $filter) {
                ForEach(SidebarQueueFilter.allCases) { f in
                    Text(f.localizedLabel(in: lang)).tag(f)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .controlSize(.small)
            .padding(.horizontal, 14)
            .padding(.bottom, 10)

            Divider()

            if filteredJobs.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 26, weight: .ultraLight))
                        .foregroundStyle(.tertiary)
                    Text(L10n.t(filter == .active ? .sidebarEmptyActive : .sidebarEmptyAll, language: lang))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(L10n.t(.sidebarEmptyHint, language: lang))
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(filteredJobs) { job in
                            SidebarJobRow(
                                job: job,
                                language: lang,
                                onCancel: { downloadManager.cancel(jobID: job.id) },
                                onRetry: { downloadManager.retry(jobID: job.id) },
                                onReveal: { downloadManager.revealInFinder(job: job) },
                                onOpen: { downloadManager.openOutputFile(job: job) },
                                onCopyFile: {
                                    if downloadManager.copyFileToClipboard(job: job) {
                                        studio.showToast(L10n.t(.toastCopiedFile, language: lang))
                                    }
                                },
                                onRemove: { downloadManager.remove(jobID: job.id) }
                            )
                        }
                    }
                    .padding(10)
                }
            }

            Divider()

            // Quiet output destination footer
            HStack(spacing: 6) {
                Button {
                    settings.ensureOutputDirectoryExists()
                    NSWorkspace.shared.open(settings.outputDirectoryURL)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "folder")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                        Text(settings.outputDirectoryURL.lastPathComponent)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
                .help(L10n.openPathHelp(path: settings.outputDirectoryPath, language: lang))

                Spacer()

                Text(L10n.savedCount(count: downloadManager.completedJobs.count, language: lang))
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
        }
        .background(.ultraThinMaterial)
        .sheet(isPresented: $showBatchSheet) {
            batchSheet
                .environment(\.layoutDirection, lang.resolved.layoutDirection)
                .environment(\.locale, lang.locale)
        }
    }

    private var detectedBatchLinkCount: Int {
        batchInput
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && YTDLPService.sanitizeURL($0) != nil }
            .count
    }

    private var batchSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(L10n.t(.batchTitle, language: lang))
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                Button(L10n.t(.pasteClipboard, language: lang)) {
                    if let s = NSPasteboard.general.string(forType: .string), !s.isEmpty {
                        batchInput = batchInput.isEmpty ? s : (batchInput + "\n" + s)
                    } else {
                        studio.showToast(L10n.t(.errorEnterValidLinkFirst, language: lang))
                    }
                }
                .controlSize(.small)
            }

            Text(L10n.batchSubtitle(preset: studio.selectedPreset.displayName(in: lang), language: lang))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            TextEditor(text: $batchInput)
                .font(.system(size: 12, design: .monospaced))
                .frame(height: 160)
                .padding(6)
                .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(FramePalette.hairlineStrong, lineWidth: 0.75))
                .environment(\.layoutDirection, .leftToRight)

            HStack {
                Button(L10n.t(.cancel, language: lang)) { showBatchSheet = false }
                    .keyboardShortcut(.cancelAction)

                if detectedBatchLinkCount > 0 {
                    Text("\(detectedBatchLinkCount)")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(FramePalette.accent)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(FramePalette.accent.opacity(0.12), in: Capsule())
                        .padding(.leading, 4)
                }

                Spacer()
                Button(L10n.t(.downloadAll, language: lang)) {
                    let count = downloadManager.enqueueBatchURLs(
                        batchInput,
                        preset: studio.selectedPreset,
                        maxResolution: studio.selectedMaxResolution
                    )
                    if count > 0 {
                        batchInput = ""
                        showBatchSheet = false
                        studio.showToast(L10n.queuedLinks(count: count, language: lang))
                    } else {
                        studio.showToast(L10n.t(.errorEnterValidLinkFirst, language: lang))
                    }
                }
                .buttonStyle(FramePrimaryPillStyle(isDisabled: detectedBatchLinkCount == 0))
                .disabled(detectedBatchLinkCount == 0)
            }
        }
        .padding(20)
        .frame(width: 460)
    }
}

struct SidebarJobRow: View {
    let job: DownloadJob
    let language: AppLanguage
    let onCancel: () -> Void
    let onRetry: () -> Void
    let onReveal: () -> Void
    let onOpen: () -> Void
    let onCopyFile: () -> Void
    let onRemove: () -> Void

    @ViewState private var isHovering = false

    var body: some View {
        let content = VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 9) {
                // Crisp 16:10 thumbnail (bounded via overlay so tall portrait thumbs never inflate row bounds)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.primary.opacity(0.06))
                    .overlay {
                        if let thumb = job.thumbnailURL {
                            AsyncImage(url: thumb) { phase in
                                if case .success(let img) = phase {
                                    img.resizable().aspectRatio(contentMode: .fill)
                                } else {
                                    Image(systemName: job.platform.symbolName)
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        } else {
                            Image(systemName: job.platform.symbolName)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 46, height: 32)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(FramePalette.hairline, lineWidth: 0.5)
                    )

                VStack(alignment: .leading, spacing: 2.5) {
                    Text(job.title)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Text(job.preset.shortLabel(in: language))
                        if !job.preset.isAudioOnly && job.preset != .animatedGIF {
                            Text("·")
                            Text(job.maxResolution.shortLabel(in: language))
                        }
                        if let cut = job.cut {
                            Text("·")
                            Text(cut.formattedRange)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(FramePalette.accent)
                                .environment(\.layoutDirection, .leftToRight)
                        }
                    }
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                }

                Spacer(minLength: 4)

                rowActions
            }

            if job.status.isActive {
                VStack(alignment: .leading, spacing: 3) {
                    ProgressView(value: job.progress, total: 1.0)
                        .progressViewStyle(.linear)
                        .tint(FramePalette.accent)
                        .scaleEffect(x: 1, y: 0.72, anchor: .center)

                    HStack(spacing: 5) {
                        Text(job.statusDetail)
                            .lineLimit(1)
                        Spacer()
                        if !job.speedText.isEmpty {
                            Text(job.speedText)
                                .font(.system(size: 10, design: .monospaced))
                        }
                        Text("\(Int((job.progress * 100).rounded()))%")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                }
            } else {
                HStack(spacing: 5) {
                    if case .failed = job.status {
                        Circle().fill(FramePalette.errorRed).frame(width: 5.5, height: 5.5)
                        Text(job.statusDetail)
                            .foregroundStyle(FramePalette.errorRed)
                            .lineLimit(2)
                    } else if job.status == .completed {
                        Circle().fill(FramePalette.cleanGreen).frame(width: 5.5, height: 5.5)
                        Text(job.fileSizeText.isEmpty ? L10n.t(.statusSaved, language: language) : job.fileSizeText)
                            .foregroundStyle(.tertiary)
                    } else {
                        Text(job.statusDetail)
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                }
                .font(.system(size: 10.5))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isHovering ? Color.primary.opacity(0.055) : Color.clear)
        )
        .onHover { hovering in
            isHovering = hovering
        }

        if job.status == .completed, let fileURL = job.outputFileURL, job.fileExistsOnDisk {
            content.draggable(fileURL)
        } else {
            content
        }
    }

    @ViewBuilder
    private var rowActions: some View {
        let exists = job.fileExistsOnDisk
        HStack(spacing: 5) {
            if job.status.isActive {
                Button(action: onCancel) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 20, height: 20)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help(L10n.t(.cancel, language: language))
                .accessibilityLabel(L10n.t(.cancel, language: language))
            } else if job.status == .completed {
                Button(action: onOpen) {
                    Image(systemName: "play.fill")
                        .flipsForRightToLeftLayoutDirection(false)
                        .font(.system(size: 9.5))
                        .foregroundStyle(exists ? .primary : .tertiary)
                        .frame(width: 22, height: 22)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(!exists)
                .help(L10n.t(.open, language: language))
                .accessibilityLabel(L10n.t(.open, language: language))

                Button(action: onCopyFile) {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundStyle(exists ? .secondary : .tertiary)
                        .frame(width: 22, height: 22)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(!exists)
                .help(L10n.t(.actionCopyFileHelp, language: language))
                .accessibilityLabel(L10n.t(.actionCopyFileHelp, language: language))

                Button(action: onReveal) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help(L10n.t(.actionShowInFinder, language: language))
                .accessibilityLabel(L10n.t(.actionShowInFinder, language: language))

                if isHovering {
                    Button(action: onRemove) {
                        Image(systemName: "xmark")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(.tertiary)
                            .frame(width: 18, height: 18)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(L10n.t(.actionRemoveFromList, language: language))
                    .accessibilityLabel(L10n.t(.actionRemoveFromList, language: language))
                }
            } else {
                Button(action: onRetry) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(FramePalette.accent)
                        .frame(width: 22, height: 22)
                        .background(FramePalette.accent.opacity(0.10), in: Circle())
                }
                .buttonStyle(.plain)
                .help(L10n.t(.retry, language: language))
                .accessibilityLabel(L10n.t(.retry, language: language))

                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.tertiary)
                        .frame(width: 18, height: 18)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(L10n.t(.actionRemoveFromList, language: language))
                .accessibilityLabel(L10n.t(.actionRemoveFromList, language: language))
            }
        }
    }
}
