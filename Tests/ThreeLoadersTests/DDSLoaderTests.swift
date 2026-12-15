import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("DDSLoader")
struct DDSLoaderTests {
    private func appendUInt32(_ data: inout Data, _ value: UInt32) {
        data.append(contentsOf: [
            UInt8(value & 0xff),
            UInt8((value >> 8) & 0xff),
            UInt8((value >> 16) & 0xff),
            UInt8((value >> 24) & 0xff),
        ])
    }

    private func fourCC(_ value: String) -> UInt32 {
        let codes = Array(value.utf8)
        return UInt32(codes[0]) | (UInt32(codes[1]) << 8) | (UInt32(codes[2]) << 16) | (UInt32(codes[3]) << 24)
    }

    private func makeDDS(fourCCValue: UInt32, width: UInt32 = 4, height: UInt32 = 4) -> Data {
        var data = Data()
        appendUInt32(&data, 0x2053_4444)
        appendUInt32(&data, 124)
        appendUInt32(&data, 0)
        appendUInt32(&data, height)
        appendUInt32(&data, width)
        while data.count < 128 {
            appendUInt32(&data, 0)
        }
        if fourCCValue == fourCC("DX10") {
            // DX10 fourCC lives in the pixel format at offset 84.
        }
        var bytes = [UInt8](data)
        let ccLE = [
            UInt8(fourCCValue & 0xff), UInt8((fourCCValue >> 8) & 0xff), UInt8((fourCCValue >> 16) & 0xff),
            UInt8((fourCCValue >> 24) & 0xff),
        ]
        bytes.replaceSubrange(84..<88, with: ccLE)
        var result = Data(bytes)
        if fourCCValue == fourCC("DX10") {
            appendUInt32(&result, 0)
            appendUInt32(&result, 0)
            appendUInt32(&result, 0)
            appendUInt32(&result, 95)
            appendUInt32(&result, 0)
        }
        result.append(contentsOf: [UInt8](repeating: 0xAB, count: fourCCValue == fourCC("DXT1") ? 8 : 16))
        return result
    }

    @Test("Parses DXT1 blocks")
    func parseDXT1() throws {
        let data = makeDDS(fourCCValue: fourCC("DXT1"))
        let result = try DDSLoader().parse(data, true)
        #expect(result.width == 4)
        #expect(result.height == 4)
        #expect(result.format == RGB_S3TC_DXT1_Format)
        #expect(result.mipmapCount == 1)
        #expect(result.mipmaps.count == 1)
        #expect(result.mipmaps[0].data?.toArray() == [CGFloat](repeating: 0xAB, count: 8))
    }

    @Test("Parses uncompressed RGBA pixels")
    func parseUncompressed() throws {
        var data = makeDDS(fourCCValue: 0, width: 1, height: 1)
        // Convert header masks to ARGB layout: offsets 92..108 map to bit masks.
        var bytes = [UInt8](data.prefix(128))
        let bitCount: UInt32 = 32
        let rMask: UInt32 = 0x00ff_0000
        let gMask: UInt32 = 0x0000_ff00
        let bMask: UInt32 = 0x0000_00ff
        let aMask: UInt32 = 0xff00_0000
        for (index, value) in [(88, bitCount), (92, rMask), (96, gMask), (100, bMask), (104, aMask)] {
            bytes[index] = UInt8(value & 0xff)
            bytes[index + 1] = UInt8((value >> 8) & 0xff)
            bytes[index + 2] = UInt8((value >> 16) & 0xff)
            bytes[index + 3] = UInt8((value >> 24) & 0xff)
        }
        data = Data(bytes) + Data([1, 2, 3, 4])
        let result = try DDSLoader().parse(data, true)
        #expect(result.format == RGBAFormat)
        #expect(result.mipmaps[0].data?.toArray() == [3, 2, 1, 4])
    }

    @Test("Rejects invalid magic")
    func invalid() {
        #expect(throws: (any Error).self) {
            _ = try DDSLoader().parse(Data([0, 1, 2]))
        }
    }
}
