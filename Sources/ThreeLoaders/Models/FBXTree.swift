import CoreGraphics
import Foundation
import ThreeCodecs

enum FBXProperty {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case doubleArray([Double])
    case intArray([Int])
    case raw(Data)

    var stringValue: String? {
        switch self {
        case .string(let value):
            return value
        case .int(let value):
            return String(value)
        case .double(let value):
            return String(value)
        case .bool(let value):
            return value ? "true" : "false"
        default:
            return nil
        }
    }

    var intValue: Int? {
        switch self {
        case .int(let value):
            return value
        case .double(let value):
            return Int(value)
        case .bool(let value):
            return value ? 1 : 0
        case .string(let value):
            return Int(value)
        default:
            return nil
        }
    }

    var doubleValue: Double? {
        switch self {
        case .double(let value):
            return value
        case .int(let value):
            return Double(value)
        case .bool(let value):
            return value ? 1 : 0
        case .string(let value):
            return Double(value)
        default:
            return nil
        }
    }

    var boolValue: Bool? {
        switch self {
        case .bool(let value):
            return value
        case .int(let value):
            return value != 0
        case .double(let value):
            return value != 0
        case .string(let value):
            if value == "true" || value == "T" || value == "Y" || value == "1" { return true }
            if value == "false" || value == "F" || value == "N" || value == "0" { return false }
            return nil
        default:
            return nil
        }
    }

    var doubleArrayValue: [Double]? {
        switch self {
        case .doubleArray(let values):
            return values
        case .intArray(let values):
            return values.map { Double($0) }
        case .double(let value):
            return [value]
        case .int(let value):
            return [Double(value)]
        case .bool(let value):
            return [value ? 1 : 0]
        default:
            return nil
        }
    }

    var intArrayValue: [Int]? {
        switch self {
        case .intArray(let values):
            return values
        case .doubleArray(let values):
            return values.map { Int($0) }
        case .int(let value):
            return [value]
        case .double(let value):
            return [Int(value)]
        case .bool(let value):
            return [value ? 1 : 0]
        default:
            return nil
        }
    }
}

final class FBXNode {
    let name: String
    var properties: [FBXProperty]
    var children: [FBXNode]

    init(name: String, properties: [FBXProperty], children: [FBXNode]) {
        self.name = name
        self.properties = properties
        self.children = children
    }

    var id: Int? {
        properties.first?.intValue
    }

    var attrName: String? {
        guard properties.count > 1, let value = properties[1].stringValue else { return nil }
        if let range = value.range(of: "::") {
            return String(value[range.upperBound...])
        }
        return value
    }

    var attrType: String? {
        guard properties.count > 2 else { return nil }
        return properties[2].stringValue
    }

    func child(_ name: String) -> FBXNode? {
        children.first { $0.name == name }
    }

    func children(named name: String) -> [FBXNode] {
        children.filter { $0.name == name }
    }

    func childString(_ name: String) -> String? {
        guard let child = child(name) else { return nil }
        if let value = child.properties.first?.stringValue {
            return value
        }
        if let value = child.child("a")?.properties.first?.stringValue {
            return value
        }
        return nil
    }

    var arrayDouble: [Double] {
        for property in properties {
            if let values = property.doubleArrayValue {
                return values
            }
        }
        if let child = child("a") {
            for property in child.properties {
                if let values = property.doubleArrayValue {
                    return values
                }
            }
        }
        return []
    }

    var arrayInt: [Int] {
        for property in properties {
            if let values = property.intArrayValue {
                return values
            }
        }
        if let child = child("a") {
            for property in child.properties {
                if let values = property.intArrayValue {
                    return values
                }
            }
        }
        return []
    }

    var singleDouble: Double? {
        for property in properties {
            if let value = property.doubleValue {
                return value
            }
        }
        if let child = child("a") {
            for property in child.properties {
                if let value = property.doubleValue {
                    return value
                }
            }
        }
        return nil
    }
}

struct FBXPropertyEntry {
    let type: String
    let value: FBXProperty
    let components: [Double]?

    var double: Double? {
        components?.first ?? value.doubleValue
    }

    var doubles: [Double]? {
        components ?? value.doubleArrayValue ?? value.doubleValue.map { [$0] }
    }

    var int: Int? {
        components?.first.map { Int($0) } ?? value.intValue
    }

    var string: String? {
        value.stringValue
    }
}

extension FBXNode {
    var properties70: [String: FBXPropertyEntry] {
        var result: [String: FBXPropertyEntry] = [:]
        guard let block = child("Properties70") else { return result }
        for node in block.children(named: "P") {
            guard let rawName = node.properties.first?.stringValue else { continue }
            let name = FBXNode.normalizedPropertyName(rawName)
            let type = node.properties.count > 1 ? (node.properties[1].stringValue ?? "") : ""
            let normalizedType = FBXNode.normalizedPropertyName(type)
            let isVector =
                normalizedType == "Color"
                || normalizedType == "ColorRGB"
                || normalizedType == "Vector"
                || normalizedType == "Vector3D"
                || normalizedType.hasPrefix("Lcl_")
            var components: [Double]?
            if isVector, node.properties.count >= 7 {
                let x = node.properties[4].doubleValue ?? 0
                let y = node.properties[5].doubleValue ?? 0
                let z = node.properties[6].doubleValue ?? 0
                components = [x, y, z]
            }
            let value = node.properties.count > 4 ? node.properties[4] : .string("")
            result[name] = FBXPropertyEntry(type: normalizedType, value: value, components: components)
        }
        return result
    }

    static func normalizedPropertyName(_ name: String) -> String {
        if name.hasPrefix("Lcl ") {
            return "Lcl_" + name.dropFirst(4)
        }
        return name
    }
}

enum FBXBinaryParser {
    static let magic: [UInt8] = Array("Kaydara FBX Binary  \0".utf8)

    static func parse(_ data: Data) throws -> [FBXNode] {
        let bytes = [UInt8](data)
        guard bytes.count >= 27 else {
            throw LoaderError("FBXLoader: Truncated FBX binary header.")
        }
        guard Array(bytes[0..<magic.count]) == magic else {
            throw LoaderError("FBXLoader: Unknown binary FBX magic.")
        }
        let version = readUInt32(bytes, 23)
        guard version >= 6400 else {
            throw LoaderError("FBXLoader: FBX version not supported, FileVersion: \(version).")
        }
        var reader = Reader(bytes: bytes, position: 27)
        var nodes: [FBXNode] = []
        while reader.position + (version >= 7500 ? 25 : 13) <= bytes.count {
            if let node = try reader.parseNode(version: version) {
                nodes.append(node)
            } else {
                break
            }
        }
        return nodes
    }

    private struct Reader {
        let bytes: [UInt8]
        var position: Int

        mutating func parseNode(version: UInt32) throws -> FBXNode? {
            let wide = version >= 7500
            let start = position
            guard start + (wide ? 25 : 13) <= bytes.count else {
                throw LoaderError("FBXLoader: Truncated FBX node header.")
            }
            let endOffsetValue =
                wide
                ? FBXBinaryParser.readUInt64(bytes, position) : UInt64(FBXBinaryParser.readUInt32(bytes, position))
            position += wide ? 8 : 4
            let propertyCountValue =
                wide
                ? FBXBinaryParser.readUInt64(bytes, position) : UInt64(FBXBinaryParser.readUInt32(bytes, position))
            position += wide ? 8 : 4
            position += wide ? 8 : 4
            let nameLength = Int(bytes[position])
            position += 1
            if endOffsetValue == 0 {
                position = start + (wide ? 25 : 13)
                return nil
            }
            let endOffset = Int(endOffsetValue)
            guard endOffset <= bytes.count, endOffset >= position else {
                throw LoaderError("FBXLoader: Invalid FBX node end offset.")
            }
            let propertyCount = Int(propertyCountValue)
            guard propertyCount >= 0, propertyCount < 10_000_000 else {
                throw LoaderError("FBXLoader: Invalid FBX property count.")
            }
            guard position + nameLength <= endOffset else {
                throw LoaderError("FBXLoader: FBX node name exceeds its bounds.")
            }
            let name = decodeString(bytes[position..<(position + nameLength)])
            position += nameLength

            var properties: [FBXProperty] = []
            properties.reserveCapacity(min(propertyCount, 1024))
            for _ in 0..<propertyCount {
                properties.append(try parseProperty())
            }
            guard position <= endOffset else {
                throw LoaderError("FBXLoader: FBX properties exceed node bounds.")
            }
            var children: [FBXNode] = []
            while position < endOffset {
                let childStart = position
                if let child = try parseNode(version: version) {
                    children.append(child)
                } else {
                    break
                }
                guard position > childStart else {
                    throw LoaderError("FBXLoader: FBX parser made no progress.")
                }
            }
            guard position == endOffset else {
                throw LoaderError("FBXLoader: FBX node length mismatch.")
            }
            return FBXNode(name: name, properties: properties, children: children)
        }

        mutating func parseProperty() throws -> FBXProperty {
            guard position < bytes.count else {
                throw LoaderError("FBXLoader: Truncated FBX property.")
            }
            let type = bytes[position]
            position += 1
            switch type {
            case 0x43:
                let value = try readByte() & 1 == 1
                return .bool(value)
            case 0x44:
                let value = try readFloat64()
                return .double(value)
            case 0x46:
                let value = try readFloat32()
                return .double(Double(value))
            case 0x49:
                let value = try readInt32()
                return .int(Int(value))
            case 0x4C:
                let value = try readInt64()
                return .int(Int(value))
            case 0x59:
                let value = try readInt16()
                return .int(Int(value))
            case 0x52:
                let length = Int(try readUInt32())
                try require(length)
                let data = Data(bytes[position..<(position + length)])
                position += length
                return .raw(data)
            case 0x53:
                let length = Int(try readUInt32())
                try require(length)
                let value = decodeString(bytes[position..<(position + length)])
                position += length
                return .string(value)
            case 0x62, 0x63, 0x64, 0x66, 0x69, 0x6C:
                let arrayLength = Int(try readUInt32())
                let encoding = try readUInt32()
                let compressedLength = Int(try readUInt32())
                guard arrayLength >= 0 else {
                    throw LoaderError("FBXLoader: Invalid FBX array length.")
                }
                let rawData: Data
                if encoding == 0 {
                    let elementSize = elementSize(for: type)
                    let byteCount = arrayLength * elementSize
                    try require(byteCount)
                    rawData = Data(bytes[position..<(position + byteCount)])
                    position += byteCount
                } else if encoding == 1 {
                    try require(compressedLength)
                    let compressed = Data(bytes[position..<(position + compressedLength)])
                    position += compressedLength
                    do {
                        rawData = try Inflate.decompress(compressed, format: .zlib)
                    } catch {
                        throw LoaderError("FBXLoader: Unable to inflate FBX array data: \(error.localizedDescription)")
                    }
                } else {
                    throw LoaderError("FBXLoader: Unsupported FBX array encoding \(encoding).")
                }
                return try decodeArray(type: type, data: rawData, count: arrayLength)
            default:
                throw LoaderError("FBXLoader: Unknown FBX property type \(Character(UnicodeScalar(type))).")
            }
        }

        private func elementSize(for type: UInt8) -> Int {
            switch type {
            case 0x62, 0x63: return 1
            case 0x69, 0x66: return 4
            case 0x64, 0x6C: return 8
            default: return 1
            }
        }

        private func decodeArray(type: UInt8, data: Data, count: Int) throws -> FBXProperty {
            let array = [UInt8](data)
            switch type {
            case 0x62, 0x63:
                guard array.count >= count else {
                    throw LoaderError("FBXLoader: Truncated FBX boolean array.")
                }
                return .intArray((0..<count).map { Int(array[$0] & 1) })
            case 0x64:
                let needed = count * 8
                guard array.count >= needed else {
                    throw LoaderError("FBXLoader: Truncated FBX double array.")
                }
                var values: [Double] = []
                values.reserveCapacity(count)
                for index in 0..<count {
                    let raw = FBXBinaryParser.readUInt64(array, index * 8)
                    values.append(Double(bitPattern: raw))
                }
                return .doubleArray(values)
            case 0x66:
                let needed = count * 4
                guard array.count >= needed else {
                    throw LoaderError("FBXLoader: Truncated FBX float array.")
                }
                var values: [Double] = []
                values.reserveCapacity(count)
                for index in 0..<count {
                    let raw = FBXBinaryParser.readUInt32(array, index * 4)
                    values.append(Double(CGFloat(floatBits: raw)))
                }
                return .doubleArray(values)
            case 0x69:
                let needed = count * 4
                guard array.count >= needed else {
                    throw LoaderError("FBXLoader: Truncated FBX integer array.")
                }
                var values: [Int] = []
                values.reserveCapacity(count)
                for index in 0..<count {
                    let raw = FBXBinaryParser.readUInt32(array, index * 4)
                    values.append(Int(Int32(bitPattern: raw)))
                }
                return .intArray(values)
            case 0x6C:
                let needed = count * 8
                guard array.count >= needed else {
                    throw LoaderError("FBXLoader: Truncated FBX long array.")
                }
                var values: [Int] = []
                values.reserveCapacity(count)
                for index in 0..<count {
                    let raw = FBXBinaryParser.readUInt64(array, index * 8)
                    values.append(Int(Int64(bitPattern: raw)))
                }
                return .intArray(values)
            default:
                throw LoaderError("FBXLoader: Unknown FBX array type.")
            }
        }

        private mutating func require(_ count: Int) throws {
            guard count >= 0, position + count <= bytes.count else {
                throw LoaderError("FBXLoader: Unexpected end of FBX binary data.")
            }
        }

        private mutating func readByte() throws -> UInt8 {
            try require(1)
            let value = bytes[position]
            position += 1
            return value
        }

        private mutating func readInt16() throws -> Int16 {
            try require(2)
            let value = UInt16(bytes[position]) | (UInt16(bytes[position + 1]) << 8)
            position += 2
            return Int16(bitPattern: value)
        }

        private mutating func readInt32() throws -> Int32 {
            try require(4)
            let value = FBXBinaryParser.readUInt32(bytes, position)
            position += 4
            return Int32(bitPattern: value)
        }

        private mutating func readUInt32() throws -> UInt32 {
            try require(4)
            let value = FBXBinaryParser.readUInt32(bytes, position)
            position += 4
            return value
        }

        private mutating func readInt64() throws -> Int64 {
            try require(8)
            let value = FBXBinaryParser.readUInt64(bytes, position)
            position += 8
            return Int64(bitPattern: value)
        }

        private mutating func readFloat32() throws -> CGFloat {
            try require(4)
            let value = FBXBinaryParser.readUInt32(bytes, position)
            position += 4
            return CGFloat(floatBits: value)
        }

        private mutating func readFloat64() throws -> Double {
            try require(8)
            let value = FBXBinaryParser.readUInt64(bytes, position)
            position += 8
            return Double(bitPattern: value)
        }
    }

    private static func decodeString(_ slice: ArraySlice<UInt8>) -> String {
        var bytes = Array(slice)
        if let nullIndex = bytes.firstIndex(of: 0) {
            bytes = Array(bytes[..<nullIndex])
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    private static func readUInt32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    private static func readUInt64(_ bytes: [UInt8], _ offset: Int) -> UInt64 {
        var value: UInt64 = 0
        for index in 0..<8 {
            value |= UInt64(bytes[offset + index]) << UInt64(index * 8)
        }
        return value
    }
}

enum FBXTextParser {
    static func parse(_ text: String) throws -> [FBXNode] {
        let logicalLines = logicalLines(from: text)
        var stack: [(node: FBXNode, parent: FBXNode?)] = []
        var rootList: [FBXNode] = []

        func appendNode(_ node: FBXNode) {
            if let parent = stack.last?.node {
                parent.children.append(node)
            } else {
                rootList.append(node)
            }
        }

        for line in logicalLines {
            var quote = false
            var openCount = 0
            var closeCount = 0
            var firstColon: String.Index?
            var firstBrace: String.Index?
            var index = line.startIndex
            while index < line.endIndex {
                let character = line[index]
                if character == "\"" {
                    quote.toggle()
                } else if !quote {
                    if character == ":", firstColon == nil, firstBrace == nil {
                        firstColon = index
                    }
                    if character == "{" {
                        if firstBrace == nil { firstBrace = index }
                        openCount += 1
                    } else if character == "}" {
                        closeCount += 1
                    }
                }
                index = line.index(after: index)
            }

            if firstColon == nil && openCount == 0 && closeCount > 0 {
                for _ in 0..<closeCount {
                    if !stack.isEmpty { stack.removeLast() }
                }
                continue
            }
            guard let colon = firstColon else { continue }
            var name = String(line[..<colon]).trimmingCharacters(in: .whitespacesAndNewlines)
            if name.hasPrefix("\"") && name.hasSuffix("\"") && name.count >= 2 {
                name = String(name.dropFirst().dropLast())
            }
            let propsEnd = firstBrace ?? line.endIndex
            let propsText: String
            if colon < propsEnd {
                propsText = String(line[line.index(after: colon)..<propsEnd])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                propsText = ""
            }
            let properties = parseProperties(propsText)
            let node = FBXNode(name: name, properties: properties, children: [])
            appendNode(node)
            if openCount > 0 {
                stack.append((node: node, parent: stack.last?.node))
            }
            if closeCount > 0 {
                for _ in 0..<closeCount {
                    if !stack.isEmpty && openCount == 0 { stack.removeLast() }
                }
            }
        }
        if !stack.isEmpty {
            throw LoaderError("FBXLoader: Unexpected end of ASCII FBX data.")
        }
        return rootList
    }

    static func version(in text: String) -> Int? {
        guard let range = text.range(of: "FBXVersion:") else { return nil }
        let remainder = text[range.upperBound...]
        let trimmed = remainder.drop(while: { $0 == " " || $0 == "\t" })
        let digits = trimmed.prefix(while: { $0.isNumber })
        return Int(digits)
    }

    private static func logicalLines(from text: String) -> [String] {
        let rawLines = text.split(whereSeparator: { $0.isNewline }).map(String.init)
        var logical: [String] = []
        var pendingContinuation: String?
        var pendingParent: String?
        for raw in rawLines {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }
            if trimmed.hasPrefix(";") { continue }
            if let parent = pendingParent, let existing = pendingContinuation {
                let combined = existing + " " + trimmed
                if hasTrailingComma(combined) {
                    pendingContinuation = combined
                } else {
                    logical.append(parent + combined)
                    pendingContinuation = nil
                    pendingParent = nil
                }
                continue
            }
            if !trimmed.contains(":") && !trimmed.hasPrefix("{") && !trimmed.hasPrefix("}") {
                if let last = logical.last {
                    let combined = last + " " + trimmed
                    logical[logical.count - 1] = combined
                }
                continue
            }
            if hasLineContinuation(trimmed) {
                if let colon = trimmed.firstIndex(of: ":") {
                    let prefix = String(trimmed[...colon])
                    let props = String(trimmed[trimmed.index(after: colon)...])
                    pendingParent = prefix
                    pendingContinuation = props
                }
            } else {
                logical.append(trimmed)
            }
        }
        if let parent = pendingParent, let rest = pendingContinuation {
            logical.append(parent + rest)
        }
        return logical
    }

    private static func hasTrailingComma(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).hasSuffix(",")
    }

    private static func hasLineContinuation(_ line: String) -> Bool {
        var quote = false
        var braceDepth = 0
        var lastSignificant: Character?
        for character in line {
            if character == "\"" { quote.toggle() }
            if !quote {
                if character == "{" { braceDepth += 1 }
                if character == "}" { braceDepth -= 1 }
            }
            if !character.isWhitespace { lastSignificant = character }
        }
        return braceDepth == 0 && lastSignificant == ","
    }

    private static func parseProperties(_ text: String) -> [FBXProperty] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [] }
        let tokens = splitTopLevel(trimmed)
        let nonEmptyTokens = tokens.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && !$0.hasPrefix("*") }
        if nonEmptyTokens.count > 1,
            nonEmptyTokens.allSatisfy({ token in
                !token.hasPrefix("\"") && (Int(token) != nil || Double(token) != nil)
            })
        {
            if nonEmptyTokens.allSatisfy({ Int($0) != nil }) {
                return [.intArray(nonEmptyTokens.compactMap { Int($0) })]
            }
            return [.doubleArray(nonEmptyTokens.compactMap { Double($0) })]
        }
        var result: [FBXProperty] = []
        for token in nonEmptyTokens {
            if let property = parseToken(token) {
                result.append(property)
            }
        }
        return result
    }

    private static func splitTopLevel(_ text: String) -> [String] {
        var result: [String] = []
        var current = ""
        var quote = false
        for character in text {
            if character == "\"" {
                quote.toggle()
                current.append(character)
            } else if character == "," && !quote {
                result.append(current)
                current = ""
            } else {
                current.append(character)
            }
        }
        result.append(current)
        return result
    }

    private static func parseToken(_ token: String) -> FBXProperty? {
        if token.hasPrefix("\"") && token.hasSuffix("\"") && token.count >= 2 {
            var value = String(token.dropFirst().dropLast())
            value = value.replacingOccurrences(of: "\\\"", with: "\"")
            value = value.replacingOccurrences(of: "\\\\", with: "\\")
            return .string(value)
        }
        if let intValue = Int(token) {
            return .int(intValue)
        }
        if let doubleValue = Double(token) {
            return .double(doubleValue)
        }
        return .string(token)
    }
}
