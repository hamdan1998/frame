# Changelog

All notable changes to **Frame** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.2.0] - 2026-12-20

### Added
- **Full 8-Language Localization & Live RTL Support:** Native, idiomatic macOS translations for **English**, **Arabic (`العربية`, full RTL)**, **Turkish (`Türkçe`)**, **German (`Deutsch`)**, **Simplified Chinese (`简体中文`)**, **Spanish (`Español`)**, **French (`Français`)**, and **Japanese (`日本語`)**, plus **System Default** auto-detection.
- **In-App Language Picker:** Switch interface language live from **Settings → Language**, updating the main window, Menu Bar Quick-Drop, Settings sheet, and RTL layout direction immediately while preserving logical LTR playback timelines.
- **Localization Test Suite:** Automated Swift Testing suite (`LocalizationTests`) verifying 100% translation completeness across all 8 languages, interpolation integrity, and RTL resolution.
- **Release Packaging & Open-Source Infrastructure:** Automated `.zip` + `.sha256` release archive generation in `scripts/build_app.sh`, `CFBundleLocalizations` metadata in `Info.plist`, GitHub Actions macOS CI workflow, and complete repository documentation (`README.md`, `CONTRIBUTING.md`, `SECURITY.md`, `LICENSE`, issue & PR templates).

### Improved
- **Accessibility, Shortcuts & Apple-HIG Polish:** Added `⌘,` Settings shortcut and `⌘L` Focus Link Field with Safari-style focus ring, clickable No Watermark toggle in Menu Bar Quick-Drop, click-to-reset `1×` timeline zoom, responsive `ViewThatFits` layout down to `780×580`, Settings **About** section, Light & Dark Mode contrast refinements, and full `.accessibilityLabel` / `.help` coverage across icon-only buttons.
- **Engine & Edge-Case Hardening:** Made `CVMETA|` live metadata parsing pipe-safe for titles containing `|`, hardened `Timecode` and `CutSegment` against `NaN`/infinite values and unsafe filename characters, added live-stream (`isLive`) and 0-duration handling, bounded `AsyncImage` overlays so wide/vertical thumbnails never clip HUD pills, and resolved Arc cookies paths cleanly via `NSHomeDirectory()`.
- **RTL Layout Readiness:** Audited views for semantic `.leading`/`.trailing` alignment, directional symbol mirroring, and proper logical LTR isolation on the visual trim timeline, media transport bar, and filesystem paths.

---

## [2.1.0] - 2026-12-20

### Added
- **Animated GIF Preset:** Studio-quality 2-pass `palettegen` / `paletteuse` GIF export (15 fps, up to 720 px wide, Lanczos scaling, Bayer dithering) optimized for trimmed clips.
- **Capture Still Frame (PNG):** Press `⌘S` (or click the camera button in the preview HUD) to extract a lossless PNG frame at the exact playhead, save it to your output folder, and copy both the image and file to the macOS clipboard.
- **Zoomable Trim Timeline (1×–10×):** Smooth horizontal timeline zoom for frame-accurate trimming inside long podcasts, livestreams, and lectures.
- **Playback Speed Controls:** Cycle preview speed through `1×`, `1.5×`, `2×`, and `0.5×` (`⌥⌘S`) with synchronized dual-stream audio playback.
- **Copy File to Clipboard:** One-click file copy from the Downloads sidebar to paste finished clips directly (`⌘V`) into Messages, Slack, Finder, Premiere Pro, or Final Cut Pro.
- **Live Metadata Discovery for Quick & Batch Jobs:** Streams live title, thumbnail, and duration (`CVMETA`) into the Downloads sidebar even when skipping preview.

### Fixed
- Prevented duplicate cut segments when clicking the same YouTube chapter more than once.

---

## [2.0.0] - 2026-12-20

### Added
- **Reimagined as Frame — Safari + QuickTime Pro Liquid Glass UI:** Minimalist unified toolbar URL omnibar, auto-hiding cinema preview HUD, floating Liquid Glass action dock, Safari-inspired circular Downloads progress ring, and collapsible translucent Downloads sidebar.
- **Frosted Ceramic Light App Icon:** Programmatic Apple-HIG macOS squircle icon generator (`scripts/generate_icon.swift`) with anodized obsidian & brushed-titanium frame geometry and luminous Apple Blue trim blade.
- **YouTube Chapters Integration:** Visual chapter rail above the timeline, hover previews, single-chapter trim selection, and one-click **Split All Chapters** multi-cut import.
- **Exact-Length Cut Sanitizer:** Prevents ghost full-video chapter tracks (`--no-embed-chapters`) and runs `PostProcessor.sanitizeCutIfNeeded` to guarantee zero black-screen tails, zero PTS start offsets, and clean A/V sync in QuickTime, Final Cut Pro, DaVinci Resolve, and Premiere Pro.
- **Drag-Out to NLEs & Finder:** Drag completed clips directly out of the Downloads sidebar into editing timelines or folders.
- **Isolated Concurrent Downloads:** Per-job temporary directories (`--paths temp:`) and collision-free filename suffixes so parallel downloads never overwrite `.part` intermediates or outputs.

---

## [1.0.0] - 2026-12-20

### Added
- Initial native macOS SwiftUI (Swift 6, macOS 14+) release (originally **ClipVault**).
- Live `AVPlayer` streaming preview with automatic dual-stream video + audio pairing and ambient blurred backdrop for 9:16 vertical videos.
- Visual In/Out trim handles, multi-cut queue, and Exact Frame vs. Fast Cut modes.
- Watermark-free stream prioritization for TikTok, Instagram, Facebook, and Threads.
- Apple Silicon hardware-accelerated **VideoToolbox** (`h264_videotoolbox` / `hevc_videotoolbox`) conversion with automatic software fallback.
- Menu Bar Quick-Drop popover for instant background downloads and timestamped clips without opening the main window.
- Browser cookie integration (Safari, Chrome, Arc, Brave, Firefox, Edge), batch URL downloads, and in-app `yt-dlp` health diagnostics and updater.
