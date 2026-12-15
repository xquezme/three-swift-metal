import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeTextures

@MainActor
@Suite("ImageBitmapLoader")
struct ImageBitmapLoaderTests {
    @Test("Extending")
    func extending() {
        let object = ImageBitmapLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ImageBitmapLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
    }

    @Test("options")
    func options() {
        let actual = ImageBitmapLoader().options
        let expected = ImageBitmapOptions()
        #expect(actual == expected)
        #expect(actual.premultiplyAlpha == "none")
    }

    @Test("isImageBitmapLoader")
    func isImageBitmapLoader() {
        let object = ImageBitmapLoader()
        #expect(object.isImageBitmapLoader)
    }

    @Test("setOptions")
    func setOptions() {
        let loader = ImageBitmapLoader()
        let options = ImageBitmapOptions(
            imageOrientation: "flipY",
            premultiplyAlpha: "none",
            resizeWidth: 128,
            resizeHeight: 64,
        )
        #expect(loader.setOptions(options) === loader)
        #expect(loader.options == options)
    }

    @Test("load")
    func load() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTestPNG(name: "bitmap.png", in: directory, width: 4, height: 2)

        let previousEnabled = Cache.enabled
        Cache.clear()
        Cache.enabled = true
        defer {
            Cache.enabled = previousEnabled
            Cache.clear()
        }

        let loaderA = ImageBitmapLoader()
        let loaderB = ImageBitmapLoader()
        var results: [ImageSource?] = [nil, nil]
        var errors: [Error] = []

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            var completed = 0
            func finish() {
                completed += 1
                if completed == 2 {
                    continuation.resume()
                }
            }
            loaderA.load(
                url.path,
                { image in
                    results[0] = image
                    finish()
                },
                nil,
                { error in
                    errors.append(error)
                    finish()
                },
            )
            loaderB.load(
                url.path,
                { image in
                    results[1] = image
                    finish()
                },
                nil,
                { error in
                    errors.append(error)
                    finish()
                },
            )
        }

        #expect(errors.isEmpty)
        let firstImage = results[0]
        let secondImage = results[1]
        #expect(firstImage?.size.width == 4)
        #expect(firstImage?.size.height == 2)
        #expect(secondImage?.size.width == 4)
        #expect(secondImage?.size.height == 2)
    }

    @Test("resized decode")
    func resizedDecode() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTestPNG(name: "resize.png", in: directory, width: 4, height: 4)

        let loader = ImageBitmapLoader().setOptions(ImageBitmapOptions(resizeWidth: 2, resizeHeight: 2))
        let result = try await loader.loadAsync(url.path) as? ImageSource
        #expect(result?.size.width == 2)
        #expect(result?.size.height == 2)
    }
}
