import Foundation
import Observation

@MainActor
@Observable
public final class AppSettings {
    private enum Keys {
        static let appLanguage = "frame.appLanguage"
        static let outputDirectory = "frame.outputDirectory"
        static let defaultPreset = "frame.defaultPreset"
        static let defaultMaxResolution = "frame.defaultMaxResolution"
        static let noWatermark = "frame.noWatermark"
        static let cutPrecision = "frame.cutPrecision"
        static let embedThumbnail = "frame.embedThumbnail"
        static let embedMetadata = "frame.embedMetadata"
        static let downloadSubtitles = "frame.downloadSubtitles"
        static let maxConcurrentDownloads = "frame.maxConcurrentDownloads"
        static let concurrentFragments = "frame.concurrentFragments"
        static let cookiesSource = "frame.cookiesSource"
        static let customYtdlpPath = "frame.customYtdlpPath"
        static let customFfmpegPath = "frame.customFfmpegPath"
    }

    private let defaults: UserDefaults

    public var appLanguage: AppLanguage {
        didSet { defaults.set(appLanguage.rawValue, forKey: Keys.appLanguage) }
    }

    public var outputDirectoryPath: String {
        didSet { defaults.set(outputDirectoryPath, forKey: Keys.outputDirectory) }
    }

    public var defaultPreset: DownloadPreset {
        didSet { defaults.set(defaultPreset.rawValue, forKey: Keys.defaultPreset) }
    }

    public var defaultMaxResolution: MaxResolution {
        didSet { defaults.set(defaultMaxResolution.rawValue, forKey: Keys.defaultMaxResolution) }
    }

    public var noWatermark: Bool {
        didSet { defaults.set(noWatermark, forKey: Keys.noWatermark) }
    }

    public var cutPrecision: CutPrecision {
        didSet { defaults.set(cutPrecision.rawValue, forKey: Keys.cutPrecision) }
    }

    public var embedThumbnail: Bool {
        didSet { defaults.set(embedThumbnail, forKey: Keys.embedThumbnail) }
    }

    public var embedMetadata: Bool {
        didSet { defaults.set(embedMetadata, forKey: Keys.embedMetadata) }
    }

    public var downloadSubtitles: Bool {
        didSet { defaults.set(downloadSubtitles, forKey: Keys.downloadSubtitles) }
    }

    public var maxConcurrentDownloads: Int {
        didSet { defaults.set(maxConcurrentDownloads, forKey: Keys.maxConcurrentDownloads) }
    }

    public var concurrentFragments: Int {
        didSet { defaults.set(concurrentFragments, forKey: Keys.concurrentFragments) }
    }

    public var cookiesSource: BrowserCookiesSource {
        didSet { defaults.set(cookiesSource.rawValue, forKey: Keys.cookiesSource) }
    }

    public var customYtdlpPath: String {
        didSet { defaults.set(customYtdlpPath, forKey: Keys.customYtdlpPath) }
    }

    public var customFfmpegPath: String {
        didSet { defaults.set(customFfmpegPath, forKey: Keys.customFfmpegPath) }
    }

    public var outputDirectoryURL: URL {
        URL(fileURLWithPath: outputDirectoryPath, isDirectory: true)
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let defaultDownloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first?
            .appendingPathComponent("Frame", isDirectory: true).path
            ?? (NSHomeDirectory() + "/Downloads/Frame")

        self.appLanguage = AppLanguage(rawValue: defaults.string(forKey: Keys.appLanguage) ?? "") ?? .system
        self.outputDirectoryPath = defaults.string(forKey: Keys.outputDirectory) ?? defaultDownloads
        self.defaultPreset = DownloadPreset(rawValue: defaults.string(forKey: Keys.defaultPreset) ?? "") ?? .editingMP4
        self.defaultMaxResolution = MaxResolution(rawValue: defaults.object(forKey: Keys.defaultMaxResolution) as? Int ?? 0) ?? .unlimited
        self.noWatermark = defaults.object(forKey: Keys.noWatermark) as? Bool ?? true
        self.cutPrecision = CutPrecision(rawValue: defaults.string(forKey: Keys.cutPrecision) ?? "") ?? .frameAccurate
        self.embedThumbnail = defaults.object(forKey: Keys.embedThumbnail) as? Bool ?? true
        self.embedMetadata = defaults.object(forKey: Keys.embedMetadata) as? Bool ?? true
        self.downloadSubtitles = defaults.object(forKey: Keys.downloadSubtitles) as? Bool ?? false
        self.maxConcurrentDownloads = max(1, min(5, defaults.object(forKey: Keys.maxConcurrentDownloads) as? Int ?? 3))
        self.concurrentFragments = max(1, min(16, defaults.object(forKey: Keys.concurrentFragments) as? Int ?? 8))
        self.cookiesSource = BrowserCookiesSource(rawValue: defaults.string(forKey: Keys.cookiesSource) ?? "") ?? .none
        self.customYtdlpPath = defaults.string(forKey: Keys.customYtdlpPath) ?? ""
        self.customFfmpegPath = defaults.string(forKey: Keys.customFfmpegPath) ?? ""

        ensureOutputDirectoryExists()
    }

    public func ensureOutputDirectoryExists() {
        try? FileManager.default.createDirectory(at: outputDirectoryURL, withIntermediateDirectories: true)
    }
}
