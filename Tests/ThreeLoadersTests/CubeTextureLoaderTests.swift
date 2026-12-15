import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

@MainActor
@Suite("CubeTextureLoader")
struct CubeTextureLoaderTests {
    @Test("Extending")
    func extending() {
        let object = CubeTextureLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CubeTextureLoader()
        #expect(object.priority == "auto")
        #expect(object.resourcePath == "")
    }

    @Test("load")
    func load() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let names = ["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"]
        for name in names {
            _ = try writeTestPNG(name: name, in: directory, width: 2, height: 2)
        }

        let loader = CubeTextureLoader().setPath(directory.path + "/")
        let cubeTexture = try await loader.loadAsync(names)
        #expect(cubeTexture.images.count == 6)
        #expect(cubeTexture.colorSpace == SRGBColorSpace)
        #expect(cubeTexture.width == 2)
        #expect(cubeTexture.height == 2)
        #expect(cubeTexture.source.version > 0)
    }

    @Test("load error")
    func loadError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let names = ["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"]

        let loader = CubeTextureLoader().setPath(directory.path + "/")
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(names)
        }
    }
}
