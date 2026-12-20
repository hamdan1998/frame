import SwiftUI
import AppKit

struct SettingsView: View {
    @Bindable var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    @ViewState private var health: BinaryHealthReport? = nil
    @ViewState private var isUpdatingYtdlp = false
    @ViewState private var updateLog: String? = nil

    private var lang: AppLanguage { settings.appLanguage }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.2.0"
    }

    private var displayOutputPath: String {
        let home = NSHomeDirectory()
        if settings.outputDirectoryPath.hasPrefix(home) {
            return "~" + settings.outputDirectoryPath.dropFirst(home.count)
        }
        return settings.outputDirectoryPath
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                FrameBrandMedallion(size: 28)
                VStack(alignment: .leading, spacing: 1) {
                    Text(L10n.t(.appName, language: lang))
                        .font(.system(size: 14, weight: .semibold))
                    Text(L10n.versionLabel(appVersion, language: lang))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(L10n.t(.done, language: lang)) { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)

            Divider()

            Form {
                Section(L10n.t(.settingsSectionGeneral, language: lang)) {
                    Picker(selection: $settings.appLanguage) {
                        ForEach(AppLanguage.allCases) { option in
                            Text(option.displayName(in: lang))
                                .tag(option)
                        }
                    } label: {
                        Label(L10n.t(.settingsLanguage, language: lang), systemImage: "globe")
                    }

                    Text(L10n.t(.settingsLanguageHint, language: lang))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                Section(L10n.t(.settingsSectionOutput, language: lang)) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.t(.settingsSaveLocation, language: lang))
                            Text(displayOutputPath)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .environment(\.layoutDirection, .leftToRight)
                                .help(settings.outputDirectoryPath)
                        }
                        Spacer()
                        Button {
                            settings.ensureOutputDirectoryExists()
                            NSWorkspace.shared.open(settings.outputDirectoryURL)
                        } label: {
                            Image(systemName: "folder")
                        }
                        .help(L10n.openPathHelp(path: settings.outputDirectoryPath, language: lang))
                        .accessibilityLabel(L10n.t(.menuBarOpenFolder, language: lang))
                        Button(L10n.t(.settingsChooseFolder, language: lang)) { chooseOutputFolder() }
                    }

                    Picker(L10n.t(.settingsDefaultFormat, language: lang), selection: $settings.defaultPreset) {
                        ForEach(DownloadPreset.allCases) { p in
                            Text(p.displayName(in: lang)).tag(p)
                        }
                    }

                    Picker(L10n.t(.settingsDefaultResolution, language: lang), selection: $settings.defaultMaxResolution) {
                        ForEach(MaxResolution.allCases) { r in
                            Text(r.label(in: lang)).tag(r)
                        }
                    }

                    Toggle(L10n.t(.settingsWatermarkFreeMode, language: lang), isOn: $settings.noWatermark)
                    Toggle(L10n.t(.settingsEmbedArtwork, language: lang), isOn: $settings.embedThumbnail)
                    Toggle(L10n.t(.settingsEmbedMetadata, language: lang), isOn: $settings.embedMetadata)
                    Toggle(L10n.t(.settingsIncludeSubtitles, language: lang), isOn: $settings.downloadSubtitles)
                }

                Section(L10n.t(.settingsSectionNetwork, language: lang)) {
                    Stepper(
                        L10n.concurrentDownloads(count: settings.maxConcurrentDownloads, language: lang),
                        value: $settings.maxConcurrentDownloads,
                        in: 1...5
                    )
                    Stepper(
                        L10n.parallelFragments(count: settings.concurrentFragments, language: lang),
                        value: $settings.concurrentFragments,
                        in: 1...16
                    )

                    Picker(L10n.t(.settingsBrowserCookies, language: lang), selection: $settings.cookiesSource) {
                        ForEach(BrowserCookiesSource.allCases) { src in
                            Text(src.displayName(in: lang)).tag(src)
                        }
                    }

                    Text(L10n.t(.settingsBrowserCookiesHint, language: lang))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                Section(L10n.t(.settingsSectionEngine, language: lang)) {
                    if let health {
                        engineRow(name: "yt-dlp", path: health.ytdlpPath, version: health.ytdlpVersion)
                        engineRow(name: "FFmpeg", path: health.ffmpegPath, version: health.ffmpegVersion)
                        engineRow(
                            name: L10n.t(.settingsJSRuntime, language: lang),
                            path: health.jsRuntimePath,
                            version: health.jsRuntimeName
                        )
                    } else {
                        ProgressView(L10n.t(.settingsCheckingEngine, language: lang))
                            .controlSize(.small)
                    }

                    HStack {
                        Button {
                            runYtdlpUpdate()
                        } label: {
                            HStack(spacing: 6) {
                                if isUpdatingYtdlp {
                                    ProgressView().controlSize(.small)
                                }
                                Text(L10n.t(isUpdatingYtdlp ? .settingsUpdatingYtdlp : .settingsUpdateYtdlp, language: lang))
                            }
                        }
                        .disabled(isUpdatingYtdlp)

                        Spacer()

                        Button(L10n.t(.settingsRecheck, language: lang)) {
                            Task { await refreshHealth() }
                        }
                    }

                    if let updateLog {
                        Text(updateLog)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .textSelection(.enabled)
                    }

                    TextField(L10n.t(.settingsCustomYtdlpPlaceholder, language: lang), text: $settings.customYtdlpPath)
                        .font(.system(size: 11.5, design: .monospaced))
                        .environment(\.layoutDirection, .leftToRight)
                        .onSubmit { Task { await refreshHealth() } }
                    TextField(L10n.t(.settingsCustomFfmpegPlaceholder, language: lang), text: $settings.customFfmpegPath)
                        .font(.system(size: 11.5, design: .monospaced))
                        .environment(\.layoutDirection, .leftToRight)
                        .onSubmit { Task { await refreshHealth() } }
                }

                Section(L10n.t(.settingsSectionAbout, language: lang)) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(L10n.t(.appName, language: lang)) \(appVersion)")
                            .font(.system(size: 12.5, weight: .semibold))
                        Text(L10n.t(.aboutTagline, language: lang))
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 8) {
                        if let repoURL = URL(string: "https://github.com/hamdan1998/frame") {
                            Button {
                                NSWorkspace.shared.open(repoURL)
                            } label: {
                                HStack(spacing: 4) {
                                    Text(L10n.t(.aboutGitHub, language: lang))
                                    Image(systemName: "arrow.up.right")
                                        .flipsForRightToLeftLayoutDirection(true)
                                        .font(.system(size: 9.5, weight: .semibold))
                                }
                            }
                        }
                        if let issuesURL = URL(string: "https://github.com/hamdan1998/frame/issues") {
                            Button {
                                NSWorkspace.shared.open(issuesURL)
                            } label: {
                                HStack(spacing: 4) {
                                    Text(L10n.t(.aboutReportIssue, language: lang))
                                    Image(systemName: "arrow.up.right")
                                        .flipsForRightToLeftLayoutDirection(true)
                                        .font(.system(size: 9.5, weight: .semibold))
                                }
                            }
                        }
                        Spacer()
                    }

                    Text("\(L10n.t(.aboutCredits, language: lang)) · MIT License")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 530, height: 640)
        .environment(\.layoutDirection, lang.resolved.layoutDirection)
        .environment(\.locale, lang.locale)
        .task {
            await refreshHealth()
        }
    }

    private func engineRow(name: String, path: String?, version: String?) -> some View {
        HStack {
            Circle()
                .fill(path != nil ? FramePalette.cleanGreen : FramePalette.errorRed)
                .frame(width: 7, height: 7)
            Text(name)
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text(version ?? L10n.t(path != nil ? .engineStatusReady : .engineStatusMissing, language: lang))
                    .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                if let path {
                    Text(path)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .environment(\.layoutDirection, .leftToRight)
                }
            }
        }
    }

    private func chooseOutputFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.directoryURL = settings.outputDirectoryURL
        if panel.runModal() == .OK, let url = panel.url {
            settings.outputDirectoryPath = url.path
        }
    }

    private func refreshHealth() async {
        health = await BinaryResolver.inspectHealth(
            customYtdlp: settings.customYtdlpPath,
            customFfmpeg: settings.customFfmpegPath
        )
    }

    private func runYtdlpUpdate() {
        isUpdatingYtdlp = true
        updateLog = nil
        let yPath = settings.customYtdlpPath
        let fPath = settings.customFfmpegPath
        let language = settings.appLanguage
        Task {
            let bins = BinaryResolver.resolve(customYtdlp: yPath, customFfmpeg: fPath)
            do {
                updateLog = try await YTDLPService.updateYTDLP(binaries: bins, language: language)
            } catch {
                updateLog = error.localizedDescription
            }
            await refreshHealth()
            isUpdatingYtdlp = false
        }
    }
}
