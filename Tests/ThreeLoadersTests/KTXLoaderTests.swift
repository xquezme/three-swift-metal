import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("KTXLoader")
struct KTXLoaderTests {
    private func appendUInt32(_ data: inout Data, _ value: UInt32, littleEndian: Bool) {
        let bytes: [UInt8] =
            littleEndian
            ? [
                UInt8(value & 0xff), UInt8((value >> 8) & 0xff), UInt8((value >> 16) & 0xff),
                UInt8((value >> 24) & 0xff),
            ]
            : [
                UInt8((value >> 24) & 0xff), UInt8((value >> 16) & 0xff), UInt8((value >> 8) & 0xff),
                UInt8(value & 0xff),
            ]
        data.append(contentsOf: bytes)
    }

    @Test("Parses KTX header and mip levels")
    func parse() throws {
        var data = Data([0xAB, 0x4B, 0x54, 0x58, 0x20, 0x31, 0x31, 0xBB, 0x0D, 0x0A, 0x1A, 0x0A])
        appendUInt32(&data, 0x0403_0201, littleEndian: true)
        appendUInt32(&data, 0, littleEndian: true)
        appendUInt32(&data, 1, littleEndian: true)
        appendUInt32(&data, 0, littleEndian: true)
        appendUInt32(&data, 33776, littleEndian: true)
        appendUInt32(&data, 0x1907, littleEndian: true)
        appendUInt32(&data, 4, littleEndian: true)
        appendUInt32(&data, 4, littleEndian: true)
        appendUInt32(&data, 0, littleEndian: true)
        appendUInt32(&data, 0, littleEndian: true)
        appendUInt32(&data, 1, littleEndian: true)
        appendUInt32(&data, 2, littleEndian: true)
        appendUInt32(&data, 8, littleEndian: true)
        data.append(contentsOf: [UInt8](repeating: 0, count: 8))
        appendUInt32(&data, 12, littleEndian: true)
        data.append(contentsOf: [UInt8](repeating: 0x7F, count: 12))
        appendUInt32(&data, 8, littleEndian: true)
        data.append(contentsOf: [UInt8](repeating: 0x22, count: 8))
        let result = try KTXLoader().parse(data, true)
        #expect(result.width == 4)
        #expect(result.height == 4)
        #expect(result.format == RGB_S3TC_DXT1_Format)
        #expect(result.mipmapCount == 2)
        #expect(result.mipmaps.count == 2)
        #expect(result.mipmaps[0].width == 4)
        #expect(result.mipmaps[0].height == 4)
        #expect(result.mipmaps[0].data?.toArray() == [CGFloat](repeating: 0x7F, count: 12))
        #expect(result.mipmaps[1].width == 2)
        #expect(result.mipmaps[1].height == 2)
        #expect(result.mipmaps[1].data?.toArray() == [CGFloat](repeating: 0x22, count: 8))
    }

    @Test("Rejects invalid KTX data")
    func invalid() {
        #expect(throws: (any Error).self) {
            _ = try KTXLoader().parse(Data([0, 1, 2]))
        }
    }
}
