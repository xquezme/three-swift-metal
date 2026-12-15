import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

private final class TestDataTextureLoader: DataTextureLoader {
    override func parse(_ buffer: Data) throws -> TexData {
        let width = Int(buffer.first ?? 1)
        let height = Int(buffer.dropFirst().first ?? 1)
        let pixels = TypedArray.uint8([UInt8](repeating: 255, count: width * height * 4))
        return TexData(
            width: width,
            height: height,
            data: pixels,
            format: RGBAFormat,
            type: UnsignedByteType,
            generateMipmaps: false,
            mipmapCount: 1,
        )
    }
}

private final class FailingDataTextureLoader: DataTextureLoader {
    override func parse(_ buffer: Data) throws -> TexData {
        throw LoaderError("DataTextureLoader: Invalid payload.")
    }
}

@MainActor
@Suite("DataTextureLoader")
struct DataTextureLoaderTests {
    @Test("Extending")
    func extending() {
        let object = DataTextureLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = DataTextureLoader()
        #expect(object.priority == "auto")
        #expect(object.requestHeader.isEmpty)
    }

    @Test("createDataTexture")
    func createDataTexture() throws {
        let loader = TestDataTextureLoader()
        let texture = try loader.createDataTexture(Data([2, 2]))
        #expect(texture.width == 2)
        #expect(texture.height == 2)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.generateMipmaps == false)
        #expect(texture.source.version > 0)
    }

    @Test("load")
    func load() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "texture.bin", data: Data([3, 4]), in: directory)

        let loader = TestDataTextureLoader()
        let texture = loader.load(url.path) { loaded, texData in
            #expect(loaded.width == 3)
            #expect(loaded.height == 4)
            #expect(texData.width == 3)
            #expect(texData.height == 4)
        }
        #expect(texture.width == 1)

        let loaded = try await loader.loadAsync(url.path) as? DataTexture
        #expect(loaded?.width == 3)
        #expect(loaded?.height == 4)
    }

    @Test("parse error")
    func parseError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "bad.bin", data: Data([1]), in: directory)

        let loader = FailingDataTextureLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }

    @Test("mipmaps")
    func mipmaps() throws {
        let loader = TestDataTextureLoader()
        let texture = try loader.createDataTexture(Data([1, 1]))
        #expect(texture.mipmaps.isEmpty)

        final class MipmapLoader: DataTextureLoader {
            override func parse(_ buffer: Data) throws -> TexData {
                let mipmap = TextureMipmap(data: TypedArray.uint8([0, 0, 0, 255]), width: 1, height: 1)
                return TexData(
                    width: 1,
                    height: 1,
                    data: TypedArray.uint8([0, 0, 0, 255]),
                    mipmaps: [mipmap],
                    mipmapCount: 2,
                )
            }
        }

        let withMipmaps = try MipmapLoader().createDataTexture(Data())
        #expect(withMipmaps.mipmaps.count == 1)
        #expect(withMipmaps.minFilter == LinearMipmapLinearFilter)

        final class SingleMipLoader: DataTextureLoader {
            override func parse(_ buffer: Data) throws -> TexData {
                let mipmap = TextureMipmap(data: TypedArray.uint8([0, 0, 0, 255]), width: 1, height: 1)
                return TexData(
                    width: 1,
                    height: 1,
                    data: TypedArray.uint8([0, 0, 0, 255]),
                    mipmaps: [mipmap],
                    mipmapCount: 1,
                )
            }
        }

        let single = try SingleMipLoader().createDataTexture(Data())
        #expect(single.minFilter == LinearFilter)
    }
}
