import Foundation
import Testing
import ThreeCodecs

@Suite("Inflate")
struct InflateTests {
    private func flipped(_ data: Data, at index: Int, mask: UInt8 = 0xFF) -> Data {
        var copy = data
        copy[copy.startIndex + index] ^= mask
        return copy
    }

    @Test("stored block")
    func storedBlock() throws {
        let output = try Inflate.decompress(TestVectors.storedRaw, format: .deflate)
        #expect(output == TestVectors.storedPayload)
    }

    @Test("fixed Huffman block")
    func fixedHuffmanBlock() throws {
        let output = try Inflate.decompress(TestVectors.fixedRaw, format: .deflate)
        #expect(output == TestVectors.fixedPayload)
    }

    @Test("dynamic Huffman block with repetitive long text")
    func dynamicHuffmanBlock() throws {
        let output = try Inflate.decompress(TestVectors.dynamicRaw, format: .deflate)
        #expect(output == TestVectors.dynamicPayload)
    }

    @Test("zlib container")
    func zlibContainer() throws {
        #expect(try Inflate.decompress(TestVectors.zlibData, format: .zlib) == TestVectors.zlibPayload)
        #expect(try Inflate.decompress(TestVectors.zlibData) == TestVectors.zlibPayload)
    }

    @Test("gzip container")
    func gzipContainer() throws {
        let output = try Inflate.decompress(TestVectors.gzipData, format: .gzip)
        #expect(output == TestVectors.gzipPayload)
    }

    @Test("gzip header flags")
    func gzipHeaderFlags() throws {
        let output = try Inflate.decompress(TestVectors.gzipFlagsData, format: .gzip)
        #expect(output == TestVectors.gzipFlagsPayload)
    }

    @Test("empty inputs")
    func emptyInputs() throws {
        #expect(try Inflate.decompress(TestVectors.emptyRaw, format: .deflate).isEmpty)
        #expect(try Inflate.decompress(TestVectors.emptyZlib, format: .zlib).isEmpty)
        #expect(try Inflate.decompress(TestVectors.emptyGzip, format: .gzip).isEmpty)
    }

    @Test("round-trip deterministic payloads")
    func roundTripPayloads() throws {
        #expect(TestVectors.roundTrips.count == 8)
        for (index, vector) in TestVectors.roundTrips.enumerated() {
            #expect(try Inflate.decompress(vector.raw, format: .deflate) == vector.payload, "raw \(index)")
            #expect(try Inflate.decompress(vector.zlib, format: .zlib) == vector.payload, "zlib \(index)")
            #expect(try Inflate.decompress(vector.gzip, format: .gzip) == vector.payload, "gzip \(index)")
            #expect(try Inflate.decompress(vector.zlib) == vector.payload, "default \(index)")
        }
    }

    @Test("truncated inputs throw truncatedInput")
    func truncatedInputs() {
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.zlibData.prefix(1)), format: .zlib)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.dynamicRaw.dropLast()), format: .deflate)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.storedRaw.dropLast()), format: .deflate)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.emptyRaw.prefix(1)), format: .deflate)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.zlibData.dropLast(2)), format: .zlib)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.gzipData.prefix(5)), format: .gzip)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.gzipData.dropLast(4)), format: .gzip)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.gzipFlagsData.prefix(18)), format: .gzip)
        }
    }

    @Test("invalid zlib headers")
    func invalidZlibHeaders() {
        let badCheck = flipped(TestVectors.zlibData, at: 1, mask: 0x01)
        #expect(throws: InflateError.invalidHeader) {
            try Inflate.decompress(badCheck, format: .zlib)
        }
        #expect(throws: InflateError.invalidHeader) {
            try Inflate.decompress(Data([0x78, 0x20]), format: .zlib)
        }
        #expect(throws: InflateError.invalidHeader) {
            try Inflate.decompress(Data([0x79, 0x00]), format: .zlib)
        }
        #expect(throws: InflateError.invalidHeader) {
            try Inflate.decompress(Data([0x88, 0x00]), format: .zlib)
        }
    }

    @Test("invalid zlib checksum")
    func invalidZlibChecksum() {
        let badAdler = flipped(TestVectors.zlibData, at: TestVectors.zlibData.count - 1, mask: 0x01)
        #expect(throws: InflateError.checksumMismatch) {
            try Inflate.decompress(badAdler, format: .zlib)
        }
    }

    @Test("invalid gzip headers")
    func invalidGzipHeaders() {
        let badMagic = flipped(TestVectors.gzipData, at: 0, mask: 0x01)
        #expect(throws: InflateError.invalidGzipHeader) {
            try Inflate.decompress(badMagic, format: .gzip)
        }
        let badMethod = flipped(TestVectors.gzipData, at: 2, mask: 0x0F)
        #expect(throws: InflateError.invalidGzipHeader) {
            try Inflate.decompress(badMethod, format: .gzip)
        }
        let reservedFlags = flipped(TestVectors.gzipData, at: 3, mask: 0x20)
        #expect(throws: InflateError.invalidGzipHeader) {
            try Inflate.decompress(reservedFlags, format: .gzip)
        }
        #expect(throws: InflateError.truncatedInput) {
            try Inflate.decompress(Data(TestVectors.gzipData.prefix(1)), format: .gzip)
        }
    }

    @Test("invalid gzip checksums")
    func invalidGzipChecksums() {
        let badCRC = flipped(TestVectors.gzipData, at: TestVectors.gzipData.count - 8, mask: 0x01)
        #expect(throws: InflateError.checksumMismatch) {
            try Inflate.decompress(badCRC, format: .gzip)
        }
        let badSize = flipped(TestVectors.gzipData, at: TestVectors.gzipData.count - 1, mask: 0x01)
        #expect(throws: InflateError.checksumMismatch) {
            try Inflate.decompress(badSize, format: .gzip)
        }
        let badHeaderCRC = flipped(
            TestVectors.gzipFlagsData,
            at: TestVectors.gzipFlagsHeaderCRCOffset,
            mask: 0x01,
        )
        #expect(throws: InflateError.checksumMismatch) {
            try Inflate.decompress(badHeaderCRC, format: .gzip)
        }
    }

    @Test("invalid block types and stored lengths")
    func invalidBlockAndStoredLengths() {
        #expect(throws: InflateError.invalidBlockType) {
            try Inflate.decompress(TestVectors.invalidBlockType, format: .deflate)
        }
        #expect(throws: InflateError.invalidStoredLength) {
            try Inflate.decompress(TestVectors.invalidStoredLength, format: .deflate)
        }
    }

    @Test("invalid distances")
    func invalidDistances() {
        #expect(throws: InflateError.invalidDistance) {
            try Inflate.decompress(TestVectors.invalidDistance, format: .deflate)
        }
        #expect(throws: InflateError.invalidDistance) {
            try Inflate.decompress(TestVectors.invalidDistanceAfterLiteral, format: .deflate)
        }
    }

    @Test("invalid Huffman trees and symbols")
    func invalidHuffmanCodes() {
        #expect(throws: InflateError.invalidHuffmanTree) {
            try Inflate.decompress(TestVectors.invalidHuffmanTree, format: .deflate)
        }
        #expect(throws: InflateError.invalidHuffmanTree) {
            try Inflate.decompress(TestVectors.invalidSymbol286, format: .deflate)
        }
    }
}
