import Foundation

/// Exhaustive typed key catalog covering every user-facing string in Frame.
public enum L10nKey: String, CaseIterable, Hashable, Sendable {

    // MARK: - App & Menu Commands (FrameApp)
    case appName
    case menuPasteAndInspect
    case menuToggleDownloadsSidebar
    case menuPlayPausePreview
    case menuCyclePlaybackSpeed
    case menuCaptureCurrentFrame
    case menuSetTrimStart
    case menuSetTrimEnd
    case menuAddAnotherClip

    // MARK: - Common Actions & Controls
    case download
    case downloadAudio
    case paste
    case pasteClipboard
    case clear
    case cancel
    case done
    case settings
    case dismiss
    case play
    case pause
    case open
    case retry

    // MARK: - Toolbar & Omnibar (MainWindowView / FrameDesignSystem)
    case toolbarNewLink
    case toolbarInstantDownloadHelp
    case toolbarHideDownloads
    case toolbarShowDownloads
    case dropLinkToInspect
    case omnibarPlaceholder
    case omnibarClearLink
    case omnibarInspectHelp
    case omnibarPasteHelp

    // MARK: - Empty State (MainWindowView)
    case emptyInspecting
    case emptyHeadline
    case emptySubtitle
    case pasteFromClipboard
    case emptyFooterDropHint
    case emptyFooterMenuBarActive

    // MARK: - Media Stage & Floating Dock (MainWindowView)
    case openOriginalWebpage
    case noWatermark
    case noWatermarkHelp

    // MARK: - Video Preview & HUD (VideoPreviewView)
    case previewLoading
    case previewBack5s
    case previewPlayPauseHelp
    case previewForward5s
    case previewPlaybackSpeedHelp
    case previewCaptureFrameHelp
    case previewUnmute
    case previewMute
    case previewFallbackThumbnail
    case liveStream

    // MARK: - Trim Timeline (CutTimelineView)
    case timelineHintTrimMode
    case timelineHintFullMode
    case trimIn
    case trimOut
    case trimInShort
    case trimOutShort
    case trimHandleStartHelp
    case trimHandleEndHelp

    // MARK: - Cut Controls (CutControlsView)
    case modePickerLabel
    case modeFullVideo
    case modeTrim
    case timelineZoomHelp
    case zoomOut
    case zoomIn
    case setIn
    case setInHelp
    case setOut
    case setOutHelp
    case loopActiveClipHelp
    case addClip
    case addClipHelp
    case clipNamePlaceholder
    case clipDefaultSingle
    case removeClip

    // MARK: - Presets, Resolutions, Precision, Cookies, Platform (Models)
    case presetBestOriginalName
    case presetBestOriginalShort
    case presetBestOriginalSubtitle
    case presetEditingMP4Name
    case presetEditingMP4Short
    case presetEditingMP4Subtitle
    case presetAppleHEVCName
    case presetAppleHEVCShort
    case presetAppleHEVCSubtitle
    case presetAnimatedGIFName
    case presetAnimatedGIFShort
    case presetAnimatedGIFSubtitle
    case presetAudioMP3Name
    case presetAudioMP3Short
    case presetAudioMP3Subtitle
    case presetAudioM4AName
    case presetAudioM4AShort
    case presetAudioM4ASubtitle
    case presetAudioWAVName
    case presetAudioWAVShort
    case presetAudioWAVSubtitle

    case resolutionMaximum
    case resolutionMaxShort

    case cutPrecisionExactLabel
    case cutPrecisionExactHint
    case cutPrecisionFastLabel
    case cutPrecisionFastHint

    case cookiesOff
    case platformWeb

    // MARK: - Downloads Sidebar & Batch Sheet (DownloadSidebarView)
    case downloadsTitle
    case batchPasteHelp
    case filterPickerLabel
    case filterAll
    case filterActive
    case filterDone
    case sidebarEmptyActive
    case sidebarEmptyAll
    case sidebarEmptyHint
    case batchTitle
    case downloadAll
    case actionCopyFileHelp
    case actionShowInFinder
    case actionRemoveFromList

    // MARK: - Menu Bar Popover (MenuBarPopoverView)
    case menuBarOpenWindow
    case menuBarLinkPlaceholder
    case presetLabel
    case qualityLabel
    case menuBarTrimInFrame
    case menuBarRecent
    case menuBarOpenFolder
    case menuBarReadyForLinks
    case menuBarQuitFrame
    case menuBarInvalidTimestamps
    case menuBarDownloadingBackground
    case menuBarInvalidURL

    // MARK: - Settings (SettingsView)
    case settingsSectionGeneral
    case settingsLanguage
    case languageSystemDefault
    case settingsLanguageHint

    case settingsSectionOutput
    case settingsSaveLocation
    case settingsChooseFolder
    case settingsDefaultFormat
    case settingsDefaultResolution
    case settingsWatermarkFreeMode
    case settingsEmbedArtwork
    case settingsEmbedMetadata
    case settingsIncludeSubtitles

    case settingsSectionNetwork
    case settingsBrowserCookies
    case settingsBrowserCookiesHint

    case settingsSectionEngine
    case settingsJSRuntime
    case settingsCheckingEngine
    case settingsUpdatingYtdlp
    case settingsUpdateYtdlp
    case settingsRecheck
    case settingsCustomYtdlpPlaceholder
    case settingsCustomFfmpegPlaceholder
    case engineStatusReady
    case engineStatusMissing

    case settingsSectionAbout
    case aboutTagline
    case aboutGitHub
    case aboutReportIssue
    case aboutCredits

    // MARK: - Toasts, Errors & Engine Status
    case toastCopiedFile
    case toastLoadPlayablePreview
    case toastFrameCaptureUnavailable
    case toastSelectValidTrimRange
    case toastDownloadStarted

    case errorInvalidLinkPrompt
    case errorEnterValidLinkFirst
    case errorInvalidURL
    case errorUnexpectedInspectResponse
    case errorParseMetadataFailed
    case errorTipEnableCookies
    case errorDownloadFailedHint
    case errorYtdlpNotFound
    case errorProcessCancelled
    case ytdlpUpToDate

    case untitledVideo
    case defaultChapterTitle

    case statusWaiting
    case statusPreparing
    case statusDownloading
    case statusDownloadingClip
    case statusFinalizing
    case statusMergingStreams
    case statusExtractingAudio
    case statusRenderingGIF
    case statusRenderingHighQualityGIF
    case statusVerifyingCodec
    case statusHardwareConvertingH264
    case statusHardwareConvertingHEVC
    case statusSaved
    case statusCancelled
    case statusInterrupted
    case statusMissingYtdlp
}
