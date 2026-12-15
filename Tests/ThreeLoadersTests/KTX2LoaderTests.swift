import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeTextures

private func makeKTX2Data(
    vkFormat: UInt32,
    width: UInt32,
    height: UInt32,
    levels: [[UInt8]],
    faceCount: UInt32 = 1,
    supercompressionScheme: UInt32 = 0,
    typeSize: UInt32 = 4,
) -> Data {
    let identifier: [UInt8] = [171, 75, 84, 88, 32, 50, 48, 187, 13, 10, 26, 10]
    let levelCount = UInt32(levels.count)
    let levelIndexEnd = 80 + 24 * levels.count
    var data = Data()
    data.append(contentsOf: identifier)
    appendLE32(&data, vkFormat)
    appendLE32(&data, typeSize)
    appendLE32(&data, width)
    appendLE32(&data, height)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE32(&data, faceCount)
    appendLE32(&data, levelCount)
    appendLE32(&data, supercompressionScheme)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE64(&data, 0)
    appendLE64(&data, 0)
    var offset = UInt64(levelIndexEnd)
    for level in levels {
        appendLE64(&data, offset)
        appendLE64(&data, UInt64(level.count))
        appendLE64(&data, UInt64(level.count))
        offset += UInt64(level.count)
    }
    for level in levels {
        data.append(contentsOf: level)
    }
    return data
}

@MainActor
@Suite("KTX2Loader")
struct KTX2LoaderTests {
    @Test("Instancing and configuration")
    func instancing() {
        let loader = KTX2Loader()
        #expect(loader.workerLimit == 4)
        let base: Loader = loader
        #expect(base === loader)
        #expect(loader.setWorkerLimit(0) === loader)
        #expect(loader.workerLimit == 1)
        loader.setWorkerLimit(8)
        #expect(loader.workerLimit == 8)
        loader.dispose()
        #expect(loader.workerLimit == 4)
    }

    @Test("parse uncompressed sRGB RGBA8 texture")
    func parseRGBA8() throws {
        let pixels: [UInt8] = [
            255, 0, 0, 255,
            0, 255, 0, 255,
            0, 0, 255, 255,
            255, 255, 255, 255,
        ]
        let data = makeKTX2Data(vkFormat: 43, width: 2, height: 2, levels: [pixels])
        let texture = try KTX2Loader().parse(data)
        #expect(texture.width == 2)
        #expect(texture.height == 2)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.colorSpace == SRGBColorSpace)
        #expect(texture.mipmaps.count == 1)
        #expect(texture.mipmaps[0].width == 2)
        #expect(texture.mipmaps[0].height == 2)
        #expect(texture.mipmaps[0].data?.kind == .uint8)
        #expect(texture.mipmaps[0].data?.toArray() == pixels.map { CGFloat($0) })
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.generateMipmaps == false)
        #expect(texture.version > 0)

        let base: Loader = KTX2Loader()
        let untyped = base.parse(data) as? CompressedTexture
        #expect(untyped?.width == 2)
    }

    @Test("parse mip levels with and without loadMipmaps")
    func parseMipmaps() throws {
        let base: [UInt8] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
        let mip: [UInt8] = [20, 21, 22, 23]
        let data = makeKTX2Data(vkFormat: 37, width: 2, height: 2, levels: [base, mip])
        let loader = KTX2Loader()
        let full = try loader.parse(data, loadMipmaps: true)
        #expect(full.mipmaps.count == 2)
        #expect(full.colorSpace == NoColorSpace)
        #expect(full.mipmaps[0].width == 2)
        #expect(full.mipmaps[1].width == 1)
        #expect(full.mipmaps[1].height == 1)
        #expect(full.mipmaps[1].data?.toArray() == mip.map { CGFloat($0) })
        #expect(full.minFilter == LinearMipmapLinearFilter)

        let baseOnly = try loader.parse(data, loadMipmaps: false)
        #expect(baseOnly.mipmaps.count == 1)
        #expect(baseOnly.minFilter == LinearFilter)
        #expect(baseOnly.mipmaps[0].width == 2)
    }

    @Test("parse swizzled BGRA8 texture")
    func parseBGRA8() throws {
        let data = makeKTX2Data(vkFormat: 44, width: 1, height: 1, levels: [[10, 20, 30, 40]])
        let texture = try KTX2Loader().parse(data)
        #expect(texture.format == RGBAFormat)
        #expect(texture.mipmaps[0].data?.toArray() == [30, 20, 10, 40])
    }

    @Test("parse float RGBA texture")
    func parseFloatRGBA() throws {
        var bytes: [UInt8] = []
        for value: CGFloat in [0.5, 0.25, 0.125, 1] {
            let raw = value.floatBitPattern
            bytes.append(UInt8(truncatingIfNeeded: raw))
            bytes.append(UInt8(truncatingIfNeeded: raw >> 8))
            bytes.append(UInt8(truncatingIfNeeded: raw >> 16))
            bytes.append(UInt8(truncatingIfNeeded: raw >> 24))
        }
        let data = makeKTX2Data(
            vkFormat: 109,
            width: 1,
            height: 1,
            levels: [bytes],
            typeSize: 16,
        )
        let texture = try KTX2Loader().parse(data)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == FloatType)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(texture.mipmaps[0].data?.kind == .float32)
        #expect(texture.mipmaps[0].data?.toArray() == [0.5, 0.25, 0.125, 1])
    }

    @Test("parse cubemap texture")
    func parseCubemap() throws {
        var pixels: [UInt8] = []
        for face in 0..<6 {
            pixels.append(contentsOf: [UInt8(face * 10), 0, 0, 255])
        }
        let data = makeKTX2Data(
            vkFormat: 37,
            width: 1,
            height: 1,
            levels: [pixels],
            faceCount: 6,
        )
        let texture = try KTX2Loader().parse(data)
        #expect(texture.width == 1)
        #expect(texture.height == 1)
        #expect(texture.mipmaps.isEmpty)
        guard case .compressedCube(let faces)? = texture.image else {
            Issue.record("Expected a compressed cube image source")
            return
        }
        #expect(faces.count == 6)
        #expect(faces[2].mipmaps.count == 1)
        #expect(faces[2].mipmaps[0].data?.toArray() == [20, 0, 0, 255])
    }

    @Test("unsupported formats and supercompression throw typed errors")
    func unsupportedErrors() throws {
        let valid = makeKTX2Data(vkFormat: 37, width: 1, height: 1, levels: [[1, 2, 3, 4]])
        #expect(throws: KTX2LoaderError.self) {
            _ = try KTX2Loader().parse(Data("not a ktx2 file".utf8))
        }
        let basis = makeKTX2Data(
            vkFormat: 0,
            width: 1,
            height: 1,
            levels: [[1, 2, 3, 4]],
            supercompressionScheme: 1,
        )
        do {
            _ = try KTX2Loader().parse(basis)
            Issue.record("Expected Basis transcoding failure")
        } catch let error as KTX2LoaderError {
            #expect(error == .basisTranscodingUnavailable)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        let zstdFrame = try Data(base64Encoded: "KLUv/SQEIQAAAQIDBNEuqaI=")!.map { UInt8($0) }
        let zstd = makeKTX2Data(
            vkFormat: 37,
            width: 1,
            height: 1,
            levels: [zstdFrame],
            supercompressionScheme: 2,
        )
        let zstdTexture = try KTX2Loader().parse(zstd)
        #expect(zstdTexture.width == 1)
        #expect(zstdTexture.mipmaps.count == 1)
        #expect(zstdTexture.mipmaps[0].data?.toArray() == [1, 2, 3, 4])
        let unsupported = makeKTX2Data(
            vkFormat: 37,
            width: 1,
            height: 1,
            levels: [[1, 2, 3, 4]],
            supercompressionScheme: 3,
        )
        do {
            _ = try KTX2Loader().parse(unsupported)
            Issue.record("Expected unsupported supercompression")
        } catch let error as KTX2LoaderError {
            #expect(error == .unsupportedSupercompression(3))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        let halfFormat = makeKTX2Data(
            vkFormat: 97,
            width: 1,
            height: 1,
            levels: [[0, 0, 0, 0, 0, 0, 0, 0]],
        )
        do {
            _ = try KTX2Loader().parse(halfFormat)
            Issue.record("Expected unsupported format")
        } catch let error as KTX2LoaderError {
            #expect(error == .unsupportedFormat(97))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        var shortData = valid
        shortData = shortData.dropLast(2)
        #expect(throws: KTX2LoaderError.self) {
            _ = try KTX2Loader().parse(Data(shortData))
        }
    }

    @Test("parse callbacks")
    func parseCallbacks() {
        let data = makeKTX2Data(vkFormat: 37, width: 1, height: 1, levels: [[1, 2, 3, 4]])
        var loaded: CompressedTexture?
        var failure: Error?
        KTX2Loader().parse(
            data,
            onLoad: { texture in loaded = texture },
            onError: { error in failure = error },
        )
        #expect(loaded?.width == 1)
        #expect(failure == nil)

        var badFailure: Error?
        KTX2Loader().parse(
            Data("bad".utf8),
            onLoad: { _ in Issue.record("Unexpected success") },
            onError: { error in badFailure = error },
        )
        #expect(badFailure is KTX2LoaderError)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let data = makeKTX2Data(vkFormat: 43, width: 1, height: 1, levels: [[1, 2, 3, 255]])
        let url = try writeTemporaryFile(name: "texture.ktx2", data: data, in: directory)

        let texture = try await KTX2Loader().loadAsync(url.path)
        #expect(texture.width == 1)
        #expect(texture.colorSpace == SRGBColorSpace)
        #expect(texture.mipmaps[0].data?.toArray() == [1, 2, 3, 255])

        let untyped = try await KTX2Loader().loadAsync(url.path, nil) as? CompressedTexture
        #expect(untyped?.width == 1)

        let callback = try await awaitLoaderCallback {
            (onLoad: @escaping (CompressedTexture) -> Void, onError: @escaping (Error) -> Void) in
            KTX2Loader().load(url.path, onLoad, nil, onError)
        }
        #expect(callback.width == 1)
        #expect(callback.mipmaps.count == 1)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.ktx2", data: Data("broken".utf8), in: directory)
        await #expect(throws: KTX2LoaderError.self) {
            _ = try await KTX2Loader().loadAsync(url.path)
        }
    }
}
