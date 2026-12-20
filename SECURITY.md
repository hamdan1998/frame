# Security Policy

## Supported Versions

Security updates and bug fixes are provided for the latest minor release of Frame:

| Version | Supported |
| ------- | --------- |
| 2.2.x   | Yes       |
| < 2.2   | No        |

## Reporting a Vulnerability

If you discover a security vulnerability in Frame (for example, command-argument injection, unsafe file path handling, or privilege/sandbox issues), please report it privately rather than opening a public GitHub issue.

1. Open a private report via **[GitHub Security Advisories](https://github.com/hamdan1998/frame/security/advisories/new)**.
2. Include a clear description of the issue, reproduction steps, affected version, and any suggested mitigation.

You can expect an initial acknowledgement within **72 hours**, followed by status updates as a fix is prepared and released.

## Security & Privacy Architecture

Frame is designed around a local-first, zero-telemetry architecture:

- **No Telemetry or Tracking:** Frame does not collect analytics, crash reports, usage metrics, or download history on external servers.
- **Direct Local Execution:** All media inspection, downloading, trimming, and VideoToolbox transcoding run locally on your Mac by invoking your installed `yt-dlp` and `ffmpeg` binaries via `Process` (never through a shell interpreter).
- **Opt-In Browser Cookies:** Browser cookie reading is **Off** by default. When explicitly enabled in **Settings → Network & Access**, Frame passes the selected browser identifier directly to `yt-dlp --cookies-from-browser` only for media requests that require authentication. Frame never copies, logs, or transmits your cookies.
- **Isolated Temporary Workspaces:** Every download job runs inside a dedicated temporary directory (`FrameJob_<UUID>`) that is removed automatically upon completion, failure, or cancellation, along with child-process tree cleanup.
- **Verifiable Releases:** Official macOS release archives on GitHub Releases are published alongside `.sha256` checksum files so you can verify archive integrity before opening:

```bash
shasum -a 256 -c Frame-2.2.0-macOS-arm64.zip.sha256
```

## Third-Party Media Engines

Frame orchestrates locally installed copies of [yt-dlp](https://github.com/yt-dlp/yt-dlp) and [FFmpeg](https://ffmpeg.org/). Please keep both tools up to date (you can update `yt-dlp` directly inside **Frame → Settings → Update yt-dlp**, or via Homebrew with `brew upgrade yt-dlp ffmpeg`).
