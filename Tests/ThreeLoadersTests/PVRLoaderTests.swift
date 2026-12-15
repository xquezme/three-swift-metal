import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeTextures

private func floats(_ bytes: [UInt8]) -> [CGFloat] {
    bytes.map { CGFloat($0) }
}

private func pvrHeader(_ values: [UInt32]) -> Data {
    var data = Data()
    for value in values {
        data.append(UInt8(value & 0xff))
        data.append(UInt8((value >> 8) & 0xff))
        data.append(UInt8((value >> 16) & 0xff))
        data.append(UInt8((value >> 24) & 0xff))
    }
    return data
}

private func makePVRV3(
    pixelFormat: UInt32,
    width: UInt32,
    height: UInt32,
    numFaces: UInt32 = 1,
    numMipmaps: UInt32 = 1,
    meta: [UInt8] = [],
    data: [UInt8],
) -> Data {
    var header = [UInt32](repeating: 0, count: 13)
    header[0] = 0x0352_5650
    header[2] = pixelFormat
    header[6] = height
    header[7] = width
    header[10] = numFaces
    header[11] = numMipmaps
    header[12] = UInt32(meta.count)
    var result = pvrHeader(header)
    result.append(contentsOf: meta)
    result.append(contentsOf: data)
    return result
}

private func makePVRV2(
    width: UInt32,
    height: UInt32,
    numMipmapsMinusOne: UInt32,
    flags: UInt32,
    bitmaskAlpha: UInt32,
    numSurfaces: UInt32 = 1,
    data: [UInt8],
) -> Data {
    var header = [UInt32](repeating: 0, count: 13)
    header[0] = 52
    header[1] = height
    header[2] = width
    header[3] = numMipmapsMinusOne
    header[4] = flags
    header[10] = bitmaskAlpha
    header[11] = 0x2152_5650
    header[12] = numSurfaces
    var result = pvrHeader(header)
    result.append(contentsOf: data)
    return result
}

@MainActor
@Suite("PVRLoader")
struct PVRLoaderTests {
    @Test("Extending")
    func extending() {
        let object = PVRLoader()
        let base: Loader = object
        #expect(base === object)
        let compressed: CompressedTextureLoader = object
        #expect(compressed === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = PVRLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
    }

    @Test("parse PVR v3 4bpp RGBA")
    func parseV3RGBA4() throws {
        let data = (0..<32).map { UInt8($0) }
        let pvr = makePVRV3(pixelFormat: 3, width: 8, height: 8, data: data)
        let texData = try PVRLoader().parse(pvr, true)
        #expect(texData.width == 8)
        #expect(texData.height == 8)
        #expect(texData.format == RGBA_PVRTC_4BPPV1_Format)
        #expect(texData.isCubemap == false)
        #expect(texData.mipmapCount == 1)
        #expect(texData.mipmaps.count == 1)
        #expect(texData.mipmaps[0].width == 8)
        #expect(texData.mipmaps[0].height == 8)
        #expect(texData.mipmaps[0].data?.toArray() == floats(data))
    }

    @Test("parse PVR v3 2bpp RGB with metadata and mipmaps")
    func parseV3RGB2Mipmaps() throws {
        let meta: [UInt8] = [1, 2, 3, 4, 5]
        let data = (0..<64).map { UInt8(100 + ($0 % 50)) }
        let pvr = makePVRV3(
            pixelFormat: 0,
            width: 16,
            height: 8,
            numMipmaps: 2,
            meta: meta,
            data: data,
        )
        let texData = try PVRLoader().parse(pvr, true)
        #expect(texData.width == 16)
        #expect(texData.height == 8)
        #expect(texData.format == RGB_PVRTC_2BPPV1_Format)
        #expect(texData.mipmapCount == 2)
        #expect(texData.mipmaps.count == 2)
        #expect(texData.mipmaps[0].width == 16)
        #expect(texData.mipmaps[0].height == 8)
        #expect(texData.mipmaps[0].data?.toArray() == floats(Array(data[0..<32])))
        #expect(texData.mipmaps[1].width == 8)
        #expect(texData.mipmaps[1].height == 4)
        #expect(texData.mipmaps[1].data?.toArray() == floats(Array(data[32..<64])))
    }

    @Test("parse PVR v3 cubemap")
    func parseV3Cubemap() throws {
        var data: [UInt8] = []
        for surface in 1...6 {
            data.append(contentsOf: [UInt8](repeating: UInt8(surface * 10), count: 32))
        }
        let pvr = makePVRV3(pixelFormat: 1, width: 8, height: 8, numFaces: 6, data: data)
        let texData = try PVRLoader().parse(pvr, true)
        #expect(texData.isCubemap == true)
        #expect(texData.mipmapCount == 1)
        #expect(texData.mipmaps.count == 6)
        for surface in 0..<6 {
            let first = texData.mipmaps[surface].data?.toArray().first
            #expect(first == CGFloat((surface + 1) * 10))
            #expect(texData.mipmaps[surface].width == 8)
        }
    }

    @Test("parse PVR v2 4bpp RGBA with mipmaps")
    func parseV2RGBA4() throws {
        let data = (0..<64).map { UInt8(($0 * 3) % 251) }
        let pvr = makePVRV2(
            width: 8,
            height: 8,
            numMipmapsMinusOne: 1,
            flags: 25,
            bitmaskAlpha: 0xff00,
            data: data,
        )
        let texData = try PVRLoader().parse(pvr, true)
        #expect(texData.width == 8)
        #expect(texData.height == 8)
        #expect(texData.format == RGBA_PVRTC_4BPPV1_Format)
        #expect(texData.mipmapCount == 2)
        #expect(texData.mipmaps.count == 2)
        #expect(texData.mipmaps[0].width == 8)
        #expect(texData.mipmaps[0].height == 8)
        #expect(texData.mipmaps[0].data?.toArray() == floats(Array(data[0..<32])))
        #expect(texData.mipmaps[1].width == 4)
        #expect(texData.mipmaps[1].height == 4)
        #expect(texData.mipmaps[1].data?.toArray() == floats(Array(data[32..<64])))
    }

    @Test("parse PVR v2 2bpp RGB")
    func parseV2RGB2() throws {
        let data = (0..<32).map { UInt8($0) }
        let pvr = makePVRV2(
            width: 8,
            height: 4,
            numMipmapsMinusOne: 0,
            flags: 24,
            bitmaskAlpha: 0,
            data: data,
        )
        let texData = try PVRLoader().parse(pvr, true)
        #expect(texData.format == RGB_PVRTC_2BPPV1_Format)
        #expect(texData.mipmapCount == 1)
        #expect(texData.mipmaps.count == 1)
        #expect(texData.mipmaps[0].data?.toArray().count == 32)
        #expect(texData.isCubemap == false)
    }

    @Test("load asynchronously into a compressed texture")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let data = (0..<32).map { UInt8($0) }
        let pvr = makePVRV3(pixelFormat: 3, width: 8, height: 8, data: data)
        let url = try writeTemporaryFile(name: "texture.pvr", data: pvr, in: directory)
        let loader = PVRLoader()
        let texture = try await loader.loadAsync(url.path) as? CompressedTexture
        #expect(texture?.width == 8)
        #expect(texture?.height == 8)
        #expect(texture?.format == RGBA_PVRTC_4BPPV1_Format)
        #expect(texture?.mipmaps.count == 1)
        #expect(texture?.mipmaps[0].data?.toArray() == floats(data))
        #expect((texture?.version ?? 0) > 0)
    }

    @Test("base entry point")
    func baseEntryPoint() throws {
        let data = (0..<32).map { UInt8($0) }
        let pvr = makePVRV3(pixelFormat: 3, width: 8, height: 8, data: data)
        let texData = PVRLoader().parse(pvr as Any) as? CompressedTextureLoader.TexData
        #expect(texData?.width == 8)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try PVRLoader().parse(Data())
        }
        #expect(throws: LoaderError.self) {
            _ = try PVRLoader().parse(Data(repeating: 0, count: 52))
        }
        #expect(throws: LoaderError.self) {
            _ = try PVRLoader().parse(
                makePVRV3(pixelFormat: 4, width: 8, height: 8, data: [UInt8](repeating: 0, count: 32))
            )
        }
        #expect(throws: LoaderError.self) {
            _ = try PVRLoader().parse(
                makePVRV2(
                    width: 8,
                    height: 8,
                    numMipmapsMinusOne: 0,
                    flags: 23,
                    bitmaskAlpha: 0,
                    data: [UInt8](repeating: 0, count: 32),
                )
            )
        }
        #expect(throws: LoaderError.self) {
            _ = try PVRLoader().parse(makePVRV3(pixelFormat: 3, width: 8, height: 8, data: [0, 1, 2]))
        }
        #expect(throws: LoaderError.self) {
            _ = try PVRLoader().parse(
                makePVRV3(
                    pixelFormat: 3,
                    width: 8,
                    height: 8,
                    meta: [1, 2, 3],
                    data: [UInt8](repeating: 0, count: 29),
                )
            )
        }
        #expect(throws: LoaderError.self) {
            _ = try PVRLoader().parse(
                makePVRV3(pixelFormat: 3, width: 0, height: 8, data: [UInt8](repeating: 0, count: 32))
            )
        }
    }
}
