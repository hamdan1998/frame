import SwiftUI
import AppKit

final class FrameAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep Menu Bar Quick-Drop active in background when window is closed
        return false
    }
}

@main
struct FrameApp: App {
    @NSApplicationDelegateAdaptor(FrameAppDelegate.self) private var appDelegate

    @ViewState private var settings: AppSettings
    @ViewState private var downloadManager: DownloadManager
    @ViewState private var studio: StudioViewModel

    @Environment(\.openWindow) private var openWindow

    init() {
        let s = AppSettings()
        let dm = DownloadManager(settings: s)
        let st = StudioViewModel(settings: s, downloadManager: dm)
        _settings = ViewState(initialValue: s)
        _downloadManager = ViewState(initialValue: dm)
        _studio = ViewState(initialValue: st)
    }

    var body: some Scene {
        let lang = settings.appLanguage

        WindowGroup(L10n.t(.appName, language: lang), id: "main") {
            MainWindowView(
                studio: studio,
                downloadManager: downloadManager,
                settings: settings
            )
            .environment(\.layoutDirection, lang.resolved.layoutDirection)
            .environment(\.locale, lang.locale)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: false))
        .defaultSize(width: 980, height: 680)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("\(L10n.t(.settings, language: lang))…") {
                    openMainWindowIfNeeded()
                    studio.isSettingsOpen = true
                }
                .keyboardShortcut(",", modifiers: .command)
            }

            CommandMenu(L10n.t(.appName, language: lang)) {
                Button(L10n.t(.toolbarNewLink, language: lang)) {
                    openMainWindowIfNeeded()
                    studio.focusOmnibar()
                }
                .keyboardShortcut("l", modifiers: .command)

                Button(L10n.t(.menuPasteAndInspect, language: lang)) {
                    openMainWindowIfNeeded()
                    studio.pasteAndInspectFromClipboard()
                }
                .keyboardShortcut("v", modifiers: [.command, .shift])

                Button(L10n.t(.download, language: lang)) {
                    studio.startDownload()
                }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(studio.media == nil && studio.urlInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Button(L10n.t(.menuToggleDownloadsSidebar, language: lang)) {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.88)) {
                        studio.isDownloadsSidebarOpen.toggle()
                    }
                }
                .keyboardShortcut("l", modifiers: [.command, .option])

                Divider()

                Button(L10n.t(.menuPlayPausePreview, language: lang)) {
                    studio.togglePlayPause()
                }
                .keyboardShortcut("p", modifiers: [.command, .option])
                .disabled(studio.playerState != .ready)

                Button(L10n.t(.menuCyclePlaybackSpeed, language: lang)) {
                    studio.cyclePlaybackRate()
                }
                .keyboardShortcut("s", modifiers: [.command, .option])
                .disabled(studio.playerState != .ready)

                Button(L10n.t(.menuCaptureCurrentFrame, language: lang)) {
                    studio.captureCurrentFrame()
                }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(studio.playerState != .ready || studio.isCapturingFrame)

                Divider()

                Button(L10n.t(.menuSetTrimStart, language: lang)) {
                    studio.setInAtPlayhead()
                }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(!studio.canTrim)

                Button(L10n.t(.menuSetTrimEnd, language: lang)) {
                    studio.setOutAtPlayhead()
                }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(!studio.canTrim)

                Button(L10n.t(.menuAddAnotherClip, language: lang)) {
                    studio.addNewCut()
                }
                .keyboardShortcut("k", modifiers: .command)
                .disabled(!studio.canTrim)
            }
        }

        // Minimalist Apple Menu Bar Quick-Drop
        MenuBarExtra {
            MenuBarPopoverView(
                studio: studio,
                downloadManager: downloadManager,
                settings: settings,
                onOpenMainWindow: {
                    openMainWindowIfNeeded()
                }
            )
            .environment(\.layoutDirection, lang.resolved.layoutDirection)
            .environment(\.locale, lang.locale)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: downloadManager.activeCount > 0 ? "arrow.down.circle.fill" : "viewfinder")
                if downloadManager.activeCount > 0 {
                    Text("\(Int((downloadManager.aggregateProgress * 100).rounded()))%")
                        .monospacedDigit()
                }
            }
            .accessibilityLabel(L10n.t(.appName, language: lang))
        }
        .menuBarExtraStyle(.window)
    }

    private func openMainWindowIfNeeded() {
        NSApp.activate(ignoringOtherApps: true)
        if let existing = NSApp.windows.first(where: { $0.canBecomeMain && $0.isVisible }) {
            existing.makeKeyAndOrderFront(nil)
        } else {
            openWindow(id: "main")
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
