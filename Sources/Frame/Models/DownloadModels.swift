import Foundation

public enum DownloadPreset: String, CaseIterable, Identifiable, Codable, Sendable {
    case bestOriginal = "best_original"
    case editingMP4 = "editing_mp4"
    case appleHEVC = "apple_hevc"
    case animatedGIF = "animated_gif"
    case audioMP3 = "audio_mp3"
    case audioM4A = "audio_m4a"
    case audioWAV = "audio_wav"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .bestOriginal: return "Best 4K / 8K"
        case .editingMP4: return "MP4 · H.264"
        case .appleHEVC: return "Apple HEVC"
        case .animatedGIF: return "Animated GIF"
        case .audioMP3: return "Audio · MP3"
        case .audioM4A: return "Audio · M4A"
        case .audioWAV: return "Audio · WAV"
        }
    }

    public var shortLabel: String {
        switch self {
        case .bestOriginal: return "Original"
        case .editingMP4: return "MP4"
        case .appleHEVC: return "HEVC"
        case .animatedGIF: return "GIF"
        case .audioMP3: return "MP3"
        case .audioM4A: return "M4A"
        case .audioWAV: return "WAV"
        }
    }

    public var subtitle: String {
        switch self {
        case .bestOriginal: return "Maximum native quality, HDR & framerate"
        case .editingMP4: return "Universal H.264 + AAC for QuickTime, Final Cut, Premiere & Resolve"
        case .appleHEVC: return "High-efficiency 4K/HDR H.265 native to macOS & iOS"
        case .animatedGIF: return "High-quality 2-pass palette GIF (best for trimmed clips)"
        case .audioMP3: return "320 kbps MP3 with cover art & metadata"
        case .audioM4A: return "Native Apple AAC with artwork"
        case .audioWAV: return "Uncompressed PCM WAV"
        }
    }

    public var isAudioOnly: Bool {
        switch self {
        case .audioMP3, .audioM4A, .audioWAV: return true
        default: return false
        }
    }

    public func displayName(in language: AppLanguage) -> String {
        L10n.presetDisplayName(self, language: language)
    }

    public func shortLabel(in language: AppLanguage) -> String {
        L10n.presetShortLabel(self, language: language)
    }

    public func subtitle(in language: AppLanguage) -> String {
        L10n.presetSubtitle(self, language: language)
    }
}

public enum MaxResolution: Int, CaseIterable, Identifiable, Codable, Sendable {
    case unlimited = 0
    case uhd4K = 2160
    case qhd1440 = 1440
    case fhd1080 = 1080
    case hd720 = 720

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .unlimited: return "Maximum"
        case .uhd4K: return "4K"
        case .qhd1440: return "1440p"
        case .fhd1080: return "1080p"
        case .hd720: return "720p"
        }
    }

    public var shortLabel: String {
        switch self {
        case .unlimited: return "Max"
        case .uhd4K: return "4K"
        case .qhd1440: return "1440p"
        case .fhd1080: return "1080p"
        case .hd720: return "720p"
        }
    }

    public func label(in language: AppLanguage) -> String {
        L10n.resolutionLabel(self, language: language)
    }

    public func shortLabel(in language: AppLanguage) -> String {
        L10n.resolutionShortLabel(self, language: language)
    }
}

public enum CutPrecision: String, CaseIterable, Identifiable, Codable, Sendable {
    case frameAccurate = "frame_accurate"
    case fastKeyframe = "fast_keyframe"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .frameAccurate: return "Exact Frame"
        case .fastKeyframe: return "Fast Cut"
        }
    }

    public var hint: String {
        switch self {
        case .frameAccurate: return "Frame-accurate trim with clean A/V sync"
        case .fastKeyframe: return "Instant keyframe stream cut"
        }
    }

    public func label(in language: AppLanguage) -> String {
        L10n.cutPrecisionLabel(self, language: language)
    }

    public func hint(in language: AppLanguage) -> String {
        L10n.cutPrecisionHint(self, language: language)
    }
}

public enum BrowserCookiesSource: String, CaseIterable, Identifiable, Codable, Sendable {
    case none = "none"
    case safari = "safari"
    case chrome = "chrome"
    case arc = "arc"
    case brave = "brave"
    case firefox = "firefox"
    case edge = "edge"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .none: return "Off"
        case .safari: return "Safari"
        case .chrome: return "Google Chrome"
        case .arc: return "Arc"
        case .brave: return "Brave"
        case .firefox: return "Firefox"
        case .edge: return "Microsoft Edge"
        }
    }

    public var ytdlpArgument: String? {
        switch self {
        case .none: return nil
        case .arc: return "chromium:\(NSHomeDirectory())/Library/Application Support/Arc/User Data"
        default: return rawValue
        }
    }

    public func displayName(in language: AppLanguage) -> String {
        L10n.cookiesSourceName(self, language: language)
    }
}

public enum DownloadStatus: Equatable, Codable, Sendable {
    case queued
    case fetching
    case downloading
    case cutting
    case converting
    case completed
    case failed(String)
    case cancelled

    public var isTerminal: Bool {
        switch self {
        case .completed, .failed, .cancelled: return true
        default: return false
        }
    }

    public var isActive: Bool {
        switch self {
        case .queued, .fetching, .downloading, .cutting, .converting: return true
        default: return false
        }
    }
}

public struct DownloadRequest: Sendable {
    public let url: String
    public let title: String
    public let uploader: String
    public let thumbnailURL: URL?
    public let platform: VideoPlatform
    public let totalDuration: Double
    public let cut: CutSegment?
    public let preset: DownloadPreset
    public let maxResolution: MaxResolution
    public let noWatermark: Bool
    public let cutPrecision: CutPrecision
    public let outputDirectory: URL
    public let embedThumbnail: Bool
    public let embedMetadata: Bool
    public let downloadSubtitles: Bool
    public let cookiesSource: BrowserCookiesSource
    public let concurrentFragments: Int

    public init(
        url: String,
        title: String,
        uploader: String = "",
        thumbnailURL: URL? = nil,
        platform: VideoPlatform,
        totalDuration: Double = 0,
        cut: CutSegment? = nil,
        preset: DownloadPreset,
        maxResolution: MaxResolution,
        noWatermark: Bool,
        cutPrecision: CutPrecision,
        outputDirectory: URL,
        embedThumbnail: Bool,
        embedMetadata: Bool,
        downloadSubtitles: Bool,
        cookiesSource: BrowserCookiesSource,
        concurrentFragments: Int
    ) {
        self.url = url
        self.title = title
        self.uploader = uploader
        self.thumbnailURL = thumbnailURL
        self.platform = platform
        self.totalDuration = totalDuration
        self.cut = cut
        self.preset = preset
        self.maxResolution = maxResolution
        self.noWatermark = noWatermark
        self.cutPrecision = cutPrecision
        self.outputDirectory = outputDirectory
        self.embedThumbnail = embedThumbnail
        self.embedMetadata = embedMetadata
        self.downloadSubtitles = downloadSubtitles
        self.cookiesSource = cookiesSource
        self.concurrentFragments = concurrentFragments
    }
}

public struct DownloadJob: Identifiable, Codable, Sendable {
    public let id: UUID
    public let createdAt: Date
    public var url: String
    public var title: String
    public var uploader: String
    public var thumbnailURL: URL?
    public var platform: VideoPlatform
    public var totalDuration: Double
    public var cut: CutSegment?
    public var preset: DownloadPreset
    public var maxResolution: MaxResolution
    public var noWatermark: Bool
    public var cutPrecision: CutPrecision
    public var outputDirectoryPath: String

    public var status: DownloadStatus
    public var progress: Double
    public var speedText: String
    public var etaText: String
    public var fileSizeText: String
    public var outputFilePath: String?
    public var statusDetail: String

    public init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        request: DownloadRequest,
        initialStatusDetail: String = "Waiting"
    ) {
        self.id = id
        self.createdAt = createdAt
        self.url = request.url
        self.title = request.title.isEmpty ? request.url : request.title
        self.uploader = request.uploader
        self.thumbnailURL = request.thumbnailURL
        self.platform = request.platform
        self.totalDuration = request.totalDuration
        self.cut = request.cut
        self.preset = request.preset
        self.maxResolution = request.maxResolution
        self.noWatermark = request.noWatermark
        self.cutPrecision = request.cutPrecision
        self.outputDirectoryPath = request.outputDirectory.path
        self.status = .queued
        self.progress = 0
        self.speedText = ""
        self.etaText = ""
        self.fileSizeText = ""
        self.outputFilePath = nil
        self.statusDetail = initialStatusDetail
    }

    public var outputFileURL: URL? {
        guard let outputFilePath, !outputFilePath.isEmpty else { return nil }
        return URL(fileURLWithPath: outputFilePath)
    }

    public var fileExistsOnDisk: Bool {
        guard let path = outputFilePath else { return false }
        return FileManager.default.fileExists(atPath: path)
    }
}
