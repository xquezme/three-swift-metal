import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

private final class TestCompressedTextureLoader: CompressedTextureLoader {
    override func parse(_ buffer: Data, _ loadMipmaps: Bool) throws -> TexData {
        let mipmap = TextureMipmap(data: TypedArray.uint8([0, 0, 0, 255]), width: 2, height: 2)
        return TexData(
            width: 2,
            height: 2,
            isCubemap: false,
            mipmapCount: 1,
            mipmaps: [mipmap],
            format: RGBAFormat,
        )
    }
}

private final class CubemapCompressedTextureLoader: CompressedTextureLoader {
    override func parse(_ buffer: Data, _ loadMipmaps: Bool) throws -> TexData {
        var mipmaps: [TextureMipmap] = []
        for _ in 0..<6 {
            mipmaps.append(TextureMipmap(data: TypedArray.uint8([0, 0, 0, 255]), width: 2, height: 2))
        }
        return TexData(
            width: 2,
            height: 2,
            isCubemap: true,
            mipmapCount: 1,
            mipmaps: mipmaps,
            format: RGBAFormat,
        )
    }
}

@MainActor
@Suite("CompressedTextureLoader")
struct CompressedTextureLoaderTests {
    @Test("Extending")
    func extending() {
        let object = CompressedTextureLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CompressedTextureLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
    }

    @Test("load")
    func load() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "texture.ktx2", data: Data([1, 2, 3, 4]), in: directory)

        let loader = TestCompressedTextureLoader()
        let loaded = try await loader.loadAsync(url.path) as? CompressedTexture
        #expect(loaded?.width == 2)
        #expect(loaded?.height == 2)
        #expect(loaded?.format == RGBAFormat)
        #expect(loaded?.minFilter == LinearFilter)
        #expect(loaded?.mipmaps.count == 1)
        #expect((loaded?.version ?? 0) > 0)
    }

    @Test("cubemap")
    func cubemap() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "cube.ktx2", data: Data([1, 2, 3, 4]), in: directory)

        let loader = CubemapCompressedTextureLoader()
        let loaded = try await loader.loadAsync(url.path) as? CompressedTexture
        #expect(loaded?.minFilter == LinearFilter)
        if case .compressedCube(let faces) = loaded?.image {
            #expect(faces.count == 6)
        } else {
            Issue.record("Expected compressed cube faces")
        }
    }

    @Test("parse error")
    func parseError() async throws {
        final class FailingCompressedTextureLoader: CompressedTextureLoader {
            override func parse(_ buffer: Data, _ loadMipmaps: Bool) throws -> TexData {
                throw LoaderError("CompressedTextureLoader: Invalid payload.")
            }
        }

        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "bad.ktx2", data: Data([1]), in: directory)

        let loader = FailingCompressedTextureLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }
}
