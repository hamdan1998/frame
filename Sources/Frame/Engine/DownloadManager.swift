import Foundation
import Observation
import AppKit

@MainActor
@Observable
public final class DownloadManager {
    public private(set) var jobs: [DownloadJob] = []
    private var runningTasks: [UUID: Task<Void, Never>] = [:]
    private var activeFilenameKeys: [UUID: String] = [:]
    private var placeholderTitleJobIDs: Set<UUID> = []
    private let settings: AppSettings

    private var historyFileURL: URL {
        let baseSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
                .appendingPathComponent("Library/Application Support", isDirectory: true)
        let appSupport = baseSupport.appendingPathComponent("Frame", isDirectory: true)
        try? FileManager.default.createDirectory(at: appSupport, withIntermediateDirectories: true)
        return appSupport.appendingPathComponent("history.json")
    }

    public var activeJobs: [DownloadJob] {
        jobs.filter { $0.status.isActive }
    }

    public var completedJobs: [DownloadJob] {
        jobs.filter { $0.status == .completed }
    }

    public var activeCount: Int {
        activeJobs.count
    }

    public var aggregateProgress: Double {
        let running = jobs.filter {
            switch $0.status {
            case .fetching, .downloading, .cutting, .converting: return true
            default: return false
            }
        }
        guard !running.isEmpty else { return 0 }
        return running.map(\.progress).reduce(0, +) / Double(running.count)
    }

    public init(settings: AppSettings) {
        self.settings = settings
        loadHistory()
    }

    @discardableResult
    public func enqueue(_ request: DownloadRequest) -> DownloadJob {
        settings.ensureOutputDirectoryExists()
        let job = DownloadJob(
            request: request,
            initialStatusDetail: L10n.t(.statusWaiting, language: settings.appLanguage)
        )
        jobs.insert(job, at: 0)
        persistHistory()
        pumpQueue()
        return job
    }

    public func enqueueQuickURL(
        _ rawURL: String,
        cut: CutSegment? = nil,
        preset: DownloadPreset? = nil,
        maxResolution: MaxResolution? = nil
    ) -> Bool {
        guard let clean = YTDLPService.sanitizeURL(rawURL) else { return false }
        let platform = VideoPlatform.detect(from: clean)
        let req = DownloadRequest(
            url: clean,
            title: friendlyTitlePlaceholder(for: clean, platform: platform),
            platform: platform,
            cut: cut,
            preset: preset ?? settings.defaultPreset,
            maxResolution: maxResolution ?? settings.defaultMaxResolution,
            noWatermark: settings.noWatermark,
            cutPrecision: settings.cutPrecision,
            outputDirectory: settings.outputDirectoryURL,
            embedThumbnail: settings.embedThumbnail,
            embedMetadata: settings.embedMetadata,
            downloadSubtitles: settings.downloadSubtitles,
            cookiesSource: settings.cookiesSource,
            concurrentFragments: settings.concurrentFragments
        )
        let job = enqueue(req)
        placeholderTitleJobIDs.insert(job.id)
        return true
    }

    public func enqueueBatchURLs(
        _ rawText: String,
        preset: DownloadPreset,
        maxResolution: MaxResolution
    ) -> Int {
        let lines = rawText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var count = 0
        for line in lines {
            if enqueueQuickURL(line, preset: preset, maxResolution: maxResolution) {
                count += 1
            }
        }
        return count
    }

    public func cancel(jobID: UUID) {
        runningTasks[jobID]?.cancel()
        runningTasks[jobID] = nil
        activeFilenameKeys[jobID] = nil
        if let idx = jobs.firstIndex(where: { $0.id == jobID }) {
            jobs[idx].status = .cancelled
            jobs[idx].statusDetail = L10n.t(.statusCancelled, language: settings.appLanguage)
            jobs[idx].speedText = ""
            jobs[idx].etaText = ""
            persistHistory()
        }
        pumpQueue()
    }

    public func retry(jobID: UUID) {
        guard let idx = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        jobs[idx].status = .queued
        jobs[idx].progress = 0
        jobs[idx].speedText = ""
        jobs[idx].etaText = ""
        jobs[idx].statusDetail = L10n.t(.statusWaiting, language: settings.appLanguage)
        persistHistory()
        pumpQueue()
    }

    public func remove(jobID: UUID) {
        runningTasks[jobID]?.cancel()
        runningTasks[jobID] = nil
        activeFilenameKeys[jobID] = nil
        placeholderTitleJobIDs.remove(jobID)
        jobs.removeAll { $0.id == jobID }
        persistHistory()
        pumpQueue()
    }

    public func clearFinished() {
        jobs.removeAll { $0.status.isTerminal }
        persistHistory()
    }

    public func revealInFinder(job: DownloadJob) {
        if let url = job.outputFileURL, FileManager.default.fileExists(atPath: url.path) {
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } else {
            NSWorkspace.shared.open(URL(fileURLWithPath: job.outputDirectoryPath))
        }
    }

    public func openOutputFile(job: DownloadJob) {
        if let url = job.outputFileURL, FileManager.default.fileExists(atPath: url.path) {
            NSWorkspace.shared.open(url)
        }
    }

    /// Copies the actual downloaded media file to the macOS clipboard (pasteable into Messages, Slack, Finder, Premiere!)
    public func copyFileToClipboard(job: DownloadJob) -> Bool {
        guard let url = job.outputFileURL, FileManager.default.fileExists(atPath: url.path) else {
            return false
        }
        let pb = NSPasteboard.general
        pb.clearContents()
        return pb.writeObjects([url as NSURL])
    }

    private func pumpQueue() {
        let maxConcurrent = max(1, settings.maxConcurrentDownloads)
        while runningTasks.count < maxConcurrent {
            guard let nextJob = jobs.last(where: { $0.status == .queued }) else {
                break
            }
            start(jobID: nextJob.id)
        }
    }

    private func start(jobID: UUID) {
        guard let idx = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        let job = jobs[idx]

        // Compute collision-free suffix if another active or completed job shares the exact same URL + cut tag
        let baseKey = "\(job.url)|\(job.cut?.filenameTag ?? "full")|\(job.preset.rawValue)"
        var collisionCount = activeFilenameKeys.values.filter { $0 == baseKey }.count
        if collisionCount == 0 {
            let previousMatches = jobs.filter {
                $0.id != jobID &&
                $0.status == .completed &&
                $0.url == job.url &&
                $0.cut?.filenameTag == job.cut?.filenameTag &&
                $0.preset == job.preset &&
                $0.fileExistsOnDisk
            }.count
            collisionCount = previousMatches
        }
        activeFilenameKeys[jobID] = baseKey
        let uniqueSuffix = collisionCount > 0 ? "(\(collisionCount + 1))" : ""

        let request = DownloadRequest(
            url: job.url,
            title: job.title,
            uploader: job.uploader,
            thumbnailURL: job.thumbnailURL,
            platform: job.platform,
            totalDuration: job.totalDuration,
            cut: job.cut,
            preset: job.preset,
            maxResolution: job.maxResolution,
            noWatermark: job.noWatermark,
            cutPrecision: job.cutPrecision,
            outputDirectory: URL(fileURLWithPath: job.outputDirectoryPath, isDirectory: true),
            embedThumbnail: settings.embedThumbnail,
            embedMetadata: settings.embedMetadata,
            downloadSubtitles: settings.downloadSubtitles,
            cookiesSource: settings.cookiesSource,
            concurrentFragments: settings.concurrentFragments
        )

        let customYtdlp = settings.customYtdlpPath
        let customFfmpeg = settings.customFfmpegPath
        let language = settings.appLanguage

        jobs[idx].status = .fetching
        jobs[idx].progress = 0.02
        jobs[idx].statusDetail = L10n.t(.statusPreparing, language: language)

        let task = Task { [weak self] in
            guard let self else { return }
            await self.executeDownload(
                jobID: jobID,
                request: request,
                uniqueSuffix: uniqueSuffix,
                customYtdlp: customYtdlp,
                customFfmpeg: customFfmpeg,
                language: language
            )
        }
        runningTasks[jobID] = task
    }

    private func executeDownload(
        jobID: UUID,
        request: DownloadRequest,
        uniqueSuffix: String,
        customYtdlp: String,
        customFfmpeg: String,
        language: AppLanguage
    ) async {
        // Every download gets its own isolated temp directory so concurrent jobs NEVER collide on .part files!
        let jobTempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("FrameJob_\(jobID.uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: jobTempDir, withIntermediateDirectories: true)

        defer {
            try? FileManager.default.removeItem(at: jobTempDir)
            runningTasks[jobID] = nil
            activeFilenameKeys[jobID] = nil
            pumpQueue()
        }

        let binaries = BinaryResolver.resolve(customYtdlp: customYtdlp, customFfmpeg: customFfmpeg)
        guard let ytdlp = binaries.ytdlp else {
            updateJob(jobID) { job in
                job.status = .failed(L10n.t(.errorYtdlpNotFound, language: language))
                job.statusDetail = L10n.t(.statusMissingYtdlp, language: language)
            }
            return
        }

        try? FileManager.default.createDirectory(at: request.outputDirectory, withIntermediateDirectories: true)

        let args = YTDLPService.buildDownloadArguments(
            for: request,
            binaries: binaries,
            tempDirectory: jobTempDir,
            uniqueSuffix: uniqueSuffix
        )
        let cutDuration = request.cut?.duration
        let collector = DownloadRunCollector()

        do {
            let exitCode = try await ProcessRunner.runStreaming(
                executable: ytdlp,
                arguments: args,
                environment: binaries.environment
            ) { [weak self] event in
                let line: String
                switch event {
                case .stdout(let s):
                    line = s
                case .stderr(let s):
                    line = s
                    collector.appendStderr(s)
                }

                if let update = YTDLPService.parseOutputLine(line, expectedCutDuration: cutDuration, language: language) {
                    if let fp = update.finalFilePath {
                        collector.setFinalFilePath(fp)
                    }
                    Task { @MainActor [weak self] in
                        self?.applyProgress(update, to: jobID)
                    }
                }
            }

            if Task.isCancelled { return }

            guard exitCode == 0 else {
                let errMsg = YTDLPService.extractReadableError(from: collector.stderrText(), language: language)
                updateJob(jobID) { job in
                    job.status = .failed(errMsg)
                    job.statusDetail = errMsg
                    job.speedText = ""
                    job.etaText = ""
                }
                return
            }

            var finalPath = collector.finalFilePath()

            // Post-processing pipeline
            if let path = finalPath, FileManager.default.fileExists(atPath: path) {
                if request.preset == .animatedGIF {
                    updateJob(jobID) { job in
                        job.status = .converting
                        job.statusDetail = L10n.t(.statusRenderingGIF, language: language)
                    }
                    finalPath = await PostProcessor.convertToHighQualityGIF(
                        filePath: path,
                        expectedDuration: request.cut?.duration,
                        binaries: binaries,
                        language: language
                    ) { [weak self] frac, detail in
                        Task { @MainActor [weak self] in
                            self?.updateJob(jobID) { job in
                                job.status = .converting
                                job.progress = max(job.progress, 0.72 + frac * 0.27)
                                job.statusDetail = detail
                                job.speedText = ""
                                job.etaText = ""
                            }
                        }
                    }
                } else {
                    // 1. Hardware optimize for Editing MP4 (H.264) / Apple HEVC when needed
                    if request.preset == .editingMP4 || request.preset == .appleHEVC {
                        updateJob(jobID) { job in
                            job.status = .converting
                            job.statusDetail = L10n.t(.statusVerifyingCodec, language: language)
                        }
                        finalPath = await PostProcessor.optimizeIfNeeded(
                            filePath: path,
                            preset: request.preset,
                            binaries: binaries,
                            language: language
                        ) { [weak self] frac, detail in
                            Task { @MainActor [weak self] in
                                self?.updateJob(jobID) { job in
                                    job.status = .converting
                                    job.progress = max(job.progress, 0.85 + frac * 0.12)
                                    job.statusDetail = detail
                                    job.speedText = ""
                                    job.etaText = ""
                                }
                            }
                        }
                    }

                    // 2. Ironclad exact-length cut sanitizer (guarantees ZERO ghost chapters or black tail!)
                    if let cut = request.cut, let currentPath = finalPath {
                        finalPath = await PostProcessor.sanitizeCutIfNeeded(
                            filePath: currentPath,
                            expectedDuration: cut.duration,
                            isAudioOnly: request.preset.isAudioOnly,
                            binaries: binaries
                        )
                    }
                }
            }

            var sizeStr = ""
            var discoveredTitle: String? = nil
            if let path = finalPath,
               let attrs = try? FileManager.default.attributesOfItem(atPath: path),
               let bytes = attrs[.size] as? Int64 {
                sizeStr = ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
                discoveredTitle = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
            }

            updateJob(jobID) { job in
                job.status = .completed
                job.progress = 1.0
                job.outputFilePath = finalPath
                job.speedText = ""
                job.etaText = ""
                if !sizeStr.isEmpty { job.fileSizeText = sizeStr }
                if let discoveredTitle,
                   placeholderTitleJobIDs.contains(job.id) || job.title.hasPrefix("http") || job.title.contains(" Video") {
                    job.title = discoveredTitle
                    placeholderTitleJobIDs.remove(job.id)
                }
                job.statusDetail = sizeStr.isEmpty ? L10n.t(.statusSaved, language: language) : sizeStr
            }
        } catch ProcessRunnerError.cancelled {
            updateJob(jobID) { job in
                if job.status != .cancelled {
                    job.status = .cancelled
                    job.statusDetail = L10n.t(.statusCancelled, language: language)
                }
            }
        } catch {
            updateJob(jobID) { job in
                job.status = .failed(error.localizedDescription)
                job.statusDetail = error.localizedDescription
            }
        }
    }

    private func applyProgress(_ update: YTDLPProgressUpdate, to jobID: UUID) {
        guard let idx = jobs.firstIndex(where: { $0.id == jobID }) else { return }

        // Populate live title & thumbnail for Quick / Batch downloads!
        if let t = update.discoveredTitle,
           placeholderTitleJobIDs.contains(jobID) || jobs[idx].title.hasPrefix("http") || jobs[idx].title.contains(" Video (") {
            jobs[idx].title = t
            placeholderTitleJobIDs.remove(jobID)
        }
        if let thumb = update.discoveredThumbnailURL, jobs[idx].thumbnailURL == nil {
            jobs[idx].thumbnailURL = thumb
        }
        if let dur = update.discoveredDuration, jobs[idx].totalDuration == 0 {
            jobs[idx].totalDuration = dur
        }

        if let phase = update.phase {
            jobs[idx].status = phase
        }
        if let frac = update.fraction {
            let cap: Double
            switch jobs[idx].preset {
            case .animatedGIF: cap = 0.72
            case .editingMP4, .appleHEVC: cap = 0.86
            default: cap = 0.96
            }
            jobs[idx].progress = max(jobs[idx].progress, min(cap, frac * cap))
        }
        if let speed = update.speedText, !speed.isEmpty {
            jobs[idx].speedText = speed
        }
        if let eta = update.etaText, !eta.isEmpty {
            jobs[idx].etaText = eta
        }
        if let size = update.sizeText, !size.isEmpty {
            jobs[idx].fileSizeText = size
        }
        if let detail = update.detail, !detail.isEmpty {
            jobs[idx].statusDetail = detail
        }
        if let fp = update.finalFilePath {
            jobs[idx].outputFilePath = fp
        }
    }

    private func updateJob(_ jobID: UUID, mutate: (inout DownloadJob) -> Void) {
        guard let idx = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        mutate(&jobs[idx])
        if jobs[idx].status.isTerminal {
            persistHistory()
        }
    }

    private func friendlyTitlePlaceholder(for url: String, platform: VideoPlatform) -> String {
        let lang = settings.appLanguage
        return L10n.platformVideoPlaceholder(
            platform: platform.localizedName(in: lang),
            host: URL(string: url)?.host,
            language: lang
        )
    }

    private func persistHistory() {
        let snapshot = Array(jobs.prefix(80))
        if let data = try? JSONEncoder().encode(snapshot) {
            try? data.write(to: historyFileURL, options: .atomic)
        }
    }

    private func loadHistory() {
        guard let data = try? Data(contentsOf: historyFileURL),
              var decoded = try? JSONDecoder().decode([DownloadJob].self, from: data) else {
            return
        }
        let interruptedText = L10n.t(.statusInterrupted, language: settings.appLanguage)
        for i in decoded.indices where decoded[i].status.isActive {
            decoded[i].status = .cancelled
            decoded[i].statusDetail = interruptedText
        }
        self.jobs = decoded
    }
}

private final class DownloadRunCollector: @unchecked Sendable {
    private let lock = NSLock()
    private var stderrLines: [String] = []
    private var filePath: String?

    func appendStderr(_ line: String) {
        lock.lock()
        stderrLines.append(line)
        if stderrLines.count > 120 {
            stderrLines.removeFirst(stderrLines.count - 120)
        }
        lock.unlock()
    }

    func setFinalFilePath(_ path: String) {
        lock.lock()
        filePath = path
        lock.unlock()
    }

    func stderrText() -> String {
        lock.lock()
        let text = stderrLines.joined(separator: "\n")
        lock.unlock()
        return text
    }

    func finalFilePath() -> String? {
        lock.lock()
        let fp = filePath
        lock.unlock()
        return fp
    }
}
