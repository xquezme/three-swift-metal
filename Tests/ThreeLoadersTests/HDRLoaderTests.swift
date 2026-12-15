import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

private let flatHDRBase64 =
    "Iz9SQURJQU5DRQojIHRlc3QgY29tbWVudApGT1JNQVQ9MzItYml0X3JsZV9yZ2JlCkVYUE9TVVJFPTIuMApHQU1NQT0xLjAKLVkgMiArWCAyCv8AAIAA/wCAAAD/gEAAAIE="
private let rleHDRBase64 = "Iz9SQURJQU5DRQpGT1JNQVQ9MzItYml0X3JsZV9yZ2JlCi1ZIDEgK1ggOAoCAgAIiP8IAAAAAAAAAACIgIiA"

@MainActor
@Suite("HDRLoader")
struct HDRLoaderTests {
    @Test("Extending")
    func extending() {
        let object = HDRLoader()
        let base: Loader = object
        #expect(base === object)
        let dataBase: DataTextureLoader = object
        #expect(dataBase === object)
        let rgb = RGBELoader()
        #expect((rgb as Any) is HDRLoader)
    }

    @Test("Instancing")
    func instancing() {
        let object = HDRLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
        #expect(object.type == HalfFloatType)
        let rgb = RGBELoader()
        #expect(rgb.type == HalfFloatType)
    }

    @Test("parse flat half float")
    func parseFlatHalfFloat() throws {
        let data = try #require(Data(base64Encoded: flatHDRBase64))
        let texData = try HDRLoader().parse(data)

        #expect(texData.width == 2)
        #expect(texData.height == 2)
        #expect(texData.type == HalfFloatType)
        #expect(texData.colorSpace == LinearSRGBColorSpace)
        #expect(texData.flipY == true)
        #expect(texData.generateMipmaps == false)
        #expect(texData.minFilter == LinearFilter)
        #expect(texData.magFilter == LinearFilter)
        #expect(texData.gamma == 1)
        #expect(texData.exposure == 2)
        #expect(texData.header?.hasPrefix("#?RADIANCE\n") == true)
        #expect(texData.header?.contains("# test comment") == true)
        #expect(texData.data?.kind == .uint16)
        #expect(texData.data?.length == 16)

        let values = texData.data?.toArray() ?? []
        func half(_ index: Int) -> CGFloat {
            DataUtils.fromHalfFloat(UInt16(values[index]))
        }
        #expect(abs(half(0) - 1) < 0.002)
        #expect(abs(half(1)) < 0.002)
        #expect(abs(half(2)) < 0.002)
        #expect(abs(half(3) - 1) < 0.002)
        #expect(abs(half(4)) < 0.002)
        #expect(abs(half(5) - 1) < 0.002)
        #expect(abs(half(6)) < 0.002)
        #expect(abs(half(7) - 1) < 0.002)
        #expect(abs(half(8)) < 0.002)
        #expect(abs(half(9)) < 0.002)
        #expect(abs(half(10) - 1) < 0.002)
        #expect(abs(half(11) - 1) < 0.002)
        #expect(abs(half(12) - 128.0 / 255.0) < 0.002)
        #expect(abs(half(13)) < 0.002)
        #expect(abs(half(14)) < 0.002)
        #expect(abs(half(15) - 1) < 0.002)
    }

    @Test("parse flat float")
    func parseFlatFloat() throws {
        let data = try #require(Data(base64Encoded: flatHDRBase64))
        let loader = HDRLoader()
        #expect(loader.setDataType(FloatType) === loader)
        let texData = try loader.parse(data)

        #expect(texData.type == FloatType)
        #expect(texData.data?.kind == .float32)
        let values = texData.data?.toArray() ?? []
        #expect(values.count == 16)
        #expect(abs(values[0] - 1) < 0.00001)
        #expect(abs(values[5] - 1) < 0.00001)
        #expect(abs(values[10] - 1) < 0.00001)
        #expect(abs(values[12] - 128.0 / 255.0) < 0.00001)
        #expect(abs(values[15] - 1) < 0.00001)
    }

    @Test("parse RLE scanline")
    func parseRLE() throws {
        let data = try #require(Data(base64Encoded: rleHDRBase64))
        let loader = HDRLoader().setDataType(FloatType)
        let texData = try loader.parse(data)

        #expect(texData.width == 8)
        #expect(texData.height == 1)
        let values = texData.data?.toArray() ?? []
        #expect(values.count == 32)
        for index in 0..<8 {
            let base = index * 4
            #expect(abs(values[base] - 1) < 0.00001)
            #expect(abs(values[base + 1]) < 0.00001)
            #expect(abs(values[base + 2] - 128.0 / 255.0) < 0.00001)
            #expect(abs(values[base + 3] - 1) < 0.00001)
        }
    }

    @Test("large header line")
    func largeHeaderLine() throws {
        let header =
            "#?RADIANCE\nsome large header line"
            + String(repeating: "x", count: 200)
            + "\nFORMAT=32-bit_rle_rgbe\n-Y 0 +X 0\n"
        let result = try HDRLoader().parse(Data(header.utf8))
        #expect(result.width == 0)
        #expect(result.height == 0)
        #expect(result.data != nil)
        #expect(result.data?.length == 0)
    }

    @Test("RGBELoader alias parses")
    func rgbeLoader() throws {
        let data = try #require(Data(base64Encoded: flatHDRBase64))
        let texData = try RGBELoader().parse(data)
        #expect(texData.width == 2)
        #expect(texData.height == 2)
        #expect(texData.type == HalfFloatType)
    }

    @Test("create data texture")
    func createDataTexture() throws {
        let data = try #require(Data(base64Encoded: flatHDRBase64))
        let texture = try HDRLoader().createDataTexture(data)
        #expect(texture.width == 2)
        #expect(texture.height == 2)
        #expect(texture.type == HalfFloatType)
        #expect(texture.colorSpace == LinearSRGBColorSpace)
        #expect(texture.flipY == true)
        #expect(texture.generateMipmaps == false)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.magFilter == LinearFilter)

        guard case .typedArray(let pixels, let width, let height, _)? = texture.image else {
            Issue.record("Expected typed array image source")
            return
        }
        #expect(width == 2)
        #expect(height == 2)
        #expect(pixels?.kind == .uint16)
        #expect(pixels?.length == 16)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let data = try #require(Data(base64Encoded: flatHDRBase64))
        let url = try writeTemporaryFile(name: "texture.hdr", data: data, in: directory)

        let loader = HDRLoader()
        let texture = try await loader.loadAsync(url.path) as? DataTexture
        #expect(texture?.width == 2)
        #expect(texture?.height == 2)
        #expect(texture?.type == HalfFloatType)
        #expect(texture?.flipY == true)
    }

    @Test("malformed headers and scanlines throw")
    func malformedData() throws {
        let loader = HDRLoader()
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data())
        }
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data("  RADIANCE\nFORMAT=32-bit_rle_rgbe\n-Y 1 +X 1\n".utf8))
        }
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data("#?RADIANCE\n-Y 1 +X 1\n".utf8))
        }
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data("#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n".utf8))
        }

        let header = "#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n-Y 1 +X 8\n"
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(header.utf8) + Data([2, 2, 0, 9]))
        }
        let twoScanlines = "#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n-Y 2 +X 8\n"
        #expect(throws: LoaderError.self) {
            let pixels: [UInt8] = [
                2, 2, 0, 8, 0x88, 0, 0x88, 0, 0x88, 0, 0x88, 0,
                2, 3, 0, 8,
            ]
            _ = try loader.parse(Data(twoScanlines.utf8) + Data(pixels))
        }
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(header.utf8) + Data([2, 2, 0, 8, 0]))
        }
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(header.utf8) + Data([2, 2, 0, 8, 8]))
        }
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(header.utf8) + Data([2, 2]))
        }

        let data = try #require(Data(base64Encoded: rleHDRBase64))
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(data.dropLast(4)))
        }
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(data.dropLast(12)))
        }
    }
}
