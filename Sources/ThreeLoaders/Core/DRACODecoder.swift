import CoreGraphics
import Foundation
import ThreeMacros

/// Internal failures reported while decoding a Draco bitstream.
@ThreeMemberwiseInit
struct DracoDecodeFailure: Error {
    @ThreeInit(label: "_")
    let message: String
}

/// A decoded attribute in point order.
struct DRACODecodedAttribute: Sendable {
    let type: Int
    let uniqueID: Int
    let dataType: Int
    let components: Int
    let normalized: Bool
    let values: [CGFloat]
    let pointToValue: [Int]
    let mappingIsIdentity: Bool

    func valueArray(pointCount: Int) throws -> [CGFloat] {
        guard pointCount >= 0, components > 0 else {
            throw DracoDecodeFailure("Invalid attribute dimensions.")
        }
        if mappingIsIdentity {
            guard values.count >= pointCount * components else {
                throw DracoDecodeFailure("Decoded attribute has too few values.")
            }
            return Array(values.prefix(pointCount * components))
        }
        guard pointToValue.count >= pointCount else {
            throw DracoDecodeFailure("Decoded attribute mapping is incomplete.")
        }
        var result = [CGFloat](repeating: 0, count: pointCount * components)
        for point in 0..<pointCount {
            let valueIndex = pointToValue[point]
            guard valueIndex >= 0, valueIndex < values.count / components else {
                throw DracoDecodeFailure("Decoded attribute mapping is invalid.")
            }
            let source = valueIndex * components
            let destination = point * components
            for component in 0..<components {
                result[destination + component] = values[source + component]
            }
        }
        return result
    }
}

/// The result of decoding a Draco bitstream.
struct DRACODecodedGeometry: Sendable {
    let isMesh: Bool
    let pointCount: Int
    let indices: [Int]?
    let attributes: [DRACODecodedAttribute]
}

/// Native pure-Swift Draco bitstream decoder.
enum DRACODecoder {
    static func decode(_ data: Data) throws -> DRACODecodedGeometry {
        let bytes = [UInt8](data)
        let reader = DracoReader(bytes: bytes)
        do {
            return try DracoDecodeRun(reader: reader).run()
        } catch let failure as DracoDecodeFailure {
            throw DRACOLoaderError.invalidData(failure.message)
        } catch {
            throw DRACOLoaderError.invalidData("Malformed Draco bitstream.")
        }
    }
}

// MARK: - Byte and bit input

final class DracoReader {
    let bytes: [UInt8]
    var pos: Int = 0
    var major: Int = 0
    var minor: Int = 0
    var bitstreamVersion: Int = 0

    init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    var remaining: Int {
        bytes.count - pos
    }

    func need(_ count: Int) throws {
        guard count >= 0, pos >= 0, pos + count <= bytes.count else {
            throw DracoDecodeFailure("Unexpected end of Draco data.")
        }
    }

    func readU8() throws -> UInt8 {
        try need(1)
        let value = bytes[pos]
        pos += 1
        return value
    }

    func readI8() throws -> Int8 {
        Int8(bitPattern: try readU8())
    }

    func readU16LE() throws -> UInt16 {
        try need(2)
        let value = UInt16(bytes[pos]) | (UInt16(bytes[pos + 1]) << 8)
        pos += 2
        return value
    }

    func readU32LE() throws -> UInt32 {
        try need(4)
        let value =
            UInt32(bytes[pos])
            | (UInt32(bytes[pos + 1]) << 8)
            | (UInt32(bytes[pos + 2]) << 16)
            | (UInt32(bytes[pos + 3]) << 24)
        pos += 4
        return value
    }

    func readI32LE() throws -> Int32 {
        Int32(bitPattern: try readU32LE())
    }

    func readF32LE() throws -> CGFloat {
        CGFloat(floatBits: try readU32LE())
    }

    func readBytes(_ count: Int) throws -> [UInt8] {
        try need(count)
        let result = Array(bytes[pos..<(pos + count)])
        pos += count
        return result
    }

    func readVarint32() throws -> UInt32 {
        var result: UInt64 = 0
        var shift: UInt64 = 0
        var count = 0
        while true {
            guard count < 5 else {
                throw DracoDecodeFailure("Invalid Draco varint.")
            }
            let byte = try readU8()
            result |= UInt64(byte & 0x7f) << shift
            if byte & 0x80 == 0 {
                break
            }
            shift += 7
            count += 1
        }
        guard result <= UInt64(UInt32.max) else {
            throw DracoDecodeFailure("Draco varint exceeds 32 bits.")
        }
        return UInt32(result)
    }

    func readVarint64() throws -> UInt64 {
        var result: UInt64 = 0
        var shift: UInt64 = 0
        var count = 0
        while true {
            guard count < 10 else {
                throw DracoDecodeFailure("Invalid Draco varint.")
            }
            let byte = try readU8()
            let chunk = UInt64(byte & 0x7f)
            if shift >= 64 || chunk > (UInt64.max >> shift) {
                throw DracoDecodeFailure("Draco varint overflows.")
            }
            result |= chunk << shift
            if byte & 0x80 == 0 {
                break
            }
            shift += 7
            count += 1
        }
        return result
    }

    func makeBitWindow(decodeSize: Bool) throws -> DracoBitWindow {
        var size: Int? = nil
        if decodeSize {
            size = Int(try readVarint64())
        }
        let window: DracoBitWindow
        if let size {
            try need(size)
            window = DracoBitWindow(bytes: Array(bytes[pos..<(pos + size)]))
            pos += size
        } else {
            window = DracoBitWindow(bytes: Array(bytes[pos...]))
        }
        return window
    }

    func advanceBitWindow(_ window: inout DracoBitWindow) {
        let consumed = (window.bitOffset + 7) / 8
        pos = min(bytes.count, pos + consumed)
    }
}

struct DracoBitWindow {
    let bytes: [UInt8]
    var bitOffset: Int = 0

    init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    var availableBits: Int {
        bytes.count * 8
    }

    mutating func getBits(_ count: Int) -> UInt32 {
        guard count > 0 else { return 0 }
        var value: UInt32 = 0
        var working = count
        if working > 32 { working = 32 }
        for bit in 0..<working {
            let index = bitOffset + bit
            let byteIndex = index >> 3
            var bitValue: UInt32 = 0
            if byteIndex < bytes.count {
                bitValue = UInt32((bytes[byteIndex] >> UInt8(index & 7)) & 1)
            }
            value |= bitValue << UInt32(bit)
        }
        bitOffset += working
        return value
    }
}

// MARK: - rANS entropy decoding

final class DracoRansBitDecoder {
    private var probabilityZero: UInt8 = 0
    private var state: UInt32 = 0
    private var buffer: [UInt8] = []
    private var bufferOffset: Int = 0

    init() {}

    func startDecoding(_ reader: DracoReader, version: Int) throws {
        probabilityZero = try reader.readU8()
        let size: Int
        if version < 0x0202 {
            size = Int(try reader.readU32LE())
        } else {
            size = Int(try reader.readVarint32())
        }
        guard size >= 1, size <= reader.remaining else {
            throw DracoDecodeFailure("Invalid rANS bit stream size.")
        }
        buffer = try reader.readBytes(size)
        let last = buffer[size - 1]
        let tag = last >> 6
        if tag == 0 {
            bufferOffset = size - 1
            state = UInt32(last & 0x3f)
        } else if tag == 1 {
            guard size >= 2 else { throw DracoDecodeFailure("Invalid rANS bit state.") }
            bufferOffset = size - 2
            state = (UInt32(buffer[size - 2]) | (UInt32(buffer[size - 1]) << 8)) & 0x3fff
        } else if tag == 2 {
            guard size >= 3 else { throw DracoDecodeFailure("Invalid rANS bit state.") }
            bufferOffset = size - 3
            let value =
                UInt32(buffer[size - 3])
                | (UInt32(buffer[size - 2]) << 8)
                | (UInt32(buffer[size - 1]) << 16)
            state = value & 0x3fffff
        } else {
            throw DracoDecodeFailure("Invalid rANS bit state.")
        }
        state &+= 4096
        guard state < 4096 * 256 else {
            throw DracoDecodeFailure("Invalid rANS bit state.")
        }
    }

    func decodeBit() -> Bool {
        let p = UInt32(256) - UInt32(probabilityZero)
        if state < 4096 && bufferOffset > 0 {
            bufferOffset -= 1
            state = state &* 256 &+ UInt32(buffer[bufferOffset])
        }
        let x = state
        let quotient = x / 256
        let remainder = x % 256
        let xn = quotient &* p
        let isOne = remainder < p
        if isOne {
            state = xn &+ remainder
        } else {
            state = x &- xn &- p
        }
        return isOne
    }
}

final class DracoRansSymbolDecoder {
    private let precisionBits: Int
    private let precision: UInt32
    private let base: UInt32
    private var probabilities: [UInt32] = []
    private var cumulative: [UInt32] = []
    private var lookup: [UInt32] = []
    private(set) var numSymbols: Int = 0
    private var state: UInt32 = 0
    private var buffer: [UInt8] = []
    private var bufferOffset: Int = 0

    init(bitLength: Int) {
        let unclamped = (3 * bitLength) / 2
        let bits = min(20, max(12, unclamped))
        precisionBits = bits
        precision = UInt32(1) << UInt32(bits)
        base = precision &* 4
    }

    func create(_ reader: DracoReader, version: Int) throws {
        let symbols: UInt32
        if version < 0x0200 {
            symbols = UInt32(try reader.readU8())
        } else {
            symbols = try reader.readVarint32()
        }
        guard Int(symbols) / 64 <= reader.remaining else {
            throw DracoDecodeFailure("Unreasonable symbol alphabet.")
        }
        numSymbols = Int(symbols)
        probabilities = [UInt32](repeating: 0, count: numSymbols)
        if numSymbols == 0 {
            return
        }
        var index = 0
        while index < numSymbols {
            let data = try reader.readU8()
            let token = data & 3
            if token == 3 {
                let offset = UInt32(data >> 2)
                guard index + Int(offset) < numSymbols else {
                    throw DracoDecodeFailure("Invalid probability run.")
                }
                for j in 0...Int(offset) {
                    probabilities[index + j] = 0
                }
                index += Int(offset)
            } else {
                var probability = UInt32(data >> 2)
                for b in 0..<Int(token) {
                    let extra = try reader.readU8()
                    let shift = UInt32(8 * (b + 1) - 2)
                    probability |= UInt32(extra) << shift
                }
                probabilities[index] = probability
            }
            index += 1
        }
        try buildLookup()
    }

    private func buildLookup() throws {
        lookup = [UInt32](repeating: 0, count: Int(precision))
        cumulative = [UInt32](repeating: 0, count: numSymbols)
        var total: UInt32 = 0
        var active: UInt32 = 0
        for symbol in 0..<numSymbols {
            cumulative[symbol] = total
            let probability = probabilities[symbol]
            let next = total &+ probability
            guard next <= precision else {
                throw DracoDecodeFailure("Invalid probability table.")
            }
            if next > active {
                for j in Int(active)..<Int(next) {
                    lookup[j] = UInt32(symbol)
                }
                active = next
            }
            total = next
        }
        guard total == precision else {
            throw DracoDecodeFailure("Invalid probability table sum.")
        }
    }

    func startDecoding(_ reader: DracoReader, version: Int) throws {
        let byteCount: UInt64
        if version < 0x0200 {
            byteCount = UInt64(try reader.readU32LE()) | (UInt64(try reader.readU32LE()) << 32)
        } else {
            byteCount = try reader.readVarint64()
        }
        guard byteCount <= UInt64(reader.remaining) else {
            throw DracoDecodeFailure("Invalid rANS byte count.")
        }
        let size = Int(byteCount)
        buffer = try reader.readBytes(size)
        guard size >= 1 else {
            throw DracoDecodeFailure("Empty rANS stream.")
        }
        let tag = buffer[size - 1] >> 6
        if tag == 0 {
            bufferOffset = size - 1
            state = UInt32(buffer[size - 1] & 0x3f)
        } else if tag == 1 {
            guard size >= 2 else { throw DracoDecodeFailure("Invalid rANS state.") }
            bufferOffset = size - 2
            state = (UInt32(buffer[size - 2]) | (UInt32(buffer[size - 1]) << 8)) & 0x3fff
        } else if tag == 2 {
            guard size >= 3 else { throw DracoDecodeFailure("Invalid rANS state.") }
            bufferOffset = size - 3
            let value =
                UInt32(buffer[size - 3])
                | (UInt32(buffer[size - 2]) << 8)
                | (UInt32(buffer[size - 1]) << 16)
            state = value & 0x3fffff
        } else {
            guard size >= 4 else { throw DracoDecodeFailure("Invalid rANS state.") }
            bufferOffset = size - 4
            let value =
                UInt32(buffer[size - 4])
                | (UInt32(buffer[size - 3]) << 8)
                | (UInt32(buffer[size - 2]) << 16)
                | (UInt32(buffer[size - 1]) << 24)
            state = value & 0x3fff_ffff
        }
        state = state &+ base
        guard state < base &* 256 else {
            throw DracoDecodeFailure("Invalid rANS state.")
        }
    }

    func decodeSymbol() throws -> UInt32 {
        while state < base && bufferOffset > 0 {
            bufferOffset -= 1
            state = state &* 256 &+ UInt32(buffer[bufferOffset])
        }
        let quotient = state / precision
        let remainder = state % precision
        let symbol = lookup[Int(remainder)]
        let probability = probabilities[Int(symbol)]
        let cumulativeValue = cumulative[Int(symbol)]
        state = quotient &* probability &+ remainder &- cumulativeValue
        return symbol
    }
}

func dracoDecodeSymbols(
    _ reader: DracoReader,
    numValues: Int,
    numComponents: Int,
    version: Int,
) throws -> [UInt32] {
    guard numValues >= 0, numComponents > 0 else {
        throw DracoDecodeFailure("Invalid symbol dimensions.")
    }
    if numValues == 0 {
        return []
    }
    guard numValues % numComponents == 0 else {
        throw DracoDecodeFailure("Symbol count is not aligned to components.")
    }
    let scheme = try reader.readU8()
    if scheme == 0 {
        let tagDecoder = DracoRansSymbolDecoder(bitLength: 5)
        try tagDecoder.create(reader, version: version)
        guard tagDecoder.numSymbols > 0 else {
            throw DracoDecodeFailure("Missing tag symbols.")
        }
        try tagDecoder.startDecoding(reader, version: version)
        var window = DracoBitWindow(bytes: Array(reader.bytes[reader.pos...]))
        var values = [UInt32](repeating: 0, count: numValues)
        var valueIndex = 0
        var entry = 0
        while entry < numValues / numComponents {
            let bitLength = Int(try tagDecoder.decodeSymbol())
            guard bitLength <= 32 else {
                throw DracoDecodeFailure("Invalid tag bit length.")
            }
            for _ in 0..<numComponents {
                values[valueIndex] = window.getBits(bitLength)
                valueIndex += 1
            }
            entry += 1
        }
        reader.pos = min(reader.bytes.count, reader.pos + (window.bitOffset + 7) / 8)
        return values
    } else if scheme == 1 {
        let maxBitLength = Int(try reader.readU8())
        guard maxBitLength >= 1, maxBitLength <= 18 else {
            throw DracoDecodeFailure("Invalid raw symbol bit length.")
        }
        let decoder = DracoRansSymbolDecoder(bitLength: maxBitLength)
        try decoder.create(reader, version: version)
        guard decoder.numSymbols > 0 else {
            throw DracoDecodeFailure("Missing raw symbols.")
        }
        try decoder.startDecoding(reader, version: version)
        var values = [UInt32](repeating: 0, count: numValues)
        for index in 0..<numValues {
            values[index] = try decoder.decodeSymbol()
        }
        return values
    }
    throw DracoDecodeFailure("Unknown symbol coding method.")
}

func dracoConvertSymbolsToSigned(_ values: inout [UInt32]) {
    for index in values.indices {
        let symbol = values[index]
        let half = symbol >> 1
        if symbol & 1 == 0 {
            values[index] = UInt32(bitPattern: Int32(bitPattern: half))
        } else {
            let signedHalf = Int32(bitPattern: half)
            let signed = 0 &- signedHalf &- 1
            values[index] = UInt32(bitPattern: signed)
        }
    }
}

// MARK: - Corner tables

protocol DracoConnectivityTable: AnyObject {
    var dracoNumVertices: Int { get }
    var dracoNumFaces: Int { get }
    var dracoNumCorners: Int { get }
    func dracoNext(_ corner: Int) -> Int
    func dracoPrevious(_ corner: Int) -> Int
    func dracoOpposite(_ corner: Int) -> Int
    func dracoVertex(_ corner: Int) -> Int
    func dracoLeftMostCorner(_ vertex: Int) -> Int
    func dracoFace(_ corner: Int) -> Int
    func dracoSwingLeft(_ corner: Int) -> Int
    func dracoSwingRight(_ corner: Int) -> Int
    func dracoGetLeftCorner(_ corner: Int) -> Int
    func dracoGetRightCorner(_ corner: Int) -> Int
    func dracoIsOnBoundary(_ vertex: Int) -> Bool
    func dracoIsDegenerated(face: Int) -> Bool
    func dracoFirstCorner(_ face: Int) -> Int
}

extension DracoConnectivityTable {
    func dracoSwingLeft(_ corner: Int) -> Int {
        if corner < 0 { return -1 }
        return dracoNext(dracoOpposite(dracoNext(corner)))
    }

    func dracoSwingRight(_ corner: Int) -> Int {
        if corner < 0 { return -1 }
        return dracoPrevious(dracoOpposite(dracoPrevious(corner)))
    }

    func dracoGetLeftCorner(_ corner: Int) -> Int {
        if corner < 0 { return -1 }
        return dracoOpposite(dracoPrevious(corner))
    }

    func dracoGetRightCorner(_ corner: Int) -> Int {
        if corner < 0 { return -1 }
        return dracoOpposite(dracoNext(corner))
    }

    func dracoFirstCorner(_ face: Int) -> Int {
        face < 0 ? -1 : face * 3
    }
}

final class DracoCornerTable: DracoConnectivityTable {
    private(set) var cornerToVertex: [Int] = []
    private(set) var oppositeCorners: [Int] = []
    private(set) var vertexCorners: [Int] = []

    var dracoNumVertices: Int { vertexCorners.count }
    var dracoNumFaces: Int { cornerToVertex.count / 3 }
    var dracoNumCorners: Int { cornerToVertex.count }

    func reset(numFaces: Int) throws {
        guard numFaces >= 0, numFaces <= Int(Int32.max) / 3 else {
            throw DracoDecodeFailure("Invalid face count.")
        }
        cornerToVertex = [Int](repeating: -1, count: numFaces * 3)
        oppositeCorners = [Int](repeating: -1, count: numFaces * 3)
        vertexCorners = []
    }

    func addNewVertex() -> Int {
        vertexCorners.append(-1)
        return vertexCorners.count - 1
    }

    func setOppositeCorner(_ corner: Int, _ opposite: Int) {
        guard corner >= 0, corner < oppositeCorners.count else { return }
        oppositeCorners[corner] = opposite
    }

    func setOppositeCorners(_ first: Int, _ second: Int) {
        if first >= 0 { setOppositeCorner(first, second) }
        if second >= 0 { setOppositeCorner(second, first) }
    }

    func mapCornerToVertex(_ corner: Int, _ vertex: Int) {
        guard corner >= 0, corner < cornerToVertex.count else { return }
        cornerToVertex[corner] = vertex
    }

    func setLeftMostCorner(_ vertex: Int, _ corner: Int) {
        guard vertex >= 0, vertex < vertexCorners.count else { return }
        vertexCorners[vertex] = corner
    }

    func makeVertexIsolated(_ vertex: Int) {
        guard vertex >= 0, vertex < vertexCorners.count else { return }
        vertexCorners[vertex] = -1
    }

    func dracoNext(_ corner: Int) -> Int {
        guard corner >= 0, corner < cornerToVertex.count else { return -1 }
        return corner % 3 == 2 ? corner - 2 : corner + 1
    }

    func dracoPrevious(_ corner: Int) -> Int {
        guard corner >= 0, corner < cornerToVertex.count else { return -1 }
        return corner % 3 == 0 ? corner + 2 : corner - 1
    }

    func dracoOpposite(_ corner: Int) -> Int {
        guard corner >= 0, corner < oppositeCorners.count else { return -1 }
        return oppositeCorners[corner]
    }

    func dracoVertex(_ corner: Int) -> Int {
        guard corner >= 0, corner < cornerToVertex.count else { return -1 }
        return cornerToVertex[corner]
    }

    func dracoLeftMostCorner(_ vertex: Int) -> Int {
        guard vertex >= 0, vertex < vertexCorners.count else { return -1 }
        return vertexCorners[vertex]
    }

    func dracoFace(_ corner: Int) -> Int {
        guard corner >= 0, corner < cornerToVertex.count else { return -1 }
        return corner / 3
    }

    func dracoIsOnBoundary(_ vertex: Int) -> Bool {
        let corner = dracoLeftMostCorner(vertex)
        if corner < 0 { return true }
        return dracoSwingLeft(corner) < 0
    }

    func dracoIsDegenerated(face: Int) -> Bool {
        let first = face * 3
        guard first >= 0, first + 2 < cornerToVertex.count else { return true }
        let v0 = cornerToVertex[first]
        let v1 = cornerToVertex[first + 1]
        let v2 = cornerToVertex[first + 2]
        return v0 < 0 || v1 < 0 || v2 < 0 || v0 == v1 || v0 == v2 || v1 == v2
    }
}

final class DracoMeshAttributeCornerTable: DracoConnectivityTable {
    let base: DracoCornerTable
    private(set) var isEdgeOnSeam: [Bool] = []
    private(set) var isVertexOnSeam: [Bool] = []
    private(set) var noInteriorSeams: Bool = true
    private(set) var cornerToVertex: [Int] = []
    private(set) var vertexToLeftMostCorner: [Int] = []
    private(set) var vertexToAttributeEntryId: [Int] = []

    init(base: DracoCornerTable) {
        self.base = base
        initEmpty()
    }

    func initEmpty() {
        isEdgeOnSeam = [Bool](repeating: false, count: base.dracoNumCorners)
        isVertexOnSeam = [Bool](repeating: false, count: base.dracoNumVertices)
        cornerToVertex = [Int](repeating: -1, count: base.dracoNumCorners)
        vertexToLeftMostCorner = []
        vertexToAttributeEntryId = []
        noInteriorSeams = true
    }

    func addSeamEdge(_ corner: Int) {
        guard corner >= 0, corner < isEdgeOnSeam.count else { return }
        isEdgeOnSeam[corner] = true
        markSeamVertices(for: corner)
        let opposite = base.dracoOpposite(corner)
        if opposite >= 0 {
            noInteriorSeams = false
            isEdgeOnSeam[opposite] = true
            markSeamVertices(for: opposite)
        }
    }

    private func markSeamVertices(for corner: Int) {
        let next = base.dracoNext(corner)
        let previous = base.dracoPrevious(corner)
        if next >= 0 {
            let vertex = base.dracoVertex(next)
            if vertex >= 0, vertex < isVertexOnSeam.count { isVertexOnSeam[vertex] = true }
        }
        if previous >= 0 {
            let vertex = base.dracoVertex(previous)
            if vertex >= 0, vertex < isVertexOnSeam.count { isVertexOnSeam[vertex] = true }
        }
    }

    func recomputeVertices() throws {
        vertexToAttributeEntryId = []
        vertexToLeftMostCorner = []
        cornerToVertex = [Int](repeating: -1, count: base.dracoNumCorners)
        var numNewVertices = 0
        for vertex in 0..<base.dracoNumVertices {
            let firstCorner = base.dracoLeftMostCorner(vertex)
            if firstCorner < 0 { continue }
            var firstVertId = numNewVertices
            numNewVertices += 1
            vertexToAttributeEntryId.append(firstVertId)
            var firstC = firstCorner
            if isVertexOnSeam[vertex] {
                var actC = dracoSwingLeft(firstC)
                while actC >= 0 {
                    firstC = actC
                    actC = dracoSwingLeft(actC)
                    if actC == firstCorner {
                        throw DracoDecodeFailure("Invalid attribute seam topology.")
                    }
                }
            }
            cornerToVertex[firstC] = firstVertId
            vertexToLeftMostCorner.append(firstC)
            var actC = base.dracoSwingRight(firstC)
            while actC >= 0 && actC != firstC {
                let nextCorner = base.dracoNext(actC)
                if nextCorner >= 0, isEdgeOnSeam[nextCorner] {
                    firstVertId = numNewVertices
                    numNewVertices += 1
                    vertexToAttributeEntryId.append(firstVertId)
                    vertexToLeftMostCorner.append(actC)
                }
                cornerToVertex[actC] = firstVertId
                actC = base.dracoSwingRight(actC)
            }
        }
    }

    var dracoNumVertices: Int { vertexToAttributeEntryId.count }
    var dracoNumFaces: Int { base.dracoNumFaces }
    var dracoNumCorners: Int { base.dracoNumCorners }

    func dracoNext(_ corner: Int) -> Int {
        base.dracoNext(corner)
    }

    func dracoPrevious(_ corner: Int) -> Int {
        base.dracoPrevious(corner)
    }

    func dracoOpposite(_ corner: Int) -> Int {
        guard corner >= 0, corner < isEdgeOnSeam.count else { return -1 }
        if isEdgeOnSeam[corner] { return -1 }
        return base.dracoOpposite(corner)
    }

    func dracoVertex(_ corner: Int) -> Int {
        guard corner >= 0, corner < cornerToVertex.count else { return -1 }
        return cornerToVertex[corner]
    }

    func dracoLeftMostCorner(_ vertex: Int) -> Int {
        guard vertex >= 0, vertex < vertexToLeftMostCorner.count else { return -1 }
        return vertexToLeftMostCorner[vertex]
    }

    func dracoFace(_ corner: Int) -> Int {
        base.dracoFace(corner)
    }

    func dracoIsOnBoundary(_ vertex: Int) -> Bool {
        let corner = dracoLeftMostCorner(vertex)
        if corner < 0 { return true }
        return dracoSwingLeft(corner) < 0
    }

    func dracoIsDegenerated(face: Int) -> Bool {
        base.dracoIsDegenerated(face: face)
    }

    func dracoFirstCorner(_ face: Int) -> Int {
        base.dracoFirstCorner(face)
    }

    func isCornerOnSeam(_ corner: Int) -> Bool {
        let vertex = base.dracoVertex(corner)
        guard vertex >= 0, vertex < isVertexOnSeam.count else { return false }
        return isVertexOnSeam[vertex]
    }
}

// MARK: - Shared helpers

enum DracoAttributeKind {
    static let position = 0
    static let normal = 1
    static let color = 2
    static let texCoord = 3
    static let generic = 4
    static let namedCount = 5
}

enum DracoDataType {
    static let invalid = 0
    static let int8 = 1
    static let uint8 = 2
    static let int16 = 3
    static let uint16 = 4
    static let int32 = 5
    static let uint32 = 6
    static let int64 = 7
    static let uint64 = 8
    static let float32 = 9
    static let float64 = 10
    static let bool = 11
    static let count = 12

    static func byteLength(_ type: Int) -> Int {
        switch type {
        case int8, uint8, bool: return 1
        case int16, uint16: return 2
        case int32, uint32, float32: return 4
        case int64, uint64, float64: return 8
        default: return 0
        }
    }
}

func dracoMSB(_ value: UInt32) -> Int {
    value == 0 ? 0 : 31 - value.leadingZeroBitCount
}

func dracoAddAsUnsigned(_ a: Int32, _ b: Int32) -> Int32 {
    Int32(bitPattern: UInt32(bitPattern: a) &+ UInt32(bitPattern: b))
}

func dracoWrapAdd(_ a: Int32, _ b: Int32) -> Int32 {
    Int32(bitPattern: UInt32(bitPattern: a) &+ UInt32(bitPattern: b))
}

func dracoWrapSub(_ a: Int32, _ b: Int32) -> Int32 {
    Int32(bitPattern: UInt32(bitPattern: a) &- UInt32(bitPattern: b))
}

// MARK: - Prediction transforms

final class DracoPredictionTransform {
    enum Kind {
        case wrap
        case octahedron
        case octahedronCanonicalized
    }

    let kind: Kind
    private var minValue: Int32 = 0
    private var maxValue: Int32 = 0
    private var maxDif: Int32 = 0
    private var maxCorrection: Int32 = 0
    private var minCorrection: Int32 = 0
    private(set) var centerValue: Int32 = 0
    private(set) var maxQuantizedValue: Int32 = 0
    private(set) var quantizationBits: Int = 0

    init(kind: Kind) {
        self.kind = kind
    }

    func areCorrectionsPositive() -> Bool {
        kind != .wrap
    }

    func decodeParameters(_ reader: DracoReader, version: Int) throws {
        switch kind {
        case .wrap:
            let minimum = try reader.readI32LE()
            let maximum = try reader.readI32LE()
            guard minimum <= maximum else {
                throw DracoDecodeFailure("Invalid wrap transform bounds.")
            }
            let difference = Int64(maximum) - Int64(minimum)
            guard difference >= 0, difference < Int64(Int32.max) else {
                throw DracoDecodeFailure("Invalid wrap transform range.")
            }
            minValue = minimum
            maxValue = maximum
            maxDif = Int32(difference + 1)
            maxCorrection = maxDif / 2
            minCorrection = -maxCorrection
            if maxDif & 1 == 0 {
                maxCorrection -= 1
            }
        case .octahedron, .octahedronCanonicalized:
            let maximum = try reader.readI32LE()
            if kind == .octahedron {
                if version < 0x0202 {
                    _ = try reader.readI32LE()
                }
            } else {
                _ = try reader.readI32LE()
            }
            try setMaxQuantizedValue(maximum)
            guard quantizationBits >= 2, quantizationBits <= 30 else {
                throw DracoDecodeFailure("Invalid normal quantization bits.")
            }
        }
    }

    private func setMaxQuantizedValue(_ value: Int32) throws {
        guard value > 0, value & 1 == 1 else {
            throw DracoDecodeFailure("Invalid max quantized normal value.")
        }
        let bits = dracoMSB(UInt32(bitPattern: value)) + 1
        guard bits >= 2, bits <= 30 else {
            throw DracoDecodeFailure("Invalid normal quantization bits.")
        }
        quantizationBits = bits
        maxQuantizedValue = (Int32(1) << Int32(bits)) - 1
        let maximum = maxQuantizedValue - 1
        centerValue = maximum / 2
    }

    func computeOriginal(predicted: [Int32], corrections: [Int32]) throws -> [Int32] {
        switch kind {
        case .wrap:
            var result = [Int32](repeating: 0, count: corrections.count)
            for component in corrections.indices {
                var clamped = predicted[component]
                if clamped > maxValue { clamped = maxValue }
                if clamped < minValue { clamped = minValue }
                var value = Int64(clamped) + Int64(corrections[component])
                if value > Int64(maxValue) {
                    value -= Int64(maxDif)
                } else if value < Int64(minValue) {
                    value += Int64(maxDif)
                }
                result[component] = Int32(truncatingIfNeeded: value)
            }
            return result
        case .octahedron, .octahedronCanonicalized:
            guard predicted.count >= 2, corrections.count >= 2 else {
                throw DracoDecodeFailure("Invalid normal prediction dimensions.")
            }
            let result: (Int32, Int32)
            if kind == .octahedron {
                result = computeOriginalPlain(
                    pred0: predicted[0],
                    pred1: predicted[1],
                    corr0: corrections[0],
                    corr1: corrections[1],
                )
            } else {
                result = computeOriginalCanonicalized(
                    pred0: predicted[0],
                    pred1: predicted[1],
                    corr0: corrections[0],
                    corr1: corrections[1],
                )
            }
            var output = predicted
            output[0] = result.0
            output[1] = result.1
            return output
        }
    }

    private func modMax(_ value: Int32) -> Int32 {
        if value > centerValue {
            return value - maxQuantizedValue
        }
        if value < -centerValue {
            return value + maxQuantizedValue
        }
        return value
    }

    private func isInDiamond(_ s: Int32, _ t: Int32) -> Bool {
        UInt32(abs(s)) + UInt32(abs(t)) <= UInt32(centerValue)
    }

    private func invertDiamond(_ s: inout Int32, _ t: inout Int32) {
        let signS: Int32
        let signT: Int32
        if s >= 0 && t >= 0 {
            signS = 1
            signT = 1
        } else if s <= 0 && t <= 0 {
            signS = -1
            signT = -1
        } else {
            signS = s > 0 ? 1 : -1
            signT = t > 0 ? 1 : -1
        }
        let cornerS = UInt32(bitPattern: signS * centerValue)
        let cornerT = UInt32(bitPattern: signT * centerValue)
        var us = UInt32(bitPattern: s)
        var ut = UInt32(bitPattern: t)
        us = us &+ us &- cornerS
        ut = ut &+ ut &- cornerT
        if signS * signT >= 0 {
            let temporary = us
            us = 0 &- ut
            ut = 0 &- temporary
        } else {
            swap(&us, &ut)
        }
        us = us &+ cornerS
        ut = ut &+ cornerT
        s = Int32(bitPattern: us)
        t = Int32(bitPattern: ut)
        s /= 2
        t /= 2
    }

    private func computeOriginalPlain(
        pred0: Int32,
        pred1: Int32,
        corr0: Int32,
        corr1: Int32,
    ) -> (Int32, Int32) {
        let center = centerValue
        var p0 = dracoWrapSub(pred0, center)
        var p1 = dracoWrapSub(pred1, center)
        let inDiamond = isInDiamond(p0, p1)
        if !inDiamond {
            invertDiamond(&p0, &p1)
        }
        var o0 = modMax(dracoAddAsUnsigned(p0, corr0))
        var o1 = modMax(dracoAddAsUnsigned(p1, corr1))
        if !inDiamond {
            invertDiamond(&o0, &o1)
        }
        o0 = dracoAddAsUnsigned(o0, center)
        o1 = dracoAddAsUnsigned(o1, center)
        return (o0, o1)
    }

    private func rotationCount(_ s: Int32, _ t: Int32) -> Int32 {
        if s == 0 {
            if t == 0 { return 0 }
            return t > 0 ? 3 : 1
        }
        if s > 0 {
            return t >= 0 ? 2 : 1
        }
        return t <= 0 ? 0 : 3
    }

    private func rotate(_ s: Int32, _ t: Int32, count: Int32) -> (Int32, Int32) {
        switch count {
        case 1: return (t, -s)
        case 2: return (-s, -t)
        case 3: return (-t, s)
        default: return (s, t)
        }
    }

    private func computeOriginalCanonicalized(
        pred0: Int32,
        pred1: Int32,
        corr0: Int32,
        corr1: Int32,
    ) -> (Int32, Int32) {
        let center = centerValue
        var p0 = dracoWrapSub(pred0, center)
        var p1 = dracoWrapSub(pred1, center)
        let inDiamond = isInDiamond(p0, p1)
        if !inDiamond {
            invertDiamond(&p0, &p1)
        }
        let inBottomLeft = (p0 == 0 && p1 == 0) || (p0 < 0 && p1 <= 0)
        let rotations = rotationCount(p0, p1)
        if !inBottomLeft {
            let rotated = rotate(p0, p1, count: rotations)
            p0 = rotated.0
            p1 = rotated.1
        }
        var o0 = modMax(dracoAddAsUnsigned(p0, corr0))
        var o1 = modMax(dracoAddAsUnsigned(p1, corr1))
        if !inBottomLeft {
            let reverse = (4 - rotations) % 4
            let rotated = rotate(o0, o1, count: reverse)
            o0 = rotated.0
            o1 = rotated.1
        }
        if !inDiamond {
            invertDiamond(&o0, &o1)
        }
        o0 = dracoAddAsUnsigned(o0, center)
        o1 = dracoAddAsUnsigned(o1, center)
        return (o0, o1)
    }
}

// MARK: - Octahedral normal helpers

struct DracoOctahedronToolBox {
    let quantizationBits: Int
    let maxQuantizedValue: Int32
    let maxValue: Int32
    let centerValue: Int32
    let dequantizationScale: CGFloat

    init?(quantizationBits: Int) {
        guard quantizationBits >= 2, quantizationBits <= 30 else {
            return nil
        }
        self.quantizationBits = quantizationBits
        let maxQuantized = (Int32(1) << Int32(quantizationBits)) - 1
        maxQuantizedValue = maxQuantized
        let maximum = maxQuantized - 1
        maxValue = maximum
        centerValue = maximum / 2
        dequantizationScale = 2.0 / CGFloat(maximum)
    }

    func canonicalizeOctahedralCoords(_ inputS: Int32, _ inputT: Int32) -> (Int32, Int32) {
        var s = inputS
        var t = inputT
        let center = centerValue
        let maximum = maxValue
        if (s == 0 && t == 0) || (s == 0 && t == maximum) || (s == maximum && t == 0) {
            s = maximum
            t = maximum
        } else if s == 0 && t > center {
            t = center - (t - center)
        } else if s == maximum && t < center {
            t = center + (center - t)
        } else if t == maximum && s < center {
            s = center + (center - s)
        } else if t == 0 && s > center {
            s = center - (s - center)
        }
        return (s, t)
    }

    func integerVectorToOctahedralCoords(_ vector: [Int32]) -> (Int32, Int32) {
        let center = centerValue
        var s: Int32
        var t: Int32
        if vector[0] >= 0 {
            s = vector[1] + center
            t = vector[2] + center
        } else {
            if vector[1] < 0 {
                s = abs(vector[2])
            } else {
                s = maxValue - abs(vector[2])
            }
            if vector[2] < 0 {
                t = abs(vector[1])
            } else {
                t = maxValue - abs(vector[1])
            }
        }
        return canonicalizeOctahedralCoords(s, t)
    }

    func canonicalizeIntegerVector(_ input: [Int32]) -> [Int32] {
        let center = Int64(centerValue)
        let absSum = Int64(abs(input[0])) + Int64(abs(input[1])) + Int64(abs(input[2]))
        if absSum == 0 {
            return [centerValue, 0, 0]
        }
        let v0 = Int32((Int64(input[0]) * center) / absSum)
        let v1 = Int32((Int64(input[1]) * center) / absSum)
        var v2: Int32
        if input[2] >= 0 {
            v2 = centerValue - abs(v0) - abs(v1)
        } else {
            v2 = -(centerValue - abs(v0) - abs(v1))
        }
        return [v0, v1, v2]
    }

    func octahedralCoordsToUnitVector(_ s: Int32, _ t: Int32) -> [CGFloat] {
        let inS = CGFloat(s) * dequantizationScale - 1.0
        let inT = CGFloat(t) * dequantizationScale - 1.0
        let y = inS
        let z = inT
        let x = 1.0 - abs(y) - abs(z)
        var xOffset = -x
        xOffset = xOffset < 0 ? 0 : xOffset
        let adjustedY = y + (y < 0 ? xOffset : -xOffset)
        let adjustedZ = z + (z < 0 ? xOffset : -xOffset)
        let normSquared = x * x + adjustedY * adjustedY + adjustedZ * adjustedZ
        if normSquared < 1e-6 {
            return [0, 0, 0]
        }
        let d = 1.0 / sqrt(normSquared)
        return [x * d, adjustedY * d, adjustedZ * d]
    }
}

// MARK: - Attribute storage

final class DracoEncodingData {
    var valueIndexToCorner: [Int] = []
    var vertexToValue: [Int] = []
    var numValues: Int = 0

    func prepare(numVertices: Int) {
        valueIndexToCorner = []
        vertexToValue = [Int](repeating: -1, count: max(0, numVertices))
        numValues = 0
    }
}

@ThreeMemberwiseInit
struct DracoQuantizationData: Sendable {
    let minValues: [CGFloat]
    let range: CGFloat
    let bits: Int
}

final class DracoPointAttribute {
    let id: Int
    let type: Int
    let dataType: Int
    let components: Int
    let normalized: Bool
    let uniqueID: Int
    var values: [CGFloat] = []
    var portableInts: [Int32]? = nil
    var portableComponents: Int = 0
    var pointToValue: [Int] = []
    var mappingIsIdentity: Bool = true
    var quantization: DracoQuantizationData? = nil
    var octahedralBits: Int? = nil
    var attributeDataRef: DracoAttributeData? = nil
    var decoderType: Int = 0
    var sequenceType: Int = 0

    init(
        id: Int,
        type: Int,
        dataType: Int,
        components: Int,
        normalized: Bool,
        uniqueID: Int,
    ) {
        self.id = id
        self.type = type
        self.dataType = dataType
        self.components = components
        self.normalized = normalized
        self.uniqueID = uniqueID
    }

    func mappedIndex(forPoint point: Int) -> Int {
        if mappingIsIdentity { return point }
        guard point >= 0, point < pointToValue.count else { return -1 }
        return pointToValue[point]
    }
}

final class DracoAttributeData {
    var decoderID: Int = -1
    var connectivity: DracoMeshAttributeCornerTable? = nil
    var isConnectivityUsed: Bool = true
    var encodingData = DracoEncodingData()
    var seamCorners: [Int] = []
}

final class DracoAttributeController {
    enum Kind {
        case linear
        case mesh(attDataID: Int, decoderType: Int, traversalMethod: Int)
    }

    let id: Int
    let kind: Kind
    var attributes: [DracoPointAttribute] = []
    var sequenceTypes: [Int] = []
    var pointIDs: [Int] = []
    var pointToValue: [Int] = []
    var mappingIsIdentity: Bool = true
    var encodingData: DracoEncodingData? = nil
    var attributeDataRef: DracoAttributeData? = nil
    var decoderType: Int = 0

    init(id: Int, kind: Kind) {
        self.id = id
        self.kind = kind
    }
}

// MARK: - Mesh traversal sequencing

func dracoGenerateDepthFirstSequence<T: DracoConnectivityTable>(
    table: T,
    encodingData: DracoEncodingData,
    cornerToPointID: [Int],
) throws -> [Int] {
    let numFaces = table.dracoNumFaces
    let numVertices = table.dracoNumVertices
    var visitedFaces = [Bool](repeating: false, count: numFaces)
    var visitedVertices = [Bool](repeating: false, count: numVertices)
    var sequence: [Int] = []
    sequence.reserveCapacity(numVertices)

    func isFaceVisited(_ corner: Int) -> Bool {
        if corner < 0 { return true }
        let face = corner / 3
        if face < 0 || face >= numFaces { return true }
        return visitedFaces[face]
    }

    func isFaceIndexVisited(_ face: Int) -> Bool {
        if face < 0 || face >= numFaces { return true }
        return visitedFaces[face]
    }

    func onNewVertex(_ vertex: Int, _ corner: Int) throws {
        guard vertex >= 0, vertex < numVertices else {
            throw DracoDecodeFailure("Invalid traversal vertex.")
        }
        guard corner >= 0, corner < cornerToPointID.count else {
            throw DracoDecodeFailure("Invalid traversal corner.")
        }
        sequence.append(cornerToPointID[corner])
        encodingData.valueIndexToCorner.append(corner)
        encodingData.vertexToValue[vertex] = encodingData.numValues
        encodingData.numValues += 1
    }

    func traverseFromCorner(_ startCorner: Int) throws {
        if isFaceVisited(startCorner) { return }
        var stack = [startCorner]
        let nextCorner = table.dracoNext(startCorner)
        let prevCorner = table.dracoPrevious(startCorner)
        let nextVertex = table.dracoVertex(nextCorner)
        let prevVertex = table.dracoVertex(prevCorner)
        guard nextVertex >= 0, prevVertex >= 0 else {
            throw DracoDecodeFailure("Invalid traversal face.")
        }
        if !visitedVertices[nextVertex] {
            visitedVertices[nextVertex] = true
            try onNewVertex(nextVertex, nextCorner)
        }
        if !visitedVertices[prevVertex] {
            visitedVertices[prevVertex] = true
            try onNewVertex(prevVertex, prevCorner)
        }

        while !stack.isEmpty {
            var cornerID = stack[stack.count - 1]
            var faceID = cornerID >= 0 ? cornerID / 3 : -1
            if cornerID < 0 || isFaceVisited(cornerID) {
                stack.removeLast()
                continue
            }
            while true {
                guard faceID >= 0, faceID < numFaces else {
                    throw DracoDecodeFailure("Invalid traversal face.")
                }
                visitedFaces[faceID] = true
                let vertexID = table.dracoVertex(cornerID)
                guard vertexID >= 0 else {
                    throw DracoDecodeFailure("Invalid traversal vertex.")
                }
                if !visitedVertices[vertexID] {
                    let onBoundary = table.dracoIsOnBoundary(vertexID)
                    visitedVertices[vertexID] = true
                    try onNewVertex(vertexID, cornerID)
                    if !onBoundary {
                        let next = table.dracoGetRightCorner(cornerID)
                        guard next >= 0 else {
                            throw DracoDecodeFailure("Invalid traversal corner.")
                        }
                        cornerID = next
                        faceID = cornerID / 3
                        continue
                    }
                }
                let rightCorner = table.dracoGetRightCorner(cornerID)
                let leftCorner = table.dracoGetLeftCorner(cornerID)
                let rightFace = rightCorner >= 0 ? rightCorner / 3 : -1
                let leftFace = leftCorner >= 0 ? leftCorner / 3 : -1
                if rightCorner < 0 || isFaceIndexVisited(rightFace) {
                    if leftCorner < 0 || isFaceIndexVisited(leftFace) {
                        stack.removeLast()
                        break
                    } else {
                        cornerID = leftCorner
                        faceID = leftFace
                    }
                } else if leftCorner < 0 || isFaceIndexVisited(leftFace) {
                    cornerID = rightCorner
                    faceID = rightFace
                } else {
                    stack[stack.count - 1] = leftCorner
                    stack.append(rightCorner)
                    break
                }
            }
        }
    }

    for face in 0..<numFaces {
        try traverseFromCorner(face * 3)
    }
    return sequence
}

func dracoGenerateMaxPredictionSequence<T: DracoConnectivityTable>(
    table: T,
    encodingData: DracoEncodingData,
    cornerToPointID: [Int],
) throws -> [Int] {
    let numFaces = table.dracoNumFaces
    let numVertices = table.dracoNumVertices
    var visitedFaces = [Bool](repeating: false, count: numFaces)
    var visitedVertices = [Bool](repeating: false, count: numVertices)
    var predictionDegree = [Int](repeating: 0, count: numVertices)
    var stacks = [[Int](), [Int](), [Int]()]
    var bestPriority = 0
    var sequence: [Int] = []
    sequence.reserveCapacity(numVertices)

    func isFaceVisited(_ corner: Int) -> Bool {
        if corner < 0 { return true }
        let face = corner / 3
        if face < 0 || face >= numFaces { return true }
        return visitedFaces[face]
    }

    func isFaceIndexVisited(_ face: Int) -> Bool {
        if face < 0 || face >= numFaces { return true }
        return visitedFaces[face]
    }

    func onNewVertex(_ vertex: Int, _ corner: Int) throws {
        guard vertex >= 0, vertex < numVertices else {
            throw DracoDecodeFailure("Invalid traversal vertex.")
        }
        guard corner >= 0, corner < cornerToPointID.count else {
            throw DracoDecodeFailure("Invalid traversal corner.")
        }
        sequence.append(cornerToPointID[corner])
        encodingData.valueIndexToCorner.append(corner)
        encodingData.vertexToValue[vertex] = encodingData.numValues
        encodingData.numValues += 1
    }

    func popNextCorner() -> Int? {
        for priority in bestPriority..<3 where !stacks[priority].isEmpty {
            let result = stacks[priority].removeLast()
            bestPriority = priority
            return result
        }
        return nil
    }

    func addCorner(_ corner: Int, priority: Int) {
        stacks[priority].append(corner)
        if priority < bestPriority {
            bestPriority = priority
        }
    }

    func computePriority(_ corner: Int) -> Int {
        let vertex = table.dracoVertex(corner)
        var priority = 0
        if vertex >= 0 && !visitedVertices[vertex] {
            predictionDegree[vertex] += 1
            priority = predictionDegree[vertex] > 1 ? 1 : 2
        }
        if priority >= 3 {
            priority = 2
        }
        return priority
    }

    func traverseFromCorner(_ startCorner: Int) throws {
        if numVertices == 0 { return }
        stacks[0].append(startCorner)
        bestPriority = 0
        let nextCorner = table.dracoNext(startCorner)
        let prevCorner = table.dracoPrevious(startCorner)
        let nextVertex = table.dracoVertex(nextCorner)
        let prevVertex = table.dracoVertex(prevCorner)
        if nextVertex >= 0 && !visitedVertices[nextVertex] {
            visitedVertices[nextVertex] = true
            try onNewVertex(nextVertex, nextCorner)
        }
        if prevVertex >= 0 && !visitedVertices[prevVertex] {
            visitedVertices[prevVertex] = true
            try onNewVertex(prevVertex, prevCorner)
        }
        let tipVertex = table.dracoVertex(startCorner)
        if tipVertex >= 0 && !visitedVertices[tipVertex] {
            visitedVertices[tipVertex] = true
            try onNewVertex(tipVertex, startCorner)
        }

        while let popped = popNextCorner() {
            var cornerID = popped
            var faceID = cornerID / 3
            if isFaceIndexVisited(faceID) {
                continue
            }
            while true {
                faceID = cornerID / 3
                guard faceID >= 0, faceID < numFaces else {
                    throw DracoDecodeFailure("Invalid traversal face.")
                }
                visitedFaces[faceID] = true
                let vertexID = table.dracoVertex(cornerID)
                guard vertexID >= 0 else {
                    throw DracoDecodeFailure("Invalid traversal vertex.")
                }
                if !visitedVertices[vertexID] {
                    visitedVertices[vertexID] = true
                    try onNewVertex(vertexID, cornerID)
                }
                let rightCorner = table.dracoGetRightCorner(cornerID)
                let leftCorner = table.dracoGetLeftCorner(cornerID)
                let rightFace = rightCorner >= 0 ? rightCorner / 3 : -1
                let leftFace = leftCorner >= 0 ? leftCorner / 3 : -1
                let rightVisited = rightCorner < 0 || isFaceIndexVisited(rightFace)
                let leftVisited = leftCorner < 0 || isFaceIndexVisited(leftFace)

                if !leftVisited {
                    let priority = computePriority(leftCorner)
                    if rightVisited && priority <= bestPriority {
                        cornerID = leftCorner
                        continue
                    } else {
                        addCorner(leftCorner, priority: priority)
                    }
                }
                if !rightVisited {
                    let priority = computePriority(rightCorner)
                    if priority <= bestPriority {
                        cornerID = rightCorner
                        continue
                    } else {
                        addCorner(rightCorner, priority: priority)
                    }
                }
                break
            }
        }
    }

    for face in 0..<numFaces {
        try traverseFromCorner(face * 3)
    }
    return sequence
}

func dracoGenerateMeshSequence<T: DracoConnectivityTable>(
    table: T,
    encodingData: DracoEncodingData,
    cornerToPointID: [Int],
    traversalMethod: Int,
) throws -> [Int] {
    encodingData.prepare(numVertices: table.dracoNumVertices)
    switch traversalMethod {
    case 0:
        return try dracoGenerateDepthFirstSequence(
            table: table,
            encodingData: encodingData,
            cornerToPointID: cornerToPointID,
        )
    case 1:
        return try dracoGenerateMaxPredictionSequence(
            table: table,
            encodingData: encodingData,
            cornerToPointID: cornerToPointID,
        )
    default:
        throw DracoDecodeFailure("Unsupported mesh traversal method.")
    }
}

// MARK: - Prediction schemes

func dracoIntSqrt(_ number: UInt64) -> UInt64 {
    if number == 0 { return 0 }
    var actNumber = number
    var squareRoot: UInt64 = 1
    while actNumber >= 2 {
        squareRoot &*= 2
        actNumber /= 4
    }
    repeat {
        squareRoot = (squareRoot &+ number / squareRoot) / 2
    } while squareRoot &* squareRoot > number
    return squareRoot
}

func dracoAbsUInt64(_ value: Int64) -> UInt64 {
    if value >= 0 { return UInt64(value) }
    return UInt64(bitPattern: 0 &- value)
}

func dracoCrossProduct(
    _ u: (Int64, Int64, Int64),
    _ v: (Int64, Int64, Int64),
) -> (Int64, Int64, Int64) {
    let u0 = UInt64(bitPattern: u.0)
    let u1 = UInt64(bitPattern: u.1)
    let u2 = UInt64(bitPattern: u.2)
    let v0 = UInt64(bitPattern: v.0)
    let v1 = UInt64(bitPattern: v.1)
    let v2 = UInt64(bitPattern: v.2)
    let r0 = Int64(bitPattern: u1 &* v2 &- u2 &* v1)
    let r1 = Int64(bitPattern: u2 &* v0 &- u0 &* v2)
    let r2 = Int64(bitPattern: u0 &* v1 &- u1 &* v0)
    return (r0, r1, r2)
}

func dracoAbsSum(_ value: (Int64, Int64, Int64)) -> Int64 {
    let components = [value.0, value.1, value.2]
    var result: Int64 = 0
    for component in components {
        let magnitude: Int64
        if component >= 0 {
            magnitude = component
        } else if component == Int64.min {
            magnitude = Int64.max
        } else {
            magnitude = -component
        }
        if result > Int64.max - magnitude {
            return Int64.max
        }
        result += magnitude
    }
    return result
}

func dracoComputeParallelogramPrediction(
    dataEntryID: Int,
    corner: Int,
    table: any DracoConnectivityTable,
    vertexToData: [Int],
    data: [Int32],
    numComponents: Int,
) -> [Int32]? {
    let oppositeCorner = table.dracoOpposite(corner)
    if oppositeCorner < 0 { return nil }
    let oppositeNext = table.dracoNext(oppositeCorner)
    let oppositePrevious = table.dracoPrevious(oppositeCorner)
    let oppositeVertex = table.dracoVertex(oppositeCorner)
    let nextVertex = table.dracoVertex(oppositeNext)
    let previousVertex = table.dracoVertex(oppositePrevious)
    guard oppositeVertex >= 0, nextVertex >= 0, previousVertex >= 0 else { return nil }
    guard oppositeVertex < vertexToData.count,
        nextVertex < vertexToData.count,
        previousVertex < vertexToData.count
    else { return nil }
    let oppositeEntry = vertexToData[oppositeVertex]
    let nextEntry = vertexToData[nextVertex]
    let previousEntry = vertexToData[previousVertex]
    guard oppositeEntry >= 0, nextEntry >= 0, previousEntry >= 0 else { return nil }
    guard oppositeEntry < dataEntryID, nextEntry < dataEntryID, previousEntry < dataEntryID else {
        return nil
    }
    let oppositeOffset = oppositeEntry * numComponents
    let nextOffset = nextEntry * numComponents
    let previousOffset = previousEntry * numComponents
    guard oppositeOffset + numComponents <= data.count,
        nextOffset + numComponents <= data.count,
        previousOffset + numComponents <= data.count
    else { return nil }
    var prediction = [Int32](repeating: 0, count: numComponents)
    for component in 0..<numComponents {
        let value =
            Int64(data[nextOffset + component])
            + Int64(data[previousOffset + component])
            - Int64(data[oppositeOffset + component])
        prediction[component] = Int32(truncatingIfNeeded: value)
    }
    return prediction
}

class DracoIntPredictionSchemeBase {
    let transform: DracoPredictionTransform

    init(transform: DracoPredictionTransform) {
        self.transform = transform
    }

    func areCorrectionsPositive() -> Bool {
        transform.areCorrectionsPositive()
    }

    func decodePredictionData(_ reader: DracoReader, version: Int) throws {
        try transform.decodeParameters(reader, version: version)
    }

    func computeOriginalValues(
        _ values: inout [Int32],
        numComponents: Int,
        pointIDs: [Int],
    ) throws {
        throw DracoDecodeFailure("Prediction scheme is not implemented.")
    }
}

final class DracoDeltaPredictionScheme: DracoIntPredictionSchemeBase {
    override func computeOriginalValues(
        _ values: inout [Int32],
        numComponents: Int,
        pointIDs: [Int],
    ) throws {
        guard numComponents > 0, values.count % numComponents == 0 else {
            throw DracoDecodeFailure("Invalid delta prediction dimensions.")
        }
        var predicted = [Int32](repeating: 0, count: numComponents)
        var offset = 0
        while offset < values.count {
            let corrections = Array(values[offset..<(offset + numComponents)])
            let original = try transform.computeOriginal(
                predicted: predicted,
                corrections: corrections,
            )
            for component in 0..<numComponents {
                values[offset + component] = original[component]
            }
            predicted = original
            offset += numComponents
        }
    }
}

final class DracoParallelogramPredictionScheme: DracoIntPredictionSchemeBase {
    private let table: any DracoConnectivityTable
    private let encodingData: DracoEncodingData

    init(
        transform: DracoPredictionTransform,
        table: any DracoConnectivityTable,
        encodingData: DracoEncodingData,
    ) {
        self.table = table
        self.encodingData = encodingData
        super.init(transform: transform)
    }

    override func computeOriginalValues(
        _ values: inout [Int32],
        numComponents: Int,
        pointIDs: [Int],
    ) throws {
        guard numComponents > 0 else {
            throw DracoDecodeFailure("Invalid parallelogram dimensions.")
        }
        let cornerMapSize = encodingData.valueIndexToCorner.count
        guard cornerMapSize * numComponents <= values.count else {
            throw DracoDecodeFailure("Invalid parallelogram value count.")
        }
        guard cornerMapSize > 0 else { return }
        var predicted = [Int32](repeating: 0, count: numComponents)
        var corrections = Array(values[0..<numComponents])
        var original = try transform.computeOriginal(predicted: predicted, corrections: corrections)
        for component in 0..<numComponents {
            values[component] = original[component]
        }
        for entry in 1..<cornerMapSize {
            let offset = entry * numComponents
            corrections = Array(values[offset..<(offset + numComponents)])
            let corner = encodingData.valueIndexToCorner[entry]
            if let parallelogram = dracoComputeParallelogramPrediction(
                dataEntryID: entry,
                corner: corner,
                table: table,
                vertexToData: encodingData.vertexToValue,
                data: values,
                numComponents: numComponents,
            ) {
                predicted = parallelogram
            } else {
                predicted = Array(values[(offset - numComponents)..<offset])
            }
            original = try transform.computeOriginal(predicted: predicted, corrections: corrections)
            for component in 0..<numComponents {
                values[offset + component] = original[component]
            }
        }
    }
}

final class DracoMultiParallelogramPredictionScheme: DracoIntPredictionSchemeBase {
    private let table: any DracoConnectivityTable
    private let encodingData: DracoEncodingData

    init(
        transform: DracoPredictionTransform,
        table: any DracoConnectivityTable,
        encodingData: DracoEncodingData,
    ) {
        self.table = table
        self.encodingData = encodingData
        super.init(transform: transform)
    }

    override func computeOriginalValues(
        _ values: inout [Int32],
        numComponents: Int,
        pointIDs: [Int],
    ) throws {
        guard numComponents > 0 else {
            throw DracoDecodeFailure("Invalid multi-parallelogram dimensions.")
        }
        let cornerMapSize = encodingData.valueIndexToCorner.count
        guard cornerMapSize * numComponents <= values.count else {
            throw DracoDecodeFailure("Invalid multi-parallelogram value count.")
        }
        guard cornerMapSize > 0 else { return }
        let zero = [Int32](repeating: 0, count: numComponents)
        var original = try transform.computeOriginal(
            predicted: zero,
            corrections: Array(values[0..<numComponents]),
        )
        for component in 0..<numComponents {
            values[component] = original[component]
        }
        for entry in 1..<cornerMapSize {
            let startCorner = encodingData.valueIndexToCorner[entry]
            var corner = startCorner
            var numParallelograms = 0
            var sum = [Int32](repeating: 0, count: numComponents)
            while corner >= 0 {
                if let parallelogram = dracoComputeParallelogramPrediction(
                    dataEntryID: entry,
                    corner: corner,
                    table: table,
                    vertexToData: encodingData.vertexToValue,
                    data: values,
                    numComponents: numComponents,
                ) {
                    for component in 0..<numComponents {
                        sum[component] = dracoAddAsUnsigned(sum[component], parallelogram[component])
                    }
                    numParallelograms += 1
                }
                let next = table.dracoSwingRight(corner)
                corner = next == startCorner ? -1 : next
            }
            let offset = entry * numComponents
            let corrections = Array(values[offset..<(offset + numComponents)])
            let predicted: [Int32]
            if numParallelograms == 0 {
                predicted = Array(values[(offset - numComponents)..<offset])
            } else {
                predicted = sum.map { $0 / Int32(numParallelograms) }
            }
            original = try transform.computeOriginal(predicted: predicted, corrections: corrections)
            for component in 0..<numComponents {
                values[offset + component] = original[component]
            }
        }
    }
}

final class DracoConstrainedMultiParallelogramPredictionScheme: DracoIntPredictionSchemeBase {
    private let table: any DracoConnectivityTable
    private let encodingData: DracoEncodingData
    private var creaseEdges: [[Bool]] = [[], [], [], []]
    private var creasePositions = [0, 0, 0, 0]

    init(
        transform: DracoPredictionTransform,
        table: any DracoConnectivityTable,
        encodingData: DracoEncodingData,
    ) {
        self.table = table
        self.encodingData = encodingData
        super.init(transform: transform)
    }

    override func decodePredictionData(_ reader: DracoReader, version: Int) throws {
        if version < 0x0202 {
            let mode = try reader.readU8()
            guard mode == 0 else {
                throw DracoDecodeFailure("Unsupported constrained multi-parallelogram mode.")
            }
        }
        for context in 0..<4 {
            let numFlags = Int(try reader.readVarint32())
            guard numFlags <= table.dracoNumCorners else {
                throw DracoDecodeFailure("Invalid crease flag count.")
            }
            if numFlags > 0 {
                var flags = [Bool](repeating: false, count: numFlags)
                let decoder = DracoRansBitDecoder()
                try decoder.startDecoding(reader, version: version)
                for index in 0..<numFlags {
                    flags[index] = decoder.decodeBit()
                }
                creaseEdges[context] = flags
            }
        }
        try transform.decodeParameters(reader, version: version)
    }

    override func computeOriginalValues(
        _ values: inout [Int32],
        numComponents: Int,
        pointIDs: [Int],
    ) throws {
        guard numComponents > 0 else {
            throw DracoDecodeFailure("Invalid constrained prediction dimensions.")
        }
        let cornerMapSize = encodingData.valueIndexToCorner.count
        guard cornerMapSize * numComponents <= values.count else {
            throw DracoDecodeFailure("Invalid constrained prediction value count.")
        }
        guard cornerMapSize > 0 else { return }
        let zero = [Int32](repeating: 0, count: numComponents)
        var original = try transform.computeOriginal(
            predicted: zero,
            corrections: Array(values[0..<numComponents]),
        )
        for component in 0..<numComponents {
            values[component] = original[component]
        }
        for entry in 1..<cornerMapSize {
            let startCorner = encodingData.valueIndexToCorner[entry]
            var corner = startCorner
            var numParallelograms = 0
            var firstPass = true
            var predictions: [[Int32]] = []
            while corner >= 0 {
                if let parallelogram = dracoComputeParallelogramPrediction(
                    dataEntryID: entry,
                    corner: corner,
                    table: table,
                    vertexToData: encodingData.vertexToValue,
                    data: values,
                    numComponents: numComponents,
                ) {
                    predictions.append(parallelogram)
                    numParallelograms += 1
                    if numParallelograms == 4 {
                        break
                    }
                }
                if firstPass {
                    corner = table.dracoSwingLeft(corner)
                } else {
                    corner = table.dracoSwingRight(corner)
                }
                if corner == startCorner {
                    break
                }
                if corner < 0 && firstPass {
                    firstPass = false
                    corner = table.dracoSwingRight(startCorner)
                }
            }
            let offset = entry * numComponents
            let corrections = Array(values[offset..<(offset + numComponents)])
            var predicted: [Int32]
            if numParallelograms > 0 {
                var multi = [Int32](repeating: 0, count: numComponents)
                var numUsed = 0
                for index in 0..<numParallelograms {
                    let context = numParallelograms - 1
                    let position = creasePositions[context]
                    creasePositions[context] += 1
                    guard position < creaseEdges[context].count else {
                        throw DracoDecodeFailure("Missing crease edge flags.")
                    }
                    if !creaseEdges[context][position] {
                        numUsed += 1
                        for component in 0..<numComponents {
                            multi[component] = dracoAddAsUnsigned(
                                multi[component],
                                predictions[index][component],
                            )
                        }
                    }
                }
                if numUsed == 0 {
                    predicted = Array(values[(offset - numComponents)..<offset])
                } else {
                    predicted = multi.map { $0 / Int32(numUsed) }
                }
            } else {
                predicted = Array(values[(offset - numComponents)..<offset])
            }
            original = try transform.computeOriginal(predicted: predicted, corrections: corrections)
            for component in 0..<numComponents {
                values[offset + component] = original[component]
            }
        }
    }
}

func dracoFloatToInt32Trunc(_ value: CGFloat) -> Int32 {
    if value.isNaN || Double(value) > Double(Int32.max) || Double(value) < Double(Int32.min) {
        return Int32.min
    }
    return Int32(value)
}

func dracoFloatToInt32Round(_ value: CGFloat) -> Int32 {
    let rounded = floor(Double(value) + 0.5)
    if rounded.isNaN || rounded > Double(Int32.max) || rounded < Double(Int32.min) {
        return Int32.min
    }
    return Int32(rounded)
}

final class DracoTexCoordsPredictionScheme: DracoIntPredictionSchemeBase {
    private let table: any DracoConnectivityTable
    private let encodingData: DracoEncodingData
    private let parentPosition: DracoPointAttribute
    private let portable: Bool
    private let version: Int
    private var orientations: [Bool] = []

    init(
        transform: DracoPredictionTransform,
        table: any DracoConnectivityTable,
        encodingData: DracoEncodingData,
        parentPosition: DracoPointAttribute,
        portable: Bool,
        version: Int,
    ) {
        self.table = table
        self.encodingData = encodingData
        self.parentPosition = parentPosition
        self.portable = portable
        self.version = version
        super.init(transform: transform)
    }

    override func decodePredictionData(_ reader: DracoReader, version: Int) throws {
        let count: Int
        if portable {
            let signed = try reader.readI32LE()
            guard signed >= 0 else {
                throw DracoDecodeFailure("Invalid UV orientation count.")
            }
            count = Int(signed)
        } else if version < 0x0202 {
            count = Int(try reader.readU8())
        } else {
            count = Int(try reader.readVarint32())
        }
        if !portable && count == 0 {
            throw DracoDecodeFailure("Invalid UV orientation count.")
        }
        guard count <= table.dracoNumCorners else {
            throw DracoDecodeFailure("Too many UV orientations.")
        }
        orientations = [Bool](repeating: true, count: count)
        if count > 0 {
            let decoder = DracoRansBitDecoder()
            try decoder.startDecoding(reader, version: version)
            var last = true
            for index in 0..<count {
                if !decoder.decodeBit() {
                    last.toggle()
                }
                orientations[index] = last
            }
        }
        try transform.decodeParameters(reader, version: version)
    }

    private func parentPositionInt64(entryID: Int, pointIDs: [Int]) throws -> (Int64, Int64, Int64) {
        guard entryID >= 0, entryID < pointIDs.count else {
            throw DracoDecodeFailure("Invalid UV prediction entry.")
        }
        let point = pointIDs[entryID]
        let valueIndex = parentPosition.mappedIndex(forPoint: point)
        guard valueIndex >= 0,
            parentPosition.portableComponents == 3,
            let ints = parentPosition.portableInts,
            valueIndex * 3 + 2 < ints.count
        else {
            throw DracoDecodeFailure("Missing quantized position for UV prediction.")
        }
        return (
            Int64(ints[valueIndex * 3]),
            Int64(ints[valueIndex * 3 + 1]),
            Int64(ints[valueIndex * 3 + 2]),
        )
    }

    private func parentPositionFloat(entryID: Int, pointIDs: [Int]) throws -> (CGFloat, CGFloat, CGFloat) {
        let value = try parentPositionInt64(entryID: entryID, pointIDs: pointIDs)
        return (CGFloat(value.0), CGFloat(value.1), CGFloat(value.2))
    }

    override func computeOriginalValues(
        _ values: inout [Int32],
        numComponents: Int,
        pointIDs: [Int],
    ) throws {
        guard numComponents == 2 else {
            throw DracoDecodeFailure("Texture coordinate prediction requires two components.")
        }
        let cornerMapSize = encodingData.valueIndexToCorner.count
        guard cornerMapSize * 2 <= values.count else {
            throw DracoDecodeFailure("Invalid texture coordinate value count.")
        }
        for entry in 0..<cornerMapSize {
            let predicted: [Int32]
            if portable {
                predicted = try computePortablePrediction(
                    entry: entry,
                    corner: encodingData.valueIndexToCorner[entry],
                    values: values,
                    pointIDs: pointIDs,
                )
            } else {
                predicted = try computeDeprecatedPrediction(
                    entry: entry,
                    corner: encodingData.valueIndexToCorner[entry],
                    values: values,
                    pointIDs: pointIDs,
                )
            }
            let offset = entry * 2
            let corrections = [values[offset], values[offset + 1]]
            let original = try transform.computeOriginal(predicted: predicted, corrections: corrections)
            values[offset] = original[0]
            values[offset + 1] = original[1]
        }
    }

    private func computePortablePrediction(
        entry dataID: Int,
        corner cornerID: Int,
        values: [Int32],
        pointIDs: [Int],
    ) throws -> [Int32] {
        let nextCorner = table.dracoNext(cornerID)
        let previousCorner = table.dracoPrevious(cornerID)
        let nextVertex = table.dracoVertex(nextCorner)
        let previousVertex = table.dracoVertex(previousCorner)
        guard nextVertex >= 0, previousVertex >= 0,
            nextVertex < encodingData.vertexToValue.count,
            previousVertex < encodingData.vertexToValue.count
        else {
            throw DracoDecodeFailure("Invalid UV prediction corner.")
        }
        let nextDataID = encodingData.vertexToValue[nextVertex]
        let previousDataID = encodingData.vertexToValue[previousVertex]

        if previousDataID < dataID && nextDataID < dataID {
            let nUV = (
                Int64(values[nextDataID * 2]),
                Int64(values[nextDataID * 2 + 1]),
            )
            let pUV = (
                Int64(values[previousDataID * 2]),
                Int64(values[previousDataID * 2 + 1]),
            )
            if pUV == nUV {
                return [Int32(truncatingIfNeeded: pUV.0), Int32(truncatingIfNeeded: pUV.1)]
            }
            let tip = try parentPositionInt64(entryID: dataID, pointIDs: pointIDs)
            let next = try parentPositionInt64(entryID: nextDataID, pointIDs: pointIDs)
            let previous = try parentPositionInt64(entryID: previousDataID, pointIDs: pointIDs)
            let pn = (previous.0 - next.0, previous.1 - next.1, previous.2 - next.2)
            let pnNorm2 = pn.0 * pn.0 + pn.1 * pn.1 + pn.2 * pn.2
            if pnNorm2 != 0 {
                let pnNorm = UInt64(bitPattern: pnNorm2)
                let cn = (tip.0 - next.0, tip.1 - next.1, tip.2 - next.2)
                let cnDotPn = pn.0 * cn.0 + pn.1 * cn.1 + pn.2 * cn.2
                let pnUV = (pUV.0 - nUV.0, pUV.1 - nUV.1)
                let nUVMax = max(dracoAbsUInt64(nUV.0), dracoAbsUInt64(nUV.1))
                if pnNorm > 0 && nUVMax > UInt64(Int64.max) / pnNorm {
                    return try fallbackPrediction(
                        dataID: dataID,
                        nextDataID: nextDataID,
                        previousDataID: previousDataID,
                        values: values,
                    )
                }
                let pnUVMax = max(dracoAbsUInt64(pnUV.0), dracoAbsUInt64(pnUV.1))
                if pnUVMax == 0 || dracoAbsUInt64(cnDotPn) > UInt64(Int64.max) / pnUVMax {
                    return try fallbackPrediction(
                        dataID: dataID,
                        nextDataID: nextDataID,
                        previousDataID: previousDataID,
                        values: values,
                    )
                }
                let xU = (
                    UInt64(bitPattern: nUV.0) &* pnNorm
                        &+ UInt64(bitPattern: pnUV.0) &* UInt64(bitPattern: cnDotPn),
                    UInt64(bitPattern: nUV.1) &* pnNorm
                        &+ UInt64(bitPattern: pnUV.1) &* UInt64(bitPattern: cnDotPn),
                )
                let pnMax = max(
                    max(dracoAbsUInt64(pn.0), dracoAbsUInt64(pn.1)),
                    dracoAbsUInt64(pn.2),
                )
                if dracoAbsUInt64(cnDotPn) > UInt64(Int64.max) / pnMax {
                    return try fallbackPrediction(
                        dataID: dataID,
                        nextDataID: nextDataID,
                        previousDataID: previousDataID,
                        values: values,
                    )
                }
                let divisor = Int64(bitPattern: pnNorm)
                let xPos = (
                    next.0 &+ (cnDotPn &* pn.0 / divisor),
                    next.1 &+ (cnDotPn &* pn.1 / divisor),
                    next.2 &+ (cnDotPn &* pn.2 / divisor),
                )
                let cx = (tip.0 - xPos.0, tip.1 - xPos.1, tip.2 - xPos.2)
                let cxNorm2 = UInt64(bitPattern: cx.0 &* cx.0 &+ cx.1 &* cx.1 &+ cx.2 &* cx.2)
                let normSquared = dracoIntSqrt(cxNorm2 &* pnNorm)
                let cxUV = (
                    Int64(bitPattern: UInt64(bitPattern: pnUV.1) &* normSquared),
                    Int64(bitPattern: UInt64(bitPattern: 0 &- pnUV.0) &* normSquared),
                )
                guard !orientations.isEmpty else {
                    throw DracoDecodeFailure("Missing UV orientation.")
                }
                let orientation = orientations.removeLast()
                let sumU =
                    orientation
                    ? (xU.0 &+ UInt64(bitPattern: cxUV.0), xU.1 &+ UInt64(bitPattern: cxUV.1))
                    : (xU.0 &- UInt64(bitPattern: cxUV.0), xU.1 &- UInt64(bitPattern: cxUV.1))
                let predicted0 = Int64(bitPattern: sumU.0) / divisor
                let predicted1 = Int64(bitPattern: sumU.1) / divisor
                return [Int32(truncatingIfNeeded: predicted0), Int32(truncatingIfNeeded: predicted1)]
            }
        }
        return try fallbackPrediction(
            dataID: dataID,
            nextDataID: nextDataID,
            previousDataID: previousDataID,
            values: values,
        )
    }

    private func fallbackPrediction(
        dataID: Int,
        nextDataID: Int,
        previousDataID: Int,
        values: [Int32],
    ) throws -> [Int32] {
        var dataOffset = 0
        if previousDataID < dataID {
            dataOffset = previousDataID * 2
        }
        if nextDataID < dataID {
            dataOffset = nextDataID * 2
        } else {
            if dataID > 0 {
                dataOffset = (dataID - 1) * 2
            } else {
                return [0, 0]
            }
        }
        guard dataOffset >= 0, dataOffset + 1 < values.count else {
            throw DracoDecodeFailure("Invalid UV prediction offset.")
        }
        return [values[dataOffset], values[dataOffset + 1]]
    }

    private func computeDeprecatedPrediction(
        entry dataID: Int,
        corner cornerID: Int,
        values: [Int32],
        pointIDs: [Int],
    ) throws -> [Int32] {
        let nextCorner = table.dracoNext(cornerID)
        let previousCorner = table.dracoPrevious(cornerID)
        let nextVertex = table.dracoVertex(nextCorner)
        let previousVertex = table.dracoVertex(previousCorner)
        guard nextVertex >= 0, previousVertex >= 0,
            nextVertex < encodingData.vertexToValue.count,
            previousVertex < encodingData.vertexToValue.count
        else {
            throw DracoDecodeFailure("Invalid UV prediction corner.")
        }
        let nextDataID = encodingData.vertexToValue[nextVertex]
        let previousDataID = encodingData.vertexToValue[previousVertex]
        if previousDataID < dataID && nextDataID < dataID {
            let nUV = (
                CGFloat(values[nextDataID * 2]),
                CGFloat(values[nextDataID * 2 + 1]),
            )
            let pUV = (
                CGFloat(values[previousDataID * 2]),
                CGFloat(values[previousDataID * 2 + 1]),
            )
            if pUV == nUV {
                return [
                    dracoFloatToInt32Trunc(pUV.0),
                    dracoFloatToInt32Trunc(pUV.1),
                ]
            }
            let tip = try parentPositionFloat(entryID: dataID, pointIDs: pointIDs)
            let next = try parentPositionFloat(entryID: nextDataID, pointIDs: pointIDs)
            let previous = try parentPositionFloat(entryID: previousDataID, pointIDs: pointIDs)
            let pn = (
                previous.0 - next.0,
                previous.1 - next.1,
                previous.2 - next.2,
            )
            let cn = (tip.0 - next.0, tip.1 - next.1, tip.2 - next.2)
            let pnNorm2 = pn.0 * pn.0 + pn.1 * pn.1 + pn.2 * pn.2
            var s: CGFloat = 0
            var t: CGFloat = 0
            if version < 0x0102 || pnNorm2 > 0 {
                let dot = pn.0 * cn.0 + pn.1 * cn.1 + pn.2 * cn.2
                s = dot / pnNorm2
                let diff = (
                    cn.0 - pn.0 * s,
                    cn.1 - pn.1 * s,
                    cn.2 - pn.2 * s,
                )
                t = sqrt((diff.0 * diff.0 + diff.1 * diff.1 + diff.2 * diff.2) / pnNorm2)
            }
            let pnUV = (pUV.0 - nUV.0, pUV.1 - nUV.1)
            let pnus = pnUV.0 * s + nUV.0
            let pnut = pnUV.0 * t
            let pnvs = pnUV.1 * s + nUV.1
            let pnvt = pnUV.1 * t
            guard !orientations.isEmpty else {
                throw DracoDecodeFailure("Missing UV orientation.")
            }
            let orientation = orientations.removeLast()
            let predictedUV: (CGFloat, CGFloat)
            if orientation {
                predictedUV = (pnus - pnvt, pnvs + pnut)
            } else {
                predictedUV = (pnus + pnvt, pnvs - pnut)
            }
            return [
                dracoFloatToInt32Round(predictedUV.0),
                dracoFloatToInt32Round(predictedUV.1),
            ]
        }
        return try fallbackPrediction(
            dataID: dataID,
            nextDataID: nextDataID,
            previousDataID: previousDataID,
            values: values,
        )
    }
}

final class DracoGeometricNormalPredictionScheme: DracoIntPredictionSchemeBase {
    private let table: any DracoConnectivityTable
    private let encodingData: DracoEncodingData
    private let parentPosition: DracoPointAttribute
    private let version: Int
    private var predictionMode = 1
    private var flipDecoder: DracoRansBitDecoder? = nil

    init(
        transform: DracoPredictionTransform,
        table: any DracoConnectivityTable,
        encodingData: DracoEncodingData,
        parentPosition: DracoPointAttribute,
        version: Int,
    ) {
        self.table = table
        self.encodingData = encodingData
        self.parentPosition = parentPosition
        self.version = version
        super.init(transform: transform)
    }

    override func decodePredictionData(_ reader: DracoReader, version: Int) throws {
        try transform.decodeParameters(reader, version: version)
        if version < 0x0202 {
            let mode = try reader.readU8()
            guard mode <= 1 else {
                throw DracoDecodeFailure("Invalid normal prediction mode.")
            }
            predictionMode = Int(mode)
        } else {
            predictionMode = 1
        }
        let decoder = DracoRansBitDecoder()
        try decoder.startDecoding(reader, version: version)
        flipDecoder = decoder
    }

    private func positionForEntry(_ dataID: Int, pointIDs: [Int]) throws -> (Int64, Int64, Int64) {
        guard dataID >= 0, dataID < pointIDs.count else {
            throw DracoDecodeFailure("Invalid normal parent entry.")
        }
        let point = pointIDs[dataID]
        let valueIndex = parentPosition.mappedIndex(forPoint: point)
        guard valueIndex >= 0,
            parentPosition.portableComponents == 3,
            let ints = parentPosition.portableInts,
            valueIndex * 3 + 2 < ints.count
        else {
            throw DracoDecodeFailure("Missing quantized position for normal prediction.")
        }
        return (
            Int64(ints[valueIndex * 3]),
            Int64(ints[valueIndex * 3 + 1]),
            Int64(ints[valueIndex * 3 + 2]),
        )
    }

    private func positionForCorner(
        _ corner: Int,
        pointIDs: [Int],
    ) throws -> (Int64, Int64, Int64) {
        let vertex = table.dracoVertex(corner)
        guard vertex >= 0, vertex < encodingData.vertexToValue.count else {
            throw DracoDecodeFailure("Invalid normal prediction corner.")
        }
        let dataID = encodingData.vertexToValue[vertex]
        return try positionForEntry(dataID, pointIDs: pointIDs)
    }

    private func predictNormal(
        corner cornerID: Int,
        pointIDs: [Int],
    ) throws -> [Int32] {
        let centerPosition = try positionForCorner(cornerID, pointIDs: pointIDs)
        var normal: (Int64, Int64, Int64) = (0, 0, 0)
        var citCorner = cornerID
        let citStart = cornerID
        var leftTraversal = true
        while citCorner >= 0 {
            let nextCorner: Int
            let previousCorner: Int
            if predictionMode == 0 {
                nextCorner = table.dracoNext(cornerID)
                previousCorner = table.dracoPrevious(cornerID)
            } else {
                nextCorner = table.dracoNext(citCorner)
                previousCorner = table.dracoPrevious(citCorner)
            }
            let nextPosition = try positionForCorner(nextCorner, pointIDs: pointIDs)
            let previousPosition = try positionForCorner(previousCorner, pointIDs: pointIDs)
            let deltaNext = (
                nextPosition.0 &- centerPosition.0,
                nextPosition.1 &- centerPosition.1,
                nextPosition.2 &- centerPosition.2,
            )
            let deltaPrevious = (
                previousPosition.0 &- centerPosition.0,
                previousPosition.1 &- centerPosition.1,
                previousPosition.2 &- centerPosition.2,
            )
            let cross = dracoCrossProduct(deltaNext, deltaPrevious)
            normal.0 = Int64(bitPattern: UInt64(bitPattern: normal.0) &+ UInt64(bitPattern: cross.0))
            normal.1 = Int64(bitPattern: UInt64(bitPattern: normal.1) &+ UInt64(bitPattern: cross.1))
            normal.2 = Int64(bitPattern: UInt64(bitPattern: normal.2) &+ UInt64(bitPattern: cross.2))

            if leftTraversal {
                let swung = table.dracoSwingLeft(citCorner)
                if swung < 0 {
                    citCorner = table.dracoSwingRight(citStart)
                    leftTraversal = false
                } else if swung == citStart {
                    citCorner = -1
                } else {
                    citCorner = swung
                }
            } else {
                citCorner = table.dracoSwingRight(citCorner)
            }
        }
        let upperBound: Int64 = 1 << 29
        let absSum = dracoAbsSum(normal)
        if absSum > upperBound {
            let quotient = absSum / upperBound
            if quotient > 0 {
                normal = (normal.0 / quotient, normal.1 / quotient, normal.2 / quotient)
            }
        }
        return [
            Int32(truncatingIfNeeded: normal.0),
            Int32(truncatingIfNeeded: normal.1),
            Int32(truncatingIfNeeded: normal.2),
        ]
    }

    override func computeOriginalValues(
        _ values: inout [Int32],
        numComponents: Int,
        pointIDs: [Int],
    ) throws {
        guard numComponents == 2 else {
            throw DracoDecodeFailure("Normal prediction requires two components.")
        }
        guard let box = DracoOctahedronToolBox(quantizationBits: transform.quantizationBits) else {
            throw DracoDecodeFailure("Invalid normal quantization.")
        }
        guard let flipDecoder else {
            throw DracoDecodeFailure("Missing normal flip data.")
        }
        let cornerMapSize = encodingData.valueIndexToCorner.count
        guard cornerMapSize * 2 <= values.count else {
            throw DracoDecodeFailure("Invalid normal value count.")
        }
        for entry in 0..<cornerMapSize {
            let corner = encodingData.valueIndexToCorner[entry]
            var predicted3D = try predictNormal(corner: corner, pointIDs: pointIDs)
            predicted3D = box.canonicalizeIntegerVector(predicted3D)
            if flipDecoder.decodeBit() {
                predicted3D = [
                    0 &- predicted3D[0],
                    0 &- predicted3D[1],
                    0 &- predicted3D[2],
                ]
            }
            let oct = box.integerVectorToOctahedralCoords(predicted3D)
            let offset = entry * 2
            let corrections = [values[offset], values[offset + 1]]
            let original = try transform.computeOriginal(
                predicted: [oct.0, oct.1],
                corrections: corrections,
            )
            values[offset] = original[0]
            values[offset + 1] = original[1]
        }
    }
}

extension DracoReader {
    func readU64LE() throws -> UInt64 {
        let low = UInt64(try readU32LE())
        let high = UInt64(try readU32LE())
        return low | (high << 32)
    }
}

// MARK: - Edgebreaker traversal

private let dracoTopologyC = 0
private let dracoTopologyS = 1
private let dracoTopologyL = 3
private let dracoTopologyR = 5
private let dracoTopologyE = 7
private let dracoTopologyInvalid = 9
private let dracoSymbolToTopology = [0, 1, 3, 5, 7]

struct DracoTopologySplitEvent {
    let splitSymbolID: Int
    let sourceSymbolID: Int
    var sourceEdge: Int
}

final class DracoEdgebreakerTraversal {
    enum Kind: Int {
        case standard = 0
        case predictive = 1
        case valence = 2
    }

    let kind: Kind
    let version: Int
    let reader: DracoReader
    let cornerTable: DracoCornerTable
    let numAttributeData: Int

    private var symbolWindow: DracoBitWindow? = nil
    private var startFaceDecoder: DracoRansBitDecoder? = nil
    private var startFaceWindow: DracoBitWindow? = nil
    private var seamDecoders: [DracoRansBitDecoder] = []

    private var vertexValences: [Int] = []
    private var valenceContexts: [[UInt32]] = []
    private var valenceCounters: [Int] = []
    private var activeContext = -1
    private var lastSymbol = -1

    private var predictionDecoder: DracoRansBitDecoder? = nil
    private var predictedSymbol = -1

    init(
        kind: Kind,
        version: Int,
        reader: DracoReader,
        cornerTable: DracoCornerTable,
        numAttributeData: Int,
    ) {
        self.kind = kind
        self.version = version
        self.reader = reader
        self.cornerTable = cornerTable
        self.numAttributeData = numAttributeData
    }

    func start(numVertices: Int) throws {
        if version < 0x0202 {
            throw DracoDecodeFailure("Unsupported Draco edgebreaker version.")
        }
        switch kind {
        case .standard, .predictive:
            let size = Int(try reader.readVarint64())
            guard size >= 0, size <= reader.remaining else {
                throw DracoDecodeFailure("Invalid traversal symbol size.")
            }
            let data = try reader.readBytes(size)
            symbolWindow = DracoBitWindow(bytes: data)
        case .valence:
            break
        }

        let startDecoder = DracoRansBitDecoder()
        try startDecoder.startDecoding(reader, version: version)
        startFaceDecoder = startDecoder

        seamDecoders = []
        for _ in 0..<numAttributeData {
            let decoder = DracoRansBitDecoder()
            try decoder.startDecoding(reader, version: version)
            seamDecoders.append(decoder)
        }

        switch kind {
        case .valence:
            vertexValences = [Int](repeating: 0, count: numVertices)
            valenceContexts = [[UInt32]](repeating: [], count: 6)
            valenceCounters = [Int](repeating: 0, count: 6)
            for context in 0..<6 {
                let count = Int(try reader.readVarint32())
                guard count <= cornerTable.dracoNumFaces else {
                    throw DracoDecodeFailure("Invalid edgebreaker symbol count.")
                }
                if count > 0 {
                    let symbols = try dracoDecodeSymbols(
                        reader,
                        numValues: count,
                        numComponents: 1,
                        version: version,
                    )
                    valenceContexts[context] = symbols
                    valenceCounters[context] = count
                }
            }
        case .predictive:
            let numSplitSymbols = Int(try reader.readI32LE())
            guard numSplitSymbols >= 0, numSplitSymbols < numVertices else {
                throw DracoDecodeFailure("Invalid split symbol count.")
            }
            vertexValences = [Int](repeating: 0, count: numVertices)
            let decoder = DracoRansBitDecoder()
            try decoder.startDecoding(reader, version: version)
            predictionDecoder = decoder
        case .standard:
            break
        }
    }

    private func decodeStandardSymbol() -> Int {
        guard var window = symbolWindow else { return dracoTopologyInvalid }
        let first = window.getBits(1)
        if first == 0 {
            symbolWindow = window
            return dracoTopologyC
        }
        let suffix = window.getBits(2)
        symbolWindow = window
        return Int(first | (suffix << 1))
    }

    func decodeSymbol() -> Int {
        switch kind {
        case .standard:
            lastSymbol = decodeStandardSymbol()
            return lastSymbol
        case .predictive:
            if predictedSymbol != -1, let decoder = predictionDecoder, decoder.decodeBit() {
                lastSymbol = predictedSymbol
                return predictedSymbol
            }
            lastSymbol = decodeStandardSymbol()
            return lastSymbol
        case .valence:
            if activeContext != -1 {
                valenceCounters[activeContext] -= 1
                let counter = valenceCounters[activeContext]
                if counter < 0 {
                    return dracoTopologyInvalid
                }
                let symbolID = Int(valenceContexts[activeContext][counter])
                if symbolID > 4 || symbolID < 0 {
                    return dracoTopologyInvalid
                }
                lastSymbol = dracoSymbolToTopology[symbolID]
                return lastSymbol
            }
            lastSymbol = dracoTopologyE
            return lastSymbol
        }
    }

    func decodeStartFaceConfiguration() throws -> Bool {
        if version >= 0x0202 {
            guard let decoder = startFaceDecoder else {
                throw DracoDecodeFailure("Missing start face decoder.")
            }
            return decoder.decodeBit()
        }
        guard var window = startFaceWindow else { return false }
        let bit = window.getBits(1) != 0
        startFaceWindow = window
        return bit
    }

    func decodeAttributeSeam(_ attribute: Int) throws -> Bool {
        guard attribute >= 0, attribute < seamDecoders.count else {
            throw DracoDecodeFailure("Missing attribute seam decoder.")
        }
        return seamDecoders[attribute].decodeBit()
    }

    func newActiveCornerReached(corner: Int) {
        guard kind == .valence || kind == .predictive else { return }
        let next = cornerTable.dracoNext(corner)
        let previous = cornerTable.dracoPrevious(corner)
        let vertexCorner = cornerTable.dracoVertex(corner)
        let vertexNext = cornerTable.dracoVertex(next)
        let vertexPrevious = cornerTable.dracoVertex(previous)
        guard vertexNext >= 0, vertexPrevious >= 0, vertexNext < vertexValences.count,
            vertexPrevious < vertexValences.count
        else { return }
        switch lastSymbol {
        case dracoTopologyC, dracoTopologyS:
            vertexValences[vertexNext] += 1
            vertexValences[vertexPrevious] += 1
        case dracoTopologyR:
            if vertexCorner >= 0, vertexCorner < vertexValences.count { vertexValences[vertexCorner] += 1 }
            vertexValences[vertexNext] += 1
            vertexValences[vertexPrevious] += 2
        case dracoTopologyL:
            if vertexCorner >= 0, vertexCorner < vertexValences.count { vertexValences[vertexCorner] += 1 }
            vertexValences[vertexNext] += 2
            vertexValences[vertexPrevious] += 1
        case dracoTopologyE:
            if vertexCorner >= 0, vertexCorner < vertexValences.count { vertexValences[vertexCorner] += 2 }
            vertexValences[vertexNext] += 2
            vertexValences[vertexPrevious] += 2
        default:
            break
        }

        if kind == .valence {
            let activeValence = vertexValences[vertexNext]
            let clamped = min(7, max(2, activeValence))
            activeContext = clamped - 2
        } else if lastSymbol == dracoTopologyC || lastSymbol == dracoTopologyR {
            guard next >= 0 else {
                predictedSymbol = -1
                return
            }
            let pivot = cornerTable.dracoVertex(next)
            if pivot >= 0, pivot < vertexValences.count {
                predictedSymbol = vertexValences[pivot] < 6 ? dracoTopologyR : dracoTopologyC
            } else {
                predictedSymbol = -1
            }
        } else {
            predictedSymbol = -1
        }
    }

    func mergeVertices(dest: Int, source: Int) {
        guard kind == .valence || kind == .predictive else { return }
        guard dest >= 0, source >= 0, dest < vertexValences.count, source < vertexValences.count else {
            return
        }
        vertexValences[dest] += vertexValences[source]
    }

    func done() {}
}

extension DracoRansBitDecoder: DracoBitDecoder {
    func decodeLeastSignificantBits32(_ nbits: Int) throws -> UInt32 {
        guard nbits > 0, nbits <= 32 else {
            throw DracoDecodeFailure("Invalid bit count.")
        }
        var result: UInt32 = 0
        for _ in 0..<nbits {
            result = (result << 1) | (decodeBit() ? 1 : 0)
        }
        return result
    }
}

protocol DracoBitDecoder: AnyObject {
    func startDecoding(_ reader: DracoReader, version: Int) throws
    func decodeBit() throws -> Bool
    func decodeLeastSignificantBits32(_ nbits: Int) throws -> UInt32
}

final class DracoDirectBitDecoder: DracoBitDecoder {
    private var words: [UInt32] = []
    private var wordIndex = 0
    private var usedBits = 0

    func startDecoding(_ reader: DracoReader, version: Int) throws {
        let size = Int(try reader.readU32LE())
        guard size > 0, size & 3 == 0, size <= reader.remaining else {
            throw DracoDecodeFailure("Invalid direct bit stream size.")
        }
        let count = size / 4
        var loaded = [UInt32](repeating: 0, count: count)
        for index in 0..<count {
            loaded[index] = try reader.readU32LE()
        }
        words = loaded
        wordIndex = 0
        usedBits = 0
    }

    private func nextBit() -> Bool {
        guard wordIndex < words.count else { return false }
        let selector = UInt32(1) << UInt32(31 - usedBits)
        let bit = (words[wordIndex] & selector) != 0
        usedBits += 1
        if usedBits == 32 {
            wordIndex += 1
            usedBits = 0
        }
        return bit
    }

    func decodeBit() throws -> Bool {
        if wordIndex >= words.count {
            throw DracoDecodeFailure("Direct bit stream is exhausted.")
        }
        return nextBit()
    }

    func decodeLeastSignificantBits32(_ nbits: Int) throws -> UInt32 {
        guard nbits > 0, nbits <= 32 else {
            throw DracoDecodeFailure("Invalid bit count.")
        }
        let remaining = 32 - usedBits
        if nbits <= remaining {
            guard wordIndex < words.count else {
                throw DracoDecodeFailure("Direct bit stream is exhausted.")
            }
            let value = (words[wordIndex] << UInt32(usedBits)) >> UInt32(32 - nbits)
            usedBits += nbits
            if usedBits == 32 {
                wordIndex += 1
                usedBits = 0
            }
            return value
        }
        guard wordIndex + 1 < words.count else {
            throw DracoDecodeFailure("Direct bit stream is exhausted.")
        }
        let valueLeft = words[wordIndex] << UInt32(usedBits)
        let newUsed = nbits - remaining
        wordIndex += 1
        let valueRight = words[wordIndex] >> UInt32(32 - newUsed)
        usedBits = newUsed
        return (valueLeft >> UInt32(32 - newUsed - remaining)) | valueRight
    }
}

final class DracoFoldedBit32Decoder: DracoBitDecoder {
    private var folded: [DracoRansBitDecoder] = []
    private var base: DracoRansBitDecoder? = nil

    func startDecoding(_ reader: DracoReader, version: Int) throws {
        var decoders: [DracoRansBitDecoder] = []
        decoders.reserveCapacity(32)
        for _ in 0..<32 {
            let decoder = DracoRansBitDecoder()
            try decoder.startDecoding(reader, version: version)
            decoders.append(decoder)
        }
        let baseDecoder = DracoRansBitDecoder()
        try baseDecoder.startDecoding(reader, version: version)
        folded = decoders
        base = baseDecoder
    }

    func decodeBit() throws -> Bool {
        guard let base else {
            throw DracoDecodeFailure("Folded bit decoder is not initialized.")
        }
        return base.decodeBit()
    }

    func decodeLeastSignificantBits32(_ nbits: Int) throws -> UInt32 {
        guard nbits > 0, nbits <= 32, folded.count == 32 else {
            throw DracoDecodeFailure("Invalid folded bit decoder state.")
        }
        var result: UInt32 = 0
        for index in 0..<nbits {
            let bit = folded[index].decodeBit()
            result = (result << 1) | (bit ? 1 : 0)
        }
        return result
    }
}

// MARK: - KD-tree point cloud decoding

final class DracoKdTreePointDecoder {
    struct Status {
        let numRemaining: Int
        let lastAxis: Int
        let depth: Int
    }

    struct SplitUndo {
        let depth: Int
        let axis: Int
        let oldLevel: UInt32
        let oldBase: UInt32
    }

    let reader: DracoReader
    let version: Int
    let dimension: Int
    let bitLength: Int

    init(reader: DracoReader, version: Int, dimension: Int, bitLength: Int) {
        self.reader = reader
        self.version = version
        self.dimension = dimension
        self.bitLength = bitLength
    }

    func decode(
        numPoints: Int,
        compressionLevel: Int,
    ) throws -> [UInt32] {
        guard numPoints > 0 else { return [] }
        let numbersDecoder: DracoBitDecoder
        switch compressionLevel {
        case 0, 1:
            numbersDecoder = DracoDirectBitDecoder()
        case 2, 3:
            numbersDecoder = DracoRansBitDecoder()
        case 4, 5, 6:
            numbersDecoder = DracoFoldedBit32Decoder()
        default:
            throw DracoDecodeFailure("Invalid KD-tree compression level.")
        }
        let remainingBitsDecoder = DracoDirectBitDecoder()
        let axisDecoder = DracoDirectBitDecoder()
        let halfDecoder = DracoDirectBitDecoder()
        try numbersDecoder.startDecoding(reader, version: version)
        try remainingBitsDecoder.startDecoding(reader, version: version)
        try axisDecoder.startDecoding(reader, version: version)
        try halfDecoder.startDecoding(reader, version: version)
        let selectAxis = compressionLevel == 6

        var pointValues = [UInt32](repeating: 0, count: numPoints * dimension)
        var outputIndex = 0
        var decodedCount = 0

        func emit(_ values: [UInt32]) throws {
            guard outputIndex < numPoints else {
                throw DracoDecodeFailure("KD-tree produced too many points.")
            }
            let baseOffset = outputIndex * dimension
            for index in 0..<dimension {
                pointValues[baseOffset + index] = values[index]
            }
            outputIndex += 1
            decodedCount += 1
        }

        var base = [UInt32](repeating: 0, count: dimension)
        var levels = [UInt32](repeating: 0, count: dimension)
        var undo: [SplitUndo] = []
        var currentDepth = 0
        var stack: [Status] = []
        stack.append(Status(numRemaining: numPoints, lastAxis: 0, depth: 0))

        while let status = stack.popLast() {
            if status.depth != currentDepth {
                if status.depth > currentDepth {
                    throw DracoDecodeFailure("Invalid KD-tree depth.")
                }
                while let split = undo.last {
                    if split.depth < status.depth { break }
                    base[split.axis] = split.oldBase
                    if split.depth == status.depth {
                        break
                    }
                    levels[split.axis] = split.oldLevel
                    undo.removeLast()
                }
                currentDepth = status.depth
            }
            let numRemaining = status.numRemaining
            guard numRemaining > 0, numRemaining <= numPoints else {
                throw DracoDecodeFailure("Invalid KD-tree point count.")
            }

            let axis: Int
            if !selectAxis {
                axis = (status.lastAxis + 1) % dimension
            } else if numRemaining < 64 {
                var bestAxis = 0
                for candidate in 1..<dimension where levels[bestAxis] > levels[candidate] {
                    bestAxis = candidate
                }
                axis = bestAxis
            } else {
                axis = Int(try axisDecoder.decodeLeastSignificantBits32(4))
            }
            guard axis >= 0, axis < dimension else {
                throw DracoDecodeFailure("Invalid KD-tree axis.")
            }
            let level = Int(levels[axis])
            guard level <= bitLength else {
                throw DracoDecodeFailure("Invalid KD-tree level.")
            }

            if bitLength - level == 0 {
                let baseCopy = base
                for _ in 0..<numRemaining {
                    try emit(baseCopy)
                }
                continue
            }

            if numRemaining <= 2 {
                var axes = [Int](repeating: 0, count: dimension)
                axes[0] = axis
                for index in 1..<dimension {
                    axes[index] = (axes[index - 1] + 1) % dimension
                }
                for _ in 0..<numRemaining {
                    var point = [UInt32](repeating: 0, count: dimension)
                    for index in 0..<dimension {
                        let currentAxis = axes[index]
                        point[currentAxis] = 0
                        let remaining = bitLength - Int(levels[currentAxis])
                        if remaining > 0 {
                            point[currentAxis] =
                                try remainingBitsDecoder
                                .decodeLeastSignificantBits32(remaining)
                        }
                        point[currentAxis] = base[currentAxis] | point[currentAxis]
                    }
                    try emit(point)
                }
                continue
            }

            guard decodedCount <= numPoints else {
                throw DracoDecodeFailure("KD-tree point count mismatch.")
            }
            let remainingBits = bitLength - level
            guard remainingBits >= 1, remainingBits <= 32 else {
                throw DracoDecodeFailure("Invalid KD-tree split width.")
            }
            let modifier = UInt32(1) << UInt32(remainingBits - 1)
            let incomingBits = dracoMSB(UInt32(numRemaining))
            guard incomingBits > 0, incomingBits <= 32 else {
                throw DracoDecodeFailure("Invalid KD-tree number width.")
            }
            let number = Int(try numbersDecoder.decodeLeastSignificantBits32(incomingBits))
            let half = numRemaining / 2
            guard half >= number else {
                throw DracoDecodeFailure("Invalid KD-tree split number.")
            }
            var firstHalf = half - number
            var secondHalf = numRemaining - firstHalf
            if firstHalf != secondHalf {
                if !(try halfDecoder.decodeBit()) {
                    swap(&firstHalf, &secondHalf)
                }
            }
            undo.append(
                SplitUndo(
                    depth: currentDepth,
                    axis: axis,
                    oldLevel: levels[axis],
                    oldBase: base[axis],
                )
            )
            levels[axis] = levels[axis] &+ 1
            base[axis] = base[axis] &+ modifier
            if firstHalf > 0 {
                stack.append(Status(numRemaining: firstHalf, lastAxis: axis, depth: currentDepth))
            }
            if secondHalf > 0 {
                stack.append(Status(numRemaining: secondHalf, lastAxis: axis, depth: currentDepth + 1))
            }
            currentDepth += 1
        }
        guard decodedCount == numPoints else {
            throw DracoDecodeFailure("KD-tree produced too few points.")
        }
        return pointValues
    }
}

// MARK: - Decoding run

final class DracoDecodeRun {
    let reader: DracoReader
    var version: Int = 0
    var isMesh: Bool = false
    var isEdgebreaker: Bool = false
    var isKdTreePointCloud: Bool = false
    var pointCount: Int = 0
    var indices: [Int]? = nil
    var baseCornerTable: DracoCornerTable? = nil
    var cornerToPointID: [Int] = []
    var attributeData: [DracoAttributeData] = []
    var posEncodingData = DracoEncodingData()
    var attributes: [DracoPointAttribute] = []
    var controllers: [DracoAttributeController] = []

    init(reader: DracoReader) {
        self.reader = reader
    }

    func run() throws -> DRACODecodedGeometry {
        try decodeHeader()
        if version >= 0x0103 && (_headerFlags & 0x8000) != 0 {
            try skipMetadata()
        }
        if isMesh {
            let method = _encodingMethod
            if method == 0 {
                try decodeSequentialMesh()
            } else if method == 1 {
                isEdgebreaker = true
                try decodeEdgebreakerMesh()
            } else {
                throw DracoDecodeFailure("Unsupported Draco mesh encoding method.")
            }
        } else {
            let method = _encodingMethod
            if method == 0 {
                try decodeSequentialPointCloud()
            } else if method == 1 {
                isKdTreePointCloud = true
                try decodeSequentialPointCloud()
            } else {
                throw DracoDecodeFailure("Unsupported Draco point cloud encoding method.")
            }
        }
        try decodePointAttributes()
        return try buildResult()
    }

    private var _encodingMethod: Int = 0
    private var _headerFlags: UInt16 = 0

    private func decodeHeader() throws {
        guard reader.bytes.count >= 11 else {
            throw DracoDecodeFailure("Input is too short to be a Draco file.")
        }
        reader.pos = 0
        let magic = Array(reader.bytes[0..<5])
        guard magic == Array("DRACO".utf8) else {
            throw DracoDecodeFailure("Not a Draco bitstream.")
        }
        reader.pos = 5
        let major = Int(try reader.readU8())
        let minor = Int(try reader.readU8())
        let geometryType = Int(try reader.readU8())
        let encodingMethod = Int(try reader.readU8())
        let flags = try reader.readU16LE()
        guard geometryType == 0 || geometryType == 1 else {
            throw DracoDecodeFailure("Unknown Draco geometry type.")
        }
        guard major == 2 else {
            throw DracoDecodeFailure("Unsupported Draco bitstream version.")
        }
        if geometryType == 1 {
            guard minor <= 2 else {
                throw DracoDecodeFailure("Unsupported Draco mesh version.")
            }
        } else {
            guard minor <= 3 else {
                throw DracoDecodeFailure("Unsupported Draco point cloud version.")
            }
        }
        reader.major = major
        reader.minor = minor
        version = (major << 8) | minor
        reader.bitstreamVersion = version
        isMesh = geometryType == 1
        _encodingMethod = encodingMethod
        _headerFlags = flags
    }

    private func skipMetadata() throws {
        let numAttributeMetadata = Int(try reader.readVarint32())
        guard numAttributeMetadata <= max(1, reader.remaining) else {
            throw DracoDecodeFailure("Invalid Draco metadata.")
        }
        for _ in 0..<numAttributeMetadata {
            _ = try reader.readVarint32()
            try skipMetadataBlock(depth: 0)
        }
        try skipMetadataBlock(depth: 0)
    }

    private func skipMetadataBlock(depth: Int) throws {
        guard depth <= 1000 else {
            throw DracoDecodeFailure("Draco metadata is too deep.")
        }
        let numEntries = Int(try reader.readVarint32())
        guard numEntries <= max(1, reader.remaining) else {
            throw DracoDecodeFailure("Invalid Draco metadata entry count.")
        }
        for _ in 0..<numEntries {
            let nameLength = Int(try reader.readU8())
            _ = try reader.readBytes(nameLength)
            let dataSize = Int(try reader.readVarint32())
            guard dataSize >= 0, dataSize <= reader.remaining else {
                throw DracoDecodeFailure("Invalid Draco metadata entry size.")
            }
            _ = try reader.readBytes(dataSize)
        }
        let numSubMetadata = Int(try reader.readVarint32())
        guard numSubMetadata <= max(1, reader.remaining) else {
            throw DracoDecodeFailure("Invalid Draco sub-metadata count.")
        }
        for _ in 0..<numSubMetadata {
            let nameLength = Int(try reader.readU8())
            _ = try reader.readBytes(nameLength)
            try skipMetadataBlock(depth: depth + 1)
        }
    }

    private func decodeSequentialPointCloud() throws {
        let count = Int(try reader.readI32LE())
        guard count >= 0 else {
            throw DracoDecodeFailure("Invalid point count.")
        }
        pointCount = count
        indices = nil
    }

    private func decodeSequentialMesh() throws {
        let numFaces = Int(try reader.readVarint32())
        let numPoints = Int(try reader.readVarint32())
        guard numFaces >= 0, numPoints >= 0 else {
            throw DracoDecodeFailure("Invalid mesh dimensions.")
        }
        guard numFaces <= Int(Int32.max) / 3 else {
            throw DracoDecodeFailure("Mesh has too many faces.")
        }
        let connectivityMethod = try reader.readU8()
        var faces: [Int] = []
        faces.reserveCapacity(numFaces * 3)
        if connectivityMethod == 0 {
            let symbols = try dracoDecodeSymbols(
                reader,
                numValues: numFaces * 3,
                numComponents: 1,
                version: version,
            )
            var lastIndex: Int32 = 0
            var symbolIndex = 0
            for _ in 0..<numFaces {
                for _ in 0..<3 {
                    let encoded = symbols[symbolIndex]
                    symbolIndex += 1
                    let raw = Int64(encoded >> 1)
                    let difference: Int64
                    if encoded & 1 != 0 {
                        if raw > Int64(lastIndex) {
                            throw DracoDecodeFailure("Invalid sequential mesh index.")
                        }
                        difference = -raw
                    } else {
                        if raw > Int64(Int32.max) - Int64(lastIndex) {
                            throw DracoDecodeFailure("Sequential mesh index overflow.")
                        }
                        difference = raw
                    }
                    let value = Int64(lastIndex) + difference
                    guard value >= 0, value < Int64(numPoints) else {
                        throw DracoDecodeFailure("Sequential mesh index is out of range.")
                    }
                    lastIndex = Int32(value)
                    faces.append(Int(value))
                }
            }
        } else if numPoints < 256 {
            for _ in 0..<(numFaces * 3) {
                let value = Int(try reader.readU8())
                guard value < numPoints else {
                    throw DracoDecodeFailure("Sequential mesh index is out of range.")
                }
                faces.append(value)
            }
        } else if numPoints < (1 << 16) {
            for _ in 0..<(numFaces * 3) {
                let value = Int(try reader.readU16LE())
                guard value < numPoints else {
                    throw DracoDecodeFailure("Sequential mesh index is out of range.")
                }
                faces.append(value)
            }
        } else if numPoints < (1 << 21) && version >= 0x0202 {
            for _ in 0..<(numFaces * 3) {
                let value = Int(try reader.readVarint32())
                guard value < numPoints else {
                    throw DracoDecodeFailure("Sequential mesh index is out of range.")
                }
                faces.append(value)
            }
        } else {
            for _ in 0..<(numFaces * 3) {
                let value = Int(try reader.readU32LE())
                guard value < numPoints else {
                    throw DracoDecodeFailure("Sequential mesh index is out of range.")
                }
                faces.append(value)
            }
        }
        pointCount = numPoints
        indices = faces
    }

    // MARK: Edgebreaker mesh

    private func decodeEdgebreakerMesh() throws {
        guard version >= 0x0202 else {
            throw DracoDecodeFailure("Unsupported Draco edgebreaker version.")
        }
        let traversalType = Int(try reader.readU8())
        guard let traversalKind = DracoEdgebreakerTraversal.Kind(rawValue: traversalType) else {
            throw DracoDecodeFailure("Unsupported edgebreaker traversal encoding.")
        }
        let numEncodedVertices = Int(try reader.readVarint32())
        let numFaces = Int(try reader.readVarint32())
        guard numFaces <= Int(Int32.max) / 3 else {
            throw DracoDecodeFailure("Mesh has too many faces.")
        }
        guard numEncodedVertices <= numFaces * 3 else {
            throw DracoDecodeFailure("Invalid vertex count.")
        }
        let minFaceEdges = 3 * numFaces / 2
        let vertexCount64 = Int64(numEncodedVertices)
        let maxVertexEdges = vertexCount64 * max(0, vertexCount64 - 1) / 2
        guard maxVertexEdges >= Int64(minFaceEdges) else {
            throw DracoDecodeFailure("Impossible mesh connectivity.")
        }
        let numAttributeData = Int(try reader.readU8())
        let numEncodedSymbols = Int(try reader.readVarint32())
        guard numFaces >= numEncodedSymbols else {
            throw DracoDecodeFailure("Invalid edgebreaker symbol count.")
        }
        guard numFaces <= numEncodedSymbols + numEncodedSymbols / 3 else {
            throw DracoDecodeFailure("Invalid edgebreaker face count.")
        }
        let numEncodedSplitSymbols = Int(try reader.readVarint32())
        guard numEncodedSplitSymbols <= numEncodedSymbols else {
            throw DracoDecodeFailure("Invalid split symbol count.")
        }

        let table = DracoCornerTable()
        try table.reset(numFaces: numFaces)
        baseCornerTable = table
        attributeData = (0..<numAttributeData).map { _ in DracoAttributeData() }
        let maxVertices = numEncodedVertices + numEncodedSplitSymbols
        var isVertHole = [Bool](repeating: true, count: maxVertices)

        let numTopologySplits = Int(try reader.readVarint32())
        var topologySplits: [DracoTopologySplitEvent] = []
        if numTopologySplits > 0 {
            guard numTopologySplits <= numFaces else {
                throw DracoDecodeFailure("Invalid topology split count.")
            }
            var lastSource: UInt32 = 0
            for _ in 0..<numTopologySplits {
                let sourceDelta = try reader.readVarint32()
                let source = sourceDelta &+ lastSource
                let splitDelta = try reader.readVarint32()
                guard splitDelta <= source else {
                    throw DracoDecodeFailure("Invalid topology split ids.")
                }
                let split = source &- splitDelta
                lastSource = source
                topologySplits.append(
                    DracoTopologySplitEvent(
                        splitSymbolID: Int(split),
                        sourceSymbolID: Int(source),
                        sourceEdge: 0,
                    )
                )
            }
            var window = try reader.makeBitWindow(decodeSize: false)
            for index in 0..<numTopologySplits {
                topologySplits[index].sourceEdge = Int(window.getBits(1) & 1)
            }
            reader.advanceBitWindow(&window)
        }

        let traversal = DracoEdgebreakerTraversal(
            kind: traversalKind,
            version: version,
            reader: reader,
            cornerTable: table,
            numAttributeData: numAttributeData,
        )
        try traversal.start(numVertices: maxVertices)
        let numConnectivityVertices = try decodeEdgebreakerConnectivity(
            table: table,
            traversal: traversal,
            topologySplits: &topologySplits,
            numSymbols: numEncodedSymbols,
            numFaces: numFaces,
            maxVertices: maxVertices,
            isVertHole: &isVertHole,
            removeInvalid: attributeData.isEmpty,
        )

        if !attributeData.isEmpty {
            for corner in stride(from: 0, to: table.dracoNumCorners, by: 3) {
                let corners = [
                    corner,
                    table.dracoNext(corner),
                    table.dracoPrevious(corner),
                ]
                let sourceFace = corner / 3
                for candidate in corners {
                    guard candidate >= 0 else { continue }
                    let opposite = table.dracoOpposite(candidate)
                    if opposite < 0 {
                        for index in 0..<attributeData.count {
                            attributeData[index].seamCorners.append(candidate)
                        }
                        continue
                    }
                    let oppositeFace = opposite / 3
                    if oppositeFace < sourceFace { continue }
                    for index in 0..<attributeData.count {
                        let isSeam = try traversal.decodeAttributeSeam(index)
                        if isSeam {
                            attributeData[index].seamCorners.append(candidate)
                        }
                    }
                }
            }
            for index in 0..<attributeData.count {
                let connectivity = DracoMeshAttributeCornerTable(base: table)
                for corner in attributeData[index].seamCorners {
                    connectivity.addSeamEdge(corner)
                }
                try connectivity.recomputeVertices()
                attributeData[index].connectivity = connectivity
            }
        }
        traversal.done()

        posEncodingData.prepare(numVertices: table.dracoNumVertices)
        for index in 0..<attributeData.count {
            let attributeVertices = attributeData[index].connectivity?.dracoNumVertices ?? 0
            let count = max(attributeVertices, table.dracoNumVertices)
            attributeData[index].encodingData.prepare(numVertices: count)
        }

        try assignPointsToCorners(
            table: table,
            numConnectivityVertices: numConnectivityVertices,
            isVertHole: isVertHole,
        )
    }

    private func decodeEdgebreakerConnectivity(
        table: DracoCornerTable,
        traversal: DracoEdgebreakerTraversal,
        topologySplits: inout [DracoTopologySplitEvent],
        numSymbols: Int,
        numFaces: Int,
        maxVertices: Int,
        isVertHole: inout [Bool],
        removeInvalid: Bool,
    ) throws -> Int {
        var activeStack: [Int] = []
        var topologySplitActiveCorners: [Int: Int] = [:]
        var invalidVertices: [Int] = []
        var decodedFaces = 0

        for symbolID in 0..<numSymbols {
            let face = decodedFaces
            decodedFaces += 1
            var checkSplit = false
            let symbol = traversal.decodeSymbol()
            if symbol == dracoTopologyInvalid {
                throw DracoDecodeFailure("Invalid edgebreaker symbol.")
            } else if symbol == dracoTopologyC {
                guard let cornerA = activeStack.last else {
                    throw DracoDecodeFailure("Edgebreaker active stack is empty.")
                }
                let vertexX = table.dracoVertex(table.dracoNext(cornerA))
                guard vertexX >= 0 else {
                    throw DracoDecodeFailure("Invalid edgebreaker corner.")
                }
                let leftMost = table.dracoLeftMostCorner(vertexX)
                let cornerB = table.dracoNext(leftMost)
                guard cornerB >= 0, cornerA != cornerB else {
                    throw DracoDecodeFailure("Invalid edgebreaker C symbol.")
                }
                if table.dracoOpposite(cornerA) >= 0 || table.dracoOpposite(cornerB) >= 0 {
                    throw DracoDecodeFailure("Edgebreaker corner is already connected.")
                }
                let corner = face * 3
                table.setOppositeCorners(cornerA, corner + 1)
                table.setOppositeCorners(cornerB, corner + 2)
                let vertAPrev = table.dracoVertex(table.dracoPrevious(cornerA))
                let vertBNext = table.dracoVertex(table.dracoNext(cornerB))
                guard vertAPrev >= 0, vertBNext >= 0,
                    vertexX != vertAPrev, vertexX != vertBNext
                else {
                    throw DracoDecodeFailure("Degenerate edgebreaker face.")
                }
                table.mapCornerToVertex(corner, vertexX)
                table.mapCornerToVertex(corner + 1, vertBNext)
                table.mapCornerToVertex(corner + 2, vertAPrev)
                table.setLeftMostCorner(vertAPrev, corner + 2)
                if vertexX < isVertHole.count { isVertHole[vertexX] = false }
                activeStack[activeStack.count - 1] = corner
            } else if symbol == dracoTopologyR || symbol == dracoTopologyL {
                guard let cornerA = activeStack.last else {
                    throw DracoDecodeFailure("Edgebreaker active stack is empty.")
                }
                if table.dracoOpposite(cornerA) >= 0 {
                    throw DracoDecodeFailure("Edgebreaker active edge is closed.")
                }
                let corner = face * 3
                let oppositeCorner: Int
                let cornerL: Int
                let cornerR: Int
                if symbol == dracoTopologyR {
                    oppositeCorner = corner + 2
                    cornerL = corner + 1
                    cornerR = corner
                } else {
                    oppositeCorner = corner + 1
                    cornerL = corner
                    cornerR = corner + 2
                }
                table.setOppositeCorners(oppositeCorner, cornerA)
                let newVertex = table.addNewVertex()
                guard table.dracoNumVertices <= maxVertices else {
                    throw DracoDecodeFailure("Too many edgebreaker vertices.")
                }
                table.mapCornerToVertex(oppositeCorner, newVertex)
                table.setLeftMostCorner(newVertex, oppositeCorner)
                let vertexR = table.dracoVertex(table.dracoPrevious(cornerA))
                let vertexNext = table.dracoVertex(table.dracoNext(cornerA))
                guard vertexR >= 0, vertexNext >= 0 else {
                    throw DracoDecodeFailure("Invalid edgebreaker corner.")
                }
                table.mapCornerToVertex(cornerR, vertexR)
                table.setLeftMostCorner(vertexR, cornerR)
                table.mapCornerToVertex(cornerL, vertexNext)
                activeStack[activeStack.count - 1] = corner
                checkSplit = true
            } else if symbol == dracoTopologyS {
                guard let cornerB = activeStack.popLast() else {
                    throw DracoDecodeFailure("Edgebreaker active stack is empty.")
                }
                if let splitCorner = topologySplitActiveCorners[symbolID] {
                    activeStack.append(splitCorner)
                }
                guard let cornerA = activeStack.last else {
                    throw DracoDecodeFailure("Missing edgebreaker split edge.")
                }
                if cornerA == cornerB {
                    throw DracoDecodeFailure("Invalid edgebreaker S symbol.")
                }
                if table.dracoOpposite(cornerA) >= 0 || table.dracoOpposite(cornerB) >= 0 {
                    throw DracoDecodeFailure("Edgebreaker corner is already connected.")
                }
                let corner = face * 3
                table.setOppositeCorners(cornerA, corner + 2)
                table.setOppositeCorners(cornerB, corner + 1)
                let prevA = table.dracoPrevious(cornerA)
                let nextA = table.dracoNext(cornerA)
                let prevB = table.dracoPrevious(cornerB)
                let nextB = table.dracoNext(cornerB)
                let vertexP = table.dracoVertex(prevA)
                let vertexNextA = table.dracoVertex(nextA)
                let vertBPrev = table.dracoVertex(prevB)
                let vertexN = table.dracoVertex(nextB)
                guard vertexP >= 0, vertexNextA >= 0, vertBPrev >= 0, vertexN >= 0 else {
                    throw DracoDecodeFailure("Invalid edgebreaker split vertices.")
                }
                table.mapCornerToVertex(corner, vertexP)
                table.mapCornerToVertex(corner + 1, vertexNextA)
                table.mapCornerToVertex(corner + 2, vertBPrev)
                table.setLeftMostCorner(vertBPrev, corner + 2)
                traversal.mergeVertices(dest: vertexP, source: vertexN)
                table.setLeftMostCorner(vertexP, table.dracoLeftMostCorner(vertexN))
                let firstCorner = nextB
                var cornerN = nextB
                while cornerN >= 0 {
                    table.mapCornerToVertex(cornerN, vertexP)
                    cornerN = table.dracoSwingLeft(cornerN)
                    if cornerN == firstCorner {
                        throw DracoDecodeFailure("Invalid edgebreaker split topology.")
                    }
                }
                table.makeVertexIsolated(vertexN)
                if removeInvalid {
                    invalidVertices.append(vertexN)
                }
                activeStack[activeStack.count - 1] = corner
            } else if symbol == dracoTopologyE {
                let corner = face * 3
                let firstVertex = table.addNewVertex()
                table.mapCornerToVertex(corner, firstVertex)
                let secondVertex = table.addNewVertex()
                table.mapCornerToVertex(corner + 1, secondVertex)
                let thirdVertex = table.addNewVertex()
                table.mapCornerToVertex(corner + 2, thirdVertex)
                guard table.dracoNumVertices <= maxVertices else {
                    throw DracoDecodeFailure("Too many edgebreaker vertices.")
                }
                table.setLeftMostCorner(firstVertex, corner)
                table.setLeftMostCorner(secondVertex, corner + 1)
                table.setLeftMostCorner(thirdVertex, corner + 2)
                activeStack.append(corner)
                checkSplit = true
            } else {
                throw DracoDecodeFailure("Unknown edgebreaker symbol.")
            }

            guard let activeCorner = activeStack.last else {
                throw DracoDecodeFailure("Missing edgebreaker active corner.")
            }
            traversal.newActiveCornerReached(corner: activeCorner)

            if checkSplit {
                let encoderSymbolID = numSymbols - symbolID - 1
                while !topologySplits.isEmpty {
                    let last = topologySplits[topologySplits.count - 1]
                    if last.sourceSymbolID > encoderSymbolID {
                        throw DracoDecodeFailure("Invalid topology split event.")
                    }
                    if last.sourceSymbolID != encoderSymbolID {
                        break
                    }
                    let event = topologySplits.removeLast()
                    guard let topCorner = activeStack.last else {
                        throw DracoDecodeFailure("Missing edgebreaker split corner.")
                    }
                    let newActiveCorner =
                        event.sourceEdge == 1
                        ? table.dracoNext(topCorner)
                        : table.dracoPrevious(topCorner)
                    guard newActiveCorner >= 0 else {
                        throw DracoDecodeFailure("Invalid edgebreaker split active corner.")
                    }
                    let decoderSplitID = numSymbols - event.splitSymbolID - 1
                    topologySplitActiveCorners[decoderSplitID] = newActiveCorner
                }
            }
        }

        guard table.dracoNumVertices <= maxVertices else {
            throw DracoDecodeFailure("Too many edgebreaker vertices.")
        }

        while let corner = activeStack.popLast() {
            let interior = try traversal.decodeStartFaceConfiguration()
            if interior {
                if decodedFaces >= numFaces {
                    throw DracoDecodeFailure("Too many edgebreaker faces.")
                }
                let cornerA = corner
                let vertN = table.dracoVertex(table.dracoNext(cornerA))
                guard vertN >= 0 else {
                    throw DracoDecodeFailure("Invalid start face.")
                }
                let cornerB = table.dracoNext(table.dracoLeftMostCorner(vertN))
                guard cornerB >= 0 else {
                    throw DracoDecodeFailure("Invalid start face.")
                }
                let vertX = table.dracoVertex(table.dracoNext(cornerB))
                guard vertX >= 0 else {
                    throw DracoDecodeFailure("Invalid start face.")
                }
                let cornerC = table.dracoNext(table.dracoLeftMostCorner(vertX))
                guard cornerC >= 0 else {
                    throw DracoDecodeFailure("Invalid start face.")
                }
                if corner == cornerB || corner == cornerC || cornerB == cornerC {
                    throw DracoDecodeFailure("Invalid start face corners.")
                }
                if table.dracoOpposite(corner) >= 0
                    || table.dracoOpposite(cornerB) >= 0
                    || table.dracoOpposite(cornerC) >= 0
                {
                    throw DracoDecodeFailure("Start face is already connected.")
                }
                let vertP = table.dracoVertex(table.dracoNext(cornerC))
                guard vertP >= 0 else {
                    throw DracoDecodeFailure("Invalid start face vertex.")
                }
                let face = decodedFaces
                decodedFaces += 1
                let newCorner = face * 3
                table.setOppositeCorners(newCorner, corner)
                table.setOppositeCorners(newCorner + 1, cornerB)
                table.setOppositeCorners(newCorner + 2, cornerC)
                table.mapCornerToVertex(newCorner, vertX)
                table.mapCornerToVertex(newCorner + 1, vertP)
                table.mapCornerToVertex(newCorner + 2, vertN)
                for offset in 0..<3 {
                    let vertex = table.dracoVertex(newCorner + offset)
                    if vertex >= 0, vertex < isVertHole.count {
                        isVertHole[vertex] = false
                    }
                }
            }
        }
        guard decodedFaces == numFaces else {
            throw DracoDecodeFailure("Unexpected edgebreaker face count.")
        }

        var numVertices = table.dracoNumVertices
        for invalidVertex in invalidVertices {
            var sourceVertex = numVertices - 1
            while sourceVertex >= 0 && table.dracoLeftMostCorner(sourceVertex) < 0 {
                numVertices -= 1
                sourceVertex = numVertices - 1
            }
            guard sourceVertex >= 0 else {
                throw DracoDecodeFailure("Invalid isolated edgebreaker vertex.")
            }
            if sourceVertex < invalidVertex {
                continue
            }
            let firstCorner = table.dracoLeftMostCorner(sourceVertex)
            guard firstCorner >= 0 else { continue }
            var corner = firstCorner
            var leftTraversal = true
            while corner >= 0 {
                guard table.dracoVertex(corner) == sourceVertex else {
                    throw DracoDecodeFailure("Corrupt edgebreaker vertex mapping.")
                }
                table.mapCornerToVertex(corner, invalidVertex)
                if leftTraversal {
                    let swung = table.dracoSwingLeft(corner)
                    if swung < 0 {
                        corner = table.dracoSwingRight(firstCorner)
                        leftTraversal = false
                    } else if swung == firstCorner {
                        corner = -1
                    } else {
                        corner = swung
                    }
                } else {
                    corner = table.dracoSwingRight(corner)
                }
            }
            table.setLeftMostCorner(invalidVertex, table.dracoLeftMostCorner(sourceVertex))
            table.makeVertexIsolated(sourceVertex)
            if invalidVertex < isVertHole.count, sourceVertex < isVertHole.count {
                isVertHole[invalidVertex] = isVertHole[sourceVertex]
                isVertHole[sourceVertex] = false
            }
            numVertices -= 1
        }
        return numVertices
    }

    private func assignPointsToCorners(
        table: DracoCornerTable,
        numConnectivityVertices: Int,
        isVertHole: [Bool],
    ) throws {
        let numFaces = table.dracoNumFaces
        if attributeData.isEmpty {
            var cornerMap = [Int](repeating: -1, count: table.dracoNumCorners)
            var faces: [Int] = []
            faces.reserveCapacity(numFaces * 3)
            for face in 0..<numFaces {
                for offset in 0..<3 {
                    let corner = face * 3 + offset
                    let vertex = table.dracoVertex(corner)
                    guard vertex >= 0 else {
                        throw DracoDecodeFailure("Invalid mesh face.")
                    }
                    cornerMap[corner] = vertex
                    faces.append(vertex)
                }
            }
            cornerToPointID = cornerMap
            pointCount = numConnectivityVertices
            indices = faces
            return
        }

        var pointToCornerMap: [Int] = []
        var cornerToPointMap = [Int](repeating: -1, count: table.dracoNumCorners)
        for vertex in 0..<table.dracoNumVertices {
            var corner = table.dracoLeftMostCorner(vertex)
            if corner < 0 { continue }
            var dedupFirstCorner = corner
            if vertex < isVertHole.count && !isVertHole[vertex] {
                for attributeIndex in 0..<attributeData.count {
                    guard let connectivity = attributeData[attributeIndex].connectivity else { continue }
                    if !connectivity.isCornerOnSeam(corner) { continue }
                    let vertexID = connectivity.dracoVertex(corner)
                    var activeCorner = table.dracoSwingRight(corner)
                    var seamFound = false
                    while activeCorner != corner {
                        if activeCorner < 0 {
                            throw DracoDecodeFailure("Invalid attribute seam topology.")
                        }
                        if connectivity.dracoVertex(activeCorner) != vertexID {
                            dedupFirstCorner = activeCorner
                            seamFound = true
                            break
                        }
                        activeCorner = table.dracoSwingRight(activeCorner)
                    }
                    if seamFound { break }
                }
            }
            corner = dedupFirstCorner
            cornerToPointMap[corner] = pointToCornerMap.count
            pointToCornerMap.append(corner)
            var previousCorner = corner
            corner = table.dracoSwingRight(corner)
            while corner >= 0 && corner != dedupFirstCorner {
                var attributeSeam = false
                for attributeIndex in 0..<attributeData.count {
                    guard let connectivity = attributeData[attributeIndex].connectivity else { continue }
                    if connectivity.dracoVertex(corner) != connectivity.dracoVertex(previousCorner) {
                        attributeSeam = true
                        break
                    }
                }
                if attributeSeam {
                    cornerToPointMap[corner] = pointToCornerMap.count
                    pointToCornerMap.append(corner)
                } else {
                    cornerToPointMap[corner] = cornerToPointMap[previousCorner]
                }
                previousCorner = corner
                corner = table.dracoSwingRight(corner)
            }
        }
        var faces: [Int] = []
        faces.reserveCapacity(numFaces * 3)
        for face in 0..<numFaces {
            for offset in 0..<3 {
                let point = cornerToPointMap[face * 3 + offset]
                guard point >= 0 else {
                    throw DracoDecodeFailure("Missing mesh point mapping.")
                }
                faces.append(point)
            }
        }
        cornerToPointID = cornerToPointMap
        pointCount = pointToCornerMap.count
        indices = faces
    }

    // MARK: Attribute decoding

    private func decodePointAttributes() throws {
        let numDecoders = Int(try reader.readU8())
        controllers = []
        var posDataDecoderID = -1
        if isEdgebreaker {
            for decoderID in 0..<numDecoders {
                let attDataID = Int(try reader.readI8())
                let decoderType = Int(try reader.readU8())
                let traversalMethod = version >= 0x0102 ? Int(try reader.readU8()) : 0
                if attDataID >= 0 {
                    guard attDataID < attributeData.count else {
                        throw DracoDecodeFailure("Invalid attribute data reference.")
                    }
                    if attributeData[attDataID].decoderID >= 0 {
                        throw DracoDecodeFailure("Attribute data is used by multiple decoders.")
                    }
                    attributeData[attDataID].decoderID = decoderID
                } else {
                    if posDataDecoderID >= 0 {
                        throw DracoDecodeFailure("Multiple position attribute decoders.")
                    }
                    posDataDecoderID = decoderID
                }

                if decoderType == 0 {
                    guard traversalMethod == 0 || traversalMethod == 1 else {
                        throw DracoDecodeFailure("Unsupported attribute traversal method.")
                    }
                    let controller = DracoAttributeController(
                        id: decoderID,
                        kind: .mesh(
                            attDataID: attDataID,
                            decoderType: decoderType,
                            traversalMethod: traversalMethod,
                        ),
                    )
                    if attDataID >= 0 {
                        attributeData[attDataID].isConnectivityUsed = false
                        controller.encodingData = attributeData[attDataID].encodingData
                        controller.attributeDataRef = attributeData[attDataID]
                    } else {
                        controller.encodingData = posEncodingData
                    }
                    controller.decoderType = decoderType
                    controllers.append(controller)
                } else if decoderType == 1 {
                    guard traversalMethod == 0, attDataID >= 0 else {
                        throw DracoDecodeFailure("Unsupported corner attribute decoder.")
                    }
                    let controller = DracoAttributeController(
                        id: decoderID,
                        kind: .mesh(
                            attDataID: attDataID,
                            decoderType: decoderType,
                            traversalMethod: 0,
                        ),
                    )
                    controller.encodingData = attributeData[attDataID].encodingData
                    controller.attributeDataRef = attributeData[attDataID]
                    controller.decoderType = decoderType
                    controllers.append(controller)
                } else {
                    throw DracoDecodeFailure("Unknown attribute decoder type.")
                }
            }
        } else {
            for decoderID in 0..<numDecoders {
                controllers.append(DracoAttributeController(id: decoderID, kind: .linear))
            }
        }

        for controller in controllers {
            try decodeControllerDescriptors(
                controller,
                readSequenceTypes: !isKdTreePointCloud,
            )
        }
        if isKdTreePointCloud {
            for controller in controllers {
                try decodeKdTreeAttributes(controller)
            }
        } else {
            for controller in controllers {
                try prepareControllerMapping(controller)
            }
            for controller in controllers {
                try decodeControllerAttributes(controller)
            }
        }
    }

    private func decodeControllerDescriptors(
        _ controller: DracoAttributeController,
        readSequenceTypes: Bool = true,
    ) throws {
        let numAttributes = Int(try reader.readVarint32())
        guard numAttributes > 0 else {
            throw DracoDecodeFailure("Attribute decoder has no attributes.")
        }
        guard numAttributes <= max(1, 5 * max(1, reader.remaining)) else {
            throw DracoDecodeFailure("Unreasonable attribute count.")
        }
        for _ in 0..<numAttributes {
            let type = Int(try reader.readU8())
            guard type < DracoAttributeKind.namedCount else {
                throw DracoDecodeFailure("Unknown Draco attribute type.")
            }
            let dataType = Int(try reader.readU8())
            guard dataType > DracoDataType.invalid, dataType < DracoDataType.count else {
                throw DracoDecodeFailure("Unknown Draco attribute data type.")
            }
            let components = Int(try reader.readU8())
            guard components > 0, components <= 16 else {
                throw DracoDecodeFailure("Invalid Draco attribute component count.")
            }
            let normalized = (try reader.readU8()) > 0
            let uniqueID: Int
            if version < 0x0103 {
                uniqueID = Int(try reader.readU16LE())
            } else {
                uniqueID = Int(try reader.readVarint32())
            }
            let attribute = DracoPointAttribute(
                id: attributes.count,
                type: type,
                dataType: dataType,
                components: components,
                normalized: normalized,
                uniqueID: uniqueID,
            )
            attribute.attributeDataRef = controller.attributeDataRef
            attribute.decoderType = controller.decoderType
            attributes.append(attribute)
            controller.attributes.append(attribute)
        }
        for attribute in controller.attributes {
            if readSequenceTypes {
                let sequenceType = Int(try reader.readU8())
                guard sequenceType >= 0, sequenceType <= 3 else {
                    throw DracoDecodeFailure("Unknown sequential attribute encoder type.")
                }
                attribute.sequenceType = sequenceType
                controller.sequenceTypes.append(sequenceType)
            } else {
                attribute.sequenceType = 0
                controller.sequenceTypes.append(0)
            }
        }
    }

    private func decodeKdTreeAttributes(_ controller: DracoAttributeController) throws {
        struct Plan {
            let attribute: DracoPointAttribute
            let offset: Int
            let components: Int
        }
        let compressionLevel = Int(try reader.readU8())
        guard compressionLevel >= 0, compressionLevel <= 6 else {
            throw DracoDecodeFailure("Unsupported KD-tree compression level.")
        }
        var plans: [Plan] = []
        var totalDimension = 0
        for attribute in controller.attributes {
            switch attribute.dataType {
            case DracoDataType.int8, DracoDataType.uint8,
                DracoDataType.int16, DracoDataType.uint16,
                DracoDataType.int32, DracoDataType.uint32,
                DracoDataType.float32:
                break
            default:
                throw DracoDecodeFailure("Unsupported KD-tree attribute data type.")
            }
            guard attribute.components > 0, totalDimension + attribute.components <= 1 << 20 else {
                throw DracoDecodeFailure("Invalid KD-tree attribute dimensions.")
            }
            plans.append(
                Plan(
                    attribute: attribute,
                    offset: totalDimension,
                    components: attribute.components,
                )
            )
            totalDimension += attribute.components
        }
        guard totalDimension > 0 else {
            throw DracoDecodeFailure("Attribute decoder has no components.")
        }

        let bitLength = Int(try reader.readU32LE())
        guard bitLength <= 32 else {
            throw DracoDecodeFailure("Invalid KD-tree bit length.")
        }
        let decodedPoints = Int(try reader.readU32LE())
        guard decodedPoints == pointCount else {
            throw DracoDecodeFailure("KD-tree point count mismatch.")
        }
        let pointValues: [UInt32]
        if pointCount == 0 {
            pointValues = []
        } else {
            let decoder = DracoKdTreePointDecoder(
                reader: reader,
                version: version,
                dimension: totalDimension,
                bitLength: bitLength,
            )
            pointValues = try decoder.decode(
                numPoints: pointCount,
                compressionLevel: compressionLevel,
            )
        }

        var quantization: [Int: (minValues: [CGFloat], range: CGFloat, bits: Int)] = [:]
        for plan in plans where plan.attribute.dataType == DracoDataType.float32 {
            var minValues: [CGFloat] = []
            minValues.reserveCapacity(plan.components)
            for _ in 0..<plan.components {
                minValues.append(try reader.readF32LE())
            }
            let range = try reader.readF32LE()
            let bits = Int(try reader.readU8())
            guard bits >= 1, bits <= 31 else {
                throw DracoDecodeFailure("Invalid KD-tree quantization bit count.")
            }
            quantization[plan.attribute.id] = (minValues, range, bits)
        }

        var signedMinimums: [Int: [Int32]] = [:]
        for plan in plans {
            switch plan.attribute.dataType {
            case DracoDataType.int8, DracoDataType.int16, DracoDataType.int32:
                var minimums: [Int32] = []
                minimums.reserveCapacity(plan.components)
                for _ in 0..<plan.components {
                    let symbol = try reader.readVarint32()
                    let half = Int32(bitPattern: symbol >> 1)
                    let value: Int32 = symbol & 1 == 0 ? half : (0 &- half &- 1)
                    minimums.append(value)
                }
                signedMinimums[plan.attribute.id] = minimums
            default:
                break
            }
        }

        for plan in plans {
            let attribute = plan.attribute
            var values = [CGFloat](repeating: 0, count: pointCount * plan.components)
            switch attribute.dataType {
            case DracoDataType.float32:
                guard let info = quantization[attribute.id] else {
                    throw DracoDecodeFailure("Missing KD-tree quantization data.")
                }
                let maxQuantized = CGFloat((UInt32(1) << UInt32(info.bits)) - 1)
                guard maxQuantized > 0 else {
                    throw DracoDecodeFailure("Invalid KD-tree quantization range.")
                }
                let delta = info.range / maxQuantized
                for point in 0..<pointCount {
                    let source = point * totalDimension + plan.offset
                    let destination = point * plan.components
                    for component in 0..<plan.components {
                        let raw = pointValues[source + component]
                        values[destination + component] =
                            CGFloat(raw) * delta + info.minValues[component]
                    }
                }
            case DracoDataType.uint8:
                let mask: UInt32 = 0xFF
                for point in 0..<pointCount {
                    let source = point * totalDimension + plan.offset
                    let destination = point * plan.components
                    for component in 0..<plan.components {
                        let masked = pointValues[source + component] & mask
                        values[destination + component] = dracoConvertStoredInteger(
                            Int32(bitPattern: masked),
                            targetDataType: DracoDataType.uint8,
                            normalized: attribute.normalized,
                        )
                    }
                }
            case DracoDataType.uint16:
                let mask: UInt32 = 0xFFFF
                for point in 0..<pointCount {
                    let source = point * totalDimension + plan.offset
                    let destination = point * plan.components
                    for component in 0..<plan.components {
                        let masked = pointValues[source + component] & mask
                        values[destination + component] = dracoConvertStoredInteger(
                            Int32(bitPattern: masked),
                            targetDataType: DracoDataType.uint16,
                            normalized: attribute.normalized,
                        )
                    }
                }
            case DracoDataType.uint32:
                for point in 0..<pointCount {
                    let source = point * totalDimension + plan.offset
                    let destination = point * plan.components
                    for component in 0..<plan.components {
                        let raw = pointValues[source + component]
                        values[destination + component] = dracoConvertStoredInteger(
                            Int32(bitPattern: raw),
                            targetDataType: DracoDataType.uint32,
                            normalized: attribute.normalized,
                        )
                    }
                }
            case DracoDataType.int8, DracoDataType.int16, DracoDataType.int32:
                guard let minimums = signedMinimums[attribute.id] else {
                    throw DracoDecodeFailure("Missing KD-tree signed data.")
                }
                let mask: UInt32
                switch attribute.dataType {
                case DracoDataType.int8: mask = 0xFF
                case DracoDataType.int16: mask = 0xFFFF
                default: mask = 0xFFFF_FFFF
                }
                for point in 0..<pointCount {
                    let source = point * totalDimension + plan.offset
                    let destination = point * plan.components
                    for component in 0..<plan.components {
                        let unsigned = pointValues[source + component] & mask
                        guard unsigned <= UInt32(Int32.max) else {
                            throw DracoDecodeFailure("Invalid KD-tree signed value.")
                        }
                        let signed = Int32(unsigned) &+ minimums[component]
                        let stored: Int32
                        switch attribute.dataType {
                        case DracoDataType.int8:
                            stored = Int32(Int8(truncatingIfNeeded: signed))
                        case DracoDataType.int16:
                            stored = Int32(Int16(truncatingIfNeeded: signed))
                        default:
                            stored = signed
                        }
                        values[destination + component] = dracoConvertStoredInteger(
                            stored,
                            targetDataType: attribute.dataType,
                            normalized: attribute.normalized,
                        )
                    }
                }
            default:
                throw DracoDecodeFailure("Unsupported KD-tree attribute data type.")
            }
            attribute.values = values
            attribute.pointToValue = []
            attribute.mappingIsIdentity = true
        }
    }

    private func prepareControllerMapping(_ controller: DracoAttributeController) throws {
        switch controller.kind {
        case .linear:
            controller.pointIDs = Array(0..<pointCount)
            controller.pointToValue = Array(0..<pointCount)
            controller.mappingIsIdentity = true
        case .mesh(let attDataID, let decoderType, let traversalMethod):
            guard let base = baseCornerTable else {
                throw DracoDecodeFailure("Missing mesh connectivity.")
            }
            let table: any DracoConnectivityTable
            if attDataID < 0 {
                table = base
            } else if decoderType == 0 {
                table = base
            } else {
                guard let connectivity = attributeData[attDataID].connectivity else {
                    throw DracoDecodeFailure("Missing attribute connectivity.")
                }
                table = connectivity
            }
            guard let encodingData = controller.encodingData else {
                throw DracoDecodeFailure("Missing attribute encoding data.")
            }
            let sequence = try dracoGenerateMeshSequence(
                table: table,
                encodingData: encodingData,
                cornerToPointID: cornerToPointID,
                traversalMethod: traversalMethod,
            )
            controller.pointIDs = sequence
            var mapping = [Int](repeating: -1, count: pointCount)
            for corner in 0..<base.dracoNumCorners {
                guard corner < cornerToPointID.count else { break }
                let point = cornerToPointID[corner]
                let vertex = table.dracoVertex(corner)
                guard vertex >= 0, vertex < encodingData.vertexToValue.count else {
                    throw DracoDecodeFailure("Invalid attribute vertex mapping.")
                }
                let valueIndex = encodingData.vertexToValue[vertex]
                guard valueIndex >= 0 else {
                    throw DracoDecodeFailure("Missing attribute value mapping.")
                }
                if point >= 0, point < pointCount {
                    mapping[point] = valueIndex
                }
            }
            controller.pointToValue = mapping
            controller.mappingIsIdentity = false
        }
        for attribute in controller.attributes {
            attribute.pointToValue = controller.pointToValue
            attribute.mappingIsIdentity = controller.mappingIsIdentity
        }
    }

    private func decodeControllerAttributes(_ controller: DracoAttributeController) throws {
        for attribute in controller.attributes {
            switch attribute.sequenceType {
            case 0:
                try decodeGenericAttribute(attribute, pointIDs: controller.pointIDs)
            case 1, 2, 3:
                try decodeIntegerAttribute(
                    attribute,
                    pointIDs: controller.pointIDs,
                    controller: controller,
                )
            default:
                throw DracoDecodeFailure("Unknown sequential attribute encoder type.")
            }
        }
        for attribute in controller.attributes {
            switch attribute.sequenceType {
            case 2:
                let minValues = try (0..<attribute.components).map { _ in
                    try reader.readF32LE()
                }
                let range = try reader.readF32LE()
                let bits = Int(try reader.readU8())
                guard bits >= 1, bits <= 30 else {
                    throw DracoDecodeFailure("Invalid quantization bit count.")
                }
                attribute.quantization = DracoQuantizationData(
                    minValues: minValues,
                    range: range,
                    bits: bits,
                )
            case 3:
                let bits = Int(try reader.readU8())
                guard bits >= 2, bits <= 30 else {
                    throw DracoDecodeFailure("Invalid normal quantization bit count.")
                }
                attribute.octahedralBits = bits
            default:
                break
            }
        }
        for attribute in controller.attributes {
            try transformAttributeToOriginalFormat(attribute)
        }
    }

    private func decodeGenericAttribute(
        _ attribute: DracoPointAttribute,
        pointIDs: [Int],
    ) throws {
        guard attribute.components > 0 else {
            throw DracoDecodeFailure("Invalid attribute component count.")
        }
        guard DracoDataType.byteLength(attribute.dataType) > 0 else {
            throw DracoDecodeFailure("Invalid attribute data type.")
        }
        let entryCount = pointIDs.count
        var values = [CGFloat](repeating: 0, count: entryCount * attribute.components)
        for entry in 0..<entryCount {
            for component in 0..<attribute.components {
                values[entry * attribute.components + component] = try readComponentAsFloat(
                    dataType: attribute.dataType,
                    normalized: attribute.normalized,
                )
            }
        }
        attribute.values = values
    }

    private func readComponentAsFloat(dataType: Int, normalized: Bool) throws -> CGFloat {
        switch dataType {
        case DracoDataType.int8:
            let value = Int8(bitPattern: try reader.readU8())
            return normalized ? CGFloat(value) / 127.0 : CGFloat(value)
        case DracoDataType.uint8:
            let value = try reader.readU8()
            return normalized ? CGFloat(value) / 255.0 : CGFloat(value)
        case DracoDataType.int16:
            let value = Int16(bitPattern: try reader.readU16LE())
            return normalized ? CGFloat(value) / 32767.0 : CGFloat(value)
        case DracoDataType.uint16:
            let value = try reader.readU16LE()
            return normalized ? CGFloat(value) / 65535.0 : CGFloat(value)
        case DracoDataType.int32:
            let value = try reader.readI32LE()
            return normalized ? CGFloat(value) / CGFloat(Int32.max) : CGFloat(value)
        case DracoDataType.uint32:
            let value = try reader.readU32LE()
            return normalized ? CGFloat(value) / CGFloat(UInt32.max) : CGFloat(value)
        case DracoDataType.int64:
            let value = Int64(bitPattern: try reader.readU64LE())
            return normalized ? CGFloat(value) / CGFloat(Int64.max) : CGFloat(value)
        case DracoDataType.uint64:
            let value = try reader.readU64LE()
            return normalized ? CGFloat(value) / CGFloat(UInt64.max) : CGFloat(value)
        case DracoDataType.float32:
            return try reader.readF32LE()
        case DracoDataType.float64:
            let bits = try reader.readU64LE()
            return CGFloat(Double(bitPattern: bits))
        case DracoDataType.bool:
            return (try reader.readU8()) != 0 ? 1.0 : 0.0
        default:
            throw DracoDecodeFailure("Unsupported attribute data type.")
        }
    }

    private func decodeIntegerAttribute(
        _ attribute: DracoPointAttribute,
        pointIDs: [Int],
        controller: DracoAttributeController,
    ) throws {
        let method = Int(try reader.readI8())
        guard method >= -2, method < 7 else {
            throw DracoDecodeFailure("Invalid prediction scheme method.")
        }
        var scheme: DracoIntPredictionSchemeBase? = nil
        if method != -2 {
            let transformType = Int(try reader.readI8())
            guard transformType >= -1, transformType < 4 else {
                throw DracoDecodeFailure("Invalid prediction transform type.")
            }
            scheme = try createPredictionScheme(
                method: method,
                transformType: transformType,
                attribute: attribute,
                controller: controller,
            )
        }
        let numComponents = attribute.sequenceType == 3 ? 2 : attribute.components
        guard numComponents > 0 else {
            throw DracoDecodeFailure("Invalid prediction dimensions.")
        }
        let numEntries = pointIDs.count
        let numValues = numEntries * numComponents
        let compressed = try reader.readU8()
        var symbols: [UInt32]
        if compressed > 0 {
            symbols = try dracoDecodeSymbols(
                reader,
                numValues: numValues,
                numComponents: numComponents,
                version: version,
            )
        } else {
            let numBytes = Int(try reader.readU8())
            guard numBytes >= 1, numBytes <= 4 else {
                throw DracoDecodeFailure("Invalid raw integer width.")
            }
            symbols = [UInt32](repeating: 0, count: numValues)
            for index in 0..<numValues {
                if numBytes == 4 {
                    symbols[index] = try reader.readU32LE()
                } else {
                    var value: UInt32 = 0
                    for byteIndex in 0..<numBytes {
                        value |= UInt32(try reader.readU8()) << UInt32(8 * byteIndex)
                    }
                    symbols[index] = value
                }
            }
        }
        var values: [Int32]
        if scheme == nil || !(scheme!.areCorrectionsPositive()) {
            var converted = symbols
            dracoConvertSymbolsToSigned(&converted)
            values = converted.map { Int32(bitPattern: $0) }
        } else {
            values = symbols.map { Int32(bitPattern: $0) }
        }
        if let scheme {
            try scheme.decodePredictionData(reader, version: version)
            if numValues > 0 {
                try scheme.computeOriginalValues(
                    &values,
                    numComponents: numComponents,
                    pointIDs: pointIDs,
                )
            }
        }
        attribute.portableInts = values
        attribute.portableComponents = numComponents
    }

    private func createPredictionScheme(
        method: Int,
        transformType: Int,
        attribute: DracoPointAttribute,
        controller: DracoAttributeController,
    ) throws -> DracoIntPredictionSchemeBase? {
        if attribute.sequenceType == 3 {
            guard transformType == 2 || transformType == 3 else { return nil }
            let transform = DracoPredictionTransform(
                kind: transformType == 3 ? .octahedronCanonicalized : .octahedron
            )
            if method == 6, let meshData = try meshPredictionData(for: attribute) {
                guard let parent = attributes.first(where: { $0.type == DracoAttributeKind.position }),
                    parent.components == 3
                else {
                    throw DracoDecodeFailure("Missing position for geometric normal prediction.")
                }
                return DracoGeometricNormalPredictionScheme(
                    transform: transform,
                    table: meshData.table,
                    encodingData: meshData.encodingData,
                    parentPosition: parent,
                    version: version,
                )
            }
            return DracoDeltaPredictionScheme(transform: transform)
        }

        guard transformType == 1 else { return nil }
        let transform = DracoPredictionTransform(kind: .wrap)
        if isEdgebreaker,
            [1, 2, 3, 4, 5].contains(method),
            let meshData = try meshPredictionData(for: attribute)
        {
            switch method {
            case 1:
                return DracoParallelogramPredictionScheme(
                    transform: transform,
                    table: meshData.table,
                    encodingData: meshData.encodingData,
                )
            case 2:
                return DracoMultiParallelogramPredictionScheme(
                    transform: transform,
                    table: meshData.table,
                    encodingData: meshData.encodingData,
                )
            case 4:
                return DracoConstrainedMultiParallelogramPredictionScheme(
                    transform: transform,
                    table: meshData.table,
                    encodingData: meshData.encodingData,
                )
            case 3, 5:
                guard let parent = attributes.first(where: { $0.type == DracoAttributeKind.position }),
                    parent.components == 3
                else {
                    throw DracoDecodeFailure("Missing position for texture prediction.")
                }
                return DracoTexCoordsPredictionScheme(
                    transform: transform,
                    table: meshData.table,
                    encodingData: meshData.encodingData,
                    parentPosition: parent,
                    portable: method == 5,
                    version: version,
                )
            default:
                break
            }
        }
        return DracoDeltaPredictionScheme(transform: transform)
    }

    private func meshPredictionData(
        for attribute: DracoPointAttribute
    ) throws -> (table: any DracoConnectivityTable, encodingData: DracoEncodingData)? {
        guard isEdgebreaker, let base = baseCornerTable else { return nil }
        if let reference = attribute.attributeDataRef {
            if reference.isConnectivityUsed, let connectivity = reference.connectivity {
                return (connectivity, reference.encodingData)
            }
            return (base, reference.encodingData)
        }
        return (base, posEncodingData)
    }

    private func transformAttributeToOriginalFormat(_ attribute: DracoPointAttribute) throws {
        switch attribute.sequenceType {
        case 0:
            break
        case 1:
            guard let ints = attribute.portableInts,
                attribute.portableComponents == attribute.components
            else {
                throw DracoDecodeFailure("Missing integer attribute data.")
            }
            var values = [CGFloat](repeating: 0, count: ints.count)
            for index in ints.indices {
                values[index] = dracoConvertStoredInteger(
                    ints[index],
                    targetDataType: attribute.dataType,
                    normalized: attribute.normalized,
                )
            }
            attribute.values = values
        case 2:
            guard let ints = attribute.portableInts,
                let quantization = attribute.quantization,
                attribute.portableComponents == attribute.components
            else {
                throw DracoDecodeFailure("Missing quantization data.")
            }
            let maxQuantized = CGFloat((UInt32(1) << UInt32(quantization.bits)) - 1)
            guard maxQuantized > 0 else {
                throw DracoDecodeFailure("Invalid quantization range.")
            }
            let delta = quantization.range / maxQuantized
            var values = [CGFloat](repeating: 0, count: ints.count)
            for entry in 0..<(ints.count / attribute.components) {
                for component in 0..<attribute.components {
                    let index = entry * attribute.components + component
                    values[index] = CGFloat(ints[index]) * delta + quantization.minValues[component]
                }
            }
            attribute.values = values
        case 3:
            guard let ints = attribute.portableInts,
                let bits = attribute.octahedralBits,
                let box = DracoOctahedronToolBox(quantizationBits: bits)
            else {
                throw DracoDecodeFailure("Missing octahedral normal data.")
            }
            guard attribute.components == 3, attribute.portableComponents == 2,
                ints.count % 2 == 0
            else {
                throw DracoDecodeFailure("Invalid normal attribute dimensions.")
            }
            let entryCount = ints.count / 2
            var values = [CGFloat](repeating: 0, count: entryCount * 3)
            for entry in 0..<entryCount {
                let unit = box.octahedralCoordsToUnitVector(ints[entry * 2], ints[entry * 2 + 1])
                values[entry * 3] = unit[0]
                values[entry * 3 + 1] = unit[1]
                values[entry * 3 + 2] = unit[2]
            }
            attribute.values = values
        default:
            throw DracoDecodeFailure("Unknown sequential attribute encoder type.")
        }
    }

    private func dracoConvertStoredInteger(
        _ value: Int32,
        targetDataType: Int,
        normalized: Bool,
    ) -> CGFloat {
        switch targetDataType {
        case DracoDataType.int8:
            let stored = Int8(truncatingIfNeeded: value)
            return normalized ? CGFloat(stored) / 127.0 : CGFloat(stored)
        case DracoDataType.uint8:
            let stored = UInt8(truncatingIfNeeded: value)
            return normalized ? CGFloat(stored) / 255.0 : CGFloat(stored)
        case DracoDataType.int16:
            let stored = Int16(truncatingIfNeeded: value)
            return normalized ? CGFloat(stored) / 32767.0 : CGFloat(stored)
        case DracoDataType.uint16:
            let stored = UInt16(truncatingIfNeeded: value)
            return normalized ? CGFloat(stored) / 65535.0 : CGFloat(stored)
        case DracoDataType.int32:
            return normalized ? CGFloat(value) / CGFloat(Int32.max) : CGFloat(value)
        case DracoDataType.uint32:
            let stored = UInt32(bitPattern: value)
            return normalized ? CGFloat(stored) / CGFloat(UInt32.max) : CGFloat(stored)
        default:
            return CGFloat(value)
        }
    }

    private func buildResult() throws -> DRACODecodedGeometry {
        var decodedAttributes: [DRACODecodedAttribute] = []
        decodedAttributes.reserveCapacity(attributes.count)
        for attribute in attributes {
            guard attribute.components > 0 else {
                throw DracoDecodeFailure("Invalid decoded attribute dimensions.")
            }
            let pointValues: [CGFloat]
            if attribute.mappingIsIdentity {
                guard attribute.values.count >= pointCount * attribute.components else {
                    throw DracoDecodeFailure("Decoded attribute has too few values.")
                }
                pointValues = Array(attribute.values.prefix(pointCount * attribute.components))
            } else {
                guard attribute.pointToValue.count >= pointCount else {
                    throw DracoDecodeFailure("Decoded attribute mapping is incomplete.")
                }
                var values = [CGFloat](repeating: 0, count: pointCount * attribute.components)
                for point in 0..<pointCount {
                    let valueIndex = attribute.pointToValue[point]
                    guard valueIndex >= 0,
                        valueIndex < attribute.values.count / attribute.components
                    else {
                        throw DracoDecodeFailure("Decoded attribute mapping is invalid.")
                    }
                    let source = valueIndex * attribute.components
                    let destination = point * attribute.components
                    for component in 0..<attribute.components {
                        values[destination + component] = attribute.values[source + component]
                    }
                }
                pointValues = values
            }
            decodedAttributes.append(
                DRACODecodedAttribute(
                    type: attribute.type,
                    uniqueID: attribute.uniqueID,
                    dataType: attribute.dataType,
                    components: attribute.components,
                    normalized: attribute.normalized,
                    values: pointValues,
                    pointToValue: [],
                    mappingIsIdentity: true,
                )
            )
        }
        return DRACODecodedGeometry(
            isMesh: isMesh,
            pointCount: pointCount,
            indices: isMesh ? (indices ?? []) : nil,
            attributes: decodedAttributes,
        )
    }
}
