import Foundation
import SwiftUI
import Testing
@testable import Frame

@Suite("Frame Localization & RTL Tests")
struct LocalizationTests {

    @Test("Every L10nKey has a non-empty translation across all 8 concrete languages")
    func testAllKeysTranslatedInAllLanguages() {
        #expect(AppLanguage.concreteLanguages.count == 8)
        #expect(!L10nKey.allCases.isEmpty)

        for lang in AppLanguage.concreteLanguages {
            for key in L10nKey.allCases {
                let value = L10n.t(key, language: lang)
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                #expect(!trimmed.isEmpty, "Missing translation for \(key.rawValue) in \(lang.rawValue)")
                #expect(!value.contains("%@"), "Raw format specifier leaked in \(key.rawValue) (\(lang.rawValue))")
                #expect(!value.contains("%d"), "Raw format specifier leaked in \(key.rawValue) (\(lang.rawValue))")
            }
        }
    }

    @Test("Non-English languages provide authentic localized UI strings")
    func testNonEnglishLanguagesAreLocalized() {
        let sampleKeys: [L10nKey] = [
            .emptyHeadline,
            .noWatermark,
            .modeFullVideo,
            .settings,
            .actionShowInFinder
        ]

        for lang in AppLanguage.concreteLanguages where lang != .english {
            for key in sampleKeys {
                let en = L10n.t(key, language: .english)
                let localized = L10n.t(key, language: lang)
                #expect(localized != en, "Expected \(key.rawValue) in \(lang.rawValue) to differ from English")
            }
        }
    }

    @Test("Arabic resolves RTL layout while all other concrete languages resolve LTR")
    func testRTLAndLayoutDirection() {
        #expect(AppLanguage.arabic.isRTL == true)
        #expect(AppLanguage.arabic.layoutDirection == .rightToLeft)

        for lang in AppLanguage.concreteLanguages where lang != .arabic {
            #expect(lang.isRTL == false, "\(lang.rawValue) must not be RTL")
            #expect(lang.layoutDirection == .leftToRight, "\(lang.rawValue) must be LTR")
        }
    }

    @Test("AppLanguage metadata, native autonyms, Codable round-trip, and system resolution")
    func testAppLanguageResolutionAndMetadata() throws {
        #expect(AppLanguage.system.nativeDisplayName == "System Default")
        #expect(AppLanguage.english.nativeDisplayName == "English")
        #expect(AppLanguage.arabic.nativeDisplayName == "العربية")
        #expect(AppLanguage.turkish.nativeDisplayName == "Türkçe")
        #expect(AppLanguage.german.nativeDisplayName == "Deutsch")
        #expect(AppLanguage.chineseSimplified.nativeDisplayName == "简体中文")
        #expect(AppLanguage.spanish.nativeDisplayName == "Español")
        #expect(AppLanguage.french.nativeDisplayName == "Français")
        #expect(AppLanguage.japanese.nativeDisplayName == "日本語")

        #expect(AppLanguage.resolve(preferredLanguages: ["ar-SA", "en-US"]) == .arabic)
        #expect(AppLanguage.resolve(preferredLanguages: ["tr-TR"]) == .turkish)
        #expect(AppLanguage.resolve(preferredLanguages: ["de-DE"]) == .german)
        #expect(AppLanguage.resolve(preferredLanguages: ["zh-Hans-CN"]) == .chineseSimplified)
        #expect(AppLanguage.resolve(preferredLanguages: ["zh_CN"]) == .chineseSimplified)
        #expect(AppLanguage.resolve(preferredLanguages: ["es-MX"]) == .spanish)
        #expect(AppLanguage.resolve(preferredLanguages: ["fr-CA"]) == .french)
        #expect(AppLanguage.resolve(preferredLanguages: ["ja-JP"]) == .japanese)
        #expect(AppLanguage.resolve(preferredLanguages: ["en-GB"]) == .english)
        #expect(AppLanguage.resolve(preferredLanguages: ["ko-KR", "ru-RU"]) == .english)
        #expect(AppLanguage.resolve(preferredLanguages: []) == .english)

        // System default display name translates in UI language while concrete languages keep autonyms
        for lang in AppLanguage.concreteLanguages {
            #expect(!AppLanguage.system.displayName(in: lang).isEmpty)
            #expect(lang.displayName(in: .arabic) == lang.nativeDisplayName)
            #expect(lang.localeIdentifier == lang.rawValue)
        }

        // Codable persistence round-trip
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        for lang in AppLanguage.allCases {
            let data = try encoder.encode(lang)
            let decoded = try decoder.decode(AppLanguage.self, from: data)
            #expect(decoded == lang)
        }
    }

    @Test("Formatted string helpers interpolate arguments cleanly across all 8 languages")
    func testFormattedHelpersAcrossAllLanguages() {
        for lang in AppLanguage.concreteLanguages {
            let clip1 = L10n.downloadClips(count: 1, language: lang)
            let clip2 = L10n.downloadClips(count: 2, language: lang)
            let clip5 = L10n.downloadClips(count: 5, language: lang)
            let clip12 = L10n.downloadClips(count: 12, language: lang)
            #expect(!clip1.isEmpty)
            #expect(!clip2.isEmpty)
            #expect(clip5.contains("5"), "downloadClips(5) missing count in \(lang.rawValue): \(clip5)")
            #expect(clip12.contains("12"), "downloadClips(12) missing count in \(lang.rawValue): \(clip12)")

            let ch = L10n.chapters(count: 7, language: lang)
            #expect(ch.contains("7"), "chapters(7) missing count in \(lang.rawValue): \(ch)")

            let splitCh = L10n.splitAllChapters(count: 8, language: lang)
            #expect(splitCh.contains("8"), "splitAllChapters(8) missing count in \(lang.rawValue): \(splitCh)")

            let q1 = L10n.queuedLinks(count: 1, language: lang)
            let q2 = L10n.queuedLinks(count: 2, language: lang)
            let q4 = L10n.queuedLinks(count: 4, language: lang)
            let q15 = L10n.queuedLinks(count: 15, language: lang)
            #expect(!q1.isEmpty && !q2.isEmpty)
            #expect(q4.contains("4"), "queuedLinks(4) missing count in \(lang.rawValue): \(q4)")
            #expect(q15.contains("15"), "queuedLinks(15) missing count in \(lang.rawValue): \(q15)")

            for savedN in [0, 1, 2, 6, 20] {
                let saved = L10n.savedCount(count: savedN, language: lang)
                #expect(saved.contains("\(savedN)"), "savedCount(\(savedN)) missing count in \(lang.rawValue): \(saved)")
            }

            let copied = L10n.inspectCopiedLink(platform: "YouTube", language: lang)
            #expect(copied.contains("YouTube"), "inspectCopiedLink missing platform in \(lang.rawValue)")

            let upTo = L10n.upToResolution(badge: "4K", list: "2160p / 1440p", language: lang)
            #expect(upTo.contains("4K") && upTo.contains("2160p / 1440p"))

            let batch = L10n.batchSubtitle(preset: "MP4 · H.264", language: lang)
            #expect(batch.contains("MP4 · H.264"))

            let frame = L10n.savedAndCopiedFrame(stamp: "01m24s", language: lang)
            #expect(frame.contains("01m24s"))

            let trimCount = L10n.trimModeCount(count: 3, language: lang)
            #expect(trimCount.contains("3"))

            let clipName = L10n.defaultClipName(index: 2, language: lang)
            #expect(clipName.contains("2"))

            let addedCh = L10n.addedChaptersAsClips(count: 6, language: lang)
            #expect(addedCh.contains("6"))

            let queuedTrim1 = L10n.queuedTrimmedClips(count: 1, language: lang)
            let queuedTrim4 = L10n.queuedTrimmedClips(count: 4, language: lang)
            #expect(!queuedTrim1.isEmpty)
            #expect(queuedTrim4.contains("4"))

            let dlTitle = L10n.downloadingTitle(title: "Keynote", language: lang)
            #expect(dlTitle.contains("Keynote"))

            let chTip = L10n.trimToChapter(title: "Intro", language: lang)
            #expect(chTip.contains("Intro"))

            #expect(L10n.trimInLabel(timecode: "00:10.5", language: lang).contains("00:10.5"))
            #expect(L10n.trimOutLabel(timecode: "00:42.0", language: lang).contains("00:42.0"))
            #expect(L10n.openPathHelp(path: "/Downloads/Frame", language: lang).contains("/Downloads/Frame"))
            #expect(L10n.versionLabel("2.2", language: lang).contains("2.2"))
            #expect(L10n.concurrentDownloads(count: 3, language: lang).contains("3"))
            #expect(L10n.parallelFragments(count: 8, language: lang).contains("8"))
            #expect(L10n.statusFinalizingStep(step: "Merger", language: lang).contains("Merger"))

            let cutProg = L10n.statusCuttingProgress(elapsed: "00:05", total: "00:20", language: lang)
            #expect(cutProg.contains("00:05") && cutProg.contains("00:20"))

            #expect(L10n.statusProcessingProgress(elapsed: "00:12", language: lang).contains("00:12"))
            #expect(L10n.statusEncodingGIF(percent: 65, language: lang).contains("65"))
            #expect(L10n.statusOptimizing(percent: 82, language: lang).contains("82"))
            #expect(L10n.errorBinaryMissing(name: "yt-dlp", language: lang).contains("yt-dlp"))
            #expect(L10n.errorWithCookiesHint(error: "Login required", language: lang).contains("Login required"))
            #expect(L10n.ytdlpUpdateFailed(code: 2, language: lang).contains("2"))
            #expect(L10n.errorLaunchFailed(message: "Permission denied", language: lang).contains("Permission denied"))
            #expect(L10n.errorProcessExited(code: 127, language: lang).contains("127"))

            let placeholder = L10n.platformVideoPlaceholder(platform: "TikTok", host: "tiktok.com", language: lang)
            #expect(placeholder.contains("TikTok") && placeholder.contains("tiktok.com"))
        }
    }

    @Test("Domain model localization helpers cover every enum case in all 8 languages")
    func testDomainModelHelpers() {
        for lang in AppLanguage.concreteLanguages {
            for preset in DownloadPreset.allCases {
                #expect(!L10n.presetDisplayName(preset, language: lang).isEmpty)
                #expect(!L10n.presetShortLabel(preset, language: lang).isEmpty)
                #expect(!L10n.presetSubtitle(preset, language: lang).isEmpty)
            }
            for res in MaxResolution.allCases {
                #expect(!L10n.resolutionLabel(res, language: lang).isEmpty)
                #expect(!L10n.resolutionShortLabel(res, language: lang).isEmpty)
            }
            for prec in CutPrecision.allCases {
                #expect(!L10n.cutPrecisionLabel(prec, language: lang).isEmpty)
                #expect(!L10n.cutPrecisionHint(prec, language: lang).isEmpty)
            }
            for src in BrowserCookiesSource.allCases {
                #expect(!L10n.cookiesSourceName(src, language: lang).isEmpty)
            }
            for plat in VideoPlatform.allCases {
                #expect(!L10n.platformName(plat, language: lang).isEmpty)
            }
            #expect(!L10n.studioModeLabel(.fullVideo, cutCount: 1, language: lang).isEmpty)
            #expect(!L10n.studioModeLabel(.cuts, cutCount: 1, language: lang).isEmpty)
            #expect(L10n.studioModeLabel(.cuts, cutCount: 3, language: lang).contains("3"))
        }
    }
}
