import Foundation

/// Pure-Swift encoder for DEFLATE streams and their zlib and gzip containers.
///
/// The encoder emits a single fixed-Huffman block with hash-chain LZ77 matching
/// and produces deterministic output with zero timestamps.
public enum Deflate: Sendable {
    private static let lengthBase = [
        3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31,
        35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258,
    ]
    private static let lengthExtra = [
        0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2,
        3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0,
    ]
    private static let distanceBase = [
        1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193,
        257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577,
    ]
    private static let distanceExtra = [
        0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
        7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13,
    ]

    /// Compresses `data` in the given container `format`.
    ///
    /// The default format is `CompressionFormat.zlib`. Pass `.deflate` for a raw
    /// DEFLATE stream or `.gzip` for a deterministic gzip stream with zero
    /// modification time.
    public static func compress(_ data: Data, format: CompressionFormat = .zlib) -> Data {
        let compressed = deflate([UInt8](data))
        switch format {
        case .deflate:
            return Data(compressed)
        case .zlib:
            var output: [UInt8] = [0x78, 0x9C]
            output.append(contentsOf: compressed)
            let checksum = Adler32.checksum(data)
            output.append(UInt8(truncatingIfNeeded: checksum >> 24))
            output.append(UInt8(truncatingIfNeeded: checksum >> 16))
            output.append(UInt8(truncatingIfNeeded: checksum >> 8))
            output.append(UInt8(truncatingIfNeeded: checksum))
            return Data(output)
        case .gzip:
            var output: [UInt8] = [0x1F, 0x8B, 0x08, 0x00, 0, 0, 0, 0, 0, 0xFF]
            output.append(contentsOf: compressed)
            let checksum = CRC32.checksum(data)
            let size = UInt32(truncatingIfNeeded: data.count)
            for shift in 0..<4 {
                output.append(UInt8(truncatingIfNeeded: checksum >> UInt32(shift * 8)))
            }
            for shift in 0..<4 {
                output.append(UInt8(truncatingIfNeeded: size >> UInt32(shift * 8)))
            }
            return Data(output)
        }
    }

    private static func deflate(_ bytes: [UInt8]) -> [UInt8] {
        var writer = BitWriter()
        writer.write(1, bits: 1)
        writer.write(1, bits: 2)

        let count = bytes.count
        let hashSize = 1 << 15
        var head = [Int](repeating: -1, count: hashSize)
        var previous = [Int](repeating: -1, count: count)
        var position = 0

        func hash(_ index: Int) -> Int {
            ((Int(bytes[index]) << 10) ^ (Int(bytes[index + 1]) << 5) ^ Int(bytes[index + 2])) & (hashSize - 1)
        }

        while position < count {
            var bestLength = 0
            var bestDistance = 0
            if position + 2 < count {
                let bucket = hash(position)
                var candidate = head[bucket]
                var chain = 0
                let maximumLength = min(258, count - position)
                while candidate >= 0 && chain < 24 {
                    let distance = position - candidate
                    if distance > 32_768 { break }
                    var length = 0
                    while length < maximumLength && bytes[candidate + length] == bytes[position + length] {
                        length += 1
                    }
                    if length > bestLength {
                        bestLength = length
                        bestDistance = distance
                        if length == maximumLength { break }
                    }
                    candidate = previous[candidate]
                    chain += 1
                }
            }

            if bestLength >= 3 {
                emitLength(bestLength, to: &writer)
                emitDistance(bestDistance, to: &writer)
                for offset in 0..<bestLength {
                    let index = position + offset
                    if index + 2 < count {
                        let bucket = hash(index)
                        previous[index] = head[bucket]
                        head[bucket] = index
                    }
                }
                position += bestLength
            } else {
                emitSymbol(Int(bytes[position]), to: &writer)
                if position + 2 < count {
                    let bucket = hash(position)
                    previous[position] = head[bucket]
                    head[bucket] = position
                }
                position += 1
            }
        }

        emitSymbol(256, to: &writer)
        writer.align()
        return writer.bytes
    }

    private static func emitSymbol(_ symbol: Int, to writer: inout BitWriter) {
        switch symbol {
        case 0...143:
            writer.writeHuffman(UInt32(0x30 + symbol), bits: 8)
        case 144...255:
            writer.writeHuffman(UInt32(0x190 + symbol - 144), bits: 9)
        case 256...279:
            writer.writeHuffman(UInt32(symbol - 256), bits: 7)
        default:
            writer.writeHuffman(UInt32(0xC0 + symbol - 280), bits: 8)
        }
    }

    private static func emitLength(_ length: Int, to writer: inout BitWriter) {
        var index = lengthBase.count - 1
        while index > 0 && lengthBase[index] > length {
            index -= 1
        }
        emitSymbol(257 + index, to: &writer)
        let extra = lengthExtra[index]
        if extra > 0 {
            writer.write(UInt32(length - lengthBase[index]), bits: extra)
        }
    }

    private static func emitDistance(_ distance: Int, to writer: inout BitWriter) {
        var index = distanceBase.count - 1
        while index > 0 && distanceBase[index] > distance {
            index -= 1
        }
        writer.writeHuffman(UInt32(index), bits: 5)
        let extra = distanceExtra[index]
        if extra > 0 {
            writer.write(UInt32(distance - distanceBase[index]), bits: extra)
        }
    }

    private struct BitWriter {
        var bytes: [UInt8] = []
        private var buffer: UInt32 = 0
        private var count = 0

        mutating func write(_ value: UInt32, bits: Int) {
            guard bits > 0 else { return }
            let mask: UInt32 = bits == 32 ? .max : (1 << UInt32(bits)) - 1
            buffer |= (value & mask) << UInt32(count)
            count += bits
            while count >= 8 {
                bytes.append(UInt8(truncatingIfNeeded: buffer))
                buffer >>= 8
                count -= 8
            }
        }

        mutating func writeHuffman(_ code: UInt32, bits: Int) {
            var reversed: UInt32 = 0
            var value = code
            for _ in 0..<bits {
                reversed = (reversed << 1) | (value & 1)
                value >>= 1
            }
            write(reversed, bits: bits)
        }

        mutating func align() {
            if count > 0 {
                bytes.append(UInt8(truncatingIfNeeded: buffer))
                buffer = 0
                count = 0
            }
        }
    }
}
