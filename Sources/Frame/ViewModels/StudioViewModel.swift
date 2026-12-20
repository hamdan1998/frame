import Foundation
import AVFoundation
import AppKit
import Observation

public enum StudioDownloadMode: String, CaseIterable, Identifiable, Sendable {
    case fullVideo = "Full Video"
    case cuts = "Trim"
    public var id: String { rawValue }
}

public enum PreviewPlayerState: Equatable, Sendable {
    case idle
    case loading
    case ready
    case fallbackThumbnail
}

@MainActor
@Observable
public final class StudioViewModel {
    public var urlInput: String = ""
    public var isInspecting: Bool = false
    public var inspectError: String? = nil
    public var media: InspectedMedia? = nil

    public var downloadMode: StudioDownloadMode = .fullVideo
    public var cuts: [CutSegment] = []
    public var selectedCutID: UUID? = nil

    public var selectedPreset: DownloadPreset
    public var selectedMaxResolution: MaxResolution
    public var noWatermark: Bool
    public var cutPrecision: CutPrecision

    // Live AVPlayer Preview State
    public private(set) var player: AVPlayer? = nil
    private var audioPlayer: AVPlayer? = nil
    public private(set) var playerState: PreviewPlayerState = .idle
    public var currentTime: Double = 0
    public var isPlaying: Bool = false
    public var isMuted: Bool = false
    public var loopActiveCut: Bool = true
    public var playbackRate: Float = 1.0
    public var timelineZoom: Double = 1.0
    public var isCapturingFrame: Bool = false

    // Sidebar & modal visibility
    public var isDownloadsSidebarOpen: Bool = false
    public var isSettingsOpen: Bool = false
    public var omnibarFocusToken: Int = 0

    // Clipboard helper
    public var clipboardDetectedURL: String? = nil
    private var lastDismissedClipboardURL: String? = nil

    // Subtle floating feedback pill
    public var toastMessage: String? = nil
    private var toastTask: Task<Void, Never>? = nil

    private let settings: AppSettings
    private let downloadManager: DownloadManager
    private var inspectTask: Task<Void, Never>? = nil
    private var timeObserverToken: Any? = nil
    private var statusObservation: NSKeyValueObservation? = nil
    private var rateObservation: NSKeyValueObservation? = nil
    private var endObserver: NSObjectProtocol? = nil
    private var isScrubbing: Bool = false
    private var hasUserEditedCuts: Bool = false

    public var isLiveMedia: Bool {
        media?.isLive ?? false
    }

    public var language: AppLanguage {
        settings.appLanguage
    }

    public var canTrim: Bool {
        effectiveDuration >= 1.0 && !isLiveMedia
    }

    public func focusOmnibar() {
        omnibarFocusToken &+= 1
    }

    public func resetTimelineZoom() {
        timelineZoom = 1.0
    }

    public var detectedInputPlatform: VideoPlatform? {
        guard let clean = YTDLPService.sanitizeURL(urlInput) else { return nil }
        return VideoPlatform.detect(from: clean)
    }

    public var activeCut: CutSegment? {
        if let id = selectedCutID, let found = cuts.first(where: { $0.id == id }) {
            return found
        }
        return cuts.first
    }

    public var effectiveDuration: Double {
        if let m = media, m.duration > 0 { return m.duration }
        if let dur = player?.currentItem?.duration, dur.isNumeric, dur.seconds > 0 {
            return dur.seconds
        }
        return 0
    }

    public init(settings: AppSettings, downloadManager: DownloadManager) {
        self.settings = settings
        self.downloadManager = downloadManager
        self.selectedPreset = settings.defaultPreset
        self.selectedMaxResolution = settings.defaultMaxResolution
        self.noWatermark = settings.noWatermark
        self.cutPrecision = settings.cutPrecision
        self.isDownloadsSidebarOpen = !downloadManager.activeJobs.isEmpty
    }

    public func checkClipboard() {
        guard let str = NSPasteboard.general.string(forType: .string)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !str.isEmpty,
              str != lastDismissedClipboardURL,
              str != urlInput,
              str != media?.originalURL,
              let sanitized = YTDLPService.sanitizeURL(str),
              Self.isLikelyVideoLink(sanitized) else {
            return
        }
        clipboardDetectedURL = sanitized
    }

    public func dismissClipboardBanner() {
        lastDismissedClipboardURL = clipboardDetectedURL
        clipboardDetectedURL = nil
    }

    public func pasteAndInspectFromClipboard() {
        if let str = NSPasteboard.general.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
           !str.isEmpty {
            urlInput = str
            clipboardDetectedURL = nil
            inspectCurrentURL()
        } else {
            showToast(L10n.t(.errorEnterValidLinkFirst, language: language))
        }
    }

    public func loadAndInspect(url: String) {
        urlInput = url.trimmingCharacters(in: .whitespacesAndNewlines)
        clipboardDetectedURL = nil
        inspectCurrentURL()
    }

    public func clearWorkspace() {
        inspectTask?.cancel()
        teardownPlayer()
        media = nil
        urlInput = ""
        inspectError = nil
        isInspecting = false
        cuts = []
        selectedCutID = nil
        downloadMode = .fullVideo
    }

    public func inspectCurrentURL() {
        guard let cleanURL = YTDLPService.sanitizeURL(urlInput) else {
            inspectError = L10n.t(.errorInvalidLinkPrompt, language: language)
            return
        }

        inspectTask?.cancel()
        teardownPlayer()

        isInspecting = true
        inspectError = nil
        let cookies = settings.cookiesSource
        let customYtdlp = settings.customYtdlpPath
        let customFfmpeg = settings.customFfmpegPath
        let lang = settings.appLanguage

        inspectTask = Task { [weak self] in
            guard let self else { return }
            let binaries = BinaryResolver.resolve(customYtdlp: customYtdlp, customFfmpeg: customFfmpeg)
            do {
                let inspected = try await YTDLPService.inspect(
                    url: cleanURL,
                    cookiesSource: cookies,
                    binaries: binaries,
                    language: lang
                )
                guard !Task.isCancelled else { return }
                self.applyInspectedMedia(inspected)
            } catch ProcessRunnerError.cancelled {
                // Ignore superseded inspect
            } catch {
                guard !Task.isCancelled else { return }
                self.isInspecting = false
                self.inspectError = error.localizedDescription
            }
        }
    }

    private func applyInspectedMedia(_ inspected: InspectedMedia) {
        self.media = inspected
        self.isInspecting = false
        self.inspectError = nil
        self.currentTime = 0
        self.downloadMode = .fullVideo
        self.playbackRate = 1.0
        self.timelineZoom = 1.0
        self.hasUserEditedCuts = false

        if inspected.duration >= 1.0 && !inspected.isLive {
            let dur = inspected.duration
            let defaultEnd = dur > 60 ? min(dur, 30.0) : dur
            let initialCut = CutSegment(
                label: L10n.defaultClipName(index: 1, language: language),
                startTime: 0,
                endTime: defaultEnd
            )
            self.cuts = [initialCut]
            self.selectedCutID = initialCut.id
        } else {
            self.cuts = []
            self.selectedCutID = nil
        }

        setupPreviewPlayer(for: inspected)
    }

    private func setupPreviewPlayer(for media: InspectedMedia) {
        teardownPlayer()

        guard let streamURL = media.previewStreamURL else {
            playerState = .fallbackThumbnail
            return
        }

        playerState = .loading

        var options: [String: Any] = [:]
        if !media.previewHeaders.isEmpty {
            options["AVURLAssetHTTPHeaderFieldsKey"] = media.previewHeaders
        }

        let asset = AVURLAsset(url: streamURL, options: options)
        let item = AVPlayerItem(asset: asset)
        item.preferredForwardBufferDuration = 6.0

        let avPlayer = AVPlayer(playerItem: item)
        avPlayer.isMuted = isMuted
        avPlayer.automaticallyWaitsToMinimizeStalling = true
        self.player = avPlayer

        if let audioURL = media.previewAudioURL {
            var audioOpts: [String: Any] = [:]
            if !media.previewAudioHeaders.isEmpty {
                audioOpts["AVURLAssetHTTPHeaderFieldsKey"] = media.previewAudioHeaders
            }
            let audioAsset = AVURLAsset(url: audioURL, options: audioOpts)
            let audioItem = AVPlayerItem(asset: audioAsset)
            audioItem.preferredForwardBufferDuration = 6.0
            let companion = AVPlayer(playerItem: audioItem)
            companion.isMuted = isMuted
            companion.automaticallyWaitsToMinimizeStalling = true
            self.audioPlayer = companion
        }

        statusObservation = item.observe(\.status, options: [.new, .initial]) { [weak self] playerItem, _ in
            let st = playerItem.status
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch st {
                case .readyToPlay:
                    self.playerState = .ready
                    // If metadata reported 0 duration (e.g. direct stream), initialize default cut once AVPlayer learns duration
                    if !self.hasUserEditedCuts, self.cuts.isEmpty, self.canTrim {
                        let dur = self.effectiveDuration
                        let defaultEnd = dur > 60 ? min(dur, 30.0) : dur
                        let initialCut = CutSegment(
                            label: L10n.defaultClipName(index: 1, language: self.language),
                            startTime: 0,
                            endTime: defaultEnd
                        )
                        self.cuts = [initialCut]
                        self.selectedCutID = initialCut.id
                    }
                case .failed:
                    self.playerState = .fallbackThumbnail
                default:
                    break
                }
            }
        }

        rateObservation = avPlayer.observe(\.timeControlStatus, options: [.new]) { [weak self] pl, _ in
            let playing = pl.timeControlStatus == .playing
            Task { @MainActor [weak self] in
                self?.isPlaying = playing
            }
        }

        let interval = CMTime(seconds: 0.05, preferredTimescale: 600)
        timeObserverToken = avPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] cmTime in
            let secs = cmTime.seconds
            guard secs.isFinite else { return }
            MainActor.assumeIsolated {
                guard let self, !self.isScrubbing else { return }
                self.currentTime = secs

                if self.isPlaying, let ap = self.audioPlayer {
                    let aSecs = ap.currentTime().seconds
                    if aSecs.isFinite, abs(aSecs - secs) > 0.22 {
                        ap.seek(to: CMTime(seconds: secs, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
                    }
                }

                if self.isPlaying,
                   self.downloadMode == .cuts,
                   self.loopActiveCut,
                   let cut = self.activeCut,
                   cut.duration > 0.3,
                   secs >= cut.endTime - 0.04 {
                    self.seek(to: cut.startTime, resumeIfPlaying: true)
                }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                if self.downloadMode == .cuts, self.loopActiveCut, let cut = self.activeCut {
                    self.seek(to: cut.startTime, resumeIfPlaying: true)
                } else {
                    self.isPlaying = false
                }
            }
        }
    }

    public func teardownPlayer() {
        if let token = timeObserverToken, let pl = player {
            pl.removeTimeObserver(token)
        }
        timeObserverToken = nil
        statusObservation?.invalidate()
        statusObservation = nil
        rateObservation?.invalidate()
        rateObservation = nil
        if let obs = endObserver {
            NotificationCenter.default.removeObserver(obs)
        }
        endObserver = nil
        player?.pause()
        player = nil
        audioPlayer?.pause()
        audioPlayer = nil
        isPlaying = false
        playerState = .idle
    }

    public func togglePlayPause() {
        guard let player, playerState == .ready else { return }
        if isPlaying {
            player.pause()
            audioPlayer?.pause()
            isPlaying = false
        } else {
            if downloadMode == .cuts, let cut = activeCut {
                if currentTime < cut.startTime || currentTime >= cut.endTime - 0.1 {
                    seek(to: cut.startTime, resumeIfPlaying: false)
                }
            } else if effectiveDuration > 0, currentTime >= effectiveDuration - 0.1 {
                seek(to: 0, resumeIfPlaying: false)
            }
            let cm = CMTime(seconds: currentTime, preferredTimescale: 600)
            audioPlayer?.seek(to: cm, toleranceBefore: .zero, toleranceAfter: .zero)
            player.playImmediately(atRate: playbackRate)
            audioPlayer?.playImmediately(atRate: playbackRate)
            isPlaying = true
        }
    }

    public func cyclePlaybackRate() {
        let rates: [Float] = [1.0, 1.5, 2.0, 0.5]
        let idx = rates.firstIndex(where: { abs($0 - playbackRate) < 0.05 }) ?? 0
        playbackRate = rates[(idx + 1) % rates.count]
        if isPlaying {
            player?.rate = playbackRate
            audioPlayer?.rate = playbackRate
        }
    }

    public var playbackRateLabel: String {
        if playbackRate == floor(playbackRate) {
            return "\(Int(playbackRate))×"
        }
        return String(format: "%.1f×", playbackRate)
    }

    public func toggleMute() {
        isMuted.toggle()
        player?.isMuted = isMuted
        audioPlayer?.isMuted = isMuted
    }

    public func step(by delta: Double) {
        let target = min(max(0, currentTime + delta), max(0, effectiveDuration))
        seek(to: target)
    }

    public func beginScrubbing() {
        isScrubbing = true
    }

    public func endScrubbing(at time: Double) {
        isScrubbing = false
        seek(to: time)
    }

    public func seek(to seconds: Double, resumeIfPlaying: Bool? = nil) {
        let clamped = min(max(0, seconds), max(0, effectiveDuration))
        currentTime = clamped
        guard let player else { return }
        let cm = CMTime(seconds: clamped, preferredTimescale: 600)
        audioPlayer?.seek(to: cm, toleranceBefore: .zero, toleranceAfter: .zero)
        player.seek(to: cm, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if resumeIfPlaying == true {
                    self.player?.playImmediately(atRate: self.playbackRate)
                    self.audioPlayer?.playImmediately(atRate: self.playbackRate)
                    self.isPlaying = true
                }
            }
        }
    }

    // MARK: - Cut Editing

    public func selectCut(_ cut: CutSegment) {
        guard canTrim else { return }
        downloadMode = .cuts
        selectedCutID = cut.id
        seek(to: cut.startTime)
    }

    public func updateActiveCut(start: Double? = nil, end: Double? = nil, label: String? = nil) {
        guard canTrim else { return }
        let dur = effectiveDuration
        let minGap = min(0.5, dur * 0.5)
        guard let idx = activeCutIndex() else { return }
        hasUserEditedCuts = true
        var seg = cuts[idx]
        if let start {
            seg.startTime = min(max(0, start), max(0, seg.endTime - minGap))
        }
        if let end {
            seg.endTime = max(min(dur, end), min(dur, seg.startTime + minGap))
        }
        if let label {
            seg.label = label
        }
        cuts[idx] = seg
        downloadMode = .cuts
    }

    public func setInAtPlayhead() {
        guard canTrim else { return }
        downloadMode = .cuts
        ensureDefaultCutIfNeeded()
        guard let idx = activeCutIndex() else { return }
        hasUserEditedCuts = true
        let dur = effectiveDuration
        var seg = cuts[idx]
        seg.startTime = min(currentTime, max(0, dur - 0.5))
        if seg.endTime <= seg.startTime + 0.5 {
            seg.endTime = min(dur, seg.startTime + 10.0)
        }
        cuts[idx] = seg
    }

    public func setOutAtPlayhead() {
        guard canTrim else { return }
        downloadMode = .cuts
        ensureDefaultCutIfNeeded()
        guard let idx = activeCutIndex() else { return }
        hasUserEditedCuts = true
        let dur = effectiveDuration
        var seg = cuts[idx]
        seg.endTime = max(min(currentTime, dur), 0.5)
        if seg.startTime >= seg.endTime - 0.5 {
            seg.startTime = max(0, seg.endTime - 10.0)
        }
        cuts[idx] = seg
    }

    public func addNewCut() {
        guard canTrim else { return }
        downloadMode = .cuts
        hasUserEditedCuts = true
        let dur = effectiveDuration
        let lastEnd = cuts.map(\.endTime).max() ?? 0
        let start = (lastEnd + 1.0 < dur) ? lastEnd : max(0, currentTime)
        let end = min(dur, start + min(30.0, max(5.0, dur * 0.2)))
        let safeStart = end - start < 1.0 ? max(0, end - 5.0) : start
        let newCut = CutSegment(
            label: L10n.defaultClipName(index: cuts.count + 1, language: language),
            startTime: safeStart,
            endTime: end
        )
        cuts.append(newCut)
        selectedCutID = newCut.id
        seek(to: newCut.startTime)
    }

    private func ensureDefaultCutIfNeeded() {
        if cuts.isEmpty && canTrim {
            let dur = effectiveDuration
            let initialCut = CutSegment(
                label: L10n.defaultClipName(index: 1, language: language),
                startTime: 0,
                endTime: dur > 60 ? min(dur, 30.0) : dur
            )
            cuts = [initialCut]
            selectedCutID = initialCut.id
        }
    }

    public func removeCut(id: UUID) {
        cuts.removeAll { $0.id == id }
        if selectedCutID == id {
            selectedCutID = cuts.first?.id
        }
        if cuts.isEmpty {
            let dur = max(1.0, effectiveDuration)
            let fallback = CutSegment(
                label: L10n.defaultClipName(index: 1, language: language),
                startTime: 0,
                endTime: min(dur, 30)
            )
            cuts = [fallback]
            selectedCutID = fallback.id
            downloadMode = .fullVideo
        }
    }

    public func nudgeActiveCut(startDelta: Double = 0, endDelta: Double = 0) {
        guard let cut = activeCut else { return }
        if startDelta != 0 {
            let nextS = max(0, min(cut.startTime + startDelta, cut.endTime - 0.5))
            updateActiveCut(start: nextS)
            seek(to: nextS)
        }
        if endDelta != 0 {
            let dur = max(1.0, effectiveDuration)
            let nextE = min(dur, max(cut.endTime + endDelta, cut.startTime + 0.5))
            updateActiveCut(end: nextE)
            seek(to: nextE)
        }
    }

    /// Captures the exact video frame at the current playhead as a lossless PNG (saves to Downloads + copies to clipboard!)
    public func captureCurrentFrame() {
        guard let media, let urlAsset = player?.currentItem?.asset as? AVURLAsset, !isCapturingFrame else {
            showToast(L10n.t(.toastLoadPlayablePreview, language: language))
            return
        }
        isCapturingFrame = true
        let targetTime = CMTime(seconds: currentTime, preferredTimescale: 600)
        let stamp = Timecode.filenameStamp(currentTime)
        let forbidden = CharacterSet(charactersIn: "/:\\*?\"<>|\r\n\t")
        let cleanedTitle = media.title
            .components(separatedBy: forbidden)
            .joined(separator: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        let safeTitle = cleanedTitle.isEmpty ? "Frame" : String(cleanedTitle.prefix(90))
        settings.ensureOutputDirectoryExists()
        var outURL = settings.outputDirectoryURL.appendingPathComponent("\(safeTitle) - Frame [\(stamp)].png")
        var counter = 2
        while FileManager.default.fileExists(atPath: outURL.path) {
            outURL = settings.outputDirectoryURL.appendingPathComponent("\(safeTitle) - Frame [\(stamp)] (\(counter)).png")
            counter += 1
        }
        let streamURL = urlAsset.url
        let headers = media.previewHeaders

        Task { [weak self] in
            let cgImage = await Self.extractFrameImage(streamURL: streamURL, headers: headers, at: targetTime, saveTo: outURL)
            guard let self else { return }
            self.isCapturingFrame = false
            if let cgImage {
                let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
                let pb = NSPasteboard.general
                pb.clearContents()
                pb.writeObjects([nsImage, outURL as NSURL])
                self.showToast(L10n.savedAndCopiedFrame(stamp: stamp, language: self.language))
            } else {
                self.showToast(L10n.t(.toastFrameCaptureUnavailable, language: self.language))
            }
        }
    }

    private nonisolated static func extractFrameImage(
        streamURL: URL,
        headers: [String: String],
        at time: CMTime,
        saveTo outURL: URL
    ) async -> CGImage? {
        var opts: [String: Any] = [:]
        if !headers.isEmpty {
            opts["AVURLAssetHTTPHeaderFieldsKey"] = headers
        }
        let asset = AVURLAsset(url: streamURL, options: opts)
        let gen = AVAssetImageGenerator(asset: asset)
        gen.appliesPreferredTrackTransform = true
        gen.requestedTimeToleranceBefore = .zero
        gen.requestedTimeToleranceAfter = .zero

        do {
            let (cgImage, _) = try await gen.image(at: time)
            let rep = NSBitmapImageRep(cgImage: cgImage)
            guard let pngData = rep.representation(using: .png, properties: [:]) else {
                return nil
            }
            try pngData.write(to: outURL, options: .atomic)
            return cgImage
        } catch {
            return nil
        }
    }

    public func addChapterAsCut(_ chapter: MediaChapter) {
        downloadMode = .cuts
        // Prevent accidental duplicate chapter cuts when clicking the same chapter twice!
        if let existing = cuts.first(where: { abs($0.startTime - chapter.startTime) < 0.5 && abs($0.endTime - chapter.endTime) < 0.5 }) {
            selectedCutID = existing.id
            seek(to: existing.startTime)
            return
        }
        let newCut = CutSegment(
            label: chapter.title,
            startTime: chapter.startTime,
            endTime: chapter.endTime
        )
        if cuts.count == 1, !hasUserEditedCuts, cuts[0].startTime == 0 {
            cuts = [newCut]
        } else {
            cuts.append(newCut)
        }
        hasUserEditedCuts = true
        selectedCutID = newCut.id
        seek(to: newCut.startTime)
    }

    public func importAllChapters() {
        guard let chapters = media?.chapters, !chapters.isEmpty else { return }
        downloadMode = .cuts
        hasUserEditedCuts = true
        cuts = chapters.map {
            CutSegment(label: $0.title, startTime: $0.startTime, endTime: $0.endTime)
        }
        selectedCutID = cuts.first?.id
        if let first = cuts.first {
            seek(to: first.startTime)
        }
        showToast(L10n.addedChaptersAsClips(count: cuts.count, language: language))
    }

    private func activeCutIndex() -> Int? {
        if let id = selectedCutID, let idx = cuts.firstIndex(where: { $0.id == id }) {
            return idx
        }
        return cuts.isEmpty ? nil : 0
    }

    // MARK: - Enqueue Downloads

    public func startDownload() {
        guard let media else {
            quickDownloadCurrentURL()
            return
        }

        settings.defaultPreset = selectedPreset
        settings.defaultMaxResolution = selectedMaxResolution
        settings.noWatermark = noWatermark
        settings.cutPrecision = cutPrecision

        if downloadMode == .cuts {
            let validCuts = cuts.filter { $0.duration >= 0.3 }
            guard !validCuts.isEmpty else {
                showToast(L10n.t(.toastSelectValidTrimRange, language: language))
                return
            }
            for seg in validCuts {
                let req = DownloadRequest(
                    url: media.webpageURL,
                    title: media.title,
                    uploader: media.uploader,
                    thumbnailURL: media.thumbnailURL,
                    platform: media.platform,
                    totalDuration: media.duration,
                    cut: seg,
                    preset: selectedPreset,
                    maxResolution: selectedMaxResolution,
                    noWatermark: noWatermark,
                    cutPrecision: cutPrecision,
                    outputDirectory: settings.outputDirectoryURL,
                    embedThumbnail: settings.embedThumbnail,
                    embedMetadata: settings.embedMetadata,
                    downloadSubtitles: settings.downloadSubtitles,
                    cookiesSource: settings.cookiesSource,
                    concurrentFragments: settings.concurrentFragments
                )
                downloadManager.enqueue(req)
            }
            isDownloadsSidebarOpen = true
            showToast(L10n.queuedTrimmedClips(count: validCuts.count, language: language))
        } else {
            let req = DownloadRequest(
                url: media.webpageURL,
                title: media.title,
                uploader: media.uploader,
                thumbnailURL: media.thumbnailURL,
                platform: media.platform,
                totalDuration: media.duration,
                cut: nil,
                preset: selectedPreset,
                maxResolution: selectedMaxResolution,
                noWatermark: noWatermark,
                cutPrecision: cutPrecision,
                outputDirectory: settings.outputDirectoryURL,
                embedThumbnail: settings.embedThumbnail,
                embedMetadata: settings.embedMetadata,
                downloadSubtitles: settings.downloadSubtitles,
                cookiesSource: settings.cookiesSource,
                concurrentFragments: settings.concurrentFragments
            )
            downloadManager.enqueue(req)
            isDownloadsSidebarOpen = true
            showToast(L10n.downloadingTitle(title: media.title, language: language))
        }
    }

    public func quickDownloadCurrentURL() {
        if downloadManager.enqueueQuickURL(
            urlInput,
            cut: nil,
            preset: selectedPreset,
            maxResolution: selectedMaxResolution
        ) {
            isDownloadsSidebarOpen = true
            showToast(L10n.t(.toastDownloadStarted, language: language))
        } else {
            inspectError = L10n.t(.errorEnterValidLinkFirst, language: language)
        }
    }

    public func showToast(_ text: String) {
        toastTask?.cancel()
        toastMessage = text
        toastTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }

    public static func isLikelyVideoLink(_ urlString: String) -> Bool {
        let lower = urlString.lowercased()
        let hosts = [
            "youtube.com", "youtu.be", "tiktok.com", "instagram.com", "instagr.am",
            "x.com", "twitter.com", "vimeo.com", "twitch.tv", "reddit.com", "redd.it",
            "facebook.com", "fb.watch", "threads.net", "threads.com", "bilibili.com",
            "dailymotion.com", "rumble.com", "soundcloud.com", "kick.com"
        ]
        return hosts.contains(where: { lower.contains($0) })
    }
}
