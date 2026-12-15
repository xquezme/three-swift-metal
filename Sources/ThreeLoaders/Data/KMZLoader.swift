import Foundation
import ThreeCodecs
import ThreeCore
import ThreeMacros
import ThreeObjects

@ThreeMemberwiseInit

/// Result of loading a KMZ archive.
@MainActor
public struct KMZResult {
    public let scene: Group
}

/// Loads KMZ archives that contain a Collada model.
///
/// ```js
/// const loader = new KMZLoader();
/// const kmz = await loader.loadAsync( './models/kmz/Box.kmz' );
/// scene.add( kmz.scene );
/// ```
///
/// ```swift
/// let kmz = try await KMZLoader().loadAsync("models/kmz/Box.kmz")
/// scene.add(kmz.scene)
/// ```
@MainActor
open class KMZLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    public func load(
        _ url: String,
        _ onLoad: ((KMZResult) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    onError?(LoaderError("KMZLoader: Expected binary KMZ data for \"\(url)\"."))
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
                } catch {
                    self.manager.itemError(url)
                    onError?(error)
                }
            },
            onProgress,
            onError,
        )
    }

    public func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> KMZResult {
        var result: KMZResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            load(
                url,
                { (value: KMZResult) in
                    result = value
                    continuation.resume()
                },
                onProgress,
                { error in
                    continuation.resume(throwing: error)
                },
            )
        }
        guard let result else {
            throw LoaderError("KMZLoader: No KMZ result was produced for \"\(url)\".")
        }
        return result
    }

    /// Parses KMZ archive bytes and returns the Collada scene.
    public func parse(_ data: Data) throws -> KMZResult {
        let archive = try ZipArchive(data: data)
        let manager = LoadingManager()
        let archiveDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("three-swift-kmz-\(UUID().uuidString)", isDirectory: true)
        var extractedPaths: [String] = []
        for entry in archive.entries where !entry.path.hasSuffix("/") {
            guard let entryData = try? archive.data(for: entry.path) else { continue }
            let destination = archiveDirectory.appendingPathComponent(entry.path)
            do {
                try FileManager.default.createDirectory(
                    at: destination.deletingLastPathComponent(),
                    withIntermediateDirectories: true,
                )
                try entryData.write(to: destination)
                extractedPaths.append(entry.path)
            } catch {
                continue
            }
        }
        manager.setURLModifier { url in
            if url.hasPrefix("file:") || url.hasPrefix("data:")
                || url.hasPrefix("http:") || url.hasPrefix("https:")
            {
                return url
            }
            let normalized = url.replacingOccurrences(of: "\\", with: "/")
            for path in extractedPaths
            where path == normalized || path.hasSuffix("/" + normalized) || path.hasSuffix(normalized) {
                return archiveDirectory.appendingPathComponent(path).path
            }
            return url
        }
        if archive.contains("doc.kml"), let kml = try? archive.data(for: "doc.kml"),
            let text = String(data: kml, encoding: .utf8)
        {
            let href = Self.firstHref(in: text)
            if let href, let path = Self.findEntry(archive, suffix: href),
                let modelData = try? archive.data(for: path)
            {
                let loader = ColladaLoader(manager)
                loader.setPriority(priority)
                loader.setCache(cache)
                return KMZResult(scene: try loader.parse(modelData).scene)
            }
        }
        for entry in archive.entries where entry.path.lowercased().hasSuffix(".dae") {
            if let modelData = try? archive.data(for: entry.path) {
                let loader = ColladaLoader(manager)
                loader.setPriority(priority)
                loader.setCache(cache)
                return KMZResult(scene: try loader.parse(modelData).scene)
            }
        }
        throw LoaderError("KMZLoader: Could not find a .dae file in the archive.")
    }

    private static func firstHref(in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: "<href>([^<]+)</href>", options: [.caseInsensitive]) else {
            return nil
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, range: range), match.numberOfRanges > 1,
            let hrefRange = Range(match.range(at: 1), in: text)
        else {
            return nil
        }
        return String(text[hrefRange]).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func findEntry(_ archive: ZipArchive, suffix: String) -> String? {
        let normalized = suffix.replacingOccurrences(of: "\\", with: "/")
        for entry in archive.entries where entry.path.hasSuffix(normalized) || entry.path == normalized {
            return entry.path
        }
        return nil
    }
}
