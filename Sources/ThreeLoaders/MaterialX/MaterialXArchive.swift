import Foundation
import ThreeCodecs

/// Errors thrown while reading a MaterialX archive.
public enum MaterialXArchiveError: Error, LocalizedError, Sendable, Equatable {
    case invalidArchive
    case missingMtlx
    case multipleMtlx

    public var errorDescription: String? {
        switch self {
        case .invalidArchive: return "MaterialXLoader: Invalid .mtlx.zip archive."
        case .missingMtlx: return "MaterialXLoader: Invalid .mtlx.zip package. Missing .mtlx file."
        case .multipleMtlx: return "MaterialXLoader: Invalid .mtlx.zip package. Exactly one .mtlx file is required."
        }
    }
}

/// Contents of a MaterialX zip archive.
public struct MaterialXArchive: Sendable {
    public var text: String
    public var mtlxPath: String
    public var files: [String: Data]
}

/// Resolves files stored inside a MaterialX archive.
@MainActor
public final class MaterialXArchiveResolver {
    private let files: [String: Data]
    private var resolved: [String: Data] = [:]

    public init(files: [String: Data]) {
        self.files = files
    }

    /// Returns file bytes matching a URI path.
    public func resolve(_ uri: String) -> Data? {
        if let cached = resolved[uri] { return cached }
        let normalized = MaterialXArchive.normalizePath(uri.removingPercentEncoding ?? uri)
        if let bytes = files[normalized] {
            resolved[uri] = bytes
            return bytes
        }
        for (path, bytes) in files where path.hasSuffix(normalized) {
            resolved[uri] = bytes
            return bytes
        }
        return nil
    }

    /// Clears cached resolution state.
    public func dispose() {
        resolved.removeAll()
    }
}

extension MaterialXArchive {
    static func normalizePath(_ path: String) -> String {
        var normalized = path.replacingOccurrences(of: "\\", with: "/")
        while normalized.hasPrefix("./") { normalized.removeFirst(2) }
        while normalized.hasPrefix("/") { normalized.removeFirst() }
        return normalized
    }
}

/// Returns whether the buffer starts with a zip signature.
public func isZipBuffer(_ buffer: Data) -> Bool {
    let bytes = [UInt8](buffer.prefix(2))
    return bytes.count >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B
}

/// Reads and extracts a `.mtlx.zip` archive.
public func readMtlxArchive(_ buffer: Data) throws -> MaterialXArchive {
    let archive: ZipArchive
    do {
        archive = try ZipArchive(data: buffer)
    } catch {
        throw MaterialXArchiveError.invalidArchive
    }
    var fileMap: [String: Data] = [:]
    var mtlxPath: String?
    for entry in archive.entries {
        let path = MaterialXArchive.normalizePath(entry.path)
        guard let data = try? archive.data(for: entry.path) else { continue }
        fileMap[path] = data
        if path.lowercased().hasSuffix(".mtlx") {
            if mtlxPath != nil { throw MaterialXArchiveError.multipleMtlx }
            mtlxPath = path
        }
    }
    guard let mtlxPath, let mtlxData = fileMap[mtlxPath], let text = String(data: mtlxData, encoding: .utf8) else {
        throw MaterialXArchiveError.missingMtlx
    }
    return MaterialXArchive(text: text, mtlxPath: mtlxPath, files: fileMap)
}

/// Creates a file resolver for an extracted MaterialX archive.
@MainActor
public func createArchiveResolver(files: [String: Data]) -> MaterialXArchiveResolver {
    MaterialXArchiveResolver(files: files)
}
