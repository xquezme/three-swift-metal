import Foundation

/// Compression container formats supported by `Inflate`.
public enum CompressionFormat: Sendable {
    /// Raw DEFLATE data as defined by RFC 1951, with no container or checksum.
    case deflate
    /// zlib data as defined by RFC 1950, with a two-byte header and Adler-32 trailer.
    case zlib
    /// gzip data as defined by RFC 1952, with a variable header and CRC-32/ISIZE trailer.
    case gzip
}

/// Errors thrown while decompressing invalid or unsupported streams.
public enum InflateError: Error, Equatable, Sendable {
    /// The zlib header is malformed or requests an unsupported feature.
    case invalidHeader
    /// A DEFLATE block uses the reserved block type.
    case invalidBlockType
    /// A stored block's length and complement do not match.
    case invalidStoredLength
    /// A Huffman tree or Huffman code in the stream is invalid.
    case invalidHuffmanTree
    /// A back-reference points outside the decoded output or uses an invalid distance code.
    case invalidDistance
    /// The input ended before the stream was complete.
    case truncatedInput
    /// A zlib Adler-32, gzip CRC-32, gzip header CRC, or gzip ISIZE value does not match.
    case checksumMismatch
    /// The gzip header has a bad magic, compression method, or reserved flag bits.
    case invalidGzipHeader
}

/// Pure-Swift decoder for DEFLATE streams and their zlib and gzip containers.
public enum Inflate: Sendable {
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
    private static let codeLengthOrder = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]

    /// Decompresses `data` in the given container `format`.
    ///
    /// The default format is `CompressionFormat.zlib`. Raw DEFLATE and gzip
    /// streams are supported by passing `.deflate` and `.gzip` respectively.
    /// Throws an `InflateError` when the input is truncated, malformed, or fails
    /// its container checksum.
    public static func decompress(_ data: Data, format: CompressionFormat = .zlib) throws -> Data {
        let bytes = [UInt8](data)
        switch format {
        case .deflate:
            var reader = BitReader(bytes)
            return Data(try inflateBlocks(&reader))
        case .zlib:
            return try inflateZlib(bytes)
        case .gzip:
            return try inflateGzip(bytes)
        }
    }

    private static func inflateBlocks(_ reader: inout BitReader) throws -> [UInt8] {
        var output: [UInt8] = []
        var isFinal = false
        while !isFinal {
            isFinal = try reader.readBits(1) == 1
            let blockType = try reader.readBits(2)
            switch blockType {
            case 0:
                try inflateStored(&reader, output: &output)
            case 1:
                let trees = try fixedTrees()
                try inflateHuffman(&reader, literalTree: trees.literal, distanceTree: trees.distance, output: &output)
            case 2:
                let trees = try dynamicTrees(&reader)
                try inflateHuffman(&reader, literalTree: trees.literal, distanceTree: trees.distance, output: &output)
            default:
                throw InflateError.invalidBlockType
            }
        }
        return output
    }

    private static func inflateStored(_ reader: inout BitReader, output: inout [UInt8]) throws {
        reader.alignToByte()
        let length = try reader.readBits(16)
        let complement = try reader.readBits(16)
        guard length ^ complement == 0xFFFF else { throw InflateError.invalidStoredLength }
        for _ in 0..<length {
            output.append(UInt8(try reader.readBits(8)))
        }
    }

    private static func inflateHuffman(
        _ reader: inout BitReader,
        literalTree: Huffman,
        distanceTree: Huffman,
        output: inout [UInt8],
    ) throws {
        while true {
            let symbol = try literalTree.decode(&reader)
            if symbol < 256 {
                output.append(UInt8(symbol))
            } else if symbol == 256 {
                return
            } else if symbol <= 285 {
                let lengthIndex = symbol - 257
                let length = lengthBase[lengthIndex] + (try reader.readBits(lengthExtra[lengthIndex]))
                guard !distanceTree.isEmpty else { throw InflateError.invalidDistance }
                let distanceSymbol = try distanceTree.decode(&reader)
                guard distanceSymbol < 30 else { throw InflateError.invalidDistance }
                let distance = distanceBase[distanceSymbol] + (try reader.readBits(distanceExtra[distanceSymbol]))
                guard distance <= output.count else { throw InflateError.invalidDistance }
                let sourceStart = output.count - distance
                for offset in 0..<length {
                    output.append(output[sourceStart + offset])
                }
            } else {
                throw InflateError.invalidHuffmanTree
            }
        }
    }

    private static func fixedTrees() throws -> (literal: Huffman, distance: Huffman) {
        var literalLengths = [Int](repeating: 0, count: 288)
        for symbol in 0...143 { literalLengths[symbol] = 8 }
        for symbol in 144...255 { literalLengths[symbol] = 9 }
        for symbol in 256...279 { literalLengths[symbol] = 7 }
        for symbol in 280...287 { literalLengths[symbol] = 8 }
        let distanceLengths = [Int](repeating: 5, count: 32)
        return (
            try Huffman(lengths: literalLengths),
            try Huffman(lengths: distanceLengths),
        )
    }

    private static func dynamicTrees(_ reader: inout BitReader) throws -> (literal: Huffman, distance: Huffman) {
        let literalCount = try reader.readBits(5) + 257
        let distanceCount = try reader.readBits(5) + 1
        let codeLengthCount = try reader.readBits(4) + 4

        var codeLengthLengths = [Int](repeating: 0, count: 19)
        for index in 0..<codeLengthCount {
            codeLengthLengths[codeLengthOrder[index]] = try reader.readBits(3)
        }
        let codeLengthTree = try Huffman(lengths: codeLengthLengths, allowIncomplete: true)

        let total = literalCount + distanceCount
        var lengths = [Int](repeating: 0, count: total)
        var index = 0
        while index < total {
            let symbol = try codeLengthTree.decode(&reader)
            switch symbol {
            case 0...15:
                lengths[index] = symbol
                index += 1
            case 16:
                guard index > 0 else { throw InflateError.invalidHuffmanTree }
                let repeatCount = try reader.readBits(2) + 3
                guard index + repeatCount <= total else { throw InflateError.invalidHuffmanTree }
                let value = lengths[index - 1]
                for _ in 0..<repeatCount {
                    lengths[index] = value
                    index += 1
                }
            case 17:
                let repeatCount = try reader.readBits(3) + 3
                guard index + repeatCount <= total else { throw InflateError.invalidHuffmanTree }
                index += repeatCount
            case 18:
                let repeatCount = try reader.readBits(7) + 11
                guard index + repeatCount <= total else { throw InflateError.invalidHuffmanTree }
                index += repeatCount
            default:
                throw InflateError.invalidHuffmanTree
            }
        }

        let literalLengths = Array(lengths[0..<literalCount])
        let distanceLengths = Array(lengths[literalCount..<total])
        guard literalLengths[256] != 0 else { throw InflateError.invalidHuffmanTree }
        return (
            try Huffman(lengths: literalLengths),
            try Huffman(lengths: distanceLengths, allowEmpty: true),
        )
    }

    private static func inflateZlib(_ bytes: [UInt8]) throws -> Data {
        guard bytes.count >= 2 else { throw InflateError.truncatedInput }
        let cmf = bytes[0]
        let flg = bytes[1]
        let compressionMethod = cmf & 0x0F
        let windowBits = cmf >> 4
        guard compressionMethod == 8, windowBits <= 7 else { throw InflateError.invalidHeader }
        guard (Int(cmf) << 8 | Int(flg)) % 31 == 0 else { throw InflateError.invalidHeader }
        guard flg & 0x20 == 0 else { throw InflateError.invalidHeader }

        var reader = BitReader(bytes, start: 2)
        let output = try inflateBlocks(&reader)
        let trailer = 2 + reader.byteOffset
        guard trailer + 4 <= bytes.count else { throw InflateError.truncatedInput }
        let expected =
            UInt32(bytes[trailer]) << 24
            | UInt32(bytes[trailer + 1]) << 16
            | UInt32(bytes[trailer + 2]) << 8
            | UInt32(bytes[trailer + 3])
        let data = Data(output)
        guard Adler32.checksum(data) == expected else { throw InflateError.checksumMismatch }
        return data
    }

    private static func inflateGzip(_ bytes: [UInt8]) throws -> Data {
        guard bytes.count >= 2 else { throw InflateError.truncatedInput }
        guard bytes[0] == 0x1F, bytes[1] == 0x8B else { throw InflateError.invalidGzipHeader }
        guard bytes.count >= 10 else { throw InflateError.truncatedInput }
        guard bytes[2] == 8 else { throw InflateError.invalidGzipHeader }
        let flags = bytes[3]
        guard flags & 0xE0 == 0 else { throw InflateError.invalidGzipHeader }

        var index = 10
        if flags & 0x04 != 0 {
            guard index + 2 <= bytes.count else { throw InflateError.truncatedInput }
            let extraLength = Int(bytes[index]) | (Int(bytes[index + 1]) << 8)
            index += 2
            guard index + extraLength <= bytes.count else { throw InflateError.truncatedInput }
            index += extraLength
        }
        if flags & 0x08 != 0 {
            while index < bytes.count, bytes[index] != 0 { index += 1 }
            guard index < bytes.count else { throw InflateError.truncatedInput }
            index += 1
        }
        if flags & 0x10 != 0 {
            while index < bytes.count, bytes[index] != 0 { index += 1 }
            guard index < bytes.count else { throw InflateError.truncatedInput }
            index += 1
        }
        if flags & 0x02 != 0 {
            guard index + 2 <= bytes.count else { throw InflateError.truncatedInput }
            let expectedHeaderCRC = UInt16(bytes[index]) | (UInt16(bytes[index + 1]) << 8)
            let actualHeaderCRC = UInt16(truncatingIfNeeded: CRC32.checksum(Data(bytes[0..<index])))
            guard expectedHeaderCRC == actualHeaderCRC else { throw InflateError.checksumMismatch }
            index += 2
        }

        var reader = BitReader(bytes, start: index)
        let output = try inflateBlocks(&reader)
        let trailer = index + reader.byteOffset
        guard trailer + 8 <= bytes.count else { throw InflateError.truncatedInput }
        let expectedCRC =
            UInt32(bytes[trailer])
            | UInt32(bytes[trailer + 1]) << 8
            | UInt32(bytes[trailer + 2]) << 16
            | UInt32(bytes[trailer + 3]) << 24
        let expectedSize =
            UInt32(bytes[trailer + 4])
            | UInt32(bytes[trailer + 5]) << 8
            | UInt32(bytes[trailer + 6]) << 16
            | UInt32(bytes[trailer + 7]) << 24
        let data = Data(output)
        guard CRC32.checksum(data) == expectedCRC else { throw InflateError.checksumMismatch }
        guard UInt64(expectedSize) == UInt64(data.count) else { throw InflateError.checksumMismatch }
        return data
    }
}
