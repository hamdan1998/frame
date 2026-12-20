import Foundation
import Darwin

public struct ProcessResult: Sendable {
    public let exitCode: Int32
    public let stdout: String
    public let stderr: String
}

public enum ProcessStreamEvent: Sendable {
    case stdout(String)
    case stderr(String)
}

public enum ProcessRunnerError: LocalizedError, Sendable {
    case launchFailed(String)
    case cancelled
    case nonZeroExit(Int32, String)

    public var errorDescription: String? {
        switch self {
        case .launchFailed(let msg): return "Failed to launch process: \(msg)"
        case .cancelled: return "Process was cancelled"
        case .nonZeroExit(let code, let detail):
            return detail.isEmpty ? "Process exited with code \(code)" : detail
        }
    }
}

private final class DataAccumulator: @unchecked Sendable {
    private let lock = NSLock()
    private var data = Data()

    func append(_ chunk: Data) {
        lock.lock()
        data.append(chunk)
        lock.unlock()
    }

    func stringValue() -> String {
        lock.lock()
        let copy = data
        lock.unlock()
        return String(decoding: copy, as: UTF8.self)
    }
}

private final class LineBuffer: @unchecked Sendable {
    private let lock = NSLock()
    private var buffer = Data()

    func ingest(_ chunk: Data) -> [String] {
        lock.lock()
        defer { lock.unlock() }
        buffer.append(chunk)
        var lines: [String] = []

        // Split on both \n (0x0A) and \r (0x0D) because yt-dlp and ffmpeg use \r for in-place progress updates
        var startIdx = buffer.startIndex
        for i in buffer.indices {
            let byte = buffer[i]
            if byte == 0x0A || byte == 0x0D {
                if i > startIdx {
                    let slice = buffer[startIdx..<i]
                    let line = String(decoding: slice, as: UTF8.self)
                    if !line.isEmpty {
                        lines.append(line)
                    }
                }
                startIdx = buffer.index(after: i)
            }
        }
        if startIdx > buffer.startIndex {
            buffer.removeSubrange(buffer.startIndex..<startIdx)
        }
        return lines
    }

    func flushRemaining() -> String? {
        lock.lock()
        defer { lock.unlock() }
        guard !buffer.isEmpty else { return nil }
        let line = String(decoding: buffer, as: UTF8.self)
        buffer.removeAll(keepingCapacity: false)
        return line.isEmpty ? nil : line
    }
}

private final class ProcessBox: @unchecked Sendable {
    private let lock = NSLock()
    private var process: Process?
    private var terminated = false

    func attach(_ proc: Process) {
        lock.lock()
        let shouldKill = terminated
        process = proc
        lock.unlock()
        if shouldKill {
            killTree(proc)
        }
    }

    func cancel() {
        lock.lock()
        terminated = true
        let proc = process
        lock.unlock()
        if let proc {
            killTree(proc)
        }
    }

    private func killTree(_ proc: Process) {
        guard proc.isRunning else { return }
        let pid = proc.processIdentifier
        // Terminate direct child processes (e.g. ffmpeg spawned by yt-dlp) before terminating parent
        terminateChildren(of: pid)
        kill(pid, SIGTERM)
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.6) {
            if proc.isRunning {
                kill(pid, SIGKILL)
            }
        }
    }

    private func terminateChildren(of parentPid: pid_t) {
        let pgrep = Process()
        pgrep.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        pgrep.arguments = ["-P", "\(parentPid)"]
        let pipe = Pipe()
        pgrep.standardOutput = pipe
        pgrep.standardError = FileHandle.nullDevice
        do {
            try pgrep.run()
            pgrep.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let text = String(decoding: data, as: UTF8.self)
            for token in text.split(whereSeparator: { $0.isWhitespace || $0.isNewline }) {
                if let childPid = Int32(token) {
                    terminateChildren(of: childPid)
                    kill(childPid, SIGTERM)
                }
            }
        } catch {
            // Best-effort cleanup
        }
    }
}

public enum ProcessRunner {
    public static func runCaptured(
        executable: String,
        arguments: [String],
        environment: [String: String]? = nil,
        workingDirectory: URL? = nil
    ) async throws -> ProcessResult {
        let box = ProcessBox()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                let process = Process()
                process.executableURL = URL(fileURLWithPath: executable)
                process.arguments = arguments
                if let environment {
                    process.environment = environment
                }
                if let workingDirectory {
                    process.currentDirectoryURL = workingDirectory
                }

                let stdoutPipe = Pipe()
                let stderrPipe = Pipe()
                process.standardOutput = stdoutPipe
                process.standardError = stderrPipe
                process.standardInput = FileHandle.nullDevice

                let outAcc = DataAccumulator()
                let errAcc = DataAccumulator()

                stdoutPipe.fileHandleForReading.readabilityHandler = { handle in
                    let chunk = handle.availableData
                    if chunk.isEmpty {
                        handle.readabilityHandler = nil
                    } else {
                        outAcc.append(chunk)
                    }
                }

                stderrPipe.fileHandleForReading.readabilityHandler = { handle in
                    let chunk = handle.availableData
                    if chunk.isEmpty {
                        handle.readabilityHandler = nil
                    } else {
                        errAcc.append(chunk)
                    }
                }

                process.terminationHandler = { proc in
                    stdoutPipe.fileHandleForReading.readabilityHandler = nil
                    stderrPipe.fileHandleForReading.readabilityHandler = nil

                    let remOut = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
                    if !remOut.isEmpty { outAcc.append(remOut) }
                    let remErr = stderrPipe.fileHandleForReading.readDataToEndOfFile()
                    if !remErr.isEmpty { errAcc.append(remErr) }

                    if Task.isCancelled {
                        continuation.resume(throwing: ProcessRunnerError.cancelled)
                        return
                    }

                    continuation.resume(returning: ProcessResult(
                        exitCode: proc.terminationStatus,
                        stdout: outAcc.stringValue(),
                        stderr: errAcc.stringValue()
                    ))
                }

                do {
                    try process.run()
                    box.attach(process)
                } catch {
                    stdoutPipe.fileHandleForReading.readabilityHandler = nil
                    stderrPipe.fileHandleForReading.readabilityHandler = nil
                    continuation.resume(throwing: ProcessRunnerError.launchFailed(error.localizedDescription))
                }
            }
        } onCancel: {
            box.cancel()
        }
    }

    public static func runStreaming(
        executable: String,
        arguments: [String],
        environment: [String: String]? = nil,
        workingDirectory: URL? = nil,
        onLine: @escaping @Sendable (ProcessStreamEvent) -> Void
    ) async throws -> Int32 {
        let box = ProcessBox()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                let process = Process()
                process.executableURL = URL(fileURLWithPath: executable)
                process.arguments = arguments
                if let environment {
                    process.environment = environment
                }
                if let workingDirectory {
                    process.currentDirectoryURL = workingDirectory
                }

                let stdoutPipe = Pipe()
                let stderrPipe = Pipe()
                process.standardOutput = stdoutPipe
                process.standardError = stderrPipe
                process.standardInput = FileHandle.nullDevice

                let outBuf = LineBuffer()
                let errBuf = LineBuffer()

                stdoutPipe.fileHandleForReading.readabilityHandler = { handle in
                    let chunk = handle.availableData
                    if chunk.isEmpty {
                        handle.readabilityHandler = nil
                    } else {
                        for line in outBuf.ingest(chunk) {
                            onLine(.stdout(line))
                        }
                    }
                }

                stderrPipe.fileHandleForReading.readabilityHandler = { handle in
                    let chunk = handle.availableData
                    if chunk.isEmpty {
                        handle.readabilityHandler = nil
                    } else {
                        for line in errBuf.ingest(chunk) {
                            onLine(.stderr(line))
                        }
                    }
                }

                process.terminationHandler = { proc in
                    stdoutPipe.fileHandleForReading.readabilityHandler = nil
                    stderrPipe.fileHandleForReading.readabilityHandler = nil

                    let remOut = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
                    if !remOut.isEmpty {
                        for line in outBuf.ingest(remOut) { onLine(.stdout(line)) }
                    }
                    if let lastOut = outBuf.flushRemaining() { onLine(.stdout(lastOut)) }

                    let remErr = stderrPipe.fileHandleForReading.readDataToEndOfFile()
                    if !remErr.isEmpty {
                        for line in errBuf.ingest(remErr) { onLine(.stderr(line)) }
                    }
                    if let lastErr = errBuf.flushRemaining() { onLine(.stderr(lastErr)) }

                    if Task.isCancelled {
                        continuation.resume(throwing: ProcessRunnerError.cancelled)
                        return
                    }

                    continuation.resume(returning: proc.terminationStatus)
                }

                do {
                    try process.run()
                    box.attach(process)
                } catch {
                    stdoutPipe.fileHandleForReading.readabilityHandler = nil
                    stderrPipe.fileHandleForReading.readabilityHandler = nil
                    continuation.resume(throwing: ProcessRunnerError.launchFailed(error.localizedDescription))
                }
            }
        } onCancel: {
            box.cancel()
        }
    }
}
