import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeExporters
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

@MainActor
@Suite("KTX2Exporter")
struct KTX2ExporterTests {
    private func uint32(_ data: Data, _ offset: Int) -> UInt32 {
        var value: UInt32 = 0
        for index in 0..<4 {
            value |= UInt32(data[offset + index]) << UInt32(index * 8)
        }
        return value
    }

    private func uint64(_ data: Data, _ offset: Int) -> UInt64 {
        var value: UInt64 = 0
        for index in 0..<8 {
            value |= UInt64(data[offset + index]) << UInt64(index * 8)
        }
        return value
    }

    private func uint16(_ data: Data, _ offset: Int) -> UInt16 {
        UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
    }

    @Test("RGBA unsigned byte sRGB layout")
    func rgbaUnsignedByteSRGB() throws {
        let pixels: [UInt8] = [
            255, 0, 0, 255, 0, 255, 0, 255,
            0, 0, 255, 255, 255, 255, 0, 255,
        ]
        let texture = DataTexture(
            TypedArray.uint8(pixels),
            2,
            2,
            RGBAFormat,
            UnsignedByteType,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            LinearFilter,
            LinearFilter,
            1,
            SRGBColorSpace,
        )
        let data = try KTX2Exporter().parse(texture)
        #expect(data.prefix(12) == Data([171, 75, 84, 88, 32, 50, 48, 187, 13, 10, 26, 10]))
        #expect(uint32(data, 12) == 43)
        #expect(uint32(data, 16) == 1)
        #expect(uint32(data, 20) == 2)
        #expect(uint32(data, 24) == 2)
        #expect(uint32(data, 28) == 0)
        #expect(uint32(data, 32) == 0)
        #expect(uint32(data, 36) == 1)
        #expect(uint32(data, 40) == 1)
        #expect(uint32(data, 44) == 0)
        let dfdOffset = Int(uint32(data, 48))
        let dfdLength = Int(uint32(data, 52))
        let kvdOffset = Int(uint32(data, 56))
        let kvdLength = Int(uint32(data, 60))
        #expect(dfdOffset == 104)
        #expect(dfdLength == 92)
        #expect(kvdOffset == dfdOffset + dfdLength)
        #expect(kvdLength == 24)
        #expect(uint64(data, 64) == 0)
        #expect(uint64(data, 72) == 0)

        let levelOffset = Int(uint64(data, 80))
        let levelLength = Int(uint64(data, 88))
        let levelUncompressed = Int(uint64(data, 96))
        #expect(levelOffset % 4 == 0)
        #expect(levelLength == 16)
        #expect(levelUncompressed == 16)
        #expect(Array(data[levelOffset..<(levelOffset + 16)]) == pixels)
        #expect(data.count == levelOffset + levelLength)

        #expect(uint32(data, dfdOffset) == 92)
        #expect(uint16(data, dfdOffset + 4) == 0)
        #expect(uint16(data, dfdOffset + 6) == 0)
        #expect(uint16(data, dfdOffset + 8) == 2)
        #expect(data[dfdOffset + 12] == 1)
        #expect(data[dfdOffset + 13] == 1)
        #expect(data[dfdOffset + 14] == 2)
        #expect(data[dfdOffset + 20] == 4)
        #expect(data[dfdOffset + 28 + 3] == 0)
        #expect(data[dfdOffset + 28 + 16 + 3] == 1)
        #expect(data[dfdOffset + 28 + 32 + 3] == 2)
        #expect(data[dfdOffset + 28 + 48 + 3] == 31)

        let key = String(decoding: data[(kvdOffset + 4)..<(kvdOffset + 13)], as: UTF8.self)
        #expect(key == "KTXwriter")
        let value = String(decoding: data[(kvdOffset + 14)..<(kvdOffset + 22)], as: UTF8.self)
        #expect(value == "Three.js")
    }

    @Test("float RG two channel and 3D depth")
    func floatRGAnd3D() async throws {
        let values: [CGFloat] = [0.25, -0.5, 1.5, 2]
        let texture = DataTexture(
            TypedArray(values, kind: .float32),
            2,
            1,
            RGFormat,
            FloatType,
        )
        texture.colorSpace = LinearSRGBColorSpace
        let data = try KTX2Exporter().parse(texture)
        #expect(uint32(data, 12) == 103)
        #expect(uint32(data, 16) == 4)
        #expect(uint32(data, 20) == 2)
        #expect(uint32(data, 24) == 1)
        #expect(uint32(data, 28) == 0)
        let dfdOffset = Int(uint32(data, 48))
        let dfdLength = Int(uint32(data, 52))
        #expect(dfdLength == 60)
        #expect(data[dfdOffset + 12] == 1)
        #expect(data[dfdOffset + 13] == 1)
        #expect(data[dfdOffset + 14] == 1)
        #expect(data[dfdOffset + 20] == 8)
        let firstChannelType = data[dfdOffset + 28 + 3]
        #expect(firstChannelType == 192)
        let secondChannelType = data[dfdOffset + 28 + 16 + 3]
        #expect(secondChannelType == 193)
        let lower =
            UInt32(data[dfdOffset + 28 + 8])
            | (UInt32(data[dfdOffset + 28 + 9]) << 8)
            | (UInt32(data[dfdOffset + 28 + 10]) << 16)
            | (UInt32(data[dfdOffset + 28 + 11]) << 24)
        let upper =
            UInt32(data[dfdOffset + 28 + 12])
            | (UInt32(data[dfdOffset + 28 + 13]) << 8)
            | (UInt32(data[dfdOffset + 28 + 14]) << 16)
            | (UInt32(data[dfdOffset + 28 + 15]) << 24)
        #expect(lower == 0xbf80_0000)
        #expect(upper == 0x3f80_0000)
        let levelOffset = Int(uint64(data, 80))
        let levelLength = Int(uint64(data, 88))
        #expect(levelLength == 16)
        var decoded: [CGFloat] = []
        for index in 0..<4 {
            let base = levelOffset + index * 4
            let bits =
                UInt32(data[base])
                | (UInt32(data[base + 1]) << 8)
                | (UInt32(data[base + 2]) << 16)
                | (UInt32(data[base + 3]) << 24)
            decoded.append(CGFloat(floatBits: bits))
        }
        #expect(decoded == values)

        let volume = Data3DTexture(
            TypedArray.uint8([UInt8](repeating: 7, count: 2 * 2 * 2 * 4)),
            2,
            2,
            2,
        )
        let volumeData = try await KTX2Exporter().parseAsync(volume)
        #expect(uint32(volumeData, 12) == 37)
        #expect(uint32(volumeData, 28) == 2)
        #expect(Int(uint64(volumeData, 88)) == 32)
        #expect(uint32(volumeData, 80) == 220)
    }

    @Test("unsupported inputs and formats")
    func errors() {
        let plain = Texture()
        #expect(throws: (any Error).self) {
            _ = try KTX2Exporter().parse(plain)
        }

        let wrongFormat = DataTexture(
            TypedArray.uint8([UInt8](repeating: 0, count: 3)),
            1,
            1,
            RGBFormat,
            UnsignedByteType,
        )
        #expect(throws: (any Error).self) {
            _ = try KTX2Exporter().parse(wrongFormat)
        }

        let badColorSpace = DataTexture(
            TypedArray([CGFloat](repeating: 1, count: 4), kind: .float32),
            1,
            1,
            RGBAFormat,
            FloatType,
        )
        badColorSpace.colorSpace = SRGBColorSpace
        #expect(throws: (any Error).self) {
            _ = try KTX2Exporter().parse(badColorSpace)
        }

        let badType = DataTexture(
            TypedArray([0, 0, 0, 0], kind: .uint16),
            1,
            1,
            RGBAFormat,
            UnsignedShortType,
        )
        #expect(throws: (any Error).self) {
            _ = try KTX2Exporter().parse(badType)
        }
    }

    @Test("Render target readback export")
    func renderTargetReadback() async throws {
        let renderer = try MetalRenderer(offscreenWidth: 2, offscreenHeight: 2)
        let target = try MetalRenderTarget(width: 2, height: 2)
        target.texture.colorSpace = SRGBColorSpace
        renderer.setRenderTarget(target)
        renderer.setClearColor(Color(0xff0000), alpha: 1)
        renderer.clear()
        let data = try await KTX2Exporter().parse(renderer: renderer, renderTarget: target)
        #expect(data.prefix(12) == Data([171, 75, 84, 88, 32, 50, 48, 187, 13, 10, 26, 10]))
        #expect(uint32(data, 20) == 2)
        #expect(uint32(data, 24) == 2)
        let levelOffset = Int(uint64(data, 80))
        #expect(
            Array(data[levelOffset..<(levelOffset + 16)]) == [
                255, 0, 0, 255, 255, 0, 0, 255,
                255, 0, 0, 255, 255, 0, 0, 255,
            ]
        )
    }
}
