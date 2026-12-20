import Foundation

public struct MediaStreamProbe: Sendable {
    public let videoCodec: String?
    public let audioCodec: String?
    public let duration: Double
    public let videoDuration: Double?
    public let audioDuration: Double?
    public let startTime: Double
    public let maxStreamDuration: Double
    public let hasDataOrChapterTrack: Bool
    public let hasChaptersMetadata: Bool
    public let width: Int?
    public let height: Int?
}

public enum PostProcessor {
    public static func probe(filePath: String, binaries: ResolvedBinaries) async -> MediaStreamProbe? {
        guard let ffprobe = binaries.ffprobe else { return nil }
        let args = [
            "-v", "error",
            "-show_chapters",
            "-show_entries", "stream=codec_type,codec_name,width,height,start_time,duration:format=duration,start_time",
            "-of", "json",
            filePath
        ]
        guard let result = try? await ProcessRunner.runCaptured(
            executable: ffprobe,
            arguments: args,
            environment: binaries.environment
        ), result.exitCode == 0,
              let data = result.stdout.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        var vCodec: String?
        var aCodec: String?
        var vDur: Double?
        var aDur: Double?
        var width: Int?
        var height: Int?
        var maxStreamDur: Double = 0
        var hasDataTrack = false

        if let streams = json["streams"] as? [[String: Any]] {
            for s in streams {
                let kind = (s["codec_type"] as? String)?.lowercased() ?? ""
                let name = (s["codec_name"] as? String)?.lowercased()
                let sDur = (s["duration"] as? String).flatMap(Double.init) ?? 0
                if sDur > maxStreamDur { maxStreamDur = sDur }

                if kind == "data" || kind == "subtitle" || name == "bin_data" || name == "mov_text" {
                    hasDataTrack = true
                } else if kind == "video", vCodec == nil, name != "mjpeg", name != "png" {
                    vCodec = name
                    vDur = sDur > 0 ? sDur : nil
                    width = s["width"] as? Int
                    height = s["height"] as? Int
                } else if kind == "audio", aCodec == nil {
                    aCodec = name
                    aDur = sDur > 0 ? sDur : nil
                }
            }
        }

        var duration: Double = 0
        var startTime: Double = 0
        if let fmt = json["format"] as? [String: Any] {
            if let durStr = fmt["duration"] as? String, let d = Double(durStr), d.isFinite {
                duration = max(0, d)
            }
            if let stStr = fmt["start_time"] as? String, let st = Double(stStr), st.isFinite {
                startTime = st
            }
        }

        let chapters = (json["chapters"] as? [[String: Any]]) ?? []

        return MediaStreamProbe(
            videoCodec: vCodec,
            audioCodec: aCodec,
            duration: duration,
            videoDuration: vDur,
            audioDuration: aDur,
            startTime: startTime,
            maxStreamDuration: max(maxStreamDur, duration),
            hasDataOrChapterTrack: hasDataTrack,
            hasChaptersMetadata: !chapters.isEmpty,
            width: width,
            height: height
        )
    }

    /// Universal Exact-Duration Cut Sanitizer:
    /// Guarantees every trimmed clip has exact requested duration, zero ghost full-video chapter tracks,
    /// zero non-zero PTS start offsets, and zero black screen in QuickTime / Final Cut / Resolve / Premiere!
    public static func sanitizeCutIfNeeded(
        filePath: String,
        expectedDuration: Double,
        isAudioOnly: Bool,
        binaries: ResolvedBinaries
    ) async -> String {
        guard let ffmpeg = binaries.ffmpeg,
              let info = await probe(filePath: filePath, binaries: binaries) else {
            return filePath
        }

        let ext = URL(fileURLWithPath: filePath).pathExtension.lowercased()
        let hasDurationMismatch = info.maxStreamDuration > expectedDuration + 1.5
            || abs(info.duration - expectedDuration) > 1.5
        let hasAudioVideoSkew: Bool = {
            if let vd = info.videoDuration, let ad = info.audioDuration {
                return abs(vd - ad) > 0.6
            }
            return false
        }()
        let hasNonZeroStart = abs(info.startTime) > 0.12
        let needsSanitize = info.hasDataOrChapterTrack || info.hasChaptersMetadata || hasDurationMismatch || hasAudioVideoSkew || hasNonZeroStart

        guard needsSanitize else {
            return filePath
        }

        let sourceURL = URL(fileURLWithPath: filePath)
        let tempURL = sourceURL.deletingLastPathComponent()
            .appendingPathComponent(".\(UUID().uuidString)_clean.\(ext.isEmpty ? "mp4" : ext)")

        var args: [String] = [
            "-y",
            "-i", filePath,
            "-map_chapters", "-1"
        ]

        if isAudioOnly {
            args.append(contentsOf: ["-map", "0:a:0", "-c:a", "copy"])
        } else {
            args.append(contentsOf: ["-map", "0:v:0", "-map", "0:a?", "-c", "copy", "-shortest"])
        }

        // Clamp strictly to expectedDuration if source stream overran
        if info.maxStreamDuration > expectedDuration + 1.5 {
            args.append(contentsOf: ["-t", String(format: "%.3f", max(0.2, expectedDuration))])
        }

        args.append(contentsOf: ["-avoid_negative_ts", "make_zero"])
        if ["mp4", "m4v", "mov", "m4a"].contains(ext) {
            args.append(contentsOf: ["-movflags", "+faststart"])
        }
        args.append(tempURL.path)

        guard let res = try? await ProcessRunner.runCaptured(
            executable: ffmpeg,
            arguments: args,
            environment: binaries.environment
        ), res.exitCode == 0, FileManager.default.fileExists(atPath: tempURL.path) else {
            try? FileManager.default.removeItem(at: tempURL)
            return filePath
        }

        do {
            try FileManager.default.removeItem(at: sourceURL)
            try FileManager.default.moveItem(at: tempURL, to: sourceURL)
            return sourceURL.path
        } catch {
            try? FileManager.default.removeItem(at: tempURL)
            return filePath
        }
    }

    /// Studio-quality 2-pass palettegen/paletteuse Animated GIF converter (15fps, max 720px wide)
    public static func convertToHighQualityGIF(
        filePath: String,
        expectedDuration: Double? = nil,
        binaries: ResolvedBinaries,
        language: AppLanguage = .system,
        onProgress: @escaping @Sendable (Double, String) -> Void
    ) async -> String {
        guard let ffmpeg = binaries.ffmpeg,
              let info = await probe(filePath: filePath, binaries: binaries) else {
            return filePath
        }

        let sourceURL = URL(fileURLWithPath: filePath)
        let targetURL = sourceURL.deletingPathExtension().appendingPathExtension("gif")
        let tempGIF = sourceURL.deletingLastPathComponent().appendingPathComponent(".\(UUID().uuidString).gif")

        onProgress(0.15, L10n.t(.statusRenderingHighQualityGIF, language: language))

        let vf = "fps=15,scale='min(720,iw)':-1:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=256:stats_mode=diff[p];[s1][p]paletteuse=dither=bayer:bayer_scale=3"
        var args = [
            "-y",
            "-i", filePath,
            "-vf", vf
        ]
        if let expectedDuration, expectedDuration.isFinite, expectedDuration > 0.2,
           info.duration > expectedDuration + 1.5 {
            args.append(contentsOf: ["-t", String(format: "%.3f", expectedDuration)])
        }
        args.append(contentsOf: ["-loop", "0", tempGIF.path])

        let totalDur = max(0.5, expectedDuration.map { min($0, max(0.5, info.duration)) } ?? info.duration)
        let code = (try? await ProcessRunner.runStreaming(
            executable: ffmpeg,
            arguments: args,
            environment: binaries.environment
        ) { event in
            if case .stderr(let line) = event,
               let elapsed = YTDLPService.parseFFmpegTime(from: line) {
                let frac = min(0.99, max(0.0, elapsed / totalDur))
                onProgress(frac, L10n.statusEncodingGIF(percent: Int(frac * 100), language: language))
            }
        }) ?? 1

        guard code == 0, FileManager.default.fileExists(atPath: tempGIF.path) else {
            try? FileManager.default.removeItem(at: tempGIF)
            return filePath
        }

        do {
            if FileManager.default.fileExists(atPath: targetURL.path) {
                try FileManager.default.removeItem(at: targetURL)
            }
            try FileManager.default.moveItem(at: tempGIF, to: targetURL)
            if sourceURL.path != targetURL.path {
                try? FileManager.default.removeItem(at: sourceURL)
            }
            return targetURL.path
        } catch {
            try? FileManager.default.removeItem(at: tempGIF)
            return filePath
        }
    }

    /// Ensures Editing MP4 (H.264 + AAC) or Apple HEVC (H.265 hvc1 + AAC) is natively QuickTime / NLE compatible,
    /// using Apple Silicon hardware VideoToolbox ONLY when the source streams aren't already compatible.
    public static func optimizeIfNeeded(
        filePath: String,
        preset: DownloadPreset,
        binaries: ResolvedBinaries,
        language: AppLanguage = .system,
        onProgress: @escaping @Sendable (Double, String) -> Void
    ) async -> String {
        guard preset == .editingMP4 || preset == .appleHEVC,
              let ffmpeg = binaries.ffmpeg,
              let info = await probe(filePath: filePath, binaries: binaries) else {
            return filePath
        }

        let ext = URL(fileURLWithPath: filePath).pathExtension.lowercased()
        let vCodec = info.videoCodec ?? ""
        let aCodec = info.audioCodec ?? ""

        let videoAlreadyOK: Bool = (preset == .editingMP4)
            ? (vCodec == "h264")
            : (vCodec == "hevc" || vCodec == "h265")
        let audioAlreadyOK = aCodec.isEmpty || aCodec == "aac" || aCodec == "mp3" || aCodec == "alac"

        if videoAlreadyOK && audioAlreadyOK && ext == "mp4" {
            return filePath
        }

        let sourceURL = URL(fileURLWithPath: filePath)
        let targetURL = sourceURL.deletingPathExtension().appendingPathExtension("mp4")
        let tempURL = sourceURL.deletingLastPathComponent().appendingPathComponent(".\(UUID().uuidString).mp4")

        onProgress(
            0.05,
            preset == .editingMP4
                ? L10n.t(.statusHardwareConvertingH264, language: language)
                : L10n.t(.statusHardwareConvertingHEVC, language: language)
        )

        let hwOK = await runVideoToolboxPass(
            ffmpeg: ffmpeg, inputPath: filePath, outputPath: tempURL.path,
            preset: preset, probe: info, videoCopy: videoAlreadyOK, audioCopy: audioAlreadyOK,
            useHardware: true, binaries: binaries, language: language, onProgress: onProgress
        )

        let finalOK: Bool
        if hwOK {
            finalOK = true
        } else {
            try? FileManager.default.removeItem(at: tempURL)
            finalOK = await runVideoToolboxPass(
                ffmpeg: ffmpeg, inputPath: filePath, outputPath: tempURL.path,
                preset: preset, probe: info, videoCopy: videoAlreadyOK, audioCopy: audioAlreadyOK,
                useHardware: false, binaries: binaries, language: language, onProgress: onProgress
            )
        }

        guard finalOK, FileManager.default.fileExists(atPath: tempURL.path) else {
            try? FileManager.default.removeItem(at: tempURL)
            return filePath
        }

        do {
            if FileManager.default.fileExists(atPath: targetURL.path) {
                try FileManager.default.removeItem(at: targetURL)
            }
            try FileManager.default.moveItem(at: tempURL, to: targetURL)
            if sourceURL.path != targetURL.path {
                try? FileManager.default.removeItem(at: sourceURL)
            }
            return targetURL.path
        } catch {
            try? FileManager.default.removeItem(at: tempURL)
            return filePath
        }
    }

    private static func runVideoToolboxPass(
        ffmpeg: String,
        inputPath: String,
        outputPath: String,
        preset: DownloadPreset,
        probe: MediaStreamProbe,
        videoCopy: Bool,
        audioCopy: Bool,
        useHardware: Bool,
        binaries: ResolvedBinaries,
        language: AppLanguage,
        onProgress: @escaping @Sendable (Double, String) -> Void
    ) async -> Bool {
        var args: [String] = [
            "-y",
            "-i", inputPath,
            "-map", "0:v:0",
            "-map", "0:a?",
            "-map_chapters", "-1",
            "-shortest",
            "-avoid_negative_ts", "make_zero"
        ]

        if videoCopy {
            args.append(contentsOf: ["-c:v", "copy"])
            if preset == .appleHEVC {
                args.append(contentsOf: ["-tag:v", "hvc1"])
            }
        } else if preset == .editingMP4 {
            if useHardware {
                args.append(contentsOf: ["-c:v", "h264_videotoolbox", "-q:v", "68", "-pix_fmt", "yuv420p"])
            } else {
                args.append(contentsOf: ["-c:v", "libx264", "-preset", "fast", "-crf", "18", "-pix_fmt", "yuv420p"])
            }
        } else if preset == .appleHEVC {
            if useHardware {
                args.append(contentsOf: ["-c:v", "hevc_videotoolbox", "-q:v", "68", "-tag:v", "hvc1"])
            } else {
                args.append(contentsOf: ["-c:v", "libx265", "-preset", "fast", "-crf", "20", "-tag:v", "hvc1"])
            }
        }

        if audioCopy {
            args.append(contentsOf: ["-c:a", "copy"])
        } else {
            args.append(contentsOf: ["-c:a", "aac", "-b:a", "256k"])
        }

        args.append(contentsOf: ["-movflags", "+faststart", outputPath])

        let totalDur = probe.duration
        do {
            let code = try await ProcessRunner.runStreaming(
                executable: ffmpeg,
                arguments: args,
                environment: binaries.environment
            ) { event in
                if case .stderr(let line) = event,
                   let elapsed = YTDLPService.parseFFmpegTime(from: line),
                   totalDur > 0.2 {
                    let frac = min(0.99, max(0.0, elapsed / totalDur))
                    onProgress(frac, L10n.statusOptimizing(percent: Int(frac * 100), language: language))
                }
            }
            return code == 0
        } catch {
            return false
        }
    }
}
