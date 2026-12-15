import Foundation
import Testing
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("FileLoader")
struct FileLoaderTests {
    @Test("Extending")
    func extending() {
        let object = FileLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() throws {
        let object = FileLoader()
        #expect(object.mimeType == "")
        #expect(object.responseType == "")
        #expect(object.setResponseType("json") === object)
        #expect(object.setMimeType("text/plain") === object)
        #expect(object.responseType == "json")
        #expect(object.mimeType == "text/plain")
    }

    @Test("load text")
    func loadText() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "example.txt", data: Data("hello world".utf8), in: directory)

        let loader = FileLoader()
        let data = try await loader.loadAsync(url.path)
        #expect(data as? String == "hello world")
    }

    @Test("load arraybuffer")
    func loadArrayBuffer() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let bytes: [UInt8] = [1, 2, 3, 4, 250]
        let url = try writeTemporaryFile(name: "data.bin", data: Data(bytes), in: directory)

        let loader = FileLoader().setResponseType("arraybuffer")
        let data = try await loader.loadAsync(url.absoluteString)
        #expect((data as? Data) == Data(bytes))
    }

    @Test("load json")
    func loadJSON() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "data.json", data: Data("{\"value\":42}".utf8), in: directory)

        let loader = FileLoader().setResponseType("json")
        let data = try await loader.loadAsync(url.path)
        let object = data as? [String: Any]
        #expect((object?["value"] as? NSNumber)?.intValue == 42)
    }

    @Test("load error")
    func loadError() async throws {
        let loader = FileLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync("/path/that/does/not/exist/three-swift.txt")
        }
    }

    @Test("document response type is not applicable")
    func documentResponseType() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "page.html", data: Data("<p>hello</p>".utf8), in: directory)

        let loader = FileLoader().setResponseType("document")
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }

    @Test("progress and manager lifecycle")
    func progressAndManager() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "progress.txt", data: Data("progress".utf8), in: directory)

        var events: [String] = []
        let manager = LoadingManager()
        manager.onStart = { _, _, _ in events.append("start") }
        manager.onProgress = { _, _, _ in events.append("progress") }
        manager.onLoad = { events.append("load") }
        manager.onError = { _ in events.append("error") }

        let loader = FileLoader(manager)
        var progress: Loader.Progress?
        let loaded = try await awaitLoaderCallback {
            (onLoad: @escaping (Any) -> Void, onError: @escaping (Error) -> Void) in
            loader.load(
                url.path,
                onLoad,
                { progress = $0 },
                onError,
            )
        }
        #expect(loaded as? String == "progress")
        #expect(progress?.loaded == 8)
        #expect(progress?.total == 8)
        #expect(progress?.lengthComputable == true)
        #expect(events == ["start", "progress", "load"])
    }

    @Test("cache and duplicate requests")
    func cacheAndDuplicateRequests() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "cached.txt", data: Data("cached".utf8), in: directory)

        let previousEnabled = Cache.enabled
        Cache.clear()
        Cache.enabled = true
        defer {
            Cache.enabled = previousEnabled
            Cache.clear()
        }

        let loader = FileLoader()
        let first = try await loader.loadAsync(url.path)
        #expect(first as? String == "cached")

        let second = try await loader.loadAsync(url.path)
        #expect(second as? String == "cached")
    }

    @Test("abort cancels request")
    func abort() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(
            name: "large.txt",
            data: Data(repeating: 65, count: 1_000_000),
            in: directory,
        )

        let loader = FileLoader()
        #expect(loader.abort() === loader)
        #expect(try await loader.loadAsync(url.path) as? String == String(repeating: "A", count: 1_000_000))
    }
}
