<div align="center">
  <img src="assets/hero-banner.png" alt="Frame — Download, trim, and capture video natively on Mac" width="100%" />

  <br />
  <br />

  <p>
    <a href="https://github.com/hamdan1998/frame/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-1D1D1F?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" /></a>
    <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
    <img src="https://img.shields.io/badge/Apple_Silicon-Native_SwiftUI-0A84FF?style=flat-square&logo=apple&logoColor=white" alt="Apple Silicon Native SwiftUI" />
    <img src="https://img.shields.io/badge/Languages-8_(incl._Arabic_RTL)-30D158?style=flat-square" alt="8 Languages including Arabic RTL" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-6E6E73?style=flat-square" alt="MIT License" /></a>
    <a href="https://github.com/hamdan1998/frame/actions/workflows/ci.yml"><img src="https://github.com/hamdan1998/frame/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  </p>

  <p>
    <strong>Native macOS Liquid Glass video downloader, live previewer, and visual clip cutter</strong><br />
    for YouTube, TikTok, Instagram, X, Vimeo, Twitch, and 1,000+ websites.
  </p>

  <p>
    <strong>English</strong> ·
    <a href="README.ar.md">العربية</a> ·
    <a href="README.tr.md">Türkçe</a> ·
    <a href="README.de.md">Deutsch</a> ·
    <a href="README.zh-CN.md">简体中文</a> ·
    <a href="README.es.md">Español</a> ·
    <a href="README.fr.md">Français</a> ·
    <a href="README.ja.md">日本語</a>
  </p>

  <p>
    <a href="#installation">Install</a> ·
    <a href="#features">Features</a> ·
    <a href="#presets">Presets</a> ·
    <a href="#keyboard-shortcuts">Shortcuts</a> ·
    <a href="#languages">Languages</a> ·
    <a href="#architecture">Architecture</a> ·
    <a href="CHANGELOG.md">Changelog</a>
  </p>
</div>

---

## Why Frame

Most desktop video downloaders are either bloated Electron wrappers or command-line flags bolted onto form fields. **Frame** is built from the ground up in **Swift 6 and SwiftUI** with **zero external Swift dependencies**, designed to feel right at home alongside Safari and QuickTime Player on macOS.

- **Exact-Length Clips — Zero Ghost-Chapter Black Tails:** Standard `yt-dlp` section downloads often embed the full video's YouTube chapter track into a short clip, causing QuickTime, Final Cut Pro, and DaVinci Resolve to stretch a 30-second clip into minutes of black screen. Frame strips chapter tracks on cuts (`--no-embed-chapters`) and runs an automatic `PostProcessor` sanitizer (`-map_chapters -1`, `-avoid_negative_ts make_zero`, `-movflags +faststart`) so every clip starts cleanly at `00:00` and ends on the exact requested duration.
- **Watermark-Free Social Downloads:** Automatically prioritizes clean, unwatermarked streams on TikTok, Instagram, Facebook, and Threads — both during live preview and final export.
- **Apple Silicon Hardware Acceleration:** Streams that are already QuickTime and NLE compatible remux losslessly; incompatible codecs (VP9, AV1, Opus) convert at native hardware speed via Apple **VideoToolbox** (`h264_videotoolbox` / `hevc_videotoolbox` with `hvc1` tags) with automatic software fallback.
- **Safari + QuickTime Liquid Glass UX:** Unified toolbar URL omnibar, auto-hiding cinema HUD, floating Liquid Glass action dock, Safari-inspired circular progress ring, and a native Menu Bar Quick-Drop popover — compiled into a lightweight native Mac app.

---

## Showcase

<div align="center">
  <img src="assets/screenshot-studio.png" alt="Frame Light Mode studio inspecting a 4K HDR YouTube video with 5 chapters, 2 trim cuts, and the floating Liquid Glass action dock" width="100%" />
  <p><em>Light Mode Studio — Safari-style URL omnibar, live 4K HDR preview, interactive chapter rail, multi-cut visual timeline, and floating Liquid Glass dock.</em></p>
</div>

<br />

<div align="center">
  <img src="assets/screenshot-dark.png" alt="Frame Dark Mode studio with collapsible translucent Downloads Sidebar showing completed MP4, Apple HEVC, and Animated GIF clips" width="100%" />
  <p><em>Dark Mode &amp; Downloads Sidebar — Collapsible translucent queue with live progress, Play / Copy File / Reveal in Finder actions, and direct drag-out into NLEs.</em></p>
</div>

<br />

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshot-menubar.png" alt="Frame Menu Bar Quick-Drop popover and Settings 8-language picker" width="100%" />
      <br />
      <sub><strong>Menu Bar Quick-Drop &amp; Settings</strong> — Grab clips or timestamped trims from anywhere, and switch languages live.</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshot-rtl.png" alt="Frame full Arabic RTL interface with logical LTR timeline track" width="100%" />
      <br />
      <sub><strong>Native Arabic RTL</strong> — Full right-to-left interface mirroring with QuickTime-standard logical LTR playback timelines.</sub>
    </td>
  </tr>
</table>

---

## Features

- **Visual Trim & Multi-Cut Queue** — Stream-preview with native `AVPlayer` (automatic dual-stream video + audio sync and ambient blurred backdrop for 9:16 vertical videos), drag In/Out handles or slide the selection range, loop the active clip, choose **Exact Frame** or **Fast Cut**, and queue multiple clips from a single video concurrently.
- **YouTube Chapters** — Hover the chapter rail above the timeline to inspect timestamps, click any chapter to turn it into a trim segment, or use **Split All Chapters** to import every chapter as its own clip in one click.
- **Zoomable Timeline (1×–10×)** — Zoom smoothly into the trim track for fine-grained cuts inside long podcasts, livestreams, and lectures; click the zoom readout to reset to `1×`.
- **Capture Still Frame (PNG)** — Press `⌘S` (or click the camera button in the preview HUD) to save a lossless PNG at the exact playhead and copy both the image and file directly to your macOS clipboard.
- **Playback Speed Controls** — Cycle preview speed through `1×`, `1.5×`, `2×`, and `0.5×` (`⌥⌘S`) with synchronized companion audio.
- **Menu Bar Quick-Drop** — Always ready in the macOS menu bar with live aggregate download percentage, smart clipboard link detection, inline In/Out timestamp trimming, one-click No Watermark toggle, and instant handoff to **Trim in Frame**.
- **Drag-Out & Copy File** — Drag finished clips straight out of the Downloads sidebar into Final Cut Pro, DaVinci Resolve, Premiere Pro, or Finder, or click **Copy** to paste the actual file (`⌘V`) into Messages, Slack, or AirDrop.
- **Batch Downloads & Browser Cookies** — Paste a list of URLs to download concurrently (up to 5 jobs × 16 parallel stream fragments in isolated per-job temp folders), optionally authenticate login-gated or age-restricted links using Safari, Chrome, Arc, Brave, Firefox, or Edge cookies, embed artwork/metadata, fetch `.srt` subtitles, and update `yt-dlp` from inside Settings.

---

## Presets

Frame includes **7 purpose-built export presets** plus optional resolution caps (**Maximum**, **4K**, **1440p**, **1080p**, **720p**):

| Preset | Output | Best For |
| :--- | :--- | :--- |
| **Best 4K / 8K** | Original container (`MP4` / `MKV`) | Archiving maximum native resolution, HDR, and framerate untouched |
| **MP4 · H.264** | H.264 + AAC (`MP4`, VideoToolbox) | Universal playback & editing in QuickTime, Final Cut Pro, Premiere, and Resolve |
| **Apple HEVC** | H.265 (`hvc1`) + AAC (`MP4`, VideoToolbox) | Compact high-efficiency 4K / HDR native to macOS, iOS, and AirDrop |
| **Animated GIF** | 2-pass palette `GIF` (15 fps, max 720 px) | Crisp looping clips with Lanczos scaling and Bayer dithering |
| **Audio · MP3** | 320 kbps `MP3` | Music, podcasts, and voice clips with cover art & ID3 metadata |
| **Audio · M4A** | Native Apple `AAC` | High-efficiency Apple Music / Podcasts audio with artwork |
| **Audio · WAV** | Uncompressed `PCM WAV` | Lossless audio stems for DAWs and video editors |

---

## Installation

### Requirements

- **macOS 14.0 (Sonoma)** or later (Apple Silicon or Intel)
- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**, **[FFmpeg](https://ffmpeg.org/)**, and a JavaScript runtime (**Node.js**, **Deno**, or **Bun**) for modern YouTube extraction:

```bash
brew install yt-dlp ffmpeg node
```

> Frame automatically detects binaries installed via Homebrew (`/opt/homebrew/bin`, `/usr/local/bin`), `~/.local/bin`, `~/.deno/bin`, `~/.bun/bin`, or custom paths configured in **Settings → Media Engine**.

### Option 1: Download from GitHub Releases (Recommended)

1. Download **`Frame-2.2.0-macOS-arm64.zip`** from the **[Latest Release](https://github.com/hamdan1998/frame/releases/latest)**.
2. *(Optional)* Verify the download checksum:
   ```bash
   shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
   ```
3. Unzip the archive and drag **`Frame.app`** into `/Applications`.
4. Because Frame is an open-source ad-hoc signed build (not Apple-notarized), macOS Gatekeeper may ask for confirmation on first launch. Open it via **Right-Click → Open** (or **System Settings → Privacy & Security → Open Anyway**), or clear the quarantine attribute:
   ```bash
   xattr -dr com.apple.quarantine /Applications/Frame.app
   ```

### Option 2: Build from Source (No Xcode Required)

Frame builds cleanly with **Xcode Command Line Tools alone** — you do not need to install the multi-gigabyte Xcode app.

```bash
# Install Apple Command Line Tools if you haven't already
xcode-select --install

# Clone and build the signed release .app bundle
git clone https://github.com/hamdan1998/frame.git
cd frame
./scripts/build_app.sh

# Launch Frame
open dist/Frame.app
```

> Pass `--no-zip` (`./scripts/build_app.sh --no-zip`) during local development to skip generating the release `.zip` and `.sha256` archive.

#### Running the Test Suite

```bash
# With full Xcode installed:
swift test

# With Xcode Command Line Tools only (no Xcode.app):
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

---

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| <kbd>⌘</kbd> <kbd>L</kbd> | Focus URL omnibar (New Link) |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>V</kbd> | Paste link from clipboard & inspect |
| <kbd>↩</kbd> | Inspect link in omnibar |
| <kbd>⌘</kbd> <kbd>↩</kbd> | Start download (Full Video or Trimmed Clips) |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>L</kbd> | Toggle Downloads sidebar |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>P</kbd> | Play / Pause preview *(or click video stage)* |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>S</kbd> | Cycle playback speed (`1×`, `1.5×`, `2×`, `0.5×`) |
| <kbd>⌘</kbd> <kbd>S</kbd> | Capture current frame as lossless PNG & copy to clipboard |
| <kbd>⌘</kbd> <kbd>[</kbd> | Set trim start (In) at playhead |
| <kbd>⌘</kbd> <kbd>]</kbd> | Set trim end (Out) at playhead |
| <kbd>⌘</kbd> <kbd>K</kbd> | Add another clip segment |
| <kbd>⌘</kbd> <kbd>,</kbd> | Open Settings |

---

## Languages

Switch languages live at any time in **Settings → General → Language**, or leave it on **System Default** to follow macOS automatically:

| Language | Native Name | Code | Layout | README |
| :--- | :--- | :--- | :--- | :--- |
| English | English | `en` | LTR | [README.md](README.md) |
| Arabic | العربية | `ar` | **RTL** *(logical LTR timeline)* | [README.ar.md](README.ar.md) |
| Turkish | Türkçe | `tr` | LTR | [README.tr.md](README.tr.md) |
| German | Deutsch | `de` | LTR | [README.de.md](README.de.md) |
| Simplified Chinese | 简体中文 | `zh-Hans` | LTR | [README.zh-CN.md](README.zh-CN.md) |
| Spanish | Español | `es` | LTR | [README.es.md](README.es.md) |
| French | Français | `fr` | LTR | [README.fr.md](README.fr.md) |
| Japanese | 日本語 | `ja` | LTR | [README.ja.md](README.ja.md) |

---

## Architecture

Frame is a single-target Swift 6 Package (`StrictConcurrency` enabled) with zero external SwiftPM dependencies:

```text
frame/
├── Package.swift
├── Sources/Frame/
│   ├── FrameApp.swift                  # WindowGroup, Menu commands & MenuBarExtra Quick-Drop
│   ├── Models/
│   │   ├── AppSettings.swift           # @Observable UserDefaults-backed preferences & language
│   │   ├── DownloadModels.swift        # Presets, resolution caps, cut precision, cookies & jobs
│   │   └── MediaModels.swift           # Platforms, chapters, AVPlayer format scoring & Timecode
│   ├── Engine/
│   │   ├── BinaryResolver.swift        # yt-dlp / FFmpeg / ffprobe / JS runtime discovery & health
│   │   ├── DownloadManager.swift       # Concurrent job queue, isolated temp dirs & history
│   │   ├── PostProcessor.swift         # Exact-cut sanitizer, VideoToolbox H.264/HEVC & 2-pass GIF
│   │   ├── ProcessRunner.swift         # Async Process wrapper with \r/\n streaming & tree kill
│   │   └── YTDLPService.swift          # Metadata inspection, argument builder & progress parser
│   ├── ViewModels/
│   │   └── StudioViewModel.swift       # Live AVPlayer dual-stream sync, cuts & PNG frame capture
│   ├── Localization/
│   │   ├── AppLanguage.swift           # System locale resolution & RTL LayoutDirection
│   │   ├── L10nKey.swift               # Exhaustive compile-time localization key enum
│   │   ├── L10n.swift                  # Sendable lookup & formatted interpolation helpers
│   │   └── Strings*.swift              # Native tables for all 8 supported languages
│   └── Views/
│       ├── Components/
│       │   └── FrameDesignSystem.swift # Liquid Glass modifiers, palette, medallion & @ViewState
│       ├── MainWindowView.swift        # Unified omnibar, studio stage & floating action dock
│       ├── VideoPreviewView.swift      # Borderless AVPlayerLayer & auto-hiding QuickTime HUD
│       ├── CutTimelineView.swift       # Zoomable timeline, chapter rail & trim handles
│       ├── CutControlsView.swift       # Mode switcher, timecode inputs & multi-cut pills
│       ├── DownloadSidebarView.swift   # Collapsible queue, drag-out rows & batch sheet
│       ├── MenuBarPopoverView.swift    # Menu Bar Quick-Drop popover
│       └── SettingsView.swift          # Language picker, output, cookies, engine & About
├── Tests/FrameTests/
│   ├── FrameTests.swift                # Core engine, timecode, format & argument tests
│   └── LocalizationTests.swift         # 8-language completeness, interpolation & RTL tests
├── scripts/
│   ├── build_app.sh                    # Release compiler, bundle assembler, signer & zip packager
│   ├── generate_icon.swift             # Programmatic Frosted Ceramic Light .icns generator
│   └── generate_assets.swift           # Keynote banner, social preview & screenshot framer
└── assets/                             # App icon, hero banner, social preview & live screenshots
```

---

## Privacy & Security

- **Zero Telemetry:** Frame contains no analytics SDKs, no crash-reporting beacons, and no background network calls of its own.
- **Local-Only Execution:** All media inspection, downloading, trimming, and hardware transcoding happen locally on your Mac using your installed `yt-dlp` and `ffmpeg` binaries (executed directly without shell interpolation).
- **Opt-In Browser Cookies:** Disabled by default. Only passed to `yt-dlp --cookies-from-browser` if you explicitly enable it in Settings; Frame never reads, stores, or transmits your cookies.
- **Clean Isolation:** Every job uses an isolated temporary folder that is cleaned up automatically on completion or cancellation.

See [SECURITY.md](SECURITY.md) for vulnerability reporting and release verification instructions.

---

## Contributing & Credits

Contributions, bug reports, and translation refinements are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) to get started.

- Powered by the incredible open-source work of **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** and **[FFmpeg](https://ffmpeg.org/)**.
- Showcase screenshots feature [*Spring*](https://studio.blender.org/films/spring/) by Blender Studio (CC BY 4.0).

## License

Frame is released under the **[MIT License](LICENSE)** — Copyright © 2026 Hamdan.
