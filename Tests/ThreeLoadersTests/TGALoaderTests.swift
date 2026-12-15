import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeTextures

private let tga24Base64 = "AAACAAAAAAAAAAAAAgACABggAAD/AP8A/wAA////"
private let tga32RLEBase64 = "AAAKAAAAAAAAAAAAAgACACAggQAA//8BAP8AgP8AAP8="
private let tgaGreyBase64 = "AAADAAAAAAAAAAAAAgACAAggAID/QA=="
private let tgaIndexedBase64 = "AAEBAAACABgAAAAAAgACAAggAAD/AP8AAAEBAA=="
private let tgaIndexedRLEBase64 = "AAEJAAACABgAAAAAAgACAAggAAD/AP8AgwE="
private let tgaGreyRLEBase64 = "AAALAAAAAAAAAAAAAgACAAggg4A="
private let tga16Base64 = "AAACAAAAAAAAAAAAAQABABAgAHw="
private let tga24BottomLeftBase64 = "AAACAAAAAAAAAAAAAgACABgA/wAA////AAD/AP8A"

@MainActor
@Suite("TGALoader")
struct TGALoaderTests {
    @Test("Extending")
    func extending() {
        let object = TGALoader()
        let base: Loader = object
        #expect(base === object)
        let dataBase: DataTextureLoader = object
        #expect(dataBase === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = TGALoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
    }

    @Test("parse uncompressed 24-bit")
    func parse24Bit() throws {
        let data = try #require(Data(base64Encoded: tga24Base64))
        let texData = try TGALoader().parse(data)
        #expect(texData.width == 2)
        #expect(texData.height == 2)
        #expect(texData.flipY == true)
        #expect(texData.generateMipmaps == true)
        #expect(texData.minFilter == LinearMipmapLinearFilter)
        #expect(texData.data?.kind == .uint8)
        #expect(
            texData.data?.toArray() == [
                255, 0, 0, 255,
                0, 255, 0, 255,
                0, 0, 255, 255,
                255, 255, 255, 255,
            ]
        )
    }

    @Test("parse RLE 32-bit")
    func parse32BitRLE() throws {
        let data = try #require(Data(base64Encoded: tga32RLEBase64))
        let texData = try TGALoader().parse(data)
        #expect(texData.width == 2)
        #expect(texData.height == 2)
        #expect(
            texData.data?.toArray() == [
                255, 0, 0, 255,
                255, 0, 0, 255,
                0, 255, 0, 128,
                0, 0, 255, 255,
            ]
        )
    }

    @Test("parse grayscale 8-bit and RLE")
    func parseGrayscale() throws {
        let grey = try #require(Data(base64Encoded: tgaGreyBase64))
        let greyData = try TGALoader().parse(grey)
        #expect(
            greyData.data?.toArray() == [
                0, 0, 0, 255,
                128, 128, 128, 255,
                255, 255, 255, 255,
                64, 64, 64, 255,
            ]
        )

        let greyRLE = try #require(Data(base64Encoded: tgaGreyRLEBase64))
        let greyRLEdata = try TGALoader().parse(greyRLE)
        #expect(
            greyRLEdata.data?.toArray() == [
                128, 128, 128, 255,
                128, 128, 128, 255,
                128, 128, 128, 255,
                128, 128, 128, 255,
            ]
        )
    }

    @Test("parse colormapped and RLE colormapped")
    func parseColormapped() throws {
        let indexed = try #require(Data(base64Encoded: tgaIndexedBase64))
        let indexedData = try TGALoader().parse(indexed)
        #expect(
            indexedData.data?.toArray() == [
                255, 0, 0, 255,
                0, 255, 0, 255,
                0, 255, 0, 255,
                255, 0, 0, 255,
            ]
        )

        let indexedRLE = try #require(Data(base64Encoded: tgaIndexedRLEBase64))
        let indexedRLEdata = try TGALoader().parse(indexedRLE)
        #expect(
            indexedRLEdata.data?.toArray() == [
                0, 255, 0, 255,
                0, 255, 0, 255,
                0, 255, 0, 255,
                0, 255, 0, 255,
            ]
        )
    }

    @Test("parse 16-bit true color")
    func parse16Bit() throws {
        let data = try #require(Data(base64Encoded: tga16Base64))
        let texData = try TGALoader().parse(data)
        #expect(texData.width == 1)
        #expect(texData.height == 1)
        #expect(texData.data?.toArray() == [248, 0, 0, 255])
    }

    @Test("parse bottom-left origin")
    func parseBottomLeft() throws {
        let data = try #require(Data(base64Encoded: tga24BottomLeftBase64))
        let texData = try TGALoader().parse(data)
        #expect(
            texData.data?.toArray() == [
                255, 0, 0, 255,
                0, 255, 0, 255,
                0, 0, 255, 255,
                255, 255, 255, 255,
            ]
        )
    }

    @Test("create data texture")
    func createDataTexture() throws {
        let data = try #require(Data(base64Encoded: tga24Base64))
        let texture = try TGALoader().createDataTexture(data)
        #expect(texture.width == 2)
        #expect(texture.height == 2)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.flipY == true)
        #expect(texture.generateMipmaps == true)
        #expect(texture.minFilter == LinearMipmapLinearFilter)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)

        guard case .typedArray(let pixels, let width, let height, _)? = texture.image else {
            Issue.record("Expected typed array image source")
            return
        }
        #expect(width == 2)
        #expect(height == 2)
        #expect(
            pixels?.toArray() == [
                255, 0, 0, 255,
                0, 255, 0, 255,
                0, 0, 255, 255,
                255, 255, 255, 255,
            ]
        )
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let data = try #require(Data(base64Encoded: tga24Base64))
        let url = try writeTemporaryFile(name: "texture.tga", data: data, in: directory)

        let loader = TGALoader()
        let texture = try await loader.loadAsync(url.path) as? DataTexture
        #expect(texture?.width == 2)
        #expect(texture?.height == 2)
        #expect(texture?.flipY == true)
        guard case .typedArray(let pixels, _, _, _)? = texture?.image else {
            Issue.record("Expected typed array image source")
            return
        }
        #expect(
            pixels?.toArray() == [
                255, 0, 0, 255,
                0, 255, 0, 255,
                0, 0, 255, 255,
                255, 255, 255, 255,
            ]
        )
    }

    @Test("malformed headers and truncated data throw")
    func malformedData() throws {
        let loader = TGALoader()
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data())
        }

        let base = [UInt8](try #require(Data(base64Encoded: tga24Base64)))
        var noData = base
        noData[2] = 0
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(noData))
        }

        var badType = base
        badType[2] = 99
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(badType))
        }

        var badSize = base
        badSize[12] = 0
        badSize[13] = 0
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(badSize))
        }

        var badDepth = base
        badDepth[16] = 7
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(badDepth))
        }

        var badColormap = base
        badColormap[1] = 1
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(badColormap))
        }

        var longID = base
        longID[0] = 255
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(longID))
        }

        let indexed = [UInt8](try #require(Data(base64Encoded: tgaIndexedBase64)))
        var badPalette = indexed
        badPalette[7] = 16
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(badPalette))
        }

        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(base.dropLast(1)))
        }

        let rle = [UInt8](try #require(Data(base64Encoded: tga32RLEBase64)))
        #expect(throws: LoaderError.self) {
            _ = try loader.parse(Data(rle.dropLast(3)))
        }
    }
}
