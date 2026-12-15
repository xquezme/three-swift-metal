import CoreGraphics
import Foundation

/// Errors thrown while decoding meshoptimizer buffers.
public enum MeshoptDecoderError: Error, LocalizedError, Sendable, Equatable {
    /// The meshoptimizer decoder is not available in this build.
    case decoderUnavailable
    /// The decode mode is not recognized.
    case unsupportedMode(String)
    /// The compressed buffer data is malformed.
    case malformedData(String)

    /// A human-readable description of the error.
    public var message: String {
        switch self {
        case .decoderUnavailable:
            return "MeshoptDecoder: Meshoptimizer decoding is unavailable in this build."
        case .unsupportedMode(let mode):
            return "MeshoptDecoder: Unsupported decode mode \"\(mode)\"."
        case .malformedData(let detail):
            return "MeshoptDecoder: Malformed buffer data: \(detail)"
        }
    }

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

/// Decoder for meshoptimizer-compressed glTF buffers.
///
/// `EXT_meshopt_compression` buffer views are decoded through this decoder when
/// one is supplied to `GLTFLoader`. Vertex, index, sequence, and glTF buffer
/// decoding run in Swift with optional attribute filters.
///
/// ```js
/// loader.setMeshoptDecoder( MeshoptDecoder );
/// ```
///
/// ```swift
/// loader.setMeshoptDecoder(MeshoptDecoder.shared)
/// ```
@MainActor
public final class MeshoptDecoder {
    /// The shared decoder instance.
    public static let shared = MeshoptDecoder()

    /// Whether meshoptimizer decoding is supported.
    public var supported: Bool { true }

    /// Creates a new decoder.
    public init() {}

    /// Resolves when the decoder is ready.
    ///
    /// ```js
    /// await MeshoptDecoder.ready;
    /// ```
    ///
    /// ```swift
    /// try await MeshoptDecoder().ready()
    /// ```
    public func ready() async throws {}

    /// Decodes a vertex attribute buffer.
    ///
    /// ```js
    /// MeshoptDecoder.decodeVertexBuffer( target, count, size, source, filter );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeVertexBuffer(target: &target, count: count, size: size, source: source, filter: "NONE")
    /// ```
    public func decodeVertexBuffer(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data,
        filter: String = "NONE",
    ) throws {
        guard count >= 0, size > 0, size <= 256, size % 4 == 0 else {
            throw MeshoptDecoderError.malformedData("invalid vertex buffer dimensions count=\(count) size=\(size)")
        }
        let bytes = [UInt8](source)
        var output = [UInt8](repeating: 0, count: count * size)
        let result = MeshoptCore.decodeVertexBuffer(&output, count: count, size: size, source: bytes)
        guard result == 0 else {
            throw MeshoptDecoderError.malformedData(MeshoptCore.vertexError(result))
        }
        try MeshoptCore.applyFilter(filter, target: &output, count: count, size: size)
        target = output
    }

    /// Decodes an index buffer.
    ///
    /// ```js
    /// MeshoptDecoder.decodeIndexBuffer( target, count, size, source );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeIndexBuffer(target: &target, count: count, size: size, source: source)
    /// ```
    public func decodeIndexBuffer(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data,
    ) throws {
        guard count >= 0, count % 3 == 0, size == 2 || size == 4 else {
            throw MeshoptDecoderError.malformedData("invalid index buffer dimensions count=\(count) size=\(size)")
        }
        let bytes = [UInt8](source)
        var output = [UInt8](repeating: 0, count: count * size)
        let result = MeshoptCore.decodeIndexBuffer(&output, count: count, size: size, source: bytes)
        guard result == 0 else {
            throw MeshoptDecoderError.malformedData(MeshoptCore.indexError(result))
        }
        target = output
    }

    /// Decodes an index sequence.
    ///
    /// ```js
    /// MeshoptDecoder.decodeIndexSequence( target, count, size, source );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeIndexSequence(target: &target, count: count, size: size, source: source)
    /// ```
    public func decodeIndexSequence(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data,
    ) throws {
        guard count >= 0, size == 2 || size == 4 else {
            throw MeshoptDecoderError.malformedData("invalid index sequence dimensions count=\(count) size=\(size)")
        }
        let bytes = [UInt8](source)
        var output = [UInt8](repeating: 0, count: count * size)
        let result = MeshoptCore.decodeIndexSequence(&output, count: count, size: size, source: bytes)
        guard result == 0 else {
            throw MeshoptDecoderError.malformedData(MeshoptCore.indexError(result))
        }
        target = output
    }

    /// Decodes a glTF buffer using a mode name and optional filter.
    ///
    /// ```js
    /// MeshoptDecoder.decodeGltfBuffer( target, count, size, source, mode, filter );
    /// ```
    ///
    /// ```swift
    /// try decoder.decodeGltfBuffer(target: &target, count: count, size: size, source: source, mode: "ATTRIBUTES", filter: "NONE")
    /// ```
    public func decodeGltfBuffer(
        target: inout [UInt8],
        count: Int,
        size: Int,
        source: Data,
        mode: String,
        filter: String = "NONE",
    ) throws {
        switch mode {
        case "ATTRIBUTES":
            try decodeVertexBuffer(
                target: &target,
                count: count,
                size: size,
                source: source,
                filter: filter,
            )
        case "TRIANGLES":
            try decodeIndexBuffer(target: &target, count: count, size: size, source: source)
        case "INDICES":
            try decodeIndexSequence(target: &target, count: count, size: size, source: source)
        default:
            throw MeshoptDecoderError.unsupportedMode(mode)
        }
    }

    /// Decodes a glTF buffer and returns the decoded bytes.
    ///
    /// ```js
    /// const bytes = await MeshoptDecoder.decodeGltfBufferAsync( count, size, source, mode, filter );
    /// ```
    ///
    /// ```swift
    /// let bytes = try decoder.decodeGltfBuffer(count: count, size: size, source: source, mode: "ATTRIBUTES")
    /// ```
    public func decodeGltfBuffer(
        count: Int,
        size: Int,
        source: Data,
        mode: String,
        filter: String = "NONE",
    ) throws -> [UInt8] {
        var target = [UInt8](repeating: 0, count: count * size)
        try decodeGltfBuffer(
            target: &target,
            count: count,
            size: size,
            source: source,
            mode: mode,
            filter: filter,
        )
        return target
    }
}

/// Meshoptimizer decoding algorithms (MIT-licensed format specification).
enum MeshoptCore {
    static let vertexHeader: UInt8 = 0xa0
    static let indexHeader: UInt8 = 0xe0
    static let sequenceHeader: UInt8 = 0xd0
    static let decodeVersion = 1
    static let blockSizeBytes = 8192
    static let blockMaxSize = 256
    static let byteGroupSize = 16
    static let byteGroupDecodeLimit = 24
    static let tailMinSizeV0 = 32
    static let tailMinSizeV1 = 24
    static let bitsV0: [Int] = [0, 2, 4, 8]
    static let bitsV1: [Int] = [0, 1, 2, 4, 8]
    static let codeAuxTable: [UInt8] = [
        0x00, 0x76, 0x87, 0x56, 0x67, 0x78, 0xa9, 0x86,
        0x65, 0x89, 0x68, 0x98, 0x01, 0x69, 0, 0,
    ]

    static func vertexError(_ code: Int) -> String {
        switch code {
        case -1: return "invalid vertex header or version"
        case -2: return "truncated vertex buffer"
        case -3: return "trailing byte count mismatch in vertex buffer"
        default: return "vertex decode error \(code)"
        }
    }

    static func indexError(_ code: Int) -> String {
        switch code {
        case -1: return "invalid index header or version"
        case -2: return "truncated index buffer"
        case -3: return "trailing byte count mismatch in index buffer"
        default: return "index decode error \(code)"
        }
    }

    // MARK: Vertex buffers

    static func decodeVertexBuffer(
        _ target: inout [UInt8],
        count: Int,
        size: Int,
        source: [UInt8],
    ) -> Int {
        guard !source.isEmpty else { return -2 }
        let header = source[0]
        guard (header & 0xf0) == vertexHeader else { return -1 }
        let version = Int(header & 0x0f)
        guard version <= decodeVersion else { return -1 }

        let tailSize = size + (version == 0 ? 0 : size / 4)
        let tailMin = version == 0 ? tailMinSizeV0 : tailMinSizeV1
        let tailPad = max(tailSize, tailMin)
        guard source.count - 1 >= tailPad else { return -2 }
        let tailOffset = source.count - tailSize
        guard tailOffset >= 1 else { return -2 }
        var lastVertex = Array(source[tailOffset..<(tailOffset + size)])
        let channelOffset = tailOffset + size
        let channels = version == 0 ? nil : Array(source[channelOffset..<(channelOffset + size / 4)])

        let blockSize = min(blockMaxSize, (blockSizeBytes / size) & ~(byteGroupSize - 1))
        guard blockSize > 0 else { return -2 }
        var dataOffset = 1
        var vertexOffset = 0
        while vertexOffset < count {
            let blockCount = min(blockSize, count - vertexOffset)
            guard
                let next = decodeVertexBlock(
                    source: source,
                    offset: dataOffset,
                    target: &target,
                    targetBase: vertexOffset * size,
                    vertexCount: blockCount,
                    vertexSize: size,
                    lastVertex: &lastVertex,
                    channels: channels,
                    version: version,
                )
            else { return -2 }
            dataOffset = next
            vertexOffset += blockCount
        }
        guard source.count - dataOffset == tailPad else { return -3 }
        return 0
    }

    static func decodeVertexBlock(
        source: [UInt8],
        offset: Int,
        target: inout [UInt8],
        targetBase: Int,
        vertexCount: Int,
        vertexSize: Int,
        lastVertex: inout [UInt8],
        channels: [UInt8]?,
        version: Int,
    ) -> Int? {
        let alignedCount = (vertexCount + byteGroupSize - 1) & ~(byteGroupSize - 1)
        let controlSize = version == 0 ? 0 : vertexSize / 4
        guard offset + controlSize <= source.count else { return nil }
        let controlOffset = offset
        var dataOffset = offset + controlSize
        var buffer = [UInt8](repeating: 0, count: blockMaxSize * 4)
        var transposed = [UInt8](repeating: 0, count: vertexCount * vertexSize)

        for k in stride(from: 0, to: vertexSize, by: 4) {
            let ctrlByte = version == 0 ? 0 : source[controlOffset + k / 4]
            for j in 0..<4 {
                let ctrl = Int((ctrlByte >> (UInt8(j * 2))) & 3)
                let sliceOffset = j * vertexCount
                if ctrl == 3 {
                    guard dataOffset + vertexCount <= source.count else { return nil }
                    for i in 0..<vertexCount { buffer[sliceOffset + i] = source[dataOffset + i] }
                    dataOffset += vertexCount
                } else if ctrl == 2 {
                    for i in 0..<vertexCount { buffer[sliceOffset + i] = 0 }
                } else {
                    let bits: [Int]
                    if version == 0 {
                        bits = bitsV0
                    } else {
                        let start = 4 + ctrl
                        guard start + 4 <= bitsV1.count else { return nil }
                        bits = Array(bitsV1[start..<(start + 4)])
                    }
                    guard
                        let next = decodeBytes(
                            source: source,
                            offset: dataOffset,
                            buffer: &buffer,
                            bufferOffset: sliceOffset,
                            bufferSize: alignedCount,
                            bits: bits,
                        )
                    else { return nil }
                    dataOffset = next
                }
            }

            let channel = version == 0 ? 0 : Int(channels?[k / 4] ?? 0)
            let channelType = channel & 3
            switch channelType {
            case 0:
                decodeDeltas(
                    buffer: buffer,
                    target: &transposed,
                    targetBase: k,
                    vertexCount: vertexCount,
                    vertexSize: vertexSize,
                    lastVertex: lastVertex,
                    lastOffset: k,
                    width: 1,
                    xor: false,
                    rotation: 0,
                )
            case 1:
                decodeDeltas(
                    buffer: buffer,
                    target: &transposed,
                    targetBase: k,
                    vertexCount: vertexCount,
                    vertexSize: vertexSize,
                    lastVertex: lastVertex,
                    lastOffset: k,
                    width: 2,
                    xor: false,
                    rotation: 0,
                )
            case 2:
                decodeDeltas(
                    buffer: buffer,
                    target: &transposed,
                    targetBase: k,
                    vertexCount: vertexCount,
                    vertexSize: vertexSize,
                    lastVertex: lastVertex,
                    lastOffset: k,
                    width: 4,
                    xor: true,
                    rotation: (32 - (channel >> 4)) & 31,
                )
            default:
                return nil
            }
        }

        for i in 0..<(vertexCount * vertexSize) {
            target[targetBase + i] = transposed[i]
        }
        let lastBase = (vertexCount - 1) * vertexSize
        for i in 0..<vertexSize {
            lastVertex[i] = transposed[lastBase + i]
        }
        return dataOffset
    }

    static func decodeDeltas(
        buffer: [UInt8],
        target: inout [UInt8],
        targetBase: Int,
        vertexCount: Int,
        vertexSize: Int,
        lastVertex: [UInt8],
        lastOffset: Int,
        width: Int,
        xor: Bool,
        rotation: Int,
    ) {
        let chunkCount = 4 / width
        let mask: UInt32 = width == 1 ? 0xff : (width == 2 ? 0xffff : 0xffff_ffff)
        for chunk in 0..<chunkCount {
            let chunkByte = chunk * width
            var p: UInt32 = 0
            for j in 0..<width {
                p |= UInt32(lastVertex[lastOffset + chunkByte + j]) << (8 * j)
            }
            let bufferBase = chunk * vertexCount * width
            for i in 0..<vertexCount {
                var v: UInt32 = 0
                for j in 0..<width {
                    let index = bufferBase + i + vertexCount * j
                    v |= UInt32(buffer[index]) << (8 * j)
                }
                if xor {
                    v = rotate(v, rotation) ^ p
                } else {
                    let unzigzag = (0 &- (v & 1)) ^ (v >> 1)
                    v = (unzigzag &+ p) & mask
                }
                let writeOffset = targetBase + i * vertexSize + chunkByte
                for j in 0..<width {
                    target[writeOffset + j] = UInt8((v >> (8 * j)) & 0xff)
                }
                p = v
            }
        }
    }

    static func rotate(_ value: UInt32, _ rotation: Int) -> UInt32 {
        let r = rotation & 31
        if r == 0 { return value }
        return (value << r) | (value >> (32 - r))
    }

    static func decodeBytes(
        source: [UInt8],
        offset: Int,
        buffer: inout [UInt8],
        bufferOffset: Int,
        bufferSize: Int,
        bits: [Int],
    ) -> Int? {
        let groupCount = bufferSize / byteGroupSize
        let headerSize = (groupCount + 3) / 4
        guard offset + headerSize <= source.count else { return nil }
        let header = offset
        var data = offset + headerSize
        var groupIndex = 0
        var i = 0
        while i < bufferSize {
            guard source.count - data >= byteGroupDecodeLimit else { return nil }
            let headerOffset = groupIndex / 4
            let shift = (groupIndex % 4) * 2
            guard header + headerOffset < source.count else { return nil }
            let bitsk = Int((source[header + headerOffset] >> UInt8(shift)) & 3)
            guard bitsk < bits.count else { return nil }
            guard
                let next = decodeBytesGroup(
                    source: source,
                    offset: data,
                    buffer: &buffer,
                    bufferOffset: bufferOffset + i,
                    bits: bits[bitsk],
                )
            else { return nil }
            data = next
            i += byteGroupSize
            groupIndex += 1
        }
        return data
    }

    static func reverseBits8(_ value: UInt8) -> UInt8 {
        var v = value
        var result: UInt8 = 0
        for _ in 0..<8 {
            result = (result << 1) | (v & 1)
            v >>= 1
        }
        return result
    }

    static func decodeBytesGroup(
        source: [UInt8],
        offset: Int,
        buffer: inout [UInt8],
        bufferOffset: Int,
        bits: Int,
    ) -> Int? {
        switch bits {
        case 0:
            for i in 0..<byteGroupSize { buffer[bufferOffset + i] = 0 }
            return offset
        case 1:
            guard offset + 2 <= source.count else { return nil }
            var header = offset
            var extra = offset + 2
            var outIndex = bufferOffset
            for _ in 0..<2 {
                var byte = reverseBits8(source[header])
                header += 1
                for _ in 0..<8 {
                    let enc = Int(byte >> 7)
                    byte <<= 1
                    if enc == 1 {
                        guard extra < source.count else { return nil }
                        buffer[outIndex] = source[extra]
                        extra += 1
                    } else {
                        buffer[outIndex] = 0
                    }
                    outIndex += 1
                }
            }
            return extra
        case 2:
            guard offset + 4 <= source.count else { return nil }
            var header = offset
            var extra = offset + 4
            var outIndex = bufferOffset
            for _ in 0..<4 {
                var byte = source[header]
                header += 1
                for _ in 0..<4 {
                    let enc = Int(byte >> 6)
                    byte <<= 2
                    if enc == 3 {
                        guard extra < source.count else { return nil }
                        buffer[outIndex] = source[extra]
                        extra += 1
                    } else {
                        buffer[outIndex] = UInt8(enc)
                    }
                    outIndex += 1
                }
            }
            return extra
        case 4:
            guard offset + 8 <= source.count else { return nil }
            var header = offset
            var extra = offset + 8
            var outIndex = bufferOffset
            for _ in 0..<8 {
                var byte = source[header]
                header += 1
                for _ in 0..<2 {
                    let enc = Int(byte >> 4)
                    byte <<= 4
                    if enc == 15 {
                        guard extra < source.count else { return nil }
                        buffer[outIndex] = source[extra]
                        extra += 1
                    } else {
                        buffer[outIndex] = UInt8(enc)
                    }
                    outIndex += 1
                }
            }
            return extra
        case 8:
            guard offset + byteGroupSize <= source.count else { return nil }
            for i in 0..<byteGroupSize { buffer[bufferOffset + i] = source[offset + i] }
            return offset + byteGroupSize
        default:
            return nil
        }
    }

    // MARK: Index buffers

    static func decodeVByte(_ source: [UInt8], _ offset: inout Int) -> UInt32? {
        guard offset < source.count else { return nil }
        let lead = source[offset]
        offset += 1
        if lead < 128 { return UInt32(lead) }
        var result = UInt32(lead & 127)
        var shift = 7
        for _ in 0..<4 {
            guard offset < source.count else { return nil }
            let group = source[offset]
            offset += 1
            result |= UInt32(group & 127) << shift
            shift += 7
            if group < 128 { break }
        }
        return result
    }

    static func decodeIndex(_ source: [UInt8], _ offset: inout Int, last: UInt32) -> UInt32? {
        guard let v = decodeVByte(source, &offset) else { return nil }
        let d = (v >> 1) ^ (0 &- (v & 1))
        return last &+ d
    }

    static func writeTriangle(
        _ target: inout [UInt8],
        offset: Int,
        indexSize: Int,
        a: UInt32,
        b: UInt32,
        c: UInt32,
    ) {
        if indexSize == 2 {
            let values: [UInt32] = [a, b, c]
            for (i, value) in values.enumerated() {
                target[offset + i * 2] = UInt8(value & 0xff)
                target[offset + i * 2 + 1] = UInt8((value >> 8) & 0xff)
            }
        } else {
            let values: [UInt32] = [a, b, c]
            for (i, value) in values.enumerated() {
                let base = offset + i * 4
                target[base] = UInt8(value & 0xff)
                target[base + 1] = UInt8((value >> 8) & 0xff)
                target[base + 2] = UInt8((value >> 16) & 0xff)
                target[base + 3] = UInt8((value >> 24) & 0xff)
            }
        }
    }

    static func decodeIndexBuffer(
        _ target: inout [UInt8],
        count: Int,
        size: Int,
        source: [UInt8],
    ) -> Int {
        guard count % 3 == 0 else { return -2 }
        guard source.count >= 1 + count / 3 + 16 else { return -2 }
        guard (source[0] & 0xf0) == indexHeader else { return -1 }
        let version = Int(source[0] & 0x0f)
        guard version <= decodeVersion else { return -1 }
        var edgeFifo = [(UInt32, UInt32)](repeating: (UInt32.max, UInt32.max), count: 16)
        var vertexFifo = [UInt32](repeating: UInt32.max, count: 16)
        var edgeOffset = 0
        var vertexOffset = 0
        var next: UInt32 = 0
        var last: UInt32 = 0
        let fecMax = version >= 1 ? 13 : 15

        var code = 1
        let codeEnd = 1 + count / 3
        var data = codeEnd
        let dataSafeEnd = source.count - 16
        let codeauxTable = dataSafeEnd
        var outOffset = 0

        while code < codeEnd {
            let codetri = source[code]
            code += 1
            if codetri < 0xf0 {
                let fe = Int(codetri >> 4)
                let edgeIndex = (edgeOffset - 1 - fe) & 15
                let a = edgeFifo[edgeIndex].0
                let b = edgeFifo[edgeIndex].1
                var c: UInt32 = 0
                let fec = Int(codetri & 15)
                if fec < fecMax {
                    let cfIndex = (vertexOffset - 1 - fec) & 15
                    let cf = vertexFifo[cfIndex]
                    if fec == 0 {
                        c = next
                        next = next &+ 1
                    } else {
                        c = cf
                    }
                    vertexFifo[vertexOffset] = c
                    vertexOffset = (vertexOffset + (fec == 0 ? 1 : 0)) & 15
                } else {
                    guard data <= dataSafeEnd else { return -2 }
                    if fec != 15 {
                        c = last &+ UInt32(Int32(fec * 2 - 27))
                    } else {
                        guard let decoded = decodeIndex(source, &data, last: last) else { return -2 }
                        c = decoded
                    }
                    last = c
                    vertexFifo[vertexOffset] = c
                    vertexOffset = (vertexOffset + 1) & 15
                }
                edgeFifo[edgeOffset] = (c, b)
                edgeOffset = (edgeOffset + 1) & 15
                edgeFifo[edgeOffset] = (a, c)
                edgeOffset = (edgeOffset + 1) & 15
                writeTriangle(&target, offset: outOffset, indexSize: size, a: a, b: b, c: c)
                outOffset += size * 3
            } else {
                if codetri < 0xfe {
                    guard codeauxTable + Int(codetri & 15) < source.count else { return -2 }
                    let codeaux = source[codeauxTable + Int(codetri & 15)]
                    let feb = Int(codeaux >> 4)
                    let fec = Int(codeaux & 15)
                    let a = next
                    next = next &+ 1
                    let bf = vertexFifo[(vertexOffset - feb) & 15]
                    let b: UInt32
                    if feb == 0 {
                        b = next
                        next = next &+ 1
                    } else {
                        b = bf
                    }
                    let cf = vertexFifo[(vertexOffset - fec) & 15]
                    let c: UInt32
                    if fec == 0 {
                        c = next
                        next = next &+ 1
                    } else {
                        c = cf
                    }
                    writeTriangle(&target, offset: outOffset, indexSize: size, a: a, b: b, c: c)
                    outOffset += size * 3
                    vertexFifo[vertexOffset] = a
                    vertexOffset = (vertexOffset + 1) & 15
                    vertexFifo[vertexOffset] = b
                    vertexOffset = (vertexOffset + (feb == 0 ? 1 : 0)) & 15
                    vertexFifo[vertexOffset] = c
                    vertexOffset = (vertexOffset + (fec == 0 ? 1 : 0)) & 15
                    edgeFifo[edgeOffset] = (b, a)
                    edgeOffset = (edgeOffset + 1) & 15
                    edgeFifo[edgeOffset] = (c, b)
                    edgeOffset = (edgeOffset + 1) & 15
                    edgeFifo[edgeOffset] = (a, c)
                    edgeOffset = (edgeOffset + 1) & 15
                } else {
                    guard data <= dataSafeEnd else { return -2 }
                    guard data < source.count else { return -2 }
                    let codeaux = source[data]
                    data += 1
                    let fea = codetri == 0xfe ? 0 : 15
                    let feb = Int(codeaux >> 4)
                    let fec = Int(codeaux & 15)
                    if codeaux == 0 { next = 0 }
                    var a: UInt32
                    var b: UInt32
                    var c: UInt32
                    if fea == 0 {
                        a = next
                        next = next &+ 1
                    } else {
                        a = 0
                    }
                    if feb == 0 {
                        b = next
                        next = next &+ 1
                    } else {
                        b = vertexFifo[(vertexOffset - feb) & 15]
                    }
                    if fec == 0 {
                        c = next
                        next = next &+ 1
                    } else {
                        c = vertexFifo[(vertexOffset - fec) & 15]
                    }
                    if fea == 15 {
                        guard let decoded = decodeIndex(source, &data, last: last) else { return -2 }
                        a = decoded
                        last = a
                    }
                    if feb == 15 {
                        guard let decoded = decodeIndex(source, &data, last: last) else { return -2 }
                        b = decoded
                        last = b
                    }
                    if fec == 15 {
                        guard let decoded = decodeIndex(source, &data, last: last) else { return -2 }
                        c = decoded
                        last = c
                    }
                    writeTriangle(&target, offset: outOffset, indexSize: size, a: a, b: b, c: c)
                    outOffset += size * 3
                    vertexFifo[vertexOffset] = a
                    vertexOffset = (vertexOffset + 1) & 15
                    vertexFifo[vertexOffset] = b
                    vertexOffset = (vertexOffset + ((feb == 0) || (feb == 15) ? 1 : 0)) & 15
                    vertexFifo[vertexOffset] = c
                    vertexOffset = (vertexOffset + ((fec == 0) || (fec == 15) ? 1 : 0)) & 15
                    edgeFifo[edgeOffset] = (b, a)
                    edgeOffset = (edgeOffset + 1) & 15
                    edgeFifo[edgeOffset] = (c, b)
                    edgeOffset = (edgeOffset + 1) & 15
                    edgeFifo[edgeOffset] = (a, c)
                    edgeOffset = (edgeOffset + 1) & 15
                }
            }
        }
        guard data == dataSafeEnd else { return -3 }
        return 0
    }

    static func decodeIndexSequence(
        _ target: inout [UInt8],
        count: Int,
        size: Int,
        source: [UInt8],
    ) -> Int {
        guard source.count >= 1 + count + 4 else { return -2 }
        guard (source[0] & 0xf0) == sequenceHeader else { return -1 }
        let version = Int(source[0] & 0x0f)
        guard version <= decodeVersion else { return -1 }
        var data = 1
        let dataSafeEnd = source.count - 4
        var last: [UInt32] = [0, 0]
        for i in 0..<count {
            guard data < dataSafeEnd else { return -2 }
            guard let raw = decodeVByte(source, &data) else { return -2 }
            let current = Int(raw & 1)
            let v = raw >> 1
            let d = (v >> 1) ^ (0 &- (v & 1))
            let index = last[current] &+ d
            last[current] = index
            let out = i * size
            if size == 2 {
                target[out] = UInt8(index & 0xff)
                target[out + 1] = UInt8((index >> 8) & 0xff)
            } else {
                target[out] = UInt8(index & 0xff)
                target[out + 1] = UInt8((index >> 8) & 0xff)
                target[out + 2] = UInt8((index >> 16) & 0xff)
                target[out + 3] = UInt8((index >> 24) & 0xff)
            }
        }
        guard data == dataSafeEnd else { return -3 }
        return 0
    }

    // MARK: Vertex filters

    static func applyFilter(_ filter: String, target: inout [UInt8], count: Int, size: Int) throws {
        let name = filter.uppercased()
        switch name {
        case "NONE", "":
            return
        case "OCTAHEDRAL":
            guard size == 4 || size == 8 else {
                throw MeshoptDecoderError.malformedData("octahedral filter requires stride 4 or 8, got \(size)")
            }
            decodeFilterOct(&target, count: count, stride: size)
        case "QUATERNION":
            guard size == 8 else {
                throw MeshoptDecoderError.malformedData("quaternion filter requires stride 8, got \(size)")
            }
            decodeFilterQuat(&target, count: count)
        case "EXPONENTIAL":
            guard size > 0 && size % 4 == 0 else {
                throw MeshoptDecoderError.malformedData("exponential filter requires stride multiple of 4, got \(size)")
            }
            decodeFilterExp(&target, count: count * (size / 4))
        case "COLOR":
            guard size == 4 || size == 8 else {
                throw MeshoptDecoderError.malformedData("color filter requires stride 4 or 8, got \(size)")
            }
            decodeFilterColor(&target, count: count, stride: size)
        default:
            throw MeshoptDecoderError.malformedData("unknown filter \"\(filter)\"")
        }
    }

    static func readInt8(_ bytes: [UInt8], _ offset: Int) -> Int {
        Int(Int8(bitPattern: bytes[offset]))
    }

    static func readInt16(_ bytes: [UInt8], _ offset: Int) -> Int {
        let value = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
        return Int(Int16(bitPattern: value))
    }

    static func writeInt8(_ bytes: inout [UInt8], _ offset: Int, _ value: Int) {
        bytes[offset] = UInt8(truncatingIfNeeded: value)
    }

    static func writeInt16(_ bytes: inout [UInt8], _ offset: Int, _ value: Int) {
        let v = UInt16(truncatingIfNeeded: value)
        bytes[offset] = UInt8(v & 0xff)
        bytes[offset + 1] = UInt8((v >> 8) & 0xff)
    }

    static func decodeFilterOct(_ data: inout [UInt8], count: Int, stride: Int) {
        let maxValue: CGFloat = stride == 4 ? 127 : 32767
        for i in 0..<count {
            let base = i * stride
            let x0: CGFloat
            let y0: CGFloat
            let z0: CGFloat
            if stride == 4 {
                x0 = CGFloat(readInt8(data, base))
                y0 = CGFloat(readInt8(data, base + 1))
                z0 = CGFloat(readInt8(data, base + 2))
            } else {
                x0 = CGFloat(readInt16(data, base))
                y0 = CGFloat(readInt16(data, base + 2))
                z0 = CGFloat(readInt16(data, base + 4))
            }
            var x = x0
            var y = y0
            let z = z0 - abs(x) - abs(y)
            let t: CGFloat = z >= 0 ? 0 : z
            x += x >= 0 ? t : -t
            y += y >= 0 ? t : -t
            let length = sqrt(x * x + y * y + z * z)
            let scale: CGFloat = length > 0 ? maxValue / length : 0
            let xf = Int(x * scale + (x >= 0 ? 0.5 : -0.5))
            let yf = Int(y * scale + (y >= 0 ? 0.5 : -0.5))
            let zf = Int(z * scale + (z >= 0 ? 0.5 : -0.5))
            if stride == 4 {
                writeInt8(&data, base, xf)
                writeInt8(&data, base + 1, yf)
                writeInt8(&data, base + 2, zf)
            } else {
                writeInt16(&data, base, xf)
                writeInt16(&data, base + 2, yf)
                writeInt16(&data, base + 4, zf)
            }
        }
    }

    static func decodeFilterQuat(_ data: inout [UInt8], count: Int) {
        let scale: CGFloat = 32767 / sqrt(2)
        for i in 0..<count {
            let base = i * 8
            let x0 = CGFloat(readInt16(data, base))
            let y0 = CGFloat(readInt16(data, base + 2))
            let z0 = CGFloat(readInt16(data, base + 4))
            let packed = Int(readInt16(data, base + 6))
            let sf = packed | 3
            let s = CGFloat(sf)
            let ws = s * s
            let ww = ws * 2 - x0 * x0 - y0 * y0 - z0 * z0
            let w = sqrt(max(0, ww))
            let ss = scale / s
            let xf = Int(x0 * ss + (x0 >= 0 ? 0.5 : -0.5))
            let yf = Int(y0 * ss + (y0 >= 0 ? 0.5 : -0.5))
            let zf = Int(z0 * ss + (z0 >= 0 ? 0.5 : -0.5))
            let wf = Int(w * ss + 0.5)
            let qc = packed & 3
            writeInt16(&data, base + ((qc + 1) & 3) * 2, xf)
            writeInt16(&data, base + ((qc + 2) & 3) * 2, yf)
            writeInt16(&data, base + ((qc + 3) & 3) * 2, zf)
            writeInt16(&data, base + ((qc + 0) & 3) * 2, wf)
        }
    }

    static func decodeFilterExp(_ data: inout [UInt8], count: Int) {
        for i in 0..<count {
            let base = i * 4
            let value =
                UInt32(data[base])
                | (UInt32(data[base + 1]) << 8)
                | (UInt32(data[base + 2]) << 16)
                | (UInt32(data[base + 3]) << 24)
            let m = Int(Int32(bitPattern: value << 8) >> 8)
            let e = Int(Int32(bitPattern: value) >> 24)
            let exponent = UInt32(truncatingIfNeeded: e + 127) << 23
            let f = CGFloat(floatBits: exponent) * CGFloat(m)
            let bits = f.floatBitPattern
            data[base] = UInt8(bits & 0xff)
            data[base + 1] = UInt8((bits >> 8) & 0xff)
            data[base + 2] = UInt8((bits >> 16) & 0xff)
            data[base + 3] = UInt8((bits >> 24) & 0xff)
        }
    }

    static func decodeFilterColor(_ data: inout [UInt8], count: Int, stride: Int) {
        let maxValue: CGFloat = stride == 4 ? 255 : 65535
        for i in 0..<count {
            let base = i * stride
            let raw: [Int]
            if stride == 4 {
                raw = (0..<4).map { Int(data[base + $0]) }
            } else {
                raw = (0..<4).map { Int(UInt16(data[base + $0 * 2]) | (UInt16(data[base + $0 * 2 + 1]) << 8)) }
            }
            var alphaScale = raw[3]
            alphaScale |= alphaScale >> 1
            alphaScale |= alphaScale >> 2
            alphaScale |= alphaScale >> 4
            alphaScale |= alphaScale >> 8
            let y = raw[0]
            let co = stride == 4 ? readInt8(data, base + 1) : readInt16(data, base + 2)
            let cg = stride == 4 ? readInt8(data, base + 2) : readInt16(data, base + 4)
            let r = y + co - cg
            let g = y + cg
            let b = y - co - cg
            let a = ((raw[3] << 1) & alphaScale) | (raw[3] & 1)
            let ss = maxValue / CGFloat(alphaScale)
            let rf = Int(CGFloat(r) * ss + 0.5)
            let gf = Int(CGFloat(g) * ss + 0.5)
            let bf = Int(CGFloat(b) * ss + 0.5)
            let af = Int(CGFloat(a) * ss + 0.5)
            if stride == 4 {
                data[base] = UInt8(truncatingIfNeeded: rf)
                data[base + 1] = UInt8(truncatingIfNeeded: gf)
                data[base + 2] = UInt8(truncatingIfNeeded: bf)
                data[base + 3] = UInt8(truncatingIfNeeded: af)
            } else {
                for (index, value) in [rf, gf, bf, af].enumerated() {
                    let v = UInt16(truncatingIfNeeded: value)
                    data[base + index * 2] = UInt8(v & 0xff)
                    data[base + index * 2 + 1] = UInt8((v >> 8) & 0xff)
                }
            }
        }
    }
}
