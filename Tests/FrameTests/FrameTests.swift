import Foundation
import Testing
@testable import Frame

@Suite("Frame v2 Core Engine Tests")
struct FrameTests {

    @Test("Timecode formatting, filename stamps, and parsing")
    func testTimecodeFormatAndParse() {
        #expect(Timecode.format(0) == "00:00")
        #expect(Timecode.format(65) == "01:05")
        #expect(Timecode.format(3661) == "1:01:01")
        #expect(Timecode.format(12.4, includeTenths: true) == "00:12.4")

        #expect(Timecode.parse("45") == 45)
        #expect(Timecode.parse("01:30") == 90)
        #expect(Timecode.parse("1:02:03.5") == 3723.5)
        #expect(Timecode.parse("abc") == nil)
        #expect(Timecode.ytdlpSection(start: 15.5, end: 42.25) == "*15.50-42.25")
    }

    @Test("Platform detection and URL sanitization")
    func testPlatformDetectionAndURLSanitization() {
        #expect(VideoPlatform.detect(from: "https://www.youtube.com/watch?v=dQw4w9WgXcQ") == .youtube)
        #expect(VideoPlatform.detect(from: "https://www.tiktok.com/@creator/video/7123456") == .tiktok)
        #expect(VideoPlatform.detect(from: "https://www.instagram.com/reel/CxYz123/") == .instagram)
        #expect(VideoPlatform.detect(from: "https://x.com/user/status/1234567890") == .twitter)
        #expect(YTDLPService.sanitizeURL("  youtube.com/watch?v=123  ") == "https://youtube.com/watch?v=123")
        #expect(YTDLPService.sanitizeURL("not a url") == nil)
    }

    @Test("Preview stream selector excludes watermarked & VP9, supports dual-stream audio pairing")
    func testPreviewStreamAndAudioPairing() {
        let wm = MediaFormat(
            id: "download_addr-watermarked", ext: "mp4", width: 1080, height: 1920, fps: 30,
            vcodec: "avc1.64002a", acodec: "mp4a.40.2", formatNote: "watermarked",
            filesize: 5_000_000, tbr: 2000, dynamicRange: nil,
            url: URL(string: "https://cdn.example.com/wm.mp4"), httpHeaders: [:], mediaProtocol: "https"
        )
        let dashVideo = MediaFormat(
            id: "136", ext: "mp4", width: 1280, height: 720, fps: 30,
            vcodec: "avc1.64001f", acodec: "none", formatNote: "720p",
            filesize: 8_000_000, tbr: 2200, dynamicRange: nil,
            url: URL(string: "https://cdn.example.com/v720.mp4"), httpHeaders: [:], mediaProtocol: "https"
        )
        let dashAudio = MediaFormat(
            id: "140", ext: "m4a", width: nil, height: nil, fps: nil,
            vcodec: "none", acodec: "mp4a.40.2", formatNote: "medium",
            filesize: 1_000_000, tbr: 128, dynamicRange: nil,
            url: URL(string: "https://cdn.example.com/a140.m4a"), httpHeaders: [:], mediaProtocol: "https"
        )

        #expect(wm.isWatermarked)
        #expect(!wm.isAVPlayerCompatible)
        #expect(YTDLPService.pickBestPreviewFormat(from: [wm, dashVideo, dashAudio])?.id == "136")
        #expect(YTDLPService.pickBestPreviewAudioFormat(from: [wm, dashVideo, dashAudio])?.id == "140")
    }

    @Test("Download arguments enforce watermark exclusion, cuts, keyframes & EJS solver")
    func testBuildDownloadArguments() {
        let bins = ResolvedBinaries(
            ytdlp: "/usr/local/bin/yt-dlp",
            ffmpeg: "/usr/local/bin/ffmpeg",
            ffprobe: "/usr/local/bin/ffprobe",
            jsRuntime: ("node", "/usr/local/bin/node"),
            environment: [:]
        )

        let cut = CutSegment(label: "Intro", startTime: 10.0, endTime: 32.5)
        let req = DownloadRequest(
            url: "https://www.tiktok.com/@creator/video/999",
            title: "Demo",
            platform: .tiktok,
            totalDuration: 60,
            cut: cut,
            preset: .editingMP4,
            maxResolution: .uhd4K,
            noWatermark: true,
            cutPrecision: .frameAccurate,
            outputDirectory: URL(fileURLWithPath: "/tmp/FrameTest"),
            embedThumbnail: true,
            embedMetadata: true,
            downloadSubtitles: false,
            cookiesSource: .none,
            concurrentFragments: 8
        )

        let tempDir = URL(fileURLWithPath: "/tmp/FrameJobTmp")
        let args = YTDLPService.buildDownloadArguments(
            for: req,
            binaries: bins,
            tempDirectory: tempDir,
            uniqueSuffix: "(2)"
        )
        #expect(args.contains("--download-sections"))
        #expect(args.contains("*10.00-32.50"))
        #expect(args.contains("--force-keyframes-at-cuts"))
        #expect(args.contains("--no-embed-chapters"))
        #expect(args.contains("--remote-components"))
        #expect(args.contains("ejs:github"))
        #expect(args.contains("home:/tmp/FrameTest"))
        #expect(args.contains("temp:/tmp/FrameJobTmp"))

        if let oIdx = args.firstIndex(of: "-o"), oIdx + 1 < args.count {
            #expect(!args[oIdx + 1].hasPrefix("/"))
            #expect(args[oIdx + 1].contains("(2)"))
        } else {
            Issue.record("Missing -o argument")
        }

        if let fIdx = args.firstIndex(of: "-f"), fIdx + 1 < args.count {
            #expect(args[fIdx + 1].contains("format_id!*=?watermarked"))
        } else {
            Issue.record("Missing -f argument")
        }
    }

    @Test("Progress line parser handles live CVMETA, yt-dlp templates, and FFmpeg cut progress")
    func testProgressLineParsing() {
        let meta = YTDLPService.parseOutputLine(
            "CVMETA|Demo Video Title|https://i.ytimg.com/vi/abc/maxresdefault.jpg|305",
            expectedCutDuration: nil
        )
        #expect(meta?.discoveredTitle == "Demo Video Title")
        #expect(meta?.discoveredThumbnailURL?.absoluteString == "https://i.ytimg.com/vi/abc/maxresdefault.jpg")
        #expect(meta?.discoveredDuration == 305)

        let std = YTDLPService.parseOutputLine(
            "CVPROG|downloading| 64.0%| 21.5MiB/s|00:04| 90.0MiB",
            expectedCutDuration: nil
        )
        #expect(abs((std?.fraction ?? 0) - 0.64) < 0.001)
        #expect(std?.speedText == "21.5MiB/s")

        let ff = YTDLPService.parseOutputLine(
            "frame= 240 fps=95 q=-1.0 size= 2048KiB time=00:00:10.00 bitrate=1800kbits/s speed=3.50x",
            expectedCutDuration: 20.0
        )
        #expect(abs((ff?.fraction ?? 0) - 0.50) < 0.01)
        #expect(ff?.phase == .cutting)
    }

    @Test("CVMETA parser preserves titles containing pipe separators")
    func testCVMETAPipeInTitle() {
        let meta = YTDLPService.parseOutputLine(
            "CVMETA|Apple Keynote | 2026 | Full Event|https://i.ytimg.com/vi/xyz/hqdefault.jpg|5420",
            expectedCutDuration: nil
        )
        #expect(meta?.discoveredTitle == "Apple Keynote | 2026 | Full Event")
        #expect(meta?.discoveredThumbnailURL?.absoluteString == "https://i.ytimg.com/vi/xyz/hqdefault.jpg")
        #expect(meta?.discoveredDuration == 5420)
    }

    @Test("Timecode and CutSegment safely guard NaN, infinity, and unsafe filename characters")
    func testTimecodeAndCutSegmentEdgeCases() {
        #expect(Timecode.format(.nan) == "00:00")
        #expect(Timecode.format(.infinity, includeTenths: true) == "00:00.0")
        #expect(Timecode.format(-12) == "00:00")
        #expect(Timecode.filenameStamp(.nan) == "00m00s")
        #expect(Timecode.parse("nan") == nil)
        #expect(Timecode.parse("inf") == nil)
        #expect(Timecode.ytdlpSection(start: .nan, end: .infinity) == "*0.00-0.10")

        let seg = CutSegment(label: "  ../Intro: Act *1* | Live?  ", startTime: 5, endTime: 25)
        #expect(!seg.filenameTag.contains("/"))
        #expect(!seg.filenameTag.contains(":"))
        #expect(!seg.filenameTag.contains("*"))
        #expect(!seg.filenameTag.contains("?"))
        #expect(!seg.filenameTag.contains("|"))
        #expect(!seg.filenameTag.hasPrefix("."))
    }

    @Test("URL sanitizer rejects non-HTTP schemes and non-domain strings")
    func testURLSanitizerEdgeCases() {
        #expect(YTDLPService.sanitizeURL("file:///etc/passwd") == nil)
        #expect(YTDLPService.sanitizeURL("javascript:alert(1)") == nil)
        #expect(YTDLPService.sanitizeURL("v2.2.0") == nil)
        #expect(YTDLPService.sanitizeURL("foo..bar") == nil)
        #expect(YTDLPService.sanitizeURL("line1\nline2") == nil)
        #expect(YTDLPService.sanitizeURL("https://vimeo.com/123456") == "https://vimeo.com/123456")
    }

    @Test("Metadata parser handles livestreams, empty titles, and fallback thumbnails array")
    func testMetadataEdgeCases() {
        let dict: [String: Any] = [
            "id": "live123",
            "title": "   ",
            "duration": 0,
            "is_live": true,
            "webpage_url": "https://www.youtube.com/watch?v=live123",
            "thumbnails": [
                ["url": "https://i.ytimg.com/vi/live123/default.jpg"],
                ["url": "https://i.ytimg.com/vi/live123/maxresdefault.jpg"]
            ],
            "chapters": [
                ["title": "  ", "start_time": 0, "end_time": 60]
            ]
        ]

        let media = YTDLPService.parseInspectedMedia(dict: dict, originalURL: "https://youtu.be/live123")
        #expect(media.title == "Untitled Video")
        #expect(media.isLive == true)
        #expect(media.duration == 0)
        #expect(media.thumbnailURL?.absoluteString == "https://i.ytimg.com/vi/live123/maxresdefault.jpg")
        #expect(media.chapters.first?.title == "Chapter 1")
    }

    @Test("AppSettings persists appLanguage cleanly across reloads")
    @MainActor
    func testAppSettingsLanguagePersistence() {
        let suite = "com.hamdan.frame.test.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Failed to create isolated UserDefaults suite")
            return
        }
        defer { defaults.removePersistentDomain(forName: suite) }

        let initial = AppSettings(defaults: defaults)
        #expect(initial.appLanguage == .system)

        initial.appLanguage = .arabic
        let reloaded = AppSettings(defaults: defaults)
        #expect(reloaded.appLanguage == .arabic)
        #expect(reloaded.appLanguage.resolved.isRTL == true)
    }
}
