import CoreGraphics
import Foundation

// Type enum values from crateDataTypes.h.
private enum USDCType: Int {
    case invalid = 0
    case bool = 1
    case uchar = 2
    case int = 3
    case uint = 4
    case int64 = 5
    case uint64 = 6
    case half = 7
    case float = 8
    case double = 9
    case string = 10
    case token = 11
    case assetPath = 12
    case matrix2d = 13
    case matrix3d = 14
    case matrix4d = 15
    case quatd = 16
    case quatf = 17
    case quath = 18
    case vec2d = 19
    case vec2f = 20
    case vec2h = 21
    case vec2i = 22
    case vec3d = 23
    case vec3f = 24
    case vec3h = 25
    case vec3i = 26
    case vec4d = 27
    case vec4f = 28
    case vec4h = 29
    case vec4i = 30
    case dictionary = 31
    case tokenListOp = 32
    case stringListOp = 33
    case pathListOp = 34
    case referenceListOp = 35
    case intListOp = 36
    case int64ListOp = 37
    case uintListOp = 38
    case uint64ListOp = 39
    case pathVector = 40
    case tokenVector = 41
    case specifier = 42
    case permission = 43
    case variability = 44
    case variantSelectionMap = 45
    case timeSamples = 46
    case payload = 47
    case doubleVector = 48
    case layerOffsetVector = 49
    case stringVector = 50
    case valueBlock = 51
    case value = 52
    case unregisteredValue = 53
    case unregisteredValueListOp = 54
    case payloadListOp = 55
    case timeCode = 56
    case pathExpression = 57
    case relocates = 58
    case spline = 59
    case animationBlock = 60
}

private let usdcFieldSetTerminator = 0xFFFF_FFFF
private let usdcFloatCompressionInt: Int8 = 0x69
private let usdcFloatCompressionLut: Int8 = 0x74

private enum USDCError: Error {
    case invalidFile
    case invalidPayload
    case invalidArraySize
    case invalidValue
}

private enum USDCValue {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([USDCValue])
    case object([String: USDCValue])
    case timeSamples(times: [Double], values: [USDCValue])
}

private struct USDCValueRep {
    let lo: UInt32
    let hi: UInt32

    var isArray: Bool {
        (hi & 0x8000_0000) != 0
    }

    var isInlined: Bool {
        (hi & 0x4000_0000) != 0
    }

    var isCompressed: Bool {
        (hi & 0x2000_0000) != 0
    }

    var typeEnum: Int {
        Int((hi >> 16) & 0xFF)
    }

    var payload: UInt64 {
        UInt64(lo) | (UInt64(hi & 0xFFFF) << 32)
    }

    var inlinedValue: UInt32 {
        lo
    }
}

private struct USDCSection {
    let start: Int
    let size: Int
}

private struct USDCField {
    let tokenIndex: Int
    let valueRep: USDCValueRep
}

private struct USDCSpecEntry {
    let pathIndex: Int
    let fieldSetIndex: Int
    let specType: Int
}

private func usdcByte(_ bytes: [UInt8], _ index: Int) -> UInt8 {
    index >= 0 && index < bytes.count ? bytes[index] : 0
}

private func usdcReadUInt16LE(_ bytes: [UInt8], _ offset: Int) -> UInt16 {
    UInt16(usdcByte(bytes, offset)) | (UInt16(usdcByte(bytes, offset + 1)) << 8)
}

private func usdcReadUInt32LE(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
    UInt32(usdcByte(bytes, offset))
        | (UInt32(usdcByte(bytes, offset + 1)) << 8)
        | (UInt32(usdcByte(bytes, offset + 2)) << 16)
        | (UInt32(usdcByte(bytes, offset + 3)) << 24)
}

// ============================================================================
// LZ4 Decompression (minimal implementation for USD)
// ============================================================================

private func usdcLZ4DecompressBlock(
    _ input: [UInt8],
    _ inputOffset: Int,
    _ inputEnd: Int,
    _ output: inout [UInt8],
    _ outputOffset: Int,
    _ outputEnd: Int,
) -> Int {
    var inputPosition = inputOffset
    let inputLimit = min(inputEnd, input.count)
    var outputPosition = outputOffset
    let outputLimit = min(outputEnd, output.count)

    while inputPosition < inputLimit {
        let token = input[inputPosition]
        inputPosition += 1
        if inputPosition > inputEnd {
            break
        }

        var literalLength = Int(token >> 4)
        if literalLength == 15 {
            var byte: UInt8 = 0
            repeat {
                if inputPosition >= inputLimit {
                    break
                }
                byte = input[inputPosition]
                inputPosition += 1
                literalLength += Int(byte)
            } while byte == 255 && inputPosition < inputLimit
        }

        if literalLength > 0 {
            if inputPosition + literalLength > inputLimit {
                literalLength = inputLimit - inputPosition
            }

            if literalLength > 0 {
                for _ in 0..<literalLength {
                    if outputPosition >= outputLimit {
                        break
                    }
                    output[outputPosition] = input[inputPosition]
                    outputPosition += 1
                    inputPosition += 1
                }
            }
        }

        if inputPosition >= inputLimit {
            break
        }

        if inputPosition + 2 > inputLimit {
            break
        }
        let matchOffset = Int(input[inputPosition]) | (Int(input[inputPosition + 1]) << 8)
        inputPosition += 2

        if matchOffset == 0 {
            break
        }

        var matchLength = Int(token & 0x0F) + 4
        if matchLength == 19 {
            var byte: UInt8 = 0
            repeat {
                if inputPosition >= inputLimit {
                    break
                }
                byte = input[inputPosition]
                inputPosition += 1
                matchLength += Int(byte)
            } while byte == 255 && inputPosition < inputLimit
        }

        let matchPosition = outputPosition - matchOffset
        if matchPosition < 0 {
            break
        }

        for index in 0..<matchLength {
            if outputPosition >= outputLimit {
                break
            }
            let source = matchPosition + index
            output[outputPosition] = source >= 0 && source < output.count ? output[source] : 0
            outputPosition += 1
        }
    }

    return outputPosition
}

// USD uses TfFastCompression which wraps LZ4 with chunk headers.
private func usdcDecompressLZ4(_ input: [UInt8], uncompressedSize: Int) -> [UInt8] {
    let outputSize = max(0, uncompressedSize)
    var output = [UInt8](repeating: 0, count: outputSize)
    guard let first = input.first else {
        return output
    }

    let numChunks = Int(first)
    if numChunks == 0 {
        _ = usdcLZ4DecompressBlock(input, 1, input.count, &output, 0, outputSize)
        return output
    }

    let chunkSize = 65536
    var headerOffset = 1
    var compressedSizes: [Int] = []
    compressedSizes.reserveCapacity(numChunks)

    for _ in 0..<numChunks {
        let size = usdcReadUInt32LE(input, headerOffset)
        compressedSizes.append(Int(size))
        headerOffset += 4
    }

    var inputOffset = headerOffset
    var outputOffset = 0

    for index in 0..<numChunks {
        let chunkCompressedSize = compressedSizes[index]
        let chunkOutputSize = min(chunkSize, uncompressedSize - outputOffset)
        if chunkOutputSize > 0 {
            _ = usdcLZ4DecompressBlock(
                input,
                inputOffset,
                inputOffset + chunkCompressedSize,
                &output,
                outputOffset,
                outputOffset + chunkOutputSize,
            )
        }
        inputOffset += chunkCompressedSize
        outputOffset += max(0, chunkOutputSize)
    }

    return output
}

// ============================================================================
// Integer Decompression (USD-specific delta + variable-width encoding)
// ============================================================================

private func usdcDecompressIntegers32(_ compressedData: [UInt8], numInts: Int) -> [Int32] {
    let encodedSize = numInts * 4 + ((numInts * 2 + 7) >> 3) + 4
    let encoded = usdcDecompressLZ4(compressedData, uncompressedSize: encodedSize)
    return usdcDecodeIntegers32(encoded, numInts: numInts)
}

private func usdcDecodeIntegers32(_ data: [UInt8], numInts: Int) -> [Int32] {
    guard numInts > 0 else {
        return []
    }

    let commonValue = Int32(bitPattern: usdcReadUInt32LE(data, 0))
    let numCodesBytes = (numInts * 2 + 7) >> 3
    let codesStart = 4
    let vintsStart = 4 + numCodesBytes

    var result = [Int32](repeating: 0, count: numInts)
    var previousValue: Int32 = 0
    var codesOffset = codesStart
    var vintsOffset = vintsStart
    var index = 0

    while index < numInts {
        let codeByte = usdcByte(data, codesOffset)
        codesOffset += 1

        var bit = 0
        while bit < 4 && index < numInts {
            let code = Int((codeByte >> (bit * 2)) & 3)
            var delta: Int32 = 0

            switch code {
            case 0:
                delta = commonValue
            case 1:
                delta = Int32(Int8(bitPattern: usdcByte(data, vintsOffset)))
                vintsOffset += 1
            case 2:
                delta = Int32(Int16(bitPattern: usdcReadUInt16LE(data, vintsOffset)))
                vintsOffset += 2
            default:
                delta = Int32(bitPattern: usdcReadUInt32LE(data, vintsOffset))
                vintsOffset += 4
            }

            previousValue = previousValue &+ delta
            result[index] = previousValue
            index += 1
            bit += 1
        }
    }

    return result
}

// ============================================================================
// Binary Reader Helper
// ============================================================================

private struct USDCBinaryReader {
    let bytes: [UInt8]
    var offset: Int = 0

    init(_ bytes: [UInt8]) {
        self.bytes = bytes
    }

    mutating func seek(_ value: Int) {
        offset = max(0, min(value, bytes.count))
    }

    func tell() -> Int {
        offset
    }

    private func byte(at index: Int) -> UInt8 {
        index >= 0 && index < bytes.count ? bytes[index] : 0
    }

    mutating func readUint8() -> UInt8 {
        let value = byte(at: offset)
        offset += 1
        return value
    }

    mutating func readInt8() -> Int8 {
        Int8(bitPattern: readUint8())
    }

    mutating func readUint16() -> UInt16 {
        let low = UInt16(readUint8())
        let high = UInt16(readUint8())
        return low | (high << 8)
    }

    mutating func readInt16() -> Int16 {
        Int16(bitPattern: readUint16())
    }

    mutating func readUint32() -> UInt32 {
        let b0 = UInt32(readUint8())
        let b1 = UInt32(readUint8())
        let b2 = UInt32(readUint8())
        let b3 = UInt32(readUint8())
        return b0 | (b1 << 8) | (b2 << 16) | (b3 << 24)
    }

    mutating func readInt32() -> Int32 {
        Int32(bitPattern: readUint32())
    }

    mutating func readUint64() -> UInt64 {
        let low = UInt64(readUint32())
        let high = UInt64(readUint32())
        return low | (high << 32)
    }

    mutating func readInt64() -> Int64 {
        let low = UInt64(readUint32())
        let high = Int32(bitPattern: readUint32())
        return Int64(high) * 0x1_0000_0000 + Int64(low)
    }

    mutating func readFloat32() -> CGFloat {
        CGFloat(floatBits: readUint32())
    }

    mutating func readFloat64() -> Double {
        Double(bitPattern: readUint64())
    }

    mutating func readBytes(_ length: Int) -> [UInt8] {
        guard length > 0 else {
            return []
        }

        let start = offset
        let available = start >= 0 && start < bytes.count ? bytes.count - start : 0
        let count = min(length, available)
        let result =
            count > 0 && start >= 0 && start < bytes.count
            ? Array(bytes[start..<(start + count)])
            : []

        if length > Int.max - offset {
            offset = Int.max
        } else {
            offset += length
        }
        return result
    }

    mutating func readString(_ length: Int) -> String {
        let data = readBytes(length)
        var end = 0
        while end < data.count && data[end] != 0 {
            end += 1
        }
        return String(decoding: data[0..<end], as: UTF8.self)
    }
}

// ============================================================================
// USDC Parser
// ============================================================================

/// Parses binary USDC crate data into spec data keyed by prim path.
///
/// ```js
/// const parser = new USDCParser();
/// const data = parser.parseData( buffer );
/// ```
///
/// ```swift
/// let parser = USDCParser()
/// let data = parser.parseData(buffer)
/// ```
public struct USDCParser: Sendable {
    /// Creates a parser.
    public init() {}

    /// Parses binary USDC crate data and returns spec data keyed by prim path.
    ///
    /// ```js
    /// const data = parser.parseData( buffer );
    /// ```
    ///
    /// ```swift
    /// let data = parser.parseData(buffer)
    /// ```
    public func parseData(_ buffer: Data) -> USDAParsedData {
        let state = USDCParseState(buffer: Array(buffer))
        do {
            return USDAParsedData(specsByPath: try state.parse())
        } catch {
            return USDAParsedData()
        }
    }
}

private final class USDCParseState {
    private let buffer: [UInt8]
    private var reader: USDCBinaryReader
    private var version = (major: 0, minor: 0, patch: 0)
    private var tocOffset: UInt64 = 0
    private var sections: [String: USDCSection] = [:]
    private var tokens: [String] = []
    private var strings: [UInt32] = []
    private var fields: [USDCField] = []
    private var fieldSets: [Int] = []
    private var paths: [String] = []
    private var specs: [USDCSpecEntry] = []

    init(buffer: [UInt8]) {
        self.buffer = buffer
        self.reader = USDCBinaryReader(buffer)
    }

    func parse() throws -> [String: USDASpec] {
        try readBootstrap()
        try readTOC()
        try readTokens()
        try readStrings()
        try readFields()
        try readFieldSets()
        try readPaths()
        try readSpecs()

        var specsByPath: [String: USDASpec] = [:]
        for spec in specs {
            let path = pathAt(spec.pathIndex)
            if path.isEmpty {
                continue
            }

            let rawFields = try getFieldsForSpec(spec)
            specsByPath[path] = makeSpec(specType: spec.specType, rawFields: rawFields)
        }
        return specsByPath
    }

    private func intValue(_ value: UInt64) throws -> Int {
        guard value <= UInt64(Int.max) else {
            throw USDCError.invalidValue
        }
        return Int(value)
    }

    private func tokenAt(_ index: Int) -> String {
        index >= 0 && index < tokens.count ? tokens[index] : ""
    }

    private func tokenOptional(at index: Int) -> String? {
        index >= 0 && index < tokens.count ? tokens[index] : nil
    }

    private func sessionStringToken(at stringIndex: Int) -> String {
        guard stringIndex >= 0 && stringIndex < strings.count else {
            return ""
        }
        return tokenAt(Int(clamping: strings[stringIndex]))
    }

    private func sessionStringTokenOptional(at stringIndex: Int) -> String? {
        guard stringIndex >= 0 && stringIndex < strings.count else {
            return nil
        }
        return tokenOptional(at: Int(clamping: strings[stringIndex]))
    }

    private func pathAt(_ index: Int) -> String {
        index >= 0 && index < paths.count ? paths[index] : ""
    }

    // MARK: - Header and sections

    private func readBootstrap() throws {
        reader.seek(0)
        let magic = reader.readString(8)
        guard magic == "PXR-USDC" else {
            throw USDCError.invalidFile
        }

        version.major = Int(reader.readUint8())
        version.minor = Int(reader.readUint8())
        version.patch = Int(reader.readUint8())
        _ = reader.readBytes(5)
        tocOffset = reader.readUint64()
    }

    private func readTOC() throws {
        reader.seek(Int(clamping: tocOffset))
        let numSections = try intValue(reader.readUint64())
        sections = [:]

        guard numSections >= 0 && numSections <= 1_000_000 else {
            throw USDCError.invalidFile
        }

        for _ in 0..<numSections {
            let name = reader.readString(16)
            let start = try intValue(reader.readUint64())
            let size = try intValue(reader.readUint64())
            sections[name] = USDCSection(start: start, size: size)
        }
    }

    private func readTokens() throws {
        guard let section = sections["TOKENS"] else {
            return
        }

        reader.seek(section.start)
        let numTokens = try intValue(reader.readUint64())
        tokens = []

        if version.major == 0 && version.minor < 4 {
            let tokensNumBytes = try intValue(reader.readUint64())
            let tokensData = reader.readBytes(tokensNumBytes)
            appendTokens(from: tokensData, count: numTokens)
        } else {
            let uncompressedSize = try intValue(reader.readUint64())
            let compressedSize = try intValue(reader.readUint64())
            let compressedData = reader.readBytes(compressedSize)
            let tokensData = usdcDecompressLZ4(compressedData, uncompressedSize: uncompressedSize)
            appendTokens(from: tokensData, count: numTokens)
        }
    }

    private func appendTokens(from data: [UInt8], count: Int) {
        guard count > 0 else {
            return
        }

        var stringStart = 0
        for _ in 0..<count {
            var stringEnd = stringStart
            while stringEnd < data.count && data[stringEnd] != 0 {
                stringEnd += 1
            }

            let start = min(max(stringStart, 0), data.count)
            let end = min(max(stringEnd, start), data.count)
            if start < end {
                tokens.append(String(decoding: data[start..<end], as: UTF8.self))
            } else {
                tokens.append("")
            }
            stringStart = stringEnd + 1
        }
    }

    private func readStrings() throws {
        guard let section = sections["STRINGS"] else {
            strings = []
            return
        }

        reader.seek(section.start)
        let numStrings = try intValue(reader.readUint64())
        strings = []
        guard numStrings > 0 else {
            return
        }

        for _ in 0..<numStrings {
            strings.append(reader.readUint32())
        }
    }

    private func readFields() throws {
        guard let section = sections["FIELDS"] else {
            return
        }

        reader.seek(section.start)
        fields = []

        if version.major == 0 && version.minor < 4 {
            let numFields = section.size / 12
            guard numFields > 0 else {
                return
            }

            for _ in 0..<numFields {
                let tokenIndex = Int(reader.readUint32())
                let repLo = reader.readUint32()
                let repHi = reader.readUint32()
                fields.append(
                    USDCField(
                        tokenIndex: tokenIndex,
                        valueRep: USDCValueRep(lo: repLo, hi: repHi),
                    )
                )
            }
        } else {
            let numFields = try intValue(reader.readUint64())
            let tokenIndicesCompressedSize = try intValue(reader.readUint64())
            let tokenIndicesCompressed = reader.readBytes(tokenIndicesCompressedSize)
            let tokenIndices = usdcDecompressIntegers32(tokenIndicesCompressed, numInts: numFields)

            let repsCompressedSize = try intValue(reader.readUint64())
            let repsCompressed = reader.readBytes(repsCompressedSize)
            let repsData = usdcDecompressLZ4(repsCompressed, uncompressedSize: numFields * 8)

            guard numFields > 0 else {
                return
            }

            for index in 0..<numFields {
                let base = index * 8
                let repLo = usdcReadUInt32LE(repsData, base)
                let repHi = usdcReadUInt32LE(repsData, base + 4)
                let tokenIndex = index < tokenIndices.count ? Int(tokenIndices[index]) : 0
                fields.append(
                    USDCField(
                        tokenIndex: tokenIndex,
                        valueRep: USDCValueRep(lo: repLo, hi: repHi),
                    )
                )
            }
        }
    }

    private func readFieldSets() throws {
        guard let section = sections["FIELDSETS"] else {
            return
        }

        reader.seek(section.start)
        fieldSets = []

        if version.major == 0 && version.minor < 4 {
            let numFieldSets = section.size / 4
            guard numFieldSets > 0 else {
                return
            }

            for _ in 0..<numFieldSets {
                fieldSets.append(Int(reader.readUint32()))
            }
        } else {
            let numFieldSets = try intValue(reader.readUint64())
            let compressedSize = try intValue(reader.readUint64())
            let compressed = reader.readBytes(compressedSize)
            let indices = usdcDecompressIntegers32(compressed, numInts: numFieldSets)
            fieldSets = indices.map { Int($0) }
        }
    }

    // MARK: - Paths

    private func readPaths() throws {
        guard let section = sections["PATHS"] else {
            return
        }

        reader.seek(section.start)
        let numPaths = try intValue(reader.readUint64())
        paths = [String](repeating: "", count: max(0, numPaths))

        if version.major == 0 && version.minor < 4 {
            readPathsRecursive(parentPath: "", depth: 0)
        } else {
            _ = reader.readUint64()

            let compressedSize1 = try intValue(reader.readUint64())
            let pathIndicesCompressed = reader.readBytes(compressedSize1)
            let pathIndices = usdcDecompressIntegers32(pathIndicesCompressed, numInts: numPaths)

            let compressedSize2 = try intValue(reader.readUint64())
            let elementTokenIndicesCompressed = reader.readBytes(compressedSize2)
            let elementTokenIndices = usdcDecompressIntegers32(
                elementTokenIndicesCompressed,
                numInts: numPaths,
            )

            let compressedSize3 = try intValue(reader.readUint64())
            let jumpsCompressed = reader.readBytes(compressedSize3)
            let jumps = usdcDecompressIntegers32(jumpsCompressed, numInts: numPaths)

            buildPathsFromCompressed(
                pathIndices: pathIndices,
                elementTokenIndices: elementTokenIndices,
                jumps: jumps,
            )
        }
    }

    private func readPathsRecursive(parentPath: String, depth: Int) {
        if depth > 1000 {
            return
        }

        let index = Int(reader.readUint32())
        let elementTokenIndex = Int(reader.readUint32())
        let bits = reader.readUint8()

        let hasChild = (bits & 1) != 0
        let hasSibling = (bits & 2) != 0
        let isPrimProperty = (bits & 4) != 0

        let path: String
        if parentPath.isEmpty {
            path = "/"
        } else {
            let elementToken = tokenAt(elementTokenIndex)
            if isPrimProperty {
                path = parentPath + "." + elementToken
            } else {
                path = parentPath == "/" ? "/" + elementToken : parentPath + "/" + elementToken
            }
        }

        if index >= 0 && index < paths.count {
            paths[index] = path
        }

        if hasChild && hasSibling {
            let siblingOffset = Int(clamping: reader.readUint64())
            readPathsRecursive(parentPath: path, depth: depth + 1)
            reader.seek(siblingOffset)
            readPathsRecursive(parentPath: parentPath, depth: depth + 1)
        } else if hasChild {
            readPathsRecursive(parentPath: path, depth: depth + 1)
        } else if hasSibling {
            readPathsRecursive(parentPath: parentPath, depth: depth + 1)
        }
    }

    private func buildPathsFromCompressed(
        pathIndices: [Int32],
        elementTokenIndices: [Int32],
        jumps: [Int32],
    ) {
        func buildPaths(startIndex: Int, initialParentPath: String) {
            var currentIndex = startIndex
            var parentPath = initialParentPath

            while currentIndex < pathIndices.count {
                let thisIndex = currentIndex
                currentIndex += 1

                guard thisIndex < elementTokenIndices.count, thisIndex < jumps.count else {
                    break
                }

                let pathIndex = Int(clamping: pathIndices[thisIndex])
                let elementTokenIndex = elementTokenIndices[thisIndex]
                let jump = jumps[thisIndex]

                let path: String
                if parentPath.isEmpty {
                    path = "/"
                    parentPath = path
                } else {
                    let elementToken = tokenAt(Int(elementTokenIndex.magnitude))
                    let isPrimProperty = elementTokenIndex < 0
                    if isPrimProperty {
                        path = parentPath + "." + elementToken
                    } else {
                        path = parentPath == "/" ? "/" + elementToken : parentPath + "/" + elementToken
                    }
                }

                if pathIndex >= 0 && pathIndex < paths.count {
                    paths[pathIndex] = path
                }

                let hasChild = jump > 0 || jump == -1
                let hasSibling = jump >= 0

                if hasChild {
                    if hasSibling {
                        let siblingIndex = thisIndex + Int(jump)
                        buildPaths(startIndex: siblingIndex, initialParentPath: parentPath)
                    }
                    parentPath = path
                } else if hasSibling {
                    // Continue with the next sibling and the same parent path.
                } else {
                    break
                }
            }
        }

        buildPaths(startIndex: 0, initialParentPath: "")
    }

    // MARK: - Specs

    private func readSpecs() throws {
        guard let section = sections["SPECS"] else {
            return
        }

        reader.seek(section.start)
        specs = []

        if version.major == 0 && version.minor < 4 {
            let specSize = (version.minor == 0 && version.patch == 1) ? 16 : 12
            let numSpecs = section.size / specSize
            guard numSpecs > 0 else {
                return
            }

            for _ in 0..<numSpecs {
                let pathIndex = Int(reader.readUint32())
                let fieldSetIndex = Int(reader.readUint32())
                let specType = Int(reader.readUint32())
                if specSize == 16 {
                    _ = reader.readUint32()
                }
                specs.append(
                    USDCSpecEntry(
                        pathIndex: pathIndex,
                        fieldSetIndex: fieldSetIndex,
                        specType: specType,
                    )
                )
            }
        } else {
            let numSpecs = try intValue(reader.readUint64())

            let compressedSize1 = try intValue(reader.readUint64())
            let pathIndicesCompressed = reader.readBytes(compressedSize1)
            let pathIndices = usdcDecompressIntegers32(pathIndicesCompressed, numInts: numSpecs)

            let compressedSize2 = try intValue(reader.readUint64())
            let fieldSetIndicesCompressed = reader.readBytes(compressedSize2)
            let fieldSetIndices = usdcDecompressIntegers32(fieldSetIndicesCompressed, numInts: numSpecs)

            let compressedSize3 = try intValue(reader.readUint64())
            let specTypesCompressed = reader.readBytes(compressedSize3)
            let specTypes = usdcDecompressIntegers32(specTypesCompressed, numInts: numSpecs)

            guard numSpecs > 0 else {
                return
            }

            for index in 0..<numSpecs {
                let pathIndex = index < pathIndices.count ? Int(pathIndices[index]) : 0
                let fieldSetIndex = index < fieldSetIndices.count ? Int(fieldSetIndices[index]) : 0
                let specType = index < specTypes.count ? Int(specTypes[index]) : 0
                specs.append(
                    USDCSpecEntry(
                        pathIndex: pathIndex,
                        fieldSetIndex: fieldSetIndex,
                        specType: specType,
                    )
                )
            }
        }
    }

    // MARK: - Value reading

    private func readValue(_ valueRep: USDCValueRep) throws -> USDCValue {
        let type = valueRep.typeEnum
        let isArray = valueRep.isArray

        if USDCType(rawValue: type) == .timeSamples {
            return try readTimeSamples(valueRep)
        }

        if valueRep.isInlined {
            return readInlinedValue(valueRep)
        }

        let offsetValue = valueRep.payload
        if offsetValue == 0 && isArray {
            return .array([])
        }

        guard offsetValue <= UInt64(Int.max) else {
            throw USDCError.invalidPayload
        }
        let offset = Int(offsetValue)
        if offset < 0 || offset >= buffer.count {
            throw USDCError.invalidPayload
        }

        let savedOffset = reader.tell()
        reader.seek(offset)

        let value: USDCValue
        if isArray {
            value = try readArrayValue(valueRep)
        } else {
            value = try readScalarValue(type: type)
        }

        reader.seek(savedOffset)
        return value
    }

    private func readInlinedValue(_ valueRep: USDCValueRep) -> USDCValue {
        let type = valueRep.typeEnum
        let payload = valueRep.inlinedValue
        let bytes = [
            UInt8(payload & 0xFF),
            UInt8((payload >> 8) & 0xFF),
            UInt8((payload >> 16) & 0xFF),
            UInt8((payload >> 24) & 0xFF),
        ]

        func signedByte(_ index: Int) -> Double {
            Double(Int8(bitPattern: bytes[index]))
        }

        switch USDCType(rawValue: type) {
        case .bool:
            return .bool(payload != 0)
        case .uchar:
            return .number(Double(payload & 0xFF))
        case .int, .uint:
            return .number(Double(payload))
        case .float, .double:
            return .number(Double(CGFloat(floatBits: payload)))
        case .token:
            return .string(tokenAt(Int(payload)))
        case .string:
            return .string(sessionStringToken(at: Int(payload)))
        case .assetPath:
            return .string(tokenAt(Int(payload)))
        case .specifier, .permission, .variability:
            return .number(Double(payload))
        case .vec2h:
            let first = halfToFloat(UInt16(payload & 0xFFFF))
            let second = halfToFloat(UInt16((payload >> 16) & 0xFFFF))
            return .array([.number(first), .number(second)])
        case .vec2f, .vec2i:
            return .array([.number(signedByte(0)), .number(signedByte(1))])
        case .vec3f, .vec3i:
            return .array([.number(signedByte(0)), .number(signedByte(1)), .number(signedByte(2))])
        case .vec4f, .vec4i:
            return .array([
                .number(signedByte(0)),
                .number(signedByte(1)),
                .number(signedByte(2)),
                .number(signedByte(3)),
            ])
        case .matrix2d:
            let d0 = signedByte(0)
            let d1 = signedByte(1)
            return .array([.number(d0), .number(0), .number(0), .number(d1)])
        case .matrix3d:
            let d0 = signedByte(0)
            let d1 = signedByte(1)
            let d2 = signedByte(2)
            return .array([
                .number(d0), .number(0), .number(0),
                .number(0), .number(d1), .number(0),
                .number(0), .number(0), .number(d2),
            ])
        case .matrix4d:
            let d0 = signedByte(0)
            let d1 = signedByte(1)
            let d2 = signedByte(2)
            let d3 = signedByte(3)
            return .array([
                .number(d0), .number(0), .number(0), .number(0),
                .number(0), .number(d1), .number(0), .number(0),
                .number(0), .number(0), .number(d2), .number(0),
                .number(0), .number(0), .number(0), .number(d3),
            ])
        default:
            return .number(Double(payload))
        }
    }

    private func readTimeSamples(_ valueRep: USDCValueRep) throws -> USDCValue {
        let offset = Int(clamping: valueRep.payload)
        let savedOffset = reader.tell()
        reader.seek(offset)

        let timesStart = reader.tell()
        let timesRelativeOffset = reader.readInt64()
        let timesAddress = Int(clamping: Int64(timesStart) + timesRelativeOffset)
        reader.seek(timesAddress)

        let timesRepLo = reader.readUint32()
        let timesRepHi = reader.readUint32()
        let timesRep = USDCValueRep(lo: timesRepLo, hi: timesRepHi)

        let times = try readValue(timesRep)

        let afterTimesRep = Int(clamping: Int64(timesStart) + timesRelativeOffset + 8)
        reader.seek(afterTimesRep)

        let valuesStart = reader.tell()
        let valuesRelativeOffset = reader.readInt64()
        let valuesAddress = Int(clamping: Int64(valuesStart) + valuesRelativeOffset)
        reader.seek(valuesAddress)

        let numValues = try intValue(reader.readUint64())
        var valueReps: [USDCValueRep] = []
        if numValues > 0 {
            for _ in 0..<numValues {
                let repLo = reader.readUint32()
                let repHi = reader.readUint32()
                valueReps.append(USDCValueRep(lo: repLo, hi: repHi))
            }
        }

        var values: [USDCValue] = []
        values.reserveCapacity(valueReps.count)
        for rep in valueReps {
            values.append(try readValue(rep))
        }

        reader.seek(savedOffset)

        return .timeSamples(times: timeArray(from: times), values: values)
    }

    private func timeArray(from value: USDCValue) -> [Double] {
        switch value {
        case .array(let items):
            return items.compactMap { item in
                if case .number(let number) = item {
                    return number
                }
                return nil
            }
        case .number(let number):
            return [number]
        default:
            return []
        }
    }

    private func readScalarValue(type: Int) throws -> USDCValue {
        switch USDCType(rawValue: type) {
        case .invalid:
            return .null
        case .bool:
            return .bool(reader.readUint8() != 0)
        case .uchar:
            return .number(Double(reader.readUint8()))
        case .int:
            return .number(Double(reader.readInt32()))
        case .uint:
            return .number(Double(reader.readUint32()))
        case .int64:
            return .number(Double(reader.readInt64()))
        case .uint64:
            return .number(Double(reader.readUint64()))
        case .half:
            return .number(halfToFloat(reader.readUint16()))
        case .float:
            return .number(Double(reader.readFloat32()))
        case .double:
            return .number(reader.readFloat64())
        case .string, .token:
            let index = Int(reader.readUint32())
            return .string(tokenAt(index))
        case .assetPath:
            let index = Int(reader.readUint32())
            return .string(tokenAt(index))
        case .vec2f:
            return .array([
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
            ])
        case .vec2d:
            return .array([
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
            ])
        case .vec2i:
            return .array([
                .number(Double(reader.readInt32())),
                .number(Double(reader.readInt32())),
            ])
        case .vec3f:
            return .array([
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
            ])
        case .vec3d:
            return .array([
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
            ])
        case .vec3i:
            return .array([
                .number(Double(reader.readInt32())),
                .number(Double(reader.readInt32())),
                .number(Double(reader.readInt32())),
            ])
        case .vec4f:
            return .array([
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
            ])
        case .vec4d:
            return .array([
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
            ])
        case .quatf:
            return .array([
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
                .number(Double(reader.readFloat32())),
            ])
        case .quatd:
            return .array([
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
                .number(reader.readFloat64()),
            ])
        case .matrix4d:
            var values: [USDCValue] = []
            for _ in 0..<16 {
                values.append(.number(reader.readFloat64()))
            }
            return .array(values)
        case .tokenVector:
            let count = try intValue(reader.readUint64())
            var values: [USDCValue] = []
            if count > 0 {
                for _ in 0..<count {
                    let index = Int(reader.readUint32())
                    values.append(.string(tokenAt(index)))
                }
            }
            return .array(values)
        case .pathVector:
            let count = try intValue(reader.readUint64())
            var values: [USDCValue] = []
            if count > 0 {
                for _ in 0..<count {
                    let index = Int(reader.readUint32())
                    values.append(.string(pathAt(index)))
                }
            }
            return .array(values)
        case .doubleVector:
            let count = try intValue(reader.readUint64())
            var values: [USDCValue] = []
            if count > 0 {
                for _ in 0..<count {
                    values.append(.number(reader.readFloat64()))
                }
            }
            return .array(values)
        case .dictionary:
            return try readDictionaryValue()
        case .tokenListOp, .stringListOp, .referenceListOp, .intListOp,
            .int64ListOp, .uintListOp, .uint64ListOp:
            return .null
        case .pathListOp:
            return readPathListOpValue()
        case .variantSelectionMap:
            return readVariantSelectionMapValue()
        default:
            return .null
        }
    }

    private func readDictionaryValue() throws -> USDCValue {
        let elementCount = try intValue(reader.readUint64())
        var dictionary: [String: USDCValue] = [:]

        guard elementCount > 0 else {
            return .object(dictionary)
        }

        for _ in 0..<elementCount {
            let keyIndex = Int(reader.readUint32())
            let key = tokenOptional(at: keyIndex)

            let currentPosition = reader.tell()
            let valueOffset = reader.readInt64()
            let valuePosition = Int(clamping: Int64(currentPosition) + valueOffset)

            let savedPosition = reader.tell()
            reader.seek(valuePosition)

            let valueRepData = reader.readUint64()
            let valueRep = USDCValueRep(
                lo: UInt32(truncatingIfNeeded: valueRepData & 0xFFFF_FFFF),
                hi: UInt32(truncatingIfNeeded: valueRepData >> 32),
            )

            let value: USDCValue
            if valueRep.isInlined {
                value = readInlinedValue(valueRep)
            } else if valueRep.isArray {
                reader.seek(Int(clamping: valueRep.payload))
                value = try readArrayValue(valueRep)
            } else {
                reader.seek(Int(clamping: valueRep.payload))
                value = try readScalarValue(type: valueRep.typeEnum)
            }

            reader.seek(savedPosition)

            if let key, !isNullValue(value) {
                dictionary[key] = value
            }
        }

        return .object(dictionary)
    }

    private func isNullValue(_ value: USDCValue) -> Bool {
        if case .null = value {
            return true
        }
        return false
    }

    private func readPathListOpValue() -> USDCValue {
        let flags = reader.readUint8()
        let hasExplicitItems = (flags & 0x02) != 0
        let hasAddItems = (flags & 0x04) != 0
        let hasDeleteItems = (flags & 0x08) != 0
        let hasReorderItems = (flags & 0x10) != 0
        let hasPrependItems = (flags & 0x20) != 0
        let hasAppendItems = (flags & 0x40) != 0

        func readPathList() -> [String] {
            let itemCount = Int(clamping: reader.readUint64())
            var result: [String] = []
            if itemCount > 0 {
                for _ in 0..<itemCount {
                    let pathIndex = Int(reader.readUint32())
                    result.append(pathAt(pathIndex))
                }
            }
            return result
        }

        var explicitPaths: [String]?
        var addPaths: [String]?
        var prependPaths: [String]?
        var appendPaths: [String]?

        if hasExplicitItems { explicitPaths = readPathList() }
        if hasAddItems { addPaths = readPathList() }
        if hasPrependItems { prependPaths = readPathList() }
        if hasAppendItems { appendPaths = readPathList() }
        if hasDeleteItems { _ = readPathList() }
        if hasReorderItems { _ = readPathList() }

        if let prependPaths, !prependPaths.isEmpty {
            return .array(prependPaths.map { .string($0) })
        }
        if let explicitPaths, !explicitPaths.isEmpty {
            return .array(explicitPaths.map { .string($0) })
        }
        if let appendPaths, !appendPaths.isEmpty {
            return .array(appendPaths.map { .string($0) })
        }
        if let addPaths, !addPaths.isEmpty {
            return .array(addPaths.map { .string($0) })
        }

        return .null
    }

    private func readVariantSelectionMapValue() -> USDCValue {
        let elementCount = Int(clamping: reader.readUint64())
        var map: [String: String] = [:]

        guard elementCount > 0 else {
            return .object([:])
        }

        for _ in 0..<elementCount {
            let keyIndex = Int(reader.readUint32())
            let valueIndex = Int(reader.readUint32())
            let key = sessionStringTokenOptional(at: keyIndex)
            let value = sessionStringTokenOptional(at: valueIndex)
            if let key, let value, !key.isEmpty, !value.isEmpty {
                map[key] = value
            }
        }

        return .object(map.mapValues { .string($0) })
    }

    private func readArrayValue(_ valueRep: USDCValueRep) throws -> USDCValue {
        let type = valueRep.typeEnum
        let isCompressed = valueRep.isCompressed

        let size: Int
        if version.major == 0 && version.minor < 7 {
            let rawSize = reader.readUint32()
            guard rawSize <= 0x7FFF_FFFF else {
                throw USDCError.invalidArraySize
            }
            size = Int(rawSize)
        } else {
            let rawSize = reader.readUint64()
            guard rawSize <= 0x7FFF_FFFF else {
                throw USDCError.invalidArraySize
            }
            size = Int(rawSize)
        }

        if size < 0 {
            throw USDCError.invalidArraySize
        }
        if size == 0 {
            return .array([])
        }

        if isCompressed {
            return try readCompressedArray(type: type, size: size)
        }

        switch USDCType(rawValue: type) {
        case .int:
            var values: [USDCValue] = []
            for _ in 0..<size {
                values.append(.number(Double(reader.readInt32())))
            }
            return .array(values)
        case .uint:
            var values: [USDCValue] = []
            for _ in 0..<size {
                values.append(.number(Double(reader.readUint32())))
            }
            return .array(values)
        case .float:
            var values: [USDCValue] = []
            for _ in 0..<size {
                values.append(.number(Double(reader.readFloat32())))
            }
            return .array(values)
        case .double:
            var values: [USDCValue] = []
            for _ in 0..<size {
                values.append(.number(reader.readFloat64()))
            }
            return .array(values)
        case .vec2f:
            var values: [USDCValue] = []
            for _ in 0..<(size * 2) {
                values.append(.number(Double(reader.readFloat32())))
            }
            return .array(values)
        case .vec3f:
            var values: [USDCValue] = []
            for _ in 0..<(size * 3) {
                values.append(.number(Double(reader.readFloat32())))
            }
            return .array(values)
        case .vec4f:
            var values: [USDCValue] = []
            for _ in 0..<(size * 4) {
                values.append(.number(Double(reader.readFloat32())))
            }
            return .array(values)
        case .vec3h:
            var values: [USDCValue] = []
            for _ in 0..<(size * 3) {
                values.append(.number(halfToFloat(reader.readUint16())))
            }
            return .array(values)
        case .quatf:
            var values: [USDCValue] = []
            for _ in 0..<(size * 4) {
                values.append(.number(Double(reader.readFloat32())))
            }
            return .array(values)
        case .quath:
            var values: [USDCValue] = []
            for _ in 0..<(size * 4) {
                values.append(.number(halfToFloat(reader.readUint16())))
            }
            return .array(values)
        case .matrix4d:
            var values: [USDCValue] = []
            for _ in 0..<(size * 16) {
                values.append(.number(reader.readFloat64()))
            }
            return .array(values)
        case .token:
            var values: [USDCValue] = []
            for _ in 0..<size {
                let index = Int(reader.readUint32())
                values.append(.string(tokenAt(index)))
            }
            return .array(values)
        case .half:
            var values: [USDCValue] = []
            for _ in 0..<size {
                values.append(.number(halfToFloat(reader.readUint16())))
            }
            return .array(values)
        default:
            return .array([])
        }
    }

    private func readCompressedArray(type: Int, size: Int) throws -> USDCValue {
        switch USDCType(rawValue: type) {
        case .int, .uint:
            let compressedSize = try intValue(reader.readUint64())
            let compressed = reader.readBytes(compressedSize)
            let integers = usdcDecompressIntegers32(compressed, numInts: size)
            var values: [USDCValue] = []
            for index in 0..<size {
                let integer = index < integers.count ? integers[index] : 0
                values.append(.number(Double(integer)))
            }
            return .array(values)

        case .float:
            let code = reader.readInt8()
            if code == usdcFloatCompressionInt {
                let compressedSize = try intValue(reader.readUint64())
                let compressed = reader.readBytes(compressedSize)
                let integers = usdcDecompressIntegers32(compressed, numInts: size)
                var values: [USDCValue] = []
                for index in 0..<size {
                    let integer = index < integers.count ? integers[index] : 0
                    values.append(.number(Double(CGFloat(integer))))
                }
                return .array(values)
            } else if code == usdcFloatCompressionLut {
                let lutSize = Int(reader.readUint32())
                var lut: [CGFloat] = []
                if lutSize > 0 {
                    for _ in 0..<lutSize {
                        lut.append(reader.readFloat32())
                    }
                }

                let compressedSize = try intValue(reader.readUint64())
                let compressed = reader.readBytes(compressedSize)
                let indices = usdcDecompressIntegers32(compressed, numInts: size)

                var values: [USDCValue] = []
                for index in 0..<size {
                    let lutIndex = index < indices.count ? Int(indices[index]) : -1
                    let value = lutIndex >= 0 && lutIndex < lut.count ? lut[lutIndex] : CGFloat.nan
                    values.append(.number(Double(value)))
                }
                return .array(values)
            }

            return .array([USDCValue](repeating: .number(0), count: size))

        default:
            return .array([])
        }
    }

    private func halfToFloat(_ value: UInt16) -> Double {
        let sign = (value & 0x8000) >> 15
        let exponent = (value & 0x7C00) >> 10
        let fraction = value & 0x03FF

        if exponent == 0 {
            if fraction == 0 {
                return sign != 0 ? -0.0 : 0.0
            }
            let scale = Double(sign: .plus, exponent: -14, significand: 1.0)
            return (sign != 0 ? -1.0 : 1.0) * scale * (Double(fraction) / 1024.0)
        } else if exponent == 31 {
            if fraction != 0 {
                return Double.nan
            }
            return sign != 0 ? -Double.infinity : Double.infinity
        }

        let scale = Double(sign: .plus, exponent: Int(exponent) - 15, significand: 1.0)
        return (sign != 0 ? -1.0 : 1.0) * scale * (1.0 + Double(fraction) / 1024.0)
    }

    // MARK: - Field sets and spec conversion

    private func getFieldsForSpec(_ spec: USDCSpecEntry) throws -> [String: USDCValue] {
        var result: [String: USDCValue] = [:]
        var fieldSetIndex = spec.fieldSetIndex
        let maxIterations = 10000
        var iterations = 0

        while fieldSetIndex >= 0 && fieldSetIndex < fieldSets.count && iterations < maxIterations {
            let fieldIndex = fieldSets[fieldSetIndex]
            if fieldIndex == usdcFieldSetTerminator || fieldIndex == -1 {
                break
            }

            if fieldIndex >= 0 && fieldIndex < fields.count {
                let field = fields[fieldIndex]
                let name = tokenOptional(at: field.tokenIndex) ?? "undefined"
                result[name] = try readValue(field.valueRep)
            }

            fieldSetIndex += 1
            iterations += 1
        }

        return result
    }

    private func makeSpec(specType: Int, rawFields: [String: USDCValue]) -> USDASpec {
        var fields = USDASpecFields()

        if let value = rawFields["typeName"], let string = stringValue(value) {
            fields.typeName = string
        }
        if let value = rawFields["upAxis"], let string = stringValue(value) {
            fields.upAxis = string
        }
        if let value = rawFields["defaultPrim"], let string = stringValue(value) {
            fields.defaultPrim = string
        }
        if let value = rawFields["metersPerUnit"], let number = numberValue(value) {
            fields.metersPerUnit = number
        }
        if let value = rawFields["framesPerSecond"], let number = numberValue(value) {
            fields.framesPerSecond = number
        }
        if let value = rawFields["timeCodesPerSecond"], let number = numberValue(value) {
            fields.timeCodesPerSecond = number
        }
        if let value = rawFields["primChildren"], let list = stringArrayValue(value) {
            fields.primChildren = list
        }
        if let value = rawFields["references"], let list = stringArrayValue(value) {
            fields.references = list
        }
        if let value = rawFields["payload"], let string = stringValue(value) {
            fields.payload = string
        }
        if let value = rawFields["variantSelection"], case .object(let dictionary) = value {
            var selection: [String: String] = [:]
            for (key, item) in dictionary {
                if let string = stringValue(item) {
                    selection[key] = string
                }
            }
            if !selection.isEmpty {
                fields.variantSelection = selection
            }
        }
        if let value = rawFields["xformOpOrder"], let list = stringArrayValue(value) {
            fields.xformOpOrder = list
        }
        if let value = rawFields["targetPaths"], let list = stringArrayValue(value) {
            fields.targetPaths = list
        }
        if let value = rawFields["bindMaterialAs"], let string = stringValue(value) {
            fields.bindMaterialAs = string
        }
        if let value = rawFields["connectionPaths"], let list = stringArrayValue(value) {
            fields.connectionPaths = list
        }
        if let value = rawFields["timeSamples"], case .timeSamples(let times, let values) = value {
            fields.timeSamples = USDATimeSamples(
                times: times,
                values: values.map(fieldValue),
            )
        }
        if let value = rawFields["default"] {
            fields.default = fieldValue(value)
        }
        if let value = rawFields["elementSize"], let number = numberValue(value),
            number.isFinite,
            number >= Double(Int32.min),
            number <= Double(Int32.max)
        {
            fields.elementSize = Int(number)
        }

        return USDASpec(
            specType: SpecType(rawValue: specType) ?? .unknown,
            fields: fields,
        )
    }

    private func stringValue(_ value: USDCValue) -> String? {
        if case .string(let string) = value {
            return string
        }
        return nil
    }

    private func numberValue(_ value: USDCValue) -> Double? {
        if case .number(let number) = value {
            return number
        }
        return nil
    }

    private func stringArrayValue(_ value: USDCValue) -> [String]? {
        guard case .array(let items) = value else {
            return nil
        }

        var result: [String] = []
        for item in items {
            if case .string(let string) = item {
                result.append(string)
            }
        }
        return result
    }

    private func fieldValue(_ value: USDCValue) -> USDAFieldValue {
        switch value {
        case .null:
            return .null
        case .bool(let bool):
            return .bool(bool)
        case .number(let number):
            return .number(number)
        case .string(let string):
            return .string(string)
        case .array(let items):
            return .array(items.map(fieldValue))
        case .object(let dictionary):
            return .object(dictionary.mapValues(fieldValue))
        case .timeSamples(let times, let values):
            return .object([
                "times": .array(times.map { .number($0) }),
                "values": .array(values.map(fieldValue)),
            ])
        }
    }
}
