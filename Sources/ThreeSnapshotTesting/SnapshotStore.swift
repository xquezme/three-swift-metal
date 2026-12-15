import Foundation
import ThreeMacros

public enum SnapshotError: Error, CustomStringConvertible, Sendable {
    case recordingOnCI
    case missingGolden(URL)
    case toleranceExceeded(report: String, diffPath: String, actualPath: String, expectedPath: String)
    case pngFailure(String)

    public var description: String {
        switch self {
        case .recordingOnCI:
            return "Refusing to record snapshots in CI. Unset THREE_SWIFT_SNAPSHOT_RECORD."
        case .missingGolden(let url):
            return
                "Missing snapshot golden at \(url.path). Record it locally with THREE_SWIFT_SNAPSHOT_RECORD=1 swift test --filter <Suite>."
        case .toleranceExceeded(let report, let diffPath, let actualPath, let expectedPath):
            return
                "Snapshot mismatch.\n\(report)\nExpected: \(expectedPath)\nActual:   \(actualPath)\nDiff:     \(diffPath)"
        case .pngFailure(let message):
            return "Snapshot PNG error: \(message)"
        }
    }
}

@ThreeMemberwiseInit
public struct SnapshotStore: Sendable {
    @ThreeMemberwiseInit
    public struct Mode: Sendable, Equatable {
        @ThreeInit(default: false)
        public var isRecording: Bool
        @ThreeInit(default: nil)
        public var filter: String?
        @ThreeInit(default: false)
        public var isCI: Bool
    }

    public let root: URL
    public let failureRoot: URL
    @ThreeInit(default: SnapshotStore.environment())
    public let mode: Mode

    public static func environment() -> Mode {
        let env = ProcessInfo.processInfo.environment
        return Mode(
            isRecording: env["THREE_SWIFT_SNAPSHOT_RECORD"] == "1",
            filter: env["THREE_SWIFT_SNAPSHOT_FILTER"],
            isCI: env["CI"] != nil,
        )
    }

    public static func standard(file: StaticString = #filePath) -> SnapshotStore {
        let sourceURL = URL(fileURLWithPath: "\(file)")
        var directory = sourceURL.deletingLastPathComponent()
        let fileManager = FileManager.default
        while !fileManager.fileExists(atPath: directory.appendingPathComponent("Package.swift").path) {
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        let root = directory.appendingPathComponent("Tests/__Snapshots__")
        let failureRoot = directory.appendingPathComponent(".build/snapshot-diffs")
        return SnapshotStore(root: root, failureRoot: failureRoot)
    }

    public func goldenURL(module: String, name: String, file: StaticString = #filePath) -> URL {
        let fileStem = URL(fileURLWithPath: "\(file)").deletingPathExtension().lastPathComponent
        return
            root
            .appendingPathComponent(module)
            .appendingPathComponent(fileStem)
            .appendingPathComponent(Self.sanitize(name) + ".png")
    }

    public func verify(
        _ actual: SnapshotBitmap,
        named name: String,
        module: String,
        file: StaticString = #filePath,
        tolerance: SnapshotTolerance = SnapshotTolerance(),
    ) throws {
        if let filter = mode.filter, !filter.isEmpty, !name.contains(filter), !module.contains(filter) {
            return
        }

        let golden = goldenURL(module: module, name: name, file: file)
        let fileManager = FileManager.default

        if mode.isRecording {
            if mode.isCI { throw SnapshotError.recordingOnCI }
            try fileManager.createDirectory(at: golden.deletingLastPathComponent(), withIntermediateDirectories: true)
            do {
                let data = try SnapshotPNG.encode(actual)
                try data.write(to: golden, options: .atomic)
            } catch let error as SnapshotPNGError {
                throw SnapshotError.pngFailure(error.description)
            }
            return
        }

        guard fileManager.fileExists(atPath: golden.path) else {
            throw SnapshotError.missingGolden(golden)
        }
        let expected: SnapshotBitmap
        do {
            let data = try Data(contentsOf: golden)
            expected = try SnapshotPNG.decode(data)
        } catch let error as SnapshotPNGError {
            throw SnapshotError.pngFailure(error.description)
        }
        let comparison = SnapshotComparator.compare(actual, expected, tolerance: tolerance)
        guard comparison.passes else {
            let fileStem = URL(fileURLWithPath: "\(file)").deletingPathExtension().lastPathComponent
            let failureDirectory = failureRoot.appendingPathComponent(module).appendingPathComponent(fileStem)
            try fileManager.createDirectory(at: failureDirectory, withIntermediateDirectories: true)
            let base = Self.sanitize(name)
            let actualURL = failureDirectory.appendingPathComponent(base + "-actual.png")
            let diffURL = failureDirectory.appendingPathComponent(base + "-diff.png")
            let reportURL = failureDirectory.appendingPathComponent(base + "-report.txt")
            try SnapshotPNG.encode(actual).write(to: actualURL, options: .atomic)
            try SnapshotPNG.encode(SnapshotComparator.differenceImage(actual, expected)).write(
                to: diffURL,
                options: .atomic,
            )
            let report = Self.report(comparison: comparison, tolerance: tolerance, golden: golden)
            try Data(report.utf8).write(to: reportURL, options: .atomic)
            throw SnapshotError.toleranceExceeded(
                report: report,
                diffPath: diffURL.path,
                actualPath: actualURL.path,
                expectedPath: golden.path,
            )
        }
    }

    private static func report(
        comparison: SnapshotComparison,
        tolerance: SnapshotTolerance,
        golden: URL,
    ) -> String {
        var lines: [String] = []
        if !comparison.imageSizeMatches {
            lines.append("Image size mismatch (expected \(golden.lastPathComponent)).")
        }
        lines.append(
            "Mismatched pixels: \(comparison.mismatchedPixels)/\(comparison.totalPixels) = \(String(format: "%.4f%%", comparison.mismatchedPixelFraction * 100)) (limit \(String(format: "%.4f%%", tolerance.maxMismatchedPixelFraction * 100)))"
        )
        lines.append("Max channel delta: \(comparison.maxObservedChannelDelta) (limit \(tolerance.maxChannelDelta))")
        lines.append(
            "Mean absolute error: \(String(format: "%.6f", comparison.meanAbsoluteError)) (limit \(String(format: "%.6f", tolerance.maxMeanAbsoluteError)))"
        )
        return lines.joined(separator: "\n")
    }

    private static func sanitize(_ name: String) -> String {
        let allowed = Set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_")
        let scalars = name.unicodeScalars.map { allowed.contains(Character($0)) ? Character($0) : "-" }
        let result = String(scalars).trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return result.isEmpty ? "snapshot" : result
    }
}
