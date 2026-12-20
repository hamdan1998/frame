import Foundation
import SwiftUI

public enum VideoPlatform: String, CaseIterable, Codable, Sendable {
    case youtube = "YouTube"
    case tiktok = "TikTok"
    case instagram = "Instagram"
    case twitter = "X"
    case vimeo = "Vimeo"
    case twitch = "Twitch"
    case reddit = "Reddit"
    case facebook = "Facebook"
    case threads = "Threads"
    case bilibili = "Bilibili"
    case generic = "Web"

    public static func detect(from urlString: String, extractorKey: String? = nil) -> VideoPlatform {
        let lower = (extractorKey ?? "").lowercased() + " " + urlString.lowercased()
        if lower.contains("youtube") || lower.contains("youtu.be") { return .youtube }
        if lower.contains("tiktok") || lower.contains("douyin") { return .tiktok }
        if lower.contains("instagram") || lower.contains("instagr.am") { return .instagram }
        if lower.contains("twitter") || lower.contains("://x.com") || lower.contains(".x.com") { return .twitter }
        if lower.contains("vimeo") { return .vimeo }
        if lower.contains("twitch") { return .twitch }
        if lower.contains("reddit") || lower.contains("redd.it") { return .reddit }
        if lower.contains("facebook") || lower.contains("fb.watch") { return .facebook }
        if lower.contains("threads.net") || lower.contains("threads.com") { return .threads }
        if lower.contains("bilibili") || lower.contains("b23.tv") { return .bilibili }
        return .generic
    }

    public var symbolName: String {
        switch self {
        case .youtube: return "play.rectangle"
        case .tiktok: return "music.note"
        case .instagram: return "camera.aperture"
        case .twitter: return "at"
        case .vimeo: return "film"
        case .twitch: return "gamecontroller"
        case .reddit: return "flame"
        case .facebook: return "globe"
        case .threads: return "at"
        case .bilibili: return "tv"
        case .generic: return "link"
        }
    }

    public var supportsWatermarkRemoval: Bool {
        switch self {
        case .tiktok, .instagram, .facebook, .threads:
            return true
        default:
            return false
        }
    }

    public func localizedName(in language: AppLanguage) -> String {
        L10n.platformName(self, language: language)
    }
}

public struct MediaChapter: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let title: String
    public let startTime: Double
    public let endTime: Double

    public init(id: UUID = UUID(), title: String, startTime: Double, endTime: Double) {
        self.id = id
        self.title = title
        self.startTime = max(0, startTime)
        self.endTime = max(startTime, endTime)
    }

    public var duration: Double {
        max(0, endTime - startTime)
    }
}

public struct MediaFormat: Identifiable, Hashable, Sendable {
    public let id: String
    public let ext: String
    public let width: Int?
    public let height: Int?
    public let fps: Double?
    public let vcodec: String?
    public let acodec: String?
    public let formatNote: String?
    public let filesize: Int64?
    public let tbr: Double?
    public let dynamicRange: String?
    public let url: URL?
    public let httpHeaders: [String: String]
    public let mediaProtocol: String?

    public var hasVideo: Bool {
        guard let v = vcodec?.lowercased() else { return (height ?? 0) > 0 }
        return v != "none" && !v.isEmpty
    }

    public var hasAudio: Bool {
        guard let a = acodec?.lowercased() else { return false }
        return a != "none" && !a.isEmpty
    }

    public var isWatermarked: Bool {
        let idLower = id.lowercased()
        let noteLower = (formatNote ?? "").lowercased()
        return idLower.contains("watermarked") || noteLower.contains("watermarked") || noteLower.contains("watermark")
    }

    public var isAVPlayerCompatible: Bool {
        guard let url, url.scheme == "https" || url.scheme == "http" else { return false }
        if isWatermarked { return false }

        let proto = (mediaProtocol ?? "").lowercased()
        let isHLS = proto.contains("m3u8") || url.pathExtension.lowercased() == "m3u8"
        let isProgressive = proto == "https" || proto == "http" || proto.isEmpty

        guard isHLS || isProgressive else { return false }
        guard hasVideo else { return false }

        let vc = (vcodec ?? "").lowercased()
        let ac = (acodec ?? "").lowercased()
        let extLower = ext.lowercased()

        if vc.contains("vp9") || vc.contains("vp09") || vc.contains("vp8") || vc.contains("av01") || vc.contains("av1") || extLower == "webm" {
            return false
        }

        let videoOK = vc.contains("avc") || vc.contains("h264") || vc.contains("hev") || vc.contains("hvc") || vc.contains("mp4v") || vc.isEmpty
        if isHLS { return videoOK }

        if hasAudio {
            let audioOK = ac.contains("mp4a") || ac.contains("aac") || ac.contains("mp3") || ac.isEmpty
            return (extLower == "mp4" || extLower == "mov" || extLower == "m4v") && videoOK && audioOK
        }

        return (extLower == "mp4" || extLower == "m4v") && videoOK
    }

    public var isAVPlayerCompatibleAudio: Bool {
        guard let url, url.scheme == "https" || url.scheme == "http" else { return false }
        guard !hasVideo, hasAudio else { return false }
        let proto = (mediaProtocol ?? "").lowercased()
        let isHLS = proto.contains("m3u8") || url.pathExtension.lowercased() == "m3u8"
        let isProgressive = proto == "https" || proto == "http" || proto.isEmpty
        guard isHLS || isProgressive else { return false }

        let ac = (acodec ?? "").lowercased()
        let extLower = ext.lowercased()
        if ac.contains("opus") || ac.contains("vorbis") || extLower == "webm" {
            return false
        }
        return extLower == "m4a" || extLower == "mp4" || extLower == "mp3" || ac.contains("mp4a") || ac.contains("aac") || isHLS
    }
}

public struct InspectedMedia: Identifiable, Sendable {
    public let id: String
    public let originalURL: String
    public let webpageURL: String
    public let title: String
    public let uploader: String
    public let duration: Double
    public let thumbnailURL: URL?
    public let platform: VideoPlatform
    public let width: Int?
    public let height: Int?
    public let fps: Double?
    public let isHDR: Bool
    public let chapters: [MediaChapter]
    public let formats: [MediaFormat]
    public let availableResolutions: [Int]
    public let hasWatermarkedVariants: Bool
    public let previewStreamURL: URL?
    public let previewHeaders: [String: String]
    public let previewAudioURL: URL?
    public let previewAudioHeaders: [String: String]
    public let isVertical: Bool
    public let isLive: Bool

    public init(
        id: String,
        originalURL: String,
        webpageURL: String,
        title: String,
        uploader: String,
        duration: Double,
        thumbnailURL: URL?,
        platform: VideoPlatform,
        width: Int?,
        height: Int?,
        fps: Double?,
        isHDR: Bool,
        chapters: [MediaChapter],
        formats: [MediaFormat],
        availableResolutions: [Int],
        hasWatermarkedVariants: Bool,
        previewStreamURL: URL?,
        previewHeaders: [String: String],
        previewAudioURL: URL?,
        previewAudioHeaders: [String: String],
        isVertical: Bool,
        isLive: Bool = false
    ) {
        self.id = id
        self.originalURL = originalURL
        self.webpageURL = webpageURL
        self.title = title
        self.uploader = uploader
        self.duration = duration.isFinite ? max(0, duration) : 0
        self.thumbnailURL = thumbnailURL
        self.platform = platform
        self.width = width
        self.height = height
        self.fps = fps
        self.isHDR = isHDR
        self.chapters = chapters
        self.formats = formats
        self.availableResolutions = availableResolutions
        self.hasWatermarkedVariants = hasWatermarkedVariants
        self.previewStreamURL = previewStreamURL
        self.previewHeaders = previewHeaders
        self.previewAudioURL = previewAudioURL
        self.previewAudioHeaders = previewAudioHeaders
        self.isVertical = isVertical
        self.isLive = isLive
    }

    public var maxHeight: Int {
        availableResolutions.first ?? height ?? 0
    }

    public var resolutionBadge: String {
        let h = maxHeight
        if h >= 4320 { return "8K" }
        if h >= 2160 { return "4K" }
        if h >= 1440 { return "1440p" }
        if h >= 1080 { return "1080p" }
        if h >= 720 { return "720p" }
        if h > 0 { return "\(h)p" }
        return "HD"
    }

    public var specsSummary: String {
        specsSummary(in: .english)
    }

    public func specsSummary(in language: AppLanguage) -> String {
        var parts: [String] = [platform.localizedName(in: language), resolutionBadge]
        if let fps, fps >= 48 {
            parts.append("\(Int(fps.rounded()))fps")
        }
        if isHDR {
            parts.append("HDR")
        }
        if isLive {
            parts.append(L10n.t(.liveStream, language: language))
        }
        return parts.joined(separator: " · ")
    }
}

public struct CutSegment: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var label: String
    public var startTime: Double
    public var endTime: Double

    public init(id: UUID = UUID(), label: String = "", startTime: Double, endTime: Double) {
        self.id = id
        self.label = label
        let safeStart = startTime.isFinite ? max(0, startTime) : 0
        let safeEnd = endTime.isFinite ? max(safeStart, endTime) : safeStart
        self.startTime = safeStart
        self.endTime = safeEnd
    }

    public var duration: Double {
        max(0, endTime - startTime)
    }

    public var formattedRange: String {
        "\(Timecode.format(startTime, includeTenths: false)) – \(Timecode.format(endTime, includeTenths: false))"
    }

    public var filenameTag: String {
        let s = Timecode.filenameStamp(startTime)
        let e = Timecode.filenameStamp(endTime)
        let cleanLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanLabel.isEmpty {
            let forbidden = CharacterSet(charactersIn: "/:\\*?\"<>|\r\n\t")
            let safe = cleanLabel
                .components(separatedBy: forbidden)
                .joined(separator: "-")
                .trimmingCharacters(in: CharacterSet(charactersIn: ". "))
                .prefix(48)
            if !safe.isEmpty {
                return "\(safe) [\(s)-\(e)]"
            }
        }
        return "cut [\(s)-\(e)]"
    }
}

public enum Timecode {
    public static func format(_ seconds: Double, includeTenths: Bool = false) -> String {
        guard seconds.isFinite else {
            return includeTenths ? "00:00.0" : "00:00"
        }
        let clamped = max(0, min(seconds, 359_999.9))
        let totalSeconds = Int(clamped)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let secs = totalSeconds % 60
        let tenths = Int(((clamped - Double(totalSeconds)) * 10).rounded(.down))

        if hours > 0 {
            if includeTenths {
                return String(format: "%d:%02d:%02d.%d", hours, minutes, secs, min(9, max(0, tenths)))
            }
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            if includeTenths {
                return String(format: "%02d:%02d.%d", minutes, secs, min(9, max(0, tenths)))
            }
            return String(format: "%02d:%02d", minutes, secs)
        }
    }

    public static func filenameStamp(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "00m00s" }
        let clamped = max(0, min(seconds, 359_999.0))
        let total = Int(clamped.rounded())
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%dh%02dm%02ds", h, m, s)
        }
        return String(format: "%02dm%02ds", m, s)
    }

    public static func parse(_ input: String) -> Double? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let parts = trimmed.split(separator: ":").map { String($0).trimmingCharacters(in: .whitespaces) }
        switch parts.count {
        case 1:
            guard let val = Double(parts[0]), val.isFinite, val >= 0 else { return nil }
            return val
        case 2:
            guard let m = Double(parts[0]), let s = Double(parts[1]),
                  m.isFinite, s.isFinite, m >= 0, s >= 0 else { return nil }
            return m * 60 + s
        case 3:
            guard let h = Double(parts[0]), let m = Double(parts[1]), let s = Double(parts[2]),
                  h.isFinite, m.isFinite, s.isFinite, h >= 0, m >= 0, s >= 0 else { return nil }
            return h * 3600 + m * 60 + s
        default:
            return nil
        }
    }

    public static func ytdlpSection(start: Double, end: Double) -> String {
        let s = start.isFinite ? max(0, start) : 0
        let rawEnd = end.isFinite ? end : s + 0.1
        let e = max(s + 0.1, rawEnd)
        return String(format: "*%.2f-%.2f", s, e)
    }
}
