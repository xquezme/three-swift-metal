import Foundation
import Testing
import ThreeCodecs

@Suite("DEFLATE compressor")
struct DeflateTests {
    private func randomBytes(_ count: Int, seed: UInt64 = 0x1234_5678) -> Data {
        var state = seed
        var bytes: [UInt8] = []
        bytes.reserveCapacity(count)
        for _ in 0..<count {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            bytes.append(UInt8(truncatingIfNeeded: state >> 32))
        }
        return Data(bytes)
    }

    @Test("zlib, raw DEFLATE, and gzip round trip through Inflate")
    func roundTrip() throws {
        let samples: [Data] = [
            Data(),
            Data([0]),
            Data("hello hello hello hello".utf8),
            Data(repeating: 0x41, count: 10_000),
            Data((0..<4096).map { UInt8(($0 * 31) & 0xFF) }),
            randomBytes(777),
        ]
        for format in [CompressionFormat.deflate, .zlib, .gzip] {
            for sample in samples {
                let compressed = Deflate.compress(sample, format: format)
                let inflated = try Inflate.decompress(compressed, format: format)
                #expect(inflated == sample)
            }
        }
    }

    @Test("repetitive data compresses and output is deterministic")
    func compressionRatio() throws {
        let sample = Data(repeating: UInt8(0x61), count: 20_000)
        let first = Deflate.compress(sample, format: .zlib)
        let second = Deflate.compress(sample, format: .zlib)
        #expect(first == second)
        #expect(first.count < sample.count / 10)
        #expect(try Inflate.decompress(first, format: .zlib) == sample)
    }

    @Test("zlib header and checksum are valid")
    func zlibHeader() throws {
        let sample = Data("three swift".utf8)
        let compressed = Deflate.compress(sample, format: .zlib)
        #expect(compressed.count >= 6)
        let header = (Int(compressed[compressed.startIndex]) << 8) | Int(compressed[compressed.startIndex + 1])
        #expect(header % 31 == 0)
        #expect(compressed[compressed.startIndex] & 0x0F == 8)
        let trailerStart = compressed.count - 4
        var expected: UInt32 = 0
        for index in 0..<4 {
            expected = (expected << 8) | UInt32(compressed[compressed.startIndex + trailerStart + index])
        }
        #expect(expected == Adler32.checksum(sample))
    }

    @Test("gzip header and trailer are deterministic")
    func gzipHeader() throws {
        let sample = Data("abcabcabc".utf8)
        let compressed = Deflate.compress(sample, format: .gzip)
        #expect(Array(compressed.prefix(10)) == [0x1F, 0x8B, 0x08, 0x00, 0, 0, 0, 0, 0, 0xFF])
        let trailerStart = compressed.count - 8
        var crc: UInt32 = 0
        var size: UInt32 = 0
        for index in 0..<4 {
            crc |= UInt32(compressed[compressed.startIndex + trailerStart + index]) << UInt32(index * 8)
            size |= UInt32(compressed[compressed.startIndex + trailerStart + 4 + index]) << UInt32(index * 8)
        }
        #expect(crc == CRC32.checksum(sample))
        #expect(size == UInt32(sample.count))
    }
}
