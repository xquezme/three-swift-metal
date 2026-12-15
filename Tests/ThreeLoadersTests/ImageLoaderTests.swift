import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeTextures

@MainActor
@Suite("ImageLoader")
struct ImageLoaderTests {
    @Test("image request priority")
    func imageRequestPriority() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTestPNG(name: "priority.png", in: directory)

        let loader = ImageLoader().setPriority("high")
        let image = try await loader.loadAsync(url.path) as? ImageSource
        #expect(loader.priority == "high")
        #expect(image?.size.width == 2)
        #expect(image?.size.height == 2)
    }

    @Test("Extending")
    func extending() {
        let object = ImageLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ImageLoader()
        #expect(object.crossOrigin == "anonymous")
        #expect(object.priority == "auto")
    }

    @Test("load")
    func load() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTestPNG(name: "image.png", in: directory, width: 3, height: 2)

        let loader = ImageLoader()
        let image = try await awaitLoaderCallback {
            (onLoad: @escaping (ImageSource) -> Void, onError: @escaping (Error) -> Void) in
            loader.load(url.path, onLoad, nil, onError)
        }
        #expect(image.size.width == 3)
        #expect(image.size.height == 2)
    }

    @Test("load error")
    func loadError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.png", data: Data("not an image".utf8), in: directory)

        let loader = ImageLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }
}
