# Contributing to Frame

Thank you for your interest in contributing to **Frame**! Frame is a zero-dependency, native SwiftUI macOS application designed around Apple Human Interface Guidelines: calm visuals, fast native performance, and zero clutter.

## Prerequisites

- **macOS 14.0 (Sonoma)** or later (Apple Silicon or Intel)
- **Swift 6.0+** — works with **Xcode Command Line Tools** alone (full Xcode is optional):
  ```bash
  xcode-select --install
  ```
- **Runtime media tools** via [Homebrew](https://brew.sh):
  ```bash
  brew install yt-dlp ffmpeg node
  ```
  *(You can also use `deno` or `bun` as the JavaScript runtime for YouTube EJS extraction.)*

## Building & Running Locally

### Debug Build
```bash
swift build
```

### Build & Launch the `.app` Bundle
```bash
./scripts/build_app.sh --no-zip
open dist/Frame.app
```

`scripts/build_app.sh` compiles the release binary, generates the Frosted Ceramic Light `AppIcon.icns` via `scripts/generate_icon.swift`, writes `Info.plist` (including `CFBundleLocalizations`), ad-hoc codesigns and verifies `dist/Frame.app`, and (unless `--no-zip` is passed) packages `dist/Frame-<version>-macOS-<arch>.zip` + `.sha256`.

### Running Tests

- **With full Xcode installed:**
  ```bash
  swift test
  ```
- **With Xcode Command Line Tools only (no Xcode.app):**
  ```bash
  swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
  ```

## Project Conventions

### 1. Strict Concurrency (Swift 6)
`Package.swift` enables `StrictConcurrency`. All models, services, and process callbacks must remain cleanly `Sendable`, with UI state isolated to `@MainActor` (`@Observable`).

### 2. Use `@ViewState` Instead of `@State`
Because Frame supports building with **Apple Command Line Tools alone** (without requiring Xcode's external `SwiftUIMacros` plugin), `Sources/Frame/Views/Components/FrameDesignSystem.swift` defines:

```swift
public typealias ViewState = SwiftUI.State
```

Always declare view-local state with `@ViewState` instead of `@State` so CLT-only contributors can build without Xcode.

### 3. Localization & Right-to-Left (RTL) Support
Frame ships with zero-dependency, compile-time checked localization in `Sources/Frame/Localization/` across **8 languages**:
English (`en`), Arabic (`ar`, RTL), Turkish (`tr`), German (`de`), Simplified Chinese (`zh-Hans`), Spanish (`es`), French (`fr`), and Japanese (`ja`).

When adding or changing UI copy:
1. Add a typed key in `Sources/Frame/Localization/L10nKey.swift` and provide natural, idiomatic Apple-HIG translations in all 8 `Strings*.swift` tables (plus any formatted helper in `L10n.swift`).
2. Run `swift test` — `Tests/FrameTests/LocalizationTests.swift` enforces 100% key coverage across every language, interpolation safety, and Arabic RTL resolution.
3. Prefer semantic `.leading` / `.trailing` layout edges rather than `.left` / `.right`.
4. Keep media timecode scrubbers and timeline tracks logically LTR (`00:00 → duration`), matching Apple QuickTime Player and Final Cut Pro behavior in RTL locales.

### 4. Zero External Swift Dependencies
Frame intentionally has zero third-party SwiftPM packages to keep builds fast, auditable, and resilient. Prefer native Apple frameworks (`SwiftUI`, `AppKit`, `AVFoundation`, `Observation`, `UniformTypeIdentifiers`).

### 5. Design Restraint
Before adding controls or preferences, ask whether the behavior can work intelligently by default. Keep chrome quiet, respect both Light and Dark Mode, include tooltips (`.help(...)`) and accessibility labels on icon-only controls, and preserve clean window resizing down to `780×580`.

## Pull Request Process

1. Fork the repository and create a descriptive feature branch (`git checkout -b feat/my-improvement`).
2. Keep commits focused and clear.
3. Run the full test suite and verify `./scripts/build_app.sh` produces a clean, valid `dist/Frame.app`.
4. Confirm no personal paths, secrets, or generated artifacts (`.build/`, `dist/`, `.DS_Store`) are included.
5. Open a Pull Request using the PR template and attach screenshots for any visual changes.

## Code of Conduct

Be constructive, respectful, and concise in issues, code reviews, and discussions. Everyone contributing to Frame shares the goal of making a genuinely great Mac app.
