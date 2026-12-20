import Foundation

public struct YTDLPProgressUpdate: Sendable, Equatable {
    public var fraction: Double?
    public var speedText: String?
    public var etaText: String?
    public var sizeText: String?
    public var phase: DownloadStatus?
    public var detail: String?
    public var finalFilePath: String?
    public var discoveredTitle: String?
    public var discoveredThumbnailURL: URL?
    public var discoveredDuration: Double?
}

public enum YTDLPError: LocalizedError, Sendable {
    case binaryMissing(String)
    case invalidURL
    case inspectFailed(String)
    case downloadFailed(String)

    public var errorDescription: String? {
        switch self {
        case .binaryMissing(let name):
            return "\(name) was not found. Configure its path in Settings or install it."
        case .invalidURL:
            return "Please enter a valid video URL starting with http:// or https://"
        case .inspectFailed(let msg):
            return msg
        case .downloadFailed(let msg):
            return msg
        }
    }
}

public enum YTDLPService {

    public static func sanitizeURL(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains(where: \.isNewline) else { return nil }
        let lower = trimmed.lowercased()
        if lower.hasPrefix("http://") || lower.hasPrefix("https://") {
            let candidate = URL(string: trimmed) != nil
                ? trimmed
                : trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
            guard let candidate, let url = URL(string: candidate), let host = url.host, !host.isEmpty else {
                return nil
            }
            return candidate
        }
        guard !trimmed.contains("://"),
              !trimmed.contains(" "),
              trimmed.contains(".") else {
            return nil
        }
        let candidate = "https://" + trimmed
        guard let url = URL(string: candidate),
              let host = url.host,
              !host.isEmpty,
              !host.hasPrefix("."),
              !host.hasSuffix("."),
              !host.contains("..") else {
            return nil
        }
        let labels = host.split(separator: ".")
        guard labels.count >= 2,
              let tld = labels.last,
              tld.count >= 2,
              tld.allSatisfy({ $0.isASCII && $0.isLetter }) else {
            return nil
        }
        return candidate
    }

    public static func inspect(
        url rawURL: String,
        cookiesSource: BrowserCookiesSource,
        binaries: ResolvedBinaries,
        language: AppLanguage = .system
    ) async throws -> InspectedMedia {
        guard let ytdlp = binaries.ytdlp else {
            throw YTDLPError.inspectFailed(L10n.errorBinaryMissing(name: "yt-dlp", language: language))
        }
        guard let cleanURL = sanitizeURL(rawURL) else {
            throw YTDLPError.inspectFailed(L10n.t(.errorInvalidURL, language: language))
        }

        var args: [String] = [
            "--dump-single-json",
            "--no-playlist",
            "--no-warnings",
            "--skip-download",
            "--socket-timeout", "20"
        ]

        if let js = binaries.jsRuntime {
            args.append(contentsOf: ["--js-runtimes", "\(js.name):\(js.path)", "--remote-components", "ejs:github"])
        }
        if let cookieArg = cookiesSource.ytdlpArgument {
            args.append(contentsOf: ["--cookies-from-browser", cookieArg])
        }

        args.append(cleanURL)

        let result = try await ProcessRunner.runCaptured(
            executable: ytdlp,
            arguments: args,
            environment: binaries.environment
        )

        guard result.exitCode == 0 else {
            let errMsg = extractReadableError(from: result.stderr, language: language)
            throw YTDLPError.inspectFailed(errMsg)
        }

        let rawOut = result.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
        let jsonString: String
        if let start = rawOut.firstIndex(of: "{"), let end = rawOut.lastIndex(of: "}") {
            jsonString = String(rawOut[start...end])
        } else {
            throw YTDLPError.inspectFailed(L10n.t(.errorUnexpectedInspectResponse, language: language))
        }

        guard let data = jsonString.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw YTDLPError.inspectFailed(L10n.t(.errorParseMetadataFailed, language: language))
        }

        return parseInspectedMedia(dict: dict, originalURL: cleanURL, language: language)
    }

    public static func parseInspectedMedia(
        dict: [String: Any],
        originalURL: String,
        language: AppLanguage = .english
    ) -> InspectedMedia {
        let id = (dict["id"] as? String) ?? UUID().uuidString
        let webpageURL = (dict["webpage_url"] as? String) ?? originalURL
        let rawTitle = (dict["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let title = rawTitle.isEmpty ? L10n.t(.untitledVideo, language: language) : rawTitle
        let uploader = (dict["uploader"] as? String)
            ?? (dict["channel"] as? String)
            ?? (dict["creator"] as? String)
            ?? ""
        let rawDuration = (dict["duration"] as? Double)
            ?? Double(dict["duration"] as? Int ?? 0)
        let duration = rawDuration.isFinite ? max(0, rawDuration) : 0
        let isLive = (dict["is_live"] as? Bool)
            ?? ((dict["live_status"] as? String)?.lowercased() == "is_live")
        let extractorKey = dict["extractor_key"] as? String ?? dict["extractor"] as? String
        let platform = VideoPlatform.detect(from: webpageURL, extractorKey: extractorKey)

        var thumbnailURL: URL? = nil
        if let thumbStr = dict["thumbnail"] as? String, !thumbStr.isEmpty {
            thumbnailURL = URL(string: thumbStr)
        }
        if thumbnailURL == nil, let rawThumbs = dict["thumbnails"] as? [[String: Any]] {
            for thumb in rawThumbs.reversed() {
                if let urlStr = thumb["url"] as? String,
                   let parsed = URL(string: urlStr),
                   parsed.scheme == "https" || parsed.scheme == "http" {
                    thumbnailURL = parsed
                    break
                }
            }
        }

        let topHeaders = (dict["http_headers"] as? [String: String]) ?? [:]
        let rawFormats = (dict["formats"] as? [[String: Any]]) ?? []

        var parsedFormats: [MediaFormat] = []
        var resolutionSet: Set<Int> = []
        var hasHDR = false
        var hasWatermarked = false
        var maxFPS: Double = (dict["fps"] as? Double) ?? 0

        for f in rawFormats {
            let fid = (f["format_id"] as? String) ?? UUID().uuidString
            let ext = (f["ext"] as? String) ?? "mp4"
            let w = f["width"] as? Int
            let h = f["height"] as? Int
            let fps = f["fps"] as? Double
            let vcodec = f["vcodec"] as? String
            let acodec = f["acodec"] as? String
            let note = f["format_note"] as? String
            let fsize = (f["filesize"] as? Int64)
                ?? (f["filesize"] as? Int).map(Int64.init)
                ?? (f["filesize_approx"] as? Int).map(Int64.init)
            let tbr = f["tbr"] as? Double
            let dynRange = f["dynamic_range"] as? String
            let proto = f["protocol"] as? String
            let urlStr = f["url"] as? String
            let headers = (f["http_headers"] as? [String: String]) ?? topHeaders

            let fmt = MediaFormat(
                id: fid,
                ext: ext,
                width: w,
                height: h,
                fps: fps,
                vcodec: vcodec,
                acodec: acodec,
                formatNote: note,
                filesize: fsize,
                tbr: tbr,
                dynamicRange: dynRange,
                url: urlStr.flatMap(URL.init(string:)),
                httpHeaders: headers,
                mediaProtocol: proto
            )

            parsedFormats.append(fmt)

            if fmt.isWatermarked {
                hasWatermarked = true
            }
            if fmt.hasVideo, let h, h >= 240, !fmt.isWatermarked {
                resolutionSet.insert(h)
            }
            if let fps, fps > maxFPS {
                maxFPS = fps
            }
            if let dynRange, dynRange.uppercased().contains("HDR") || dynRange.uppercased().contains("HLG") || dynRange.uppercased().contains("PQ") {
                hasHDR = true
            }
        }

        var chapters: [MediaChapter] = []
        if let rawChapters = dict["chapters"] as? [[String: Any]] {
            let defaultChapter = L10n.t(.defaultChapterTitle, language: language)
            for (idx, ch) in rawChapters.enumerated() {
                let rawChTitle = (ch["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let chTitle = rawChTitle.isEmpty ? "\(defaultChapter) \(idx + 1)" : rawChTitle
                let s = (ch["start_time"] as? Double) ?? Double(ch["start_time"] as? Int ?? 0)
                let e = (ch["end_time"] as? Double) ?? Double(ch["end_time"] as? Int ?? 0)
                if s.isFinite, e.isFinite, e > s {
                    chapters.append(MediaChapter(title: chTitle, startTime: s, endTime: e))
                }
            }
        }

        let previewFormat = pickBestPreviewFormat(from: parsedFormats)
        var previewURL = previewFormat?.url
        var previewHeaders = previewFormat?.httpHeaders ?? topHeaders
        var previewAudioURL: URL? = nil
        var previewAudioHeaders: [String: String] = [:]

        if let pf = previewFormat, !pf.hasAudio {
            if let audioFmt = pickBestPreviewAudioFormat(from: parsedFormats) {
                previewAudioURL = audioFmt.url
                previewAudioHeaders = audioFmt.httpHeaders
            }
        }

        if previewURL == nil,
           let directStr = dict["url"] as? String,
           let directURL = URL(string: directStr),
           let ext = dict["ext"] as? String,
           ["mp4", "mov", "m4v", "m3u8"].contains(ext.lowercased()) {
            previewURL = directURL
            previewHeaders = topHeaders
        }

        let topWidth = dict["width"] as? Int ?? parsedFormats.compactMap(\.width).max()
        let topHeight = dict["height"] as? Int ?? parsedFormats.compactMap(\.height).max()
        let isVertical: Bool
        if let w = topWidth, let h = topHeight, w > 0, h > 0 {
            isVertical = h > w
        } else {
            isVertical = platform == .tiktok
        }

        return InspectedMedia(
            id: id,
            originalURL: originalURL,
            webpageURL: webpageURL,
            title: title,
            uploader: uploader,
            duration: duration,
            thumbnailURL: thumbnailURL,
            platform: platform,
            width: topWidth,
            height: topHeight,
            fps: maxFPS > 0 ? maxFPS : nil,
            isHDR: hasHDR,
            chapters: chapters,
            formats: parsedFormats,
            availableResolutions: Array(resolutionSet).sorted(by: >),
            hasWatermarkedVariants: hasWatermarked,
            previewStreamURL: previewURL,
            previewHeaders: previewHeaders,
            previewAudioURL: previewAudioURL,
            previewAudioHeaders: previewAudioHeaders,
            isVertical: isVertical,
            isLive: isLive
        )
    }

    public static func pickBestPreviewFormat(from formats: [MediaFormat]) -> MediaFormat? {
        let candidates = formats.filter(\.isAVPlayerCompatible)
        guard !candidates.isEmpty else { return nil }
        return candidates.max { scorePreviewFormat($0) < scorePreviewFormat($1) }
    }

    public static func pickBestPreviewAudioFormat(from formats: [MediaFormat]) -> MediaFormat? {
        let candidates = formats.filter(\.isAVPlayerCompatibleAudio)
        guard !candidates.isEmpty else { return nil }
        return candidates.max { a, b in
            let aProg = !(a.mediaProtocol ?? "").contains("m3u8")
            let bProg = !(b.mediaProtocol ?? "").contains("m3u8")
            if aProg != bProg { return !aProg }
            let aDrc = a.id.lowercased().contains("drc")
            let bDrc = b.id.lowercased().contains("drc")
            if aDrc != bDrc { return aDrc }
            return (a.tbr ?? 0) < (b.tbr ?? 0)
        }
    }

    private static func scorePreviewFormat(_ f: MediaFormat) -> Int {
        var score = 0
        let proto = (f.mediaProtocol ?? "").lowercased()
        let isHLS = proto.contains("m3u8") || f.url?.pathExtension.lowercased() == "m3u8"
        let h = f.height ?? 360

        if !isHLS && f.hasAudio && f.hasVideo {
            score += 600
        } else if !isHLS && f.hasVideo {
            score += 460
        } else if isHLS && f.hasVideo {
            score += 350
            if f.hasAudio { score += 100 }
        }

        if h >= 480 && h <= 1080 {
            score += 200 + (h / 10)
        } else if h >= 360 && h < 480 {
            score += 160
        } else if h > 1080 {
            score += 120
        } else {
            score += 80 + (h / 10)
        }

        let vc = (f.vcodec ?? "").lowercased()
        if vc.contains("avc") || vc.contains("h264") {
            score += 80
        }
        return score
    }

    /// Pure argument builder (unit-tested) with isolated temp directory, collision suffix,
    /// exact-length cut enforcement (`--no-embed-chapters`), watermark exclusion & live metadata output
    public static func buildDownloadArguments(
        for request: DownloadRequest,
        binaries: ResolvedBinaries,
        tempDirectory: URL? = nil,
        uniqueSuffix: String = ""
    ) -> [String] {
        var args: [String] = [
            "--newline",
            "--no-playlist",
            "--no-color",
            "--retries", "10",
            "--fragment-retries", "10",
            "--file-access-retries", "5",
            "--concurrent-fragments", "\(max(1, min(16, request.concurrentFragments)))",
            "--progress-template",
            "download:CVPROG|%(progress.status)s|%(progress._percent_str)s|%(progress._speed_str)s|%(progress._eta_str)s|%(progress._total_bytes_estimate_str)s",
            "--progress-template",
            "postprocess:CVPOST|%(progress.status)s|%(progress.postprocessor)s",
            "--print", "before_dl:CVMETA|%(title)s|%(thumbnail)s|%(duration)s",
            "--print", "after_move:CVFILE|%(filepath)s"
        ]

        if let ffmpegDir = binaries.ffmpegDirectory {
            args.append(contentsOf: ["--ffmpeg-location", ffmpegDir])
        }
        if let js = binaries.jsRuntime {
            args.append(contentsOf: ["--js-runtimes", "\(js.name):\(js.path)", "--remote-components", "ejs:github"])
        }
        if let cookieArg = request.cookiesSource.ytdlpArgument {
            args.append(contentsOf: ["--cookies-from-browser", cookieArg])
        }

        // Isolate intermediate .part/.jpg/.fXXX files in per-job temp dir via --paths + RELATIVE -o template!
        args.append(contentsOf: ["--paths", "home:\(request.outputDirectory.path)"])
        if let tempDirectory {
            args.append(contentsOf: ["--paths", "temp:\(tempDirectory.path)"])
        }

        let suffix = uniqueSuffix.isEmpty ? "" : " \(uniqueSuffix)"
        let relativeTemplate: String
        if let cut = request.cut {
            let safeTag = cut.filenameTag
                .replacingOccurrences(of: "%", with: "")
                .replacingOccurrences(of: "\"", with: "")
            relativeTemplate = "%(title).105B - \(safeTag)\(suffix).%(ext)s"
        } else {
            relativeTemplate = "%(title).135B\(suffix).%(ext)s"
        }
        args.append(contentsOf: ["-o", relativeTemplate])

        let wmFilter = request.noWatermark
            ? "[format_id!*=?watermarked][format_note!*=?watermarked]"
            : ""
        let resFilter = request.maxResolution.rawValue > 0
            ? "[height<=\(request.maxResolution.rawValue)]"
            : ""

        switch request.preset {
        case .bestOriginal:
            let fmt = "bv*\(wmFilter)\(resFilter)+ba/b\(wmFilter)\(resFilter)/bv*\(resFilter)+ba/b\(resFilter)/best"
            args.append(contentsOf: ["-f", fmt])
            let resSort = request.maxResolution.rawValue > 0 ? "res:\(request.maxResolution.rawValue)," : "res,"
            args.append(contentsOf: ["-S", "\(resSort)fps,hdr"])
            args.append(contentsOf: ["--merge-output-format", "mp4/mkv"])

        case .editingMP4:
            let fmt = "bv*\(wmFilter)\(resFilter)+ba/b\(wmFilter)\(resFilter)/bv*\(resFilter)+ba/b\(resFilter)/best"
            args.append(contentsOf: ["-f", fmt])
            let resSort = request.maxResolution.rawValue > 0 ? "res:\(request.maxResolution.rawValue)," : "res,"
            args.append(contentsOf: ["-S", "\(resSort)fps,vcodec:h264,acodec:m4a,ext:mp4:m4a"])
            args.append(contentsOf: ["--merge-output-format", "mp4"])

        case .appleHEVC:
            let fmt = "bv*\(wmFilter)\(resFilter)+ba/b\(wmFilter)\(resFilter)/bv*\(resFilter)+ba/b\(resFilter)/best"
            args.append(contentsOf: ["-f", fmt])
            let resSort = request.maxResolution.rawValue > 0 ? "res:\(request.maxResolution.rawValue)," : "res,"
            args.append(contentsOf: ["-S", "\(resSort)fps,hdr,vcodec:h265,acodec:m4a,ext:mp4:m4a"])
            args.append(contentsOf: ["--merge-output-format", "mp4"])

        case .animatedGIF:
            // Download crisp <=720p video stream (no audio needed) so GIF conversion is fast & sharp
            let cap = (request.maxResolution.rawValue > 0 && request.maxResolution.rawValue < 720)
                ? request.maxResolution.rawValue
                : 720
            let fmt = "bv*\(wmFilter)[height<=\(cap)]/b\(wmFilter)[height<=\(cap)]/bv*[height<=\(cap)]/b/best"
            args.append(contentsOf: ["-f", fmt])
            args.append(contentsOf: ["-S", "res:\(cap),vcodec:h264,ext:mp4"])

        case .audioMP3:
            args.append(contentsOf: ["-f", "ba/b", "-x", "--audio-format", "mp3", "--audio-quality", "0"])

        case .audioM4A:
            args.append(contentsOf: ["-f", "ba/b", "-x", "--audio-format", "m4a", "--audio-quality", "0"])

        case .audioWAV:
            args.append(contentsOf: ["-f", "ba/b", "-x", "--audio-format", "wav"])
        }

        // Exact section cut
        if let cut = request.cut {
            args.append(contentsOf: ["--download-sections", Timecode.ytdlpSection(start: cut.startTime, end: cut.endTime)])
            if request.cutPrecision == .frameAccurate || request.preset == .animatedGIF {
                args.append("--force-keyframes-at-cuts")
            }
            // CRITICAL: Never embed full-video YouTube chapters into trimmed clips — otherwise QuickTime
            // stretches the timeline to the full video's duration with a black screen after the clip!
            args.append("--no-embed-chapters")
        }

        // Metadata & Thumbnail embedding
        if request.embedMetadata && request.preset != .animatedGIF {
            args.append("--add-metadata")
        }
        if request.embedThumbnail && request.preset != .audioWAV && request.preset != .animatedGIF {
            args.append("--embed-thumbnail")
            args.append(contentsOf: ["--convert-thumbnails", "jpg"])
        }
        if request.downloadSubtitles && !request.preset.isAudioOnly && request.preset != .animatedGIF {
            args.append(contentsOf: ["--write-subs", "--write-auto-subs", "--sub-langs", "en.*,en", "--convert-subs", "srt"])
        }

        args.append(request.url)
        return args
    }

    public static func parseOutputLine(
        _ line: String,
        expectedCutDuration: Double?,
        language: AppLanguage = .system
    ) -> YTDLPProgressUpdate? {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // 0. Live pre-download metadata for Quick / Batch downloads
        // Parse thumbnail and duration from the trailing fields so video titles containing '|' never corrupt parsing!
        if trimmed.hasPrefix("CVMETA|") {
            let parts = trimmed.components(separatedBy: "|")
            if parts.count >= 4 {
                let rawDur = Double(cleanNA(parts[parts.count - 1]))
                let rawThumb = cleanNA(parts[parts.count - 2])
                let joinedTitle = parts[1..<(parts.count - 2)].joined(separator: "|")
                let rawTitle = cleanNA(joinedTitle)
                return YTDLPProgressUpdate(
                    discoveredTitle: rawTitle.isEmpty ? nil : rawTitle,
                    discoveredThumbnailURL: rawThumb.isEmpty ? nil : URL(string: rawThumb),
                    discoveredDuration: rawDur
                )
            }
        }

        // 1. Final file output line
        if trimmed.hasPrefix("CVFILE|") {
            let path = String(trimmed.dropFirst("CVFILE|".count)).trimmingCharacters(in: .whitespacesAndNewlines)
            if !path.isEmpty {
                return YTDLPProgressUpdate(finalFilePath: path)
            }
        }

        // 2. Structured yt-dlp download progress
        if trimmed.hasPrefix("CVPROG|") {
            let parts = trimmed.components(separatedBy: "|")
            if parts.count >= 6 {
                let status = parts[1].trimmingCharacters(in: .whitespaces)
                let pctStr = parts[2].trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "%", with: "")
                let speed = cleanNA(parts[3])
                let eta = cleanNA(parts[4])
                let size = cleanNA(parts[5])

                var update = YTDLPProgressUpdate()
                if let pct = Double(pctStr) {
                    update.fraction = min(1.0, max(0.0, pct / 100.0))
                } else if status == "finished" {
                    update.fraction = 1.0
                }
                update.speedText = speed
                update.etaText = eta
                update.sizeText = size
                update.phase = (expectedCutDuration != nil) ? .cutting : .downloading
                if status == "finished" {
                    update.detail = L10n.t(.statusFinalizing, language: language)
                } else {
                    update.detail = expectedCutDuration != nil
                        ? L10n.t(.statusDownloadingClip, language: language)
                        : L10n.t(.statusDownloading, language: language)
                }
                return update
            }
        }

        // 3. Structured yt-dlp postprocessor line
        if trimmed.hasPrefix("CVPOST|") {
            let parts = trimmed.components(separatedBy: "|")
            if parts.count >= 3 {
                let ppName = parts[2].trimmingCharacters(in: .whitespaces)
                return YTDLPProgressUpdate(
                    fraction: 0.94,
                    phase: .converting,
                    detail: L10n.statusFinalizingStep(step: ppName, language: language)
                )
            }
        }

        // 4. FFmpeg progress during --download-sections
        if trimmed.contains("time=") && (trimmed.contains("bitrate=") || trimmed.contains("speed=") || trimmed.contains("size=")) {
            if let elapsed = parseFFmpegTime(from: trimmed) {
                var update = YTDLPProgressUpdate()
                update.phase = (expectedCutDuration != nil) ? .cutting : .downloading
                if let total = expectedCutDuration, total > 0.2 {
                    update.fraction = min(0.96, max(0.0, elapsed / total))
                    update.detail = L10n.statusCuttingProgress(
                        elapsed: Timecode.format(elapsed),
                        total: Timecode.format(total),
                        language: language
                    )
                } else {
                    update.detail = L10n.statusProcessingProgress(
                        elapsed: Timecode.format(elapsed),
                        language: language
                    )
                }
                if let speed = parseRegexMatch(in: trimmed, pattern: #"speed=\s*([0-9.]+x)"#) {
                    update.speedText = speed
                }
                if let size = parseRegexMatch(in: trimmed, pattern: #"size=\s*([0-9.]+[A-Za-z]+)"#) {
                    update.sizeText = size
                }
                return update
            }
        }

        if trimmed.hasPrefix("[Merger]") || trimmed.hasPrefix("[Fixup") {
            return YTDLPProgressUpdate(fraction: 0.95, phase: .converting, detail: L10n.t(.statusMergingStreams, language: language))
        }
        if trimmed.hasPrefix("[ExtractAudio]") {
            return YTDLPProgressUpdate(fraction: 0.92, phase: .converting, detail: L10n.t(.statusExtractingAudio, language: language))
        }

        return nil
    }

    public static func parseFFmpegTime(from line: String) -> Double? {
        guard let stamp = parseRegexMatch(in: line, pattern: #"time=(\d{2,}:\d{2}:\d{2}(?:\.\d+)?)"#) else {
            return nil
        }
        return Timecode.parse(stamp)
    }

    private static func parseRegexMatch(in text: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        guard let match = regex.firstMatch(in: text, range: range),
              match.numberOfRanges > 1,
              let swiftRange = Range(match.range(at: 1), in: text) else {
            return nil
        }
        return String(text[swiftRange])
    }

    private static func cleanNA(_ raw: String) -> String {
        let t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty || t == "NA" || t == "N/A" || t == "Unknown" || t.contains("~N/A") {
            return ""
        }
        return t
    }

    public static func extractReadableError(from stderr: String, language: AppLanguage = .system) -> String {
        let lines = stderr
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if let errLine = lines.last(where: { $0.hasPrefix("ERROR:") }) {
            let clean = errLine.replacingOccurrences(of: "ERROR:", with: "").trimmingCharacters(in: .whitespaces)
            if clean.lowercased().contains("login required") || clean.lowercased().contains("sign in to confirm") || clean.lowercased().contains("cookies") {
                return L10n.errorWithCookiesHint(error: clean, language: language)
            }
            return clean
        }

        return lines.last ?? L10n.t(.errorDownloadFailedHint, language: language)
    }

    public static func updateYTDLP(binaries: ResolvedBinaries, language: AppLanguage = .system) async throws -> String {
        guard let ytdlp = binaries.ytdlp else {
            throw YTDLPError.downloadFailed(L10n.errorBinaryMissing(name: "yt-dlp", language: language))
        }
        let res = try await ProcessRunner.runCaptured(
            executable: ytdlp,
            arguments: ["-U"],
            environment: binaries.environment
        )
        let combined = [res.stdout, res.stderr]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")

        if res.exitCode != 0 {
            throw YTDLPError.downloadFailed(combined.isEmpty ? L10n.ytdlpUpdateFailed(code: res.exitCode, language: language) : combined)
        }
        return combined.isEmpty ? L10n.t(.ytdlpUpToDate, language: language) : combined
    }
}
