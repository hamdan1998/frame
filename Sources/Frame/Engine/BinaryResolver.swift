import Foundation

public struct ResolvedBinaries: Sendable {
    public let ytdlp: String?
    public let ffmpeg: String?
    public let ffprobe: String?
    public let jsRuntime: (name: String, path: String)?
    public let environment: [String: String]

    public var ffmpegDirectory: String? {
        guard let ffmpeg else { return nil }
        return (ffmpeg as NSString).deletingLastPathComponent
    }

    public var isReady: Bool {
        ytdlp != nil && ffmpeg != nil
    }
}

public struct BinaryHealthReport: Sendable {
    public let ytdlpPath: String?
    public let ytdlpVersion: String?
    public let ffmpegPath: String?
    public let ffmpegVersion: String?
    public let ffprobePath: String?
    public let jsRuntimeName: String?
    public let jsRuntimePath: String?
}

public enum BinaryResolver {
    public static func searchPaths() -> [String] {
        var paths: [String] = []

        if let bundledBin = Bundle.main.resourceURL?.appendingPathComponent("bin").path {
            paths.append(bundledBin)
        }

        let home = NSHomeDirectory()
        paths.append(contentsOf: [
            "\(home)/.local/bin",
            "\(home)/.cargo/bin",
            "\(home)/.deno/bin",
            "\(home)/.bun/bin",
            "/opt/homebrew/bin",
            "/usr/local/bin",
            "/usr/bin",
            "/bin",
            "/usr/sbin",
            "/sbin"
        ])

        if let envPath = ProcessInfo.processInfo.environment["PATH"] {
            for entry in envPath.split(separator: ":").map(String.init) where !entry.isEmpty {
                if !paths.contains(entry) {
                    paths.append(entry)
                }
            }
        }
        return paths
    }

    public static func findExecutable(_ name: String, customPath: String = "") -> String? {
        let trimmedCustom = customPath.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedCustom.isEmpty, FileManager.default.isExecutableFile(atPath: trimmedCustom) {
            return trimmedCustom
        }

        for dir in searchPaths() {
            let candidate = (dir as NSString).appendingPathComponent(name)
            if FileManager.default.isExecutableFile(atPath: candidate) {
                return candidate
            }
        }
        return nil
    }

    public static func resolve(customYtdlp: String = "", customFfmpeg: String = "") -> ResolvedBinaries {
        let ytdlp = findExecutable("yt-dlp", customPath: customYtdlp)
        let ffmpeg = findExecutable("ffmpeg", customPath: customFfmpeg)

        var ffprobe: String? = nil
        if let ffmpeg {
            let sibling = ((ffmpeg as NSString).deletingLastPathComponent as NSString).appendingPathComponent("ffprobe")
            if FileManager.default.isExecutableFile(atPath: sibling) {
                ffprobe = sibling
            }
        }
        if ffprobe == nil {
            ffprobe = findExecutable("ffprobe")
        }

        var jsRuntime: (String, String)? = nil
        if let deno = findExecutable("deno") {
            jsRuntime = ("deno", deno)
        } else if let node = findExecutable("node") {
            jsRuntime = ("node", node)
        } else if let bun = findExecutable("bun") {
            jsRuntime = ("bun", bun)
        }

        var env = ProcessInfo.processInfo.environment
        var pathParts = searchPaths()
        for bin in [ytdlp, ffmpeg, ffprobe, jsRuntime?.1].compactMap({ $0 }) {
            let dir = (bin as NSString).deletingLastPathComponent
            if !pathParts.contains(dir) {
                pathParts.insert(dir, at: 0)
            }
        }
        env["PATH"] = pathParts.joined(separator: ":")
        env["PYTHONUNBUFFERED"] = "1"
        env["LC_ALL"] = "en_US.UTF-8"
        env["LANG"] = "en_US.UTF-8"

        return ResolvedBinaries(
            ytdlp: ytdlp,
            ffmpeg: ffmpeg,
            ffprobe: ffprobe,
            jsRuntime: jsRuntime,
            environment: env
        )
    }

    public static func inspectHealth(customYtdlp: String = "", customFfmpeg: String = "") async -> BinaryHealthReport {
        let bins = resolve(customYtdlp: customYtdlp, customFfmpeg: customFfmpeg)

        var ytdlpVer: String? = nil
        if let ytdlp = bins.ytdlp {
            if let res = try? await ProcessRunner.runCaptured(executable: ytdlp, arguments: ["--version"], environment: bins.environment),
               res.exitCode == 0 {
                ytdlpVer = res.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }

        var ffmpegVer: String? = nil
        if let ffmpeg = bins.ffmpeg {
            if let res = try? await ProcessRunner.runCaptured(executable: ffmpeg, arguments: ["-version"], environment: bins.environment),
               res.exitCode == 0 {
                let firstLine = res.stdout.split(separator: "\n").first.map(String.init) ?? ""
                if let range = firstLine.range(of: "ffmpeg version ") {
                    let rest = firstLine[range.upperBound...]
                    ffmpegVer = rest.split(separator: " ").first.map(String.init)
                } else {
                    ffmpegVer = firstLine
                }
            }
        }

        return BinaryHealthReport(
            ytdlpPath: bins.ytdlp,
            ytdlpVersion: ytdlpVer,
            ffmpegPath: bins.ffmpeg,
            ffmpegVersion: ffmpegVer,
            ffprobePath: bins.ffprobe,
            jsRuntimeName: bins.jsRuntime?.name,
            jsRuntimePath: bins.jsRuntime?.path
        )
    }
}
