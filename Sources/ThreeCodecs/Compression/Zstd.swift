import Foundation

/// Errors thrown while decompressing Zstandard frames.
public enum ZstdError: Error, LocalizedError, Equatable, Sendable {
    /// The frame is malformed or uses an unsupported feature.
    case malformed(String)

    public var message: String {
        switch self {
        case .malformed(let detail): return "Zstd: \(detail)"
        }
    }

    public var errorDescription: String? { message }
}

/// Pure-Swift RFC 8878 Zstandard frame decoder.
///
/// Decodes raw, RLE, and compressed blocks with Huffman literals, FSE sequence
/// tables, repeat offsets, multi-block frames, and optional XXH64 checksum.
///
/// ```js
/// const bytes = zstdDecompress( frame );
/// ```
///
/// ```swift
/// let bytes = try Zstd.decompress(frame)
/// ```
public enum Zstd: Sendable {
    /// Decompresses a single Zstandard frame.
    public static func decompress(
        _ data: Data,
        expectedSize: Int? = nil,
        maxOutputSize: Int = Zstd.defaultMaxOutputSize,
    ) throws -> Data {
        let decoder = ZstdDecoder(maxOutputSize: maxOutputSize)
        return Data(try decoder.decode([UInt8](data), expectedSize: expectedSize))
    }

    /// The maximum output size accepted by default.
    public static let defaultMaxOutputSize = ZstdDecoder.maxOutputSize
}

/// Stateful frame decoder matching the RFC 8878 decoding procedure.
final class ZstdDecoder {
    public static let magic: UInt32 = 0xFD2F_B528
    public static let maxOutputSize = 64 * 1024 * 1024
    public static let maxBlockSize = 128 * 1024

    public let maxOutputSizeValue: Int
    private let hash = Xxh64()
    private let bits = ReverseBitReader()
    private let huffman = HuffmanTable()
    private let literalLengths = FseTable(literalLengthMaxLog)
    private let matchLengths = FseTable(matchLengthMaxLog)
    private let offsets = FseTable(offsetCodeMaxLog)
    private var literalLengthsReady = false
    private var matchLengthsReady = false
    private var offsetsReady = false
    private var repeat1 = 1
    private var repeat2 = 4
    private var repeat3 = 8
    private var literals = [UInt8](repeating: 0, count: ZstdDecoder.maxBlockSize)
    private var literalAt = 0
    private var literalEnd = 0

    init(maxOutputSize: Int = Zstd.defaultMaxOutputSize) {
        self.maxOutputSizeValue = maxOutputSize
    }

    /// Decodes one complete frame; trailing bytes after the frame are rejected.
    func decode(_ source: [UInt8], expectedSize: Int? = nil) throws -> [UInt8] {
        guard source.count >= 6 else { throw ZstdError.malformed("too short to be a zstd frame") }
        let magicValue =
            UInt32(source[0]) | (UInt32(source[1]) << 8) | (UInt32(source[2]) << 16) | (UInt32(source[3]) << 24)
        guard magicValue == ZstdDecoder.magic else { throw ZstdError.malformed("not a zstd frame: bad magic") }

        let descriptor = source[4]
        var at = 5
        let contentSizeFlag = Int(descriptor >> 6)
        let singleSegment = Int((descriptor >> 5) & 1)
        guard ((descriptor >> 3) & 1) == 0 else { throw ZstdError.malformed("frame header reserved bit set") }
        let checksumFlag = Int((descriptor >> 2) & 1)
        let dictionaryFlag = Int(descriptor & 3)
        if singleSegment == 0 { at += 1 }
        guard dictionaryFlag == 0 else { throw ZstdError.malformed("dictionaries are not supported") }

        let contentSizeBytes: Int
        switch contentSizeFlag {
        case 0: contentSizeBytes = singleSegment == 1 ? 1 : 0
        case 1: contentSizeBytes = 2
        case 2: contentSizeBytes = 4
        default: contentSizeBytes = 8
        }
        guard at + contentSizeBytes <= source.count else { throw ZstdError.malformed("truncated frame header") }
        var contentSize: Int?
        if contentSizeBytes > 0 {
            var value: UInt64 = 0
            for k in 0..<contentSizeBytes {
                value |= UInt64(source[at + k]) << UInt64(8 * k)
            }
            var resolved: UInt64 = value
            if contentSizeBytes == 2 { resolved += 256 }
            if resolved > UInt64(Int.max) { throw ZstdError.malformed("frame content size overflows") }
            contentSize = Int(resolved)
            at += contentSizeBytes
        }

        guard let size = contentSize ?? expectedSize else {
            throw ZstdError.malformed("frame declares no content size and none was given")
        }
        guard size >= 0, size <= maxOutputSizeValue else {
            throw ZstdError.malformed("frame declares \(size) bytes, over the maximum")
        }
        if let contentSize, let expectedSize, contentSize != expectedSize {
            throw ZstdError.malformed("frame declares \(contentSize) bytes, not \(expectedSize)")
        }
        var output = [UInt8](repeating: 0, count: size)

        huffman.log = 0
        literalLengthsReady = false
        matchLengthsReady = false
        offsetsReady = false
        repeat1 = 1
        repeat2 = 4
        repeat3 = 8

        var written = 0
        while true {
            guard at + 3 <= source.count else { throw ZstdError.malformed("truncated block header") }
            let header = Int(source[at]) | (Int(source[at + 1]) << 8) | (Int(source[at + 2]) << 16)
            at += 3
            let last = header & 1
            let type = (header >> 1) & 3
            let blockSize = header >> 3
            guard blockSize <= ZstdDecoder.maxBlockSize else {
                throw ZstdError.malformed("block of \(blockSize) bytes is over the maximum")
            }
            switch type {
            case 0:
                guard at + blockSize <= source.count, written + blockSize <= output.count else {
                    throw ZstdError.malformed("raw block does not fit")
                }
                for i in 0..<blockSize { output[written + i] = source[at + i] }
                written += blockSize
                at += blockSize
            case 1:
                guard at < source.count, written + blockSize <= output.count else {
                    throw ZstdError.malformed("RLE block does not fit")
                }
                let value = source[at]
                for i in 0..<blockSize { output[written + i] = value }
                written += blockSize
                at += 1
            case 2:
                guard at + blockSize <= source.count else {
                    throw ZstdError.malformed("truncated compressed block")
                }
                written = try decodeBlock(source, start: at, end: at + blockSize, output: &output, written: written)
                at += blockSize
            default:
                throw ZstdError.malformed("reserved block type")
            }
            if last == 1 { break }
        }

        if checksumFlag == 1 {
            guard at + 4 <= source.count else { throw ZstdError.malformed("truncated content checksum") }
            let stored =
                UInt32(source[at])
                | (UInt32(source[at + 1]) << 8)
                | (UInt32(source[at + 2]) << 16)
                | (UInt32(source[at + 3]) << 24)
            let expected = UInt32(truncatingIfNeeded: Xxh64.digest32(output, length: written))
            guard stored == expected else { throw ZstdError.malformed("the frame checksum does not match") }
            at += 4
        }
        guard written == output.count else {
            throw ZstdError.malformed("frame decoded to \(written) bytes, not \(output.count)")
        }
        guard at == source.count else {
            throw ZstdError.malformed("\(source.count - at) bytes after the frame")
        }
        return output
    }

    private func decodeBlock(
        _ source: [UInt8],
        start: Int,
        end: Int,
        output: inout [UInt8],
        written: Int,
    ) throws -> Int {
        var at = try decodeLiterals(source, start: start, end: end)
        guard at < end else { throw ZstdError.malformed("block has no sequences section") }
        let first = source[at]
        at += 1
        let sequences: Int
        if first == 0 {
            sequences = 0
        } else if first < 128 {
            sequences = Int(first)
        } else if first < 255 {
            guard at < end else { throw ZstdError.malformed("truncated sequence count") }
            sequences = ((Int(first) - 128) << 8) + Int(source[at])
            at += 1
        } else {
            guard at + 2 <= end else { throw ZstdError.malformed("truncated sequence count") }
            sequences = Int(source[at]) + (Int(source[at + 1]) << 8) + 0x7F00
            at += 2
        }
        if sequences == 0 {
            return try copyRemainingLiterals(&output, written: written)
        }
        guard at < end else { throw ZstdError.malformed("truncated compression modes") }
        let modes = source[at]
        at += 1
        guard modes & 3 == 0 else { throw ZstdError.malformed("sequence modes reserved bits set") }
        at = try readSequenceTable(
            literalLengths,
            mode: Int(modes >> 6),
            predefined: literalLengthDefault,
            predefinedLog: 6,
            maxSymbol: literalLengthMaxSymbol,
            source: source,
            at: at,
            end: end,
            ready: literalLengthsReady,
        )
        literalLengthsReady = true
        at = try readSequenceTable(
            offsets,
            mode: Int((modes >> 4) & 3),
            predefined: offsetCodeDefault,
            predefinedLog: 5,
            maxSymbol: offsetCodeMaxSymbol,
            source: source,
            at: at,
            end: end,
            ready: offsetsReady,
        )
        offsetsReady = true
        at = try readSequenceTable(
            matchLengths,
            mode: Int((modes >> 2) & 3),
            predefined: matchLengthDefault,
            predefinedLog: 6,
            maxSymbol: matchLengthMaxSymbol,
            source: source,
            at: at,
            end: end,
            ready: matchLengthsReady,
        )
        matchLengthsReady = true
        return try executeSequences(
            source,
            start: at,
            end: end,
            output: &output,
            written: written,
            sequences: sequences,
        )
    }

    private func readSequenceTable(
        _ table: FseTable,
        mode: Int,
        predefined: [Int],
        predefinedLog: Int,
        maxSymbol: Int,
        source: [UInt8],
        at: Int,
        end: Int,
        ready: Bool,
    ) throws -> Int {
        switch mode {
        case 0:
            buildPredefined(table, values: predefined, accuracyLog: predefinedLog)
            return at
        case 1:
            guard at < end else { throw ZstdError.malformed("truncated RLE sequence table") }
            let value = Int(source[at])
            guard value <= maxSymbol else { throw ZstdError.malformed("RLE sequence symbol \(value) out of range") }
            table.setRle(value)
            return at + 1
        case 2:
            let used = try readFseTable(table, source: source, start: at, end: end, maxSymbol: maxSymbol)
            return at + used
        default:
            guard ready else { throw ZstdError.malformed("repeat mode with no previous table") }
            return at
        }
    }

    private func decodeLiterals(_ source: [UInt8], start: Int, end: Int) throws -> Int {
        guard start < end else { throw ZstdError.malformed("empty compressed block") }
        var at = start
        let header = source[at]
        let type = Int(header & 3)
        let sizeFormat = Int((header >> 2) & 3)

        if type < 2 {
            var regenerated: Int
            if sizeFormat & 1 == 0 {
                regenerated = Int(header >> 3)
                at += 1
            } else if sizeFormat == 1 {
                guard at + 2 <= end else { throw ZstdError.malformed("truncated literals header") }
                regenerated = Int(header >> 4) | (Int(source[at + 1]) << 4)
                at += 2
            } else {
                guard at + 3 <= end else { throw ZstdError.malformed("truncated literals header") }
                regenerated = Int(header >> 4) | (Int(source[at + 1]) << 4) | (Int(source[at + 2]) << 12)
                at += 3
            }
            guard regenerated <= ZstdDecoder.maxBlockSize else {
                throw ZstdError.malformed("\(regenerated) literals is over the maximum")
            }
            if literals.count < regenerated {
                literals = [UInt8](repeating: 0, count: regenerated)
            }
            if type == 0 {
                guard at + regenerated <= end else { throw ZstdError.malformed("truncated raw literals") }
                for i in 0..<regenerated { literals[i] = source[at + i] }
                literalAt = 0
                literalEnd = regenerated
                return at + regenerated
            }
            guard at < end else { throw ZstdError.malformed("truncated RLE literals") }
            let value = source[at]
            for i in 0..<regenerated { literals[i] = value }
            literalAt = 0
            literalEnd = regenerated
            return at + 1
        }

        let regenerated: Int
        let compressed: Int
        let streams: Int
        switch sizeFormat {
        case 0, 1:
            guard at + 3 <= end else { throw ZstdError.malformed("truncated literals header") }
            let value = Int(source[at]) | (Int(source[at + 1]) << 8) | (Int(source[at + 2]) << 16)
            regenerated = (value >> 4) & 0x3FF
            compressed = (value >> 14) & 0x3FF
            streams = sizeFormat == 0 ? 1 : 4
            at += 3
        case 2:
            guard at + 4 <= end else { throw ZstdError.malformed("truncated literals header") }
            let value =
                Int(source[at]) | (Int(source[at + 1]) << 8) | (Int(source[at + 2]) << 16) | (Int(source[at + 3]) << 24)
            regenerated = (value >> 4) & 0x3FFF
            compressed = (value >> 18) & 0x3FFF
            streams = 4
            at += 4
        default:
            guard at + 5 <= end else { throw ZstdError.malformed("truncated literals header") }
            let value =
                Int(source[at])
                | (Int(source[at + 1]) << 8)
                | (Int(source[at + 2]) << 16)
                | (Int(source[at + 3]) << 24)
                | (Int(source[at + 4]) << 32)
            regenerated = (value >> 4) & 0x3FFFF
            compressed = (value >> 22) & 0x3FFFF
            streams = 4
            at += 5
        }
        guard regenerated <= ZstdDecoder.maxBlockSize else {
            throw ZstdError.malformed("\(regenerated) literals is over the maximum")
        }
        guard at + compressed <= end else { throw ZstdError.malformed("truncated compressed literals") }
        if literals.count < regenerated {
            literals = [UInt8](repeating: 0, count: regenerated)
        }
        var streamStart = at
        let streamEnd = at + compressed
        if type == 2 {
            streamStart += try huffman.read(source, start: at, end: streamEnd, bitReader: bits)
        }
        if streams == 1 {
            try huffman.decodeStream(
                reader: bits,
                source: source,
                start: streamStart,
                end: streamEnd,
                output: &literals,
                outStart: 0,
                count: regenerated,
            )
        } else {
            guard streamStart + 6 <= streamEnd else { throw ZstdError.malformed("truncated literals jump table") }
            let one = Int(source[streamStart]) | (Int(source[streamStart + 1]) << 8)
            let two = Int(source[streamStart + 2]) | (Int(source[streamStart + 3]) << 8)
            let three = Int(source[streamStart + 4]) | (Int(source[streamStart + 5]) << 8)
            var from = streamStart + 6
            let four = streamEnd - from - one - two - three
            guard four >= 0 else { throw ZstdError.malformed("literals jump table does not add up") }
            let segment = (regenerated + 3) >> 2
            let sizes = [one, two, three, four]
            var outAt = 0
            for i in 0..<4 {
                let count = i == 3 ? regenerated - 3 * segment : segment
                guard count >= 0 else { throw ZstdError.malformed("literals do not split into four") }
                if count > 0 {
                    try huffman.decodeStream(
                        reader: bits,
                        source: source,
                        start: from,
                        end: from + sizes[i],
                        output: &literals,
                        outStart: outAt,
                        count: count,
                    )
                }
                from += sizes[i]
                outAt += count
            }
        }
        literalAt = 0
        literalEnd = regenerated
        return streamEnd
    }

    private func copyRemainingLiterals(_ output: inout [UInt8], written: Int) throws -> Int {
        let count = literalEnd - literalAt
        guard written + count <= output.count else {
            throw ZstdError.malformed("literals overflow the frame content size")
        }
        if count > 0 {
            for i in 0..<count { output[written + i] = literals[literalAt + i] }
        }
        literalAt = literalEnd
        return written + count
    }

    private func executeSequences(
        _ source: [UInt8],
        start: Int,
        end: Int,
        output: inout [UInt8],
        written: Int,
        sequences: Int,
    ) throws -> Int {
        bits.reset(source, start: start, end: end)
        var llState = bits.read(literalLengths.log)
        var ofState = bits.read(offsets.log)
        var mlState = bits.read(matchLengths.log)
        var at = written
        var r1 = repeat1
        var r2 = repeat2
        var r3 = repeat3

        for n in 0..<sequences {
            let llCode = Int(literalLengths.symbol[llState])
            let mlCode = Int(matchLengths.symbol[mlState])
            let ofCode = Int(offsets.symbol[ofState])
            bits.fill()
            let offsetValue = (1 << ofCode) + bits.read(ofCode)
            let matchLength = matchLengthBaseline[mlCode] + bits.read(Int(matchLengthExtra[mlCode]))
            let literalLength = literalLengthBaseline[llCode] + bits.read(Int(literalLengthExtra[llCode]))

            if n + 1 < sequences {
                bits.fill()
                let llTake = Int(literalLengths.nbBits[llState])
                llState = Int(literalLengths.newState[llState]) + bits.peek(llTake)
                bits.skip(llTake)
                let mlTake = Int(matchLengths.nbBits[mlState])
                mlState = Int(matchLengths.newState[mlState]) + bits.peek(mlTake)
                bits.skip(mlTake)
                let ofTake = Int(offsets.nbBits[ofState])
                ofState = Int(offsets.newState[ofState]) + bits.peek(ofTake)
                bits.skip(ofTake)
            }

            let offset: Int
            if offsetValue > 3 {
                offset = offsetValue - 3
                r3 = r2
                r2 = r1
                r1 = offset
            } else {
                let which = offsetValue - 1 + (literalLength == 0 ? 1 : 0)
                if which == 0 {
                    offset = r1
                } else {
                    let candidate = which == 3 ? r1 - 1 : (which == 1 ? r2 : r3)
                    guard candidate != 0 else { throw ZstdError.malformed("repeated offset of zero") }
                    offset = candidate
                    if which != 1 { r3 = r2 }
                    r2 = r1
                    r1 = offset
                }
            }

            guard literalAt + literalLength <= literalEnd else {
                throw ZstdError.malformed("sequence wants more literals than exist")
            }
            guard at + literalLength + matchLength <= output.count else {
                throw ZstdError.malformed("sequences overflow the content size")
            }
            let from = at + literalLength - offset
            guard from >= 0 else { throw ZstdError.malformed("match reaches before the output") }
            if literalLength > 0 {
                for i in 0..<literalLength { output[at + i] = literals[literalAt + i] }
                at += literalLength
                literalAt += literalLength
            }
            if matchLength < 16 || offset < matchLength {
                var sourceAt = from
                for _ in 0..<matchLength {
                    output[at] = output[sourceAt]
                    at += 1
                    sourceAt += 1
                }
            } else {
                for i in 0..<matchLength { output[at + i] = output[from + i] }
                at += matchLength
            }
        }
        guard !bits.exhausted else { throw ZstdError.malformed("sequence stream ran past its end") }
        repeat1 = r1
        repeat2 = r2
        repeat3 = r3
        return try copyRemainingLiterals(&output, written: at)
    }
}

// MARK: - Reverse and forward bit readers

final class ReverseBitReader {
    private var bytes: [UInt8] = []
    private var start = 0
    private var next = 0
    private var acc: UInt64 = 0
    private var available = 0
    private var padding = 0

    var exhausted: Bool { available < padding }

    func reset(_ bytes: [UInt8], start: Int, end: Int) {
        if end <= start { fatalError("Zstd: empty entropy stream") }
        let last = bytes[end - 1]
        if last == 0 { fatalError("Zstd: entropy stream has no end marker") }
        self.bytes = bytes
        self.start = start
        next = end - 1
        acc = UInt64(last)
        var v = last
        var bits = 0
        while v > 0 {
            bits += 1
            v >>= 1
        }
        available = bits - 1
        padding = 0
    }

    func fill() {
        if available > 48 { return }
        var currentAcc = acc & mask(available)
        var currentAvailable = available
        while currentAvailable <= 24 && next - 4 >= start {
            next -= 4
            let word =
                UInt64(bytes[next])
                | (UInt64(bytes[next + 1]) << 8)
                | (UInt64(bytes[next + 2]) << 16)
                | (UInt64(bytes[next + 3]) << 24)
            currentAcc = (currentAcc << 32) | word
            currentAvailable += 32
        }
        while currentAvailable <= 48 {
            if next > start {
                next -= 1
                currentAcc = (currentAcc << 8) | UInt64(bytes[next])
            } else {
                currentAcc <<= 8
                padding += 8
            }
            currentAvailable += 8
        }
        acc = currentAcc
        available = currentAvailable
    }

    func peek(_ count: Int) -> Int {
        if count == 0 { return 0 }
        return Int((acc >> UInt64(available - count)) & mask(count))
    }

    func skip(_ count: Int) {
        available -= count
    }

    func read(_ count: Int) -> Int {
        if count == 0 { return 0 }
        if available < count { fill() }
        available -= count
        return Int((acc >> UInt64(available)) & mask(count))
    }

    private func mask(_ count: Int) -> UInt64 {
        if count <= 0 { return 0 }
        return (1 << UInt64(count)) - 1
    }
}

struct ForwardBitReader {
    let bytes: [UInt8]
    let end: Int
    var position: Int

    init(_ bytes: [UInt8], end: Int, startByte: Int) {
        self.bytes = bytes
        self.end = end
        self.position = startByte * 8
    }

    func peek32() -> UInt64 {
        let index = position >> 3
        var value: UInt64 = 0
        for k in 0..<5 {
            let at = index + k
            if at < end { value |= UInt64(bytes[at]) << UInt64(8 * k) }
        }
        return value >> UInt64(position & 7)
    }

    mutating func skip(_ count: Int) {
        position += count
    }

    func bytesUsed(startByte: Int) -> Int {
        ((position + 7) >> 3) - startByte
    }
}

// MARK: - FSE

let literalLengthBaseline: [Int] = [
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
    16, 18, 20, 22, 24, 28, 32, 40,
    48, 64, 128, 256, 512, 1024, 2048, 4096,
    8192, 16384, 32768, 65536,
]

let literalLengthExtra: [Int] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    1, 1, 1, 1, 2, 2, 3, 3,
    4, 6, 7, 8, 9, 10, 11, 12,
    13, 14, 15, 16,
]

let matchLengthBaseline: [Int] = [
    3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
    19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34,
    35, 37, 39, 41, 43, 47, 51, 59,
    67, 83, 99, 131, 259, 515, 1027, 2051,
    4099, 8195, 16387, 32771, 65539,
]

let matchLengthExtra: [Int] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    1, 1, 1, 1, 2, 2, 3, 3,
    4, 4, 5, 7, 8, 9, 10, 11,
    12, 13, 14, 15, 16,
]

let literalLengthDefault: [Int] = [
    4, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 1, 1, 1, 1, 1,
    -1, -1, -1, -1,
]

let matchLengthDefault: [Int] = [
    1, 4, 3, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1,
    -1, -1, -1, -1, -1,
]

let offsetCodeDefault: [Int] = [
    1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1,
]

let literalLengthMaxLog = 9
let matchLengthMaxLog = 9
let offsetCodeMaxLog = 8
let literalLengthMaxSymbol = 35
let matchLengthMaxSymbol = 52
let offsetCodeMaxSymbol = 31

final class FseTable {
    let maxLog: Int
    var log = 0
    var symbol: [UInt8]
    var nbBits: [UInt8]
    var newState: [Int]
    var distribution = [Int](repeating: 0, count: 256)
    private var spread: [Int]
    private var next: [Int]

    init(_ maxLog: Int) {
        self.maxLog = maxLog
        let size = 1 << maxLog
        symbol = [UInt8](repeating: 0, count: size)
        nbBits = [UInt8](repeating: 0, count: size)
        newState = [Int](repeating: 0, count: size)
        spread = [Int](repeating: 0, count: size)
        next = [Int](repeating: 0, count: 256)
    }

    func setRle(_ value: Int) {
        log = 0
        symbol[0] = UInt8(value)
        nbBits[0] = 0
        newState[0] = 0
    }

    func build(maxSymbol: Int, accuracyLog: Int) throws {
        guard accuracyLog <= maxLog else {
            throw ZstdError.malformed("FSE accuracy log \(accuracyLog) above \(maxLog)")
        }
        let size = 1 << accuracyLog
        log = accuracyLog
        var highThreshold = size - 1
        for s in 0...maxSymbol {
            let count = distribution[s]
            if count == -1 {
                spread[highThreshold] = s
                highThreshold -= 1
                next[s] = 1
            } else {
                next[s] = count
            }
        }
        let maskValue = size - 1
        let step = (size >> 1) + (size >> 3) + 3
        var position = 0
        for s in 0...maxSymbol {
            let count = distribution[s]
            if count > 0 {
                for _ in 0..<count {
                    spread[position] = s
                    position = (position + step) & maskValue
                    while position > highThreshold {
                        position = (position + step) & maskValue
                    }
                }
            }
        }
        guard position == 0 else { throw ZstdError.malformed("FSE distribution does not fill its table") }
        for state in 0..<size {
            let s = spread[state]
            let nth = next[s]
            next[s] += 1
            var bits = 0
            var v = nth
            while v > 0 {
                bits += 1
                v >>= 1
            }
            let take = accuracyLog - (bits - 1)
            symbol[state] = UInt8(s)
            nbBits[state] = UInt8(take)
            newState[state] = (nth << take) - size
        }
    }
}

func readFseTable(
    _ table: FseTable,
    source: [UInt8],
    start: Int,
    end: Int,
    maxSymbol: Int,
) throws -> Int {
    var bits = ForwardBitReader(source, end: end, startByte: start)
    for s in 0...maxSymbol { table.distribution[s] = 0 }
    let accuracyLog = Int(bits.peek32() & 0xF) + 5
    bits.skip(4)
    guard accuracyLog <= table.maxLog else {
        throw ZstdError.malformed("FSE accuracy log \(accuracyLog) above \(table.maxLog)")
    }
    var remaining = (1 << accuracyLog) + 1
    var threshold = 1 << accuracyLog
    var nbBits = accuracyLog + 1
    var symbol = 0
    var previousZero = false
    while remaining > 1 && symbol <= maxSymbol {
        if previousZero {
            var repeatCount = 0
            while true {
                let flag = Int(bits.peek32() & 3)
                bits.skip(2)
                repeatCount += flag
                if flag != 3 { break }
            }
            while repeatCount > 0 {
                guard symbol <= maxSymbol else { throw ZstdError.malformed("FSE zero run past the last symbol") }
                table.distribution[symbol] = 0
                symbol += 1
                repeatCount -= 1
            }
            previousZero = false
            continue
        }
        let value = bits.peek32()
        let small = (2 * threshold - 1) - remaining
        var count: Int
        if Int(value & UInt64(threshold - 1)) < small {
            count = Int(value & UInt64(threshold - 1))
            bits.skip(nbBits - 1)
        } else {
            count = Int(value & UInt64(2 * threshold - 1))
            if count >= threshold { count -= small }
            bits.skip(nbBits)
        }
        count -= 1
        remaining -= count < 0 ? -count : count
        table.distribution[symbol] = count
        symbol += 1
        previousZero = count == 0
        while remaining < threshold {
            nbBits -= 1
            threshold >>= 1
        }
    }
    guard remaining == 1 else { throw ZstdError.malformed("FSE distribution is short") }
    try table.build(maxSymbol: symbol - 1, accuracyLog: accuracyLog)
    return bits.bytesUsed(startByte: start)
}

func buildPredefined(_ table: FseTable, values: [Int], accuracyLog: Int) {
    for s in 0..<values.count { table.distribution[s] = values[s] }
    try? table.build(maxSymbol: values.count - 1, accuracyLog: accuracyLog)
}

func fseDecodeInterleaved(
    _ table: FseTable,
    bits: ReverseBitReader,
    output: inout [UInt8],
    outStart: Int,
    outLimit: Int,
) throws -> Int {
    var state1 = bits.read(table.log)
    var state2 = bits.read(table.log)
    var at = outStart
    while true {
        guard at + 3 <= outLimit else { throw ZstdError.malformed("FSE stream longer than its output allows") }
        output[at] = table.symbol[state1]
        at += 1
        bits.fill()
        state1 = table.newState[state1] + bits.read(Int(table.nbBits[state1]))
        if bits.exhausted {
            output[at] = table.symbol[state2]
            at += 1
            break
        }
        output[at] = table.symbol[state2]
        at += 1
        bits.fill()
        state2 = table.newState[state2] + bits.read(Int(table.nbBits[state2]))
        if bits.exhausted {
            output[at] = table.symbol[state1]
            at += 1
            break
        }
    }
    return at - outStart
}

// MARK: - Huffman

final class HuffmanTable {
    static let maxLog = 12
    static let maxSymbols = 256

    var entries = [UInt16](repeating: 0, count: 1 << HuffmanTable.maxLog)
    var log = 0
    private var weights = [UInt8](repeating: 0, count: HuffmanTable.maxSymbols)
    private var rankCount = [Int](repeating: 0, count: HuffmanTable.maxLog + 2)
    private var rankStart = [Int](repeating: 0, count: HuffmanTable.maxLog + 2)
    private let weightTable = FseTable(6)

    func read(_ source: [UInt8], start: Int, end: Int, bitReader: ReverseBitReader) throws -> Int {
        guard start < end else { throw ZstdError.malformed("literals section has no tree") }
        let header = source[start]
        let nbWeights: Int
        let used: Int
        if header >= 128 {
            nbWeights = Int(header) - 127
            let packed = (nbWeights + 1) >> 1
            guard start + 1 + packed <= end else { throw ZstdError.malformed("truncated Huffman weights") }
            var i = 0
            while i < nbWeights {
                let byte = source[start + 1 + (i >> 1)]
                weights[i] = byte >> 4
                if i + 1 < nbWeights { weights[i + 1] = byte & 0xF }
                i += 2
            }
            used = 1 + packed
        } else {
            let size = Int(header)
            guard start + 1 + size <= end else { throw ZstdError.malformed("truncated Huffman weight stream") }
            let consumed = try readFseTable(
                weightTable,
                source: source,
                start: start + 1,
                end: start + 1 + size,
                maxSymbol: 255,
            )
            bitReader.reset(source, start: start + 1 + consumed, end: start + 1 + size)
            nbWeights = try fseDecodeInterleaved(
                weightTable,
                bits: bitReader,
                output: &weights,
                outStart: 0,
                outLimit: HuffmanTable.maxSymbols,
            )
            used = 1 + size
        }
        try buildFromWeights(nbWeights)
        return used
    }

    private func buildFromWeights(_ nbWeights: Int) throws {
        guard nbWeights >= 1, nbWeights < HuffmanTable.maxSymbols else {
            throw ZstdError.malformed("Huffman table with \(nbWeights) weights")
        }
        var total = 0
        for i in 0..<nbWeights {
            let weight = Int(weights[i])
            guard weight <= HuffmanTable.maxLog else {
                throw ZstdError.malformed("Huffman weight \(weight) out of range")
            }
            if weight > 0 { total += 1 << (weight - 1) }
        }
        guard total > 0 else { throw ZstdError.malformed("Huffman table with no used symbol") }
        var tableLog = 0
        var v = total
        while v > 0 {
            tableLog += 1
            v >>= 1
        }
        guard tableLog <= HuffmanTable.maxLog else {
            throw ZstdError.malformed("Huffman table log \(tableLog) above \(HuffmanTable.maxLog)")
        }
        let size = 1 << tableLog
        let rest = size - total
        guard rest & (rest - 1) == 0 else {
            throw ZstdError.malformed("Huffman weights do not complete a tree")
        }
        var restBits = 0
        var rv = rest
        while rv > 0 {
            restBits += 1
            rv >>= 1
        }
        weights[nbWeights] = UInt8(restBits)
        let nbSymbols = nbWeights + 1
        log = tableLog
        for n in 0..<rankCount.count { rankCount[n] = 0 }
        for s in 0..<nbSymbols {
            let weight = Int(weights[s])
            if weight > 0 { rankCount[tableLog + 1 - weight] += 1 }
        }
        var start = 0
        var n = tableLog
        while n >= 1 {
            rankStart[n] = start
            start += rankCount[n] << (tableLog - n)
            n -= 1
        }
        guard start == size else { throw ZstdError.malformed("Huffman ranks do not fill the table") }
        for s in 0..<nbSymbols {
            let weight = Int(weights[s])
            if weight == 0 { continue }
            let length = tableLog + 1 - weight
            let span = 1 << (weight - 1)
            var at = rankStart[length]
            rankStart[length] = at + span
            let entry = UInt16(s) | UInt16(length << 8)
            for _ in 0..<span {
                entries[at] = entry
                at += 1
            }
        }
    }

    func decodeStream(
        reader: ReverseBitReader,
        source: [UInt8],
        start: Int,
        end: Int,
        output: inout [UInt8],
        outStart: Int,
        count: Int,
    ) throws {
        guard log != 0 else { throw ZstdError.malformed("literals coded with no Huffman table") }
        reader.reset(source, start: start, end: end)
        var at = outStart
        let stop = outStart + count
        let groups = stop - 4
        while at <= groups {
            reader.fill()
            var entry = Int(entries[reader.peek(log)])
            output[at] = UInt8(entry & 0xFF)
            at += 1
            reader.skip(entry >> 8)
            entry = Int(entries[reader.peek(log)])
            output[at] = UInt8(entry & 0xFF)
            at += 1
            reader.skip(entry >> 8)
            entry = Int(entries[reader.peek(log)])
            output[at] = UInt8(entry & 0xFF)
            at += 1
            reader.skip(entry >> 8)
            entry = Int(entries[reader.peek(log)])
            output[at] = UInt8(entry & 0xFF)
            at += 1
            reader.skip(entry >> 8)
        }
        while at < stop {
            reader.fill()
            let entry = Int(entries[reader.peek(log)])
            output[at] = UInt8(entry & 0xFF)
            at += 1
            reader.skip(entry >> 8)
        }
        guard !reader.exhausted else { throw ZstdError.malformed("Huffman stream ran past its end") }
    }
}

// MARK: - XXH64

struct Xxh64 {
    static let prime1: UInt64 = 0x9E37_79B1_85EB_CA87
    static let prime2: UInt64 = 0xC2B2_AE3D_27D4_EB4F
    static let prime3: UInt64 = 0x1656_67B1_9E37_79F9
    static let prime4: UInt64 = 0x85EB_CA77_C2B2_AE63
    static let prime5: UInt64 = 0x27D4_EB2F_1656_67C5

    private var v1: UInt64 = 0
    private var v2: UInt64 = 0
    private var v3: UInt64 = 0
    private var v4: UInt64 = 0
    private var totalLength: UInt64 = 0
    private var tail: [UInt8] = []
    private var seed: UInt64 = 0

    init(seed: UInt64 = 0) {
        self.seed = seed
        reset()
    }

    mutating func reset() {
        v1 = seed &+ Xxh64.prime1 &+ Xxh64.prime2
        v2 = seed &+ Xxh64.prime2
        v3 = seed
        v4 = seed &- Xxh64.prime1
        totalLength = 0
        tail.removeAll(keepingCapacity: true)
    }

    mutating func update(_ bytes: [UInt8], start: Int = 0, end: Int? = nil) {
        let stop = end ?? bytes.count
        totalLength &+= UInt64(stop - start)
        var at = start
        if !tail.isEmpty {
            let take = min(stop - at, 32 - tail.count)
            tail.append(contentsOf: bytes[at..<(at + take)])
            at += take
            if tail.count < 32 { return }
            stripe(tail, 0)
            tail.removeAll(keepingCapacity: true)
        }
        while at + 32 <= stop {
            stripe(bytes, at)
            at += 32
        }
        if at < stop {
            tail.append(contentsOf: bytes[at..<stop])
        }
    }

    private mutating func stripe(_ bytes: [UInt8], _ offset: Int) {
        v1 = Xxh64.round(v1, Xxh64.read64(bytes, offset))
        v2 = Xxh64.round(v2, Xxh64.read64(bytes, offset + 8))
        v3 = Xxh64.round(v3, Xxh64.read64(bytes, offset + 16))
        v4 = Xxh64.round(v4, Xxh64.read64(bytes, offset + 24))
    }

    private static func round(_ accumulator: UInt64, _ input: UInt64) -> UInt64 {
        let v = accumulator &+ input &* prime2
        return rotl(v, 31) &* prime1
    }

    private static func merge(_ h: UInt64, _ accumulator: UInt64) -> UInt64 {
        (h ^ round(0, accumulator)) &* prime1 &+ prime4
    }

    private static func rotl(_ value: UInt64, _ bits: Int) -> UInt64 {
        (value << UInt64(bits)) | (value >> UInt64(64 - bits))
    }

    private static func read64(_ bytes: [UInt8], _ offset: Int) -> UInt64 {
        UInt64(bytes[offset])
            | (UInt64(bytes[offset + 1]) << 8)
            | (UInt64(bytes[offset + 2]) << 16)
            | (UInt64(bytes[offset + 3]) << 24)
            | (UInt64(bytes[offset + 4]) << 32)
            | (UInt64(bytes[offset + 5]) << 40)
            | (UInt64(bytes[offset + 6]) << 48)
            | (UInt64(bytes[offset + 7]) << 56)
    }

    var digest: UInt64 {
        var h: UInt64
        if totalLength >= 32 {
            h = Xxh64.rotl(v1, 1) &+ Xxh64.rotl(v2, 7) &+ Xxh64.rotl(v3, 12) &+ Xxh64.rotl(v4, 18)
            h = Xxh64.merge(h, v1)
            h = Xxh64.merge(h, v2)
            h = Xxh64.merge(h, v3)
            h = Xxh64.merge(h, v4)
        } else {
            h = v3 &+ Xxh64.prime5
        }
        h &+= totalLength
        var at = 0
        while at + 8 <= tail.count {
            h ^= Xxh64.round(0, Xxh64.read64(tail, at))
            h = Xxh64.rotl(h, 27) &* Xxh64.prime1 &+ Xxh64.prime4
            at += 8
        }
        if at + 4 <= tail.count {
            let word =
                UInt64(tail[at]) | (UInt64(tail[at + 1]) << 8) | (UInt64(tail[at + 2]) << 16)
                | (UInt64(tail[at + 3]) << 24)
            h ^= word &* Xxh64.prime1
            h = Xxh64.rotl(h, 23) &* Xxh64.prime2 &+ Xxh64.prime3
            at += 4
        }
        while at < tail.count {
            h ^= UInt64(tail[at]) &* Xxh64.prime5
            h = Xxh64.rotl(h, 11) &* Xxh64.prime1
            at += 1
        }
        h ^= h >> 33
        h &*= Xxh64.prime2
        h ^= h >> 29
        h &*= Xxh64.prime3
        h ^= h >> 32
        return h
    }

    static func digest32(_ bytes: [UInt8], length: Int) -> UInt32 {
        var hash = Xxh64()
        hash.update(bytes, start: 0, end: length)
        return UInt32(truncatingIfNeeded: hash.digest)
    }
}
