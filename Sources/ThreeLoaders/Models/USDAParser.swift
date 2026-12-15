import Foundation
import ThreeMacros

/// Spec types shared by the USD parsers and composer.
public enum SpecType: Int, Sendable, Equatable, CaseIterable {
    /// An unknown spec type.
    case unknown = 0
    /// An attribute spec.
    case attribute = 1
    /// A connection spec.
    case connection = 2
    /// An expression spec.
    case expression = 3
    /// A mapper spec.
    case mapper = 4
    /// A mapper argument spec.
    case mapperArg = 5
    /// A prim spec.
    case prim = 6
    /// A pseudo-root spec.
    case pseudoRoot = 7
    /// A relationship spec.
    case relationship = 8
    /// A relationship target spec.
    case relationshipTarget = 9
    /// A variant spec.
    case variant = 10
    /// A variant set spec.
    case variantSet = 11
}

/// A parsed USDA text node.
///
/// Keys keep their insertion order. Metadata blocks from `name = value ( ... )`
/// entries are stored separately by field name.
public struct USDAObject: Sendable, Equatable {
    /// A text node value.
    public indirect enum Value: Sendable, Equatable {
        /// A scalar text value.
        case string(String)
        /// A nested text node.
        case object(USDAObject)
    }

    /// Field names in insertion order.
    public private(set) var keys: [String] = []
    /// Value metadata keyed by field name.
    public private(set) var valueMetadata: [String: USDAObject] = [:]

    private var storage: [String: Value] = [:]

    /// Creates an empty text node.
    public init() {}

    /// Returns the value for a field name.
    public subscript(key: String) -> Value? {
        storage[key]
    }

    /// Returns the string value for a field name.
    public func string(forKey key: String) -> String? {
        guard case .string(let value)? = storage[key] else { return nil }
        return value
    }

    /// Returns the nested node for a field name.
    public func object(forKey key: String) -> USDAObject? {
        guard case .object(let value)? = storage[key] else { return nil }
        return value
    }

    /// Returns the metadata node for a field name.
    public func metadata(forKey key: String) -> USDAObject? {
        valueMetadata[key]
    }

    /// Sets a string value for a field name.
    public mutating func setString(_ value: String, forKey key: String) {
        set(.string(value), forKey: key)
    }

    /// Sets a nested node for a field name.
    public mutating func setObject(_ value: USDAObject, forKey key: String) {
        set(.object(value), forKey: key)
    }

    /// Sets a metadata node for a field name.
    public mutating func setMetadata(_ value: USDAObject, forKey key: String) {
        valueMetadata[key] = value
    }

    private mutating func set(_ value: Value, forKey key: String) {
        if storage[key] == nil {
            keys.append(key)
        }
        storage[key] = value
    }
}

/// A parsed USDA attribute value.
public indirect enum USDAFieldValue: Sendable, Equatable {
    /// An undefined value.
    case undefined
    /// A null value.
    case null
    /// A string value.
    case string(String)
    /// A numeric value.
    case number(Double)
    /// A Boolean value.
    case bool(Bool)
    /// An array value.
    case array([USDAFieldValue])
    /// An object value.
    case object([String: USDAFieldValue])

    /// Returns the string value when the value is a string.
    public var stringValue: String? {
        guard case .string(let value) = self else { return nil }
        return value
    }

    /// Returns the numeric value when the value is a number.
    public var numberValue: Double? {
        guard case .number(let value) = self else { return nil }
        return value
    }

    /// Returns the array elements when the value is an array.
    public var arrayValue: [USDAFieldValue]? {
        guard case .array(let value) = self else { return nil }
        return value
    }
}

/// Time samples for an attribute spec.
@ThreeMemberwiseInit
public struct USDATimeSamples: Sendable, Equatable {
    /// Sample times in ascending order.
    @ThreeInit(default: [])
    public var times: [Double]
    /// Sample values in the same order as the times.
    @ThreeInit(default: [])
    public var values: [USDAFieldValue]
}

/// Fields of a USD spec.
public struct USDASpecFields: Sendable, Equatable {
    /// The prim type name.
    public var typeName: String?
    /// The layer up axis.
    public var upAxis: String?
    /// The layer default prim name.
    public var defaultPrim: String?
    /// The layer meters per unit scale.
    public var metersPerUnit: Double?
    /// The layer frames per second.
    public var framesPerSecond: Double?
    /// The layer time codes per second.
    public var timeCodesPerSecond: Double?
    /// The child prim names in authored order.
    public var primChildren: [String]?
    /// The authored reference values.
    public var references: [String]?
    /// The authored payload value.
    public var payload: String?
    /// The selected variants keyed by variant set name.
    public var variantSelection: [String: String]?
    /// The transform op order list.
    public var xformOpOrder: [String]?
    /// The relationship target paths.
    public var targetPaths: [String]?
    /// The relationship material binding strength.
    public var bindMaterialAs: String?
    /// The attribute connection paths.
    public var connectionPaths: [String]?
    /// The attribute time samples.
    public var timeSamples: USDATimeSamples?
    /// The default attribute value.
    public var `default`: USDAFieldValue?
    /// The inferred element size for skinning primvars.
    public var elementSize: Int?

    /// Creates empty spec fields.
    public init() {}
}

/// A single USD spec.
@ThreeMemberwiseInit
public struct USDASpec: Sendable, Equatable {
    /// The spec type.
    public var specType: SpecType
    /// The spec fields.
    @ThreeInit(default: USDASpecFields())
    public var fields: USDASpecFields
}

/// Parsed USDA spec data keyed by prim path.
@ThreeMemberwiseInit
public struct USDAParsedData: Sendable, Equatable {
    /// Specs keyed by absolute prim or property path.
    @ThreeInit(default: [:])
    public var specsByPath: [String: USDASpec]
}

/// Parses ASCII USDA text into text trees and spec data.
///
/// ```js
/// const parser = new USDAParser();
/// const data = parser.parseData( text );
/// ```
///
/// ```swift
/// let parser = USDAParser()
/// let data = parser.parseData(text)
/// ```
public struct USDAParser: Sendable {
    private enum NodePathSegment {
        case value(String)
        case metadata(String)
    }

    /// Creates a parser.
    public init() {}

    /// Parses USDA text into a nested text tree.
    ///
    /// The parser strips comments, joins multiline arrays, and keeps value
    /// metadata blocks separate from the field values.
    ///
    /// ```js
    /// const root = parser.parseText( text );
    /// ```
    ///
    /// ```swift
    /// let root = parser.parseText(text)
    /// ```
    public func parseText(_ text: String) -> USDAObject {
        let preprocessed = preprocess(text)
        let root = USDAObject()
        var result = root
        let lines = preprocessed.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)

        var string: String?
        var currentPath: [NodePathSegment] = []
        var stack: [[NodePathSegment]] = [[]]

        for line in lines {
            if line.contains("=") {
                guard let equationIndex = Self.findAssignmentOperator(line) else {
                    string = Self.jsTrim(line)
                    continue
                }

                let lhs = Self.jsTrim(String(line[..<equationIndex]))
                let rhs = Self.jsTrim(String(line[line.index(after: equationIndex)...]))

                if rhs.hasSuffix("{") {
                    let group = USDAObject()
                    Self.mutateNode(at: currentPath, in: &result) { node in
                        node.setObject(group, forKey: lhs)
                    }
                    let nextPath = currentPath + [.value(lhs)]
                    stack.append(nextPath)
                    currentPath = nextPath
                } else if rhs.hasSuffix("(") {
                    let values = Self.jsTrim(String(rhs.dropLast()))
                    Self.mutateNode(at: currentPath, in: &result) { node in
                        node.setString(values, forKey: lhs)
                        node.setMetadata(USDAObject(), forKey: lhs)
                    }
                    let nextPath = currentPath + [.metadata(lhs)]
                    stack.append(nextPath)
                    currentPath = nextPath
                } else {
                    Self.mutateNode(at: currentPath, in: &result) { node in
                        node.setString(rhs, forKey: lhs)
                    }
                }
            } else if line.contains(":") {
                guard let colonIndex = line.firstIndex(of: ":") else { continue }
                let key = Self.jsTrim(String(line[..<colonIndex]))
                let value = Self.jsTrim(String(line[line.index(after: colonIndex)...]))

                if Self.isDictionaryNumberKey(key) {
                    Self.mutateNode(at: currentPath, in: &result) { node in
                        node.setString(value, forKey: key)
                    }
                }
            } else if line.hasSuffix("{") {
                let candidate = Self.jsTrim(String(line.dropLast()))
                if !candidate.isEmpty {
                    string = candidate
                }

                let key = string ?? "null"
                let existing =
                    Self.object(
                        at: currentPath + [.value(key)],
                        in: result,
                    ) ?? USDAObject()
                Self.mutateNode(at: currentPath, in: &result) { node in
                    node.setObject(existing, forKey: key)
                }
                let nextPath = currentPath + [.value(key)]
                stack.append(nextPath)
                currentPath = nextPath
            } else if line.hasSuffix("}") {
                if !stack.isEmpty {
                    stack.removeLast()
                }
                if stack.isEmpty {
                    continue
                }
                currentPath = stack[stack.count - 1]
            } else if line.hasSuffix("(") {
                let meta = USDAObject()
                let prefix: String
                if let parenthesisIndex = line.firstIndex(of: "(") {
                    prefix = String(line[..<parenthesisIndex])
                } else {
                    prefix = ""
                }
                let candidate = Self.jsTrim(prefix)
                if !candidate.isEmpty {
                    string = candidate
                }

                let key = string ?? "null"
                Self.mutateNode(at: currentPath, in: &result) { node in
                    node.setObject(meta, forKey: key)
                }
                let nextPath = currentPath + [.value(key)]
                stack.append(nextPath)
                currentPath = nextPath
            } else if line.hasSuffix(")") {
                if !stack.isEmpty {
                    stack.removeLast()
                }
                if let last = stack.last {
                    currentPath = last
                }
            } else if !Self.jsTrim(line).isEmpty {
                string = Self.jsTrim(line)
            }
        }

        return result
    }

    /// Parses USDA text and returns spec data keyed by prim path.
    ///
    /// ```js
    /// const data = parser.parseData( text );
    /// ```
    ///
    /// ```swift
    /// let data = parser.parseData(text)
    /// ```
    public func parseData(_ text: String) -> USDAParsedData {
        let root = parseText(text)
        var specsByPath: [String: USDASpec] = [:]

        var rootFields = USDASpecFields()
        if let header = root.object(forKey: "#usda 1.0") {
            if let upAxis = header.string(forKey: "upAxis"), !upAxis.isEmpty {
                rootFields.upAxis = upAxis.replacingOccurrences(of: "\"", with: "")
            }
            if let defaultPrim = header.string(forKey: "defaultPrim"), !defaultPrim.isEmpty {
                rootFields.defaultPrim = defaultPrim.replacingOccurrences(of: "\"", with: "")
            }
            if let value = header["metersPerUnit"] {
                rootFields.metersPerUnit = Self.jsParseFloat(Self.jsString(value))
            }
            if let value = header["framesPerSecond"] {
                rootFields.framesPerSecond = Self.jsParseFloat(Self.jsString(value))
            }
            if let value = header["timeCodesPerSecond"] {
                rootFields.timeCodesPerSecond = Self.jsParseFloat(Self.jsString(value))
            }
        }

        specsByPath["/"] = USDASpec(specType: .prim, fields: rootFields)

        let defRegex = try? NSRegularExpression(
            pattern: #"^def\s+(?:([A-Za-z0-9_]+)\s+)?"?([^"]+)"?$"#
        )
        let variantRegex = try? NSRegularExpression(
            pattern: #"^string\s+([A-Za-z0-9_]+)$"#
        )
        let attrRegex = try? NSRegularExpression(
            pattern: #"^(?:uniform\s+)?([A-Za-z0-9_]+(?:\[\])?)\s+(.+)$"#
        )

        walkTree(
            data: root,
            parentPath: "/",
            specsByPath: &specsByPath,
            defRegex: defRegex,
            variantRegex: variantRegex,
            attrRegex: attrRegex,
        )
        inferSkelElementSize(specsByPath: &specsByPath)

        return USDAParsedData(specsByPath: specsByPath)
    }

    // MARK: - Preprocessing

    private func preprocess(_ text: String) -> String {
        var result = Self.stripBlockComments(text)
        result = Self.collapseTripleQuotedStrings(result)

        let lines = result.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        var processed: [String] = []

        var inMultilineValue = false
        var bracketDepth = 0
        var parenDepth = 0
        var accumulated = ""

        for rawLine in lines {
            let line = Self.stripInlineComment(rawLine)
            let trimmed = Self.jsTrim(line)

            if inMultilineValue {
                accumulated += " " + trimmed

                for character in trimmed {
                    if character == "[" {
                        bracketDepth += 1
                    } else if character == "]" {
                        bracketDepth -= 1
                    } else if character == "(" && bracketDepth > 0 {
                        parenDepth += 1
                    } else if character == ")" && bracketDepth > 0 {
                        parenDepth -= 1
                    }
                }

                if bracketDepth == 0 && parenDepth == 0 {
                    processed.append(accumulated)
                    accumulated = ""
                    inMultilineValue = false
                }
            } else {
                if trimmed.contains("="), let equationIndex = Self.findAssignmentOperator(trimmed) {
                    let rhs = Self.jsTrim(String(trimmed[trimmed.index(after: equationIndex)...]))
                    var openBrackets = 0
                    var closeBrackets = 0

                    for character in rhs {
                        if character == "[" {
                            openBrackets += 1
                        } else if character == "]" {
                            closeBrackets += 1
                        }
                    }

                    if openBrackets > closeBrackets {
                        inMultilineValue = true
                        bracketDepth = openBrackets - closeBrackets
                        parenDepth = 0
                        accumulated = trimmed
                        continue
                    }
                }

                processed.append(trimmed)
            }
        }

        return processed.joined(separator: "\n")
    }

    private static func stripBlockComments(_ text: String) -> String {
        let characters = Array(text)
        var result = ""
        var index = 0

        while index < characters.count {
            if characters[index] == "/",
                index + 1 < characters.count,
                characters[index + 1] == "*"
            {
                var search = index + 2
                var found = false

                while search + 1 < characters.count {
                    if characters[search] == "*", characters[search + 1] == "/" {
                        index = search + 2
                        found = true
                        break
                    }
                    search += 1
                }

                if !found {
                    index = characters.count
                }
            } else if characters[index] == "\"" || characters[index] == "'" {
                let quote = characters[index]
                let isTriple =
                    index + 2 < characters.count
                    && characters[index + 1] == quote
                    && characters[index + 2] == quote
                let end: Int

                if isTriple {
                    var search = index + 3
                    var foundEnd: Int?

                    while search + 2 < characters.count {
                        if characters[search] == quote,
                            characters[search + 1] == quote,
                            characters[search + 2] == quote
                        {
                            foundEnd = search + 3
                            break
                        }
                        search += 1
                    }

                    end = foundEnd ?? characters.count
                } else {
                    var cursor = index + 1
                    var stringEnd = characters.count

                    while cursor < characters.count {
                        let character = characters[cursor]
                        if character == "\\" {
                            cursor += 2
                            continue
                        }
                        if character == quote {
                            stringEnd = cursor + 1
                            break
                        }
                        if character == "\n" {
                            stringEnd = cursor
                            break
                        }
                        cursor += 1
                    }

                    end = stringEnd
                }

                if end > index {
                    result.append(contentsOf: characters[index..<end])
                }
                index = end
            } else {
                result.append(characters[index])
                index += 1
            }
        }

        return result
    }

    private static func collapseTripleQuotedStrings(_ text: String) -> String {
        let characters = Array(text)
        var result = ""
        var index = 0

        while index < characters.count {
            let character = characters[index]
            let hasTriple =
                index + 2 < characters.count
                && ((character == "'" && characters[index + 1] == "'" && characters[index + 2] == "'")
                    || (character == "\"" && characters[index + 1] == "\"" && characters[index + 2] == "\""))

            if hasTriple {
                let quote = String(repeating: String(character), count: 3)
                result += quote

                var search = index + 3
                var endIndex: Int?

                while search + 2 < characters.count {
                    if characters[search] == character,
                        characters[search + 1] == character,
                        characters[search + 2] == character
                    {
                        endIndex = search
                        break
                    }
                    search += 1
                }

                let contentEnd = endIndex ?? characters.count
                let content = String(characters[(index + 3)..<contentEnd])
                    .replacingOccurrences(of: "\r", with: "")
                    .replacingOccurrences(of: "\n", with: "\\n")
                result += content

                guard let endIndex else { break }

                result += quote
                index = endIndex + 3
            } else {
                result.append(character)
                index += 1
            }
        }

        return result
    }

    private static func stripInlineComment(_ line: String) -> String {
        if jsTrim(line).hasPrefix("#usda") {
            return line
        }

        var inString = false
        var stringCharacter: Character?
        var escaped = false
        var index = line.startIndex

        while index < line.endIndex {
            let character = line[index]

            if escaped {
                escaped = false
                index = line.index(after: index)
                continue
            }

            if character == "\\" {
                escaped = true
                index = line.index(after: index)
                continue
            }

            if !inString && (character == "\"" || character == "'") {
                inString = true
                stringCharacter = character
            } else if inString, let activeString = stringCharacter, character == activeString {
                inString = false
                stringCharacter = nil
            } else if !inString && character == "#" {
                return jsTrimEnd(String(line[..<index]))
            }

            index = line.index(after: index)
        }

        return line
    }

    private static func findAssignmentOperator(_ line: String) -> String.Index? {
        var inString = false
        var stringCharacter: Character?
        var escaped = false
        var index = line.startIndex

        while index < line.endIndex {
            let character = line[index]

            if escaped {
                escaped = false
                index = line.index(after: index)
                continue
            }

            if character == "\\" {
                escaped = true
                index = line.index(after: index)
                continue
            }

            if !inString && (character == "\"" || character == "'") {
                inString = true
                stringCharacter = character
            } else if inString, let activeString = stringCharacter, character == activeString {
                inString = false
                stringCharacter = nil
            } else if !inString && character == "=" {
                return index
            }

            index = line.index(after: index)
        }

        return nil
    }

    // MARK: - Spec extraction

    private func walkTree(
        data: USDAObject,
        parentPath: String,
        specsByPath: inout [String: USDASpec],
        defRegex: NSRegularExpression?,
        variantRegex: NSRegularExpression?,
        attrRegex: NSRegularExpression?,
    ) {
        var primChildren: [String] = []

        for key in data.keys {
            if key == "#usda 1.0" {
                continue
            }
            if key == "variants" {
                continue
            }

            guard let definition = Self.definitionMatch(key, regex: defRegex) else {
                continue
            }

            let typeName = definition.typeName
            let name = definition.name
            let path = parentPath == "/" ? "/" + name : parentPath + "/" + name

            primChildren.append(name)

            var primFields = USDASpecFields()
            primFields.typeName = typeName

            if let primData = data.object(forKey: key) {
                extractPrimData(
                    data: primData,
                    path: path,
                    primFields: &primFields,
                    specsByPath: &specsByPath,
                    variantRegex: variantRegex,
                    attrRegex: attrRegex,
                )
                specsByPath[path] = USDASpec(specType: .prim, fields: primFields)

                walkTree(
                    data: primData,
                    parentPath: path,
                    specsByPath: &specsByPath,
                    defRegex: defRegex,
                    variantRegex: variantRegex,
                    attrRegex: attrRegex,
                )
            } else {
                specsByPath[path] = USDASpec(specType: .prim, fields: primFields)
            }
        }

        if !primChildren.isEmpty, specsByPath[parentPath] != nil {
            specsByPath[parentPath]!.fields.primChildren = primChildren
        }
    }

    private func inferSkelElementSize(specsByPath: inout [String: USDASpec]) {
        for path in Array(specsByPath.keys) {
            guard let spec = specsByPath[path] else { continue }
            if spec.specType != .prim || spec.fields.typeName != "Mesh" {
                continue
            }

            guard let pointsSpec = specsByPath[path + ".points"],
                let pointsDefault = pointsSpec.fields.default,
                Self.jsTruthy(pointsDefault),
                let pointsLength = Self.jsLength(of: pointsDefault)
            else {
                continue
            }

            let numVertices = Double(pointsLength) / 3.0
            if numVertices == 0 {
                continue
            }

            inferElementSize(
                attrPath: path + ".primvars:skel:jointIndices",
                numVertices: numVertices,
                specsByPath: &specsByPath,
            )
            inferElementSize(
                attrPath: path + ".primvars:skel:jointWeights",
                numVertices: numVertices,
                specsByPath: &specsByPath,
            )
        }
    }

    private func inferElementSize(
        attrPath: String,
        numVertices: Double,
        specsByPath: inout [String: USDASpec],
    ) {
        guard var attrSpec = specsByPath[attrPath] else { return }
        if attrSpec.fields.elementSize != nil {
            return
        }
        guard let defaultValue = attrSpec.fields.default, Self.jsTruthy(defaultValue) else {
            return
        }
        guard let length = Self.jsLength(of: defaultValue), length > 0 else {
            return
        }

        let remainder = Double(length).truncatingRemainder(dividingBy: numVertices)
        if remainder == 0 {
            attrSpec.fields.elementSize = Int(Double(length) / numVertices)
            specsByPath[attrPath] = attrSpec
        }
    }

    private func extractPrimData(
        data: USDAObject,
        path: String,
        primFields: inout USDASpecFields,
        specsByPath: inout [String: USDASpec],
        variantRegex: NSRegularExpression?,
        attrRegex: NSRegularExpression?,
    ) {
        for key in data.keys {
            if key.hasPrefix("def ") {
                continue
            }

            if key == "prepend references" {
                if let value = data[key] {
                    primFields.references = [Self.jsString(value)]
                }
                continue
            }

            if key == "payload" {
                if let value = data[key] {
                    primFields.payload = Self.jsString(value)
                }
                continue
            }

            if key == "variants" {
                var variantSelection: [String: String] = [:]
                if let variants = data.object(forKey: key) {
                    for variantKey in variants.keys {
                        guard let groups = Self.regexGroups(variantRegex, in: variantKey),
                            let variantSetName = groups[1],
                            let value = variants[variantKey]
                        else {
                            continue
                        }
                        variantSelection[variantSetName] = Self.jsString(value)
                            .replacingOccurrences(of: "\"", with: "")
                    }
                }
                if !variantSelection.isEmpty {
                    primFields.variantSelection = variantSelection
                }
                continue
            }

            if key.hasPrefix("rel ") {
                let relationshipName = String(key.dropFirst(4))
                let relationshipPath = path + "." + relationshipName
                let value = data[key].map(Self.jsString) ?? "undefined"
                let target =
                    value
                    .replacingOccurrences(of: "<", with: "")
                    .replacingOccurrences(of: ">", with: "")
                var fields = USDASpecFields()
                fields.targetPaths = [target]

                if let metadata = data.metadata(forKey: key),
                    let bindMaterialAs = metadata["bindMaterialAs"]
                {
                    fields.bindMaterialAs = Self.parseString(
                        Self.jsTrim(Self.jsString(bindMaterialAs))
                    )
                }

                specsByPath[relationshipPath] = USDASpec(specType: .relationship, fields: fields)
                continue
            }

            if key.contains("xformOpOrder") {
                let value = data[key].map(Self.jsString) ?? "undefined"
                let cleaned =
                    value
                    .replacingOccurrences(of: "[", with: "")
                    .replacingOccurrences(of: "]", with: "")
                let operations = Self.jsSplit(cleaned, separator: ",").map { item in
                    Self.jsTrim(item).replacingOccurrences(of: "\"", with: "")
                }
                primFields.xformOpOrder = operations
                continue
            }

            guard let groups = Self.regexGroups(attrRegex, in: key),
                let valueType = groups[1],
                let attrName = groups[2]
            else {
                continue
            }

            let rawValue = data[key]

            if attrName.hasSuffix(".connect") {
                let baseAttrName = String(attrName.dropLast(8))
                let attrPath = path + "." + baseAttrName
                var connectionPath = Self.jsTrim(rawValue.map(Self.jsString) ?? "undefined")
                if connectionPath.hasPrefix("<") {
                    connectionPath.removeFirst()
                }
                if connectionPath.hasSuffix(">") {
                    connectionPath.removeLast()
                }

                if specsByPath[attrPath] == nil {
                    var fields = USDASpecFields()
                    fields.typeName = valueType
                    specsByPath[attrPath] = USDASpec(specType: .attribute, fields: fields)
                }

                specsByPath[attrPath]!.fields.connectionPaths = [connectionPath]
                continue
            }

            if attrName.hasSuffix(".timeSamples"), let rawObject = data.object(forKey: key) {
                let baseAttrName = String(attrName.dropLast(12))
                let attrPath = path + "." + baseAttrName
                var samples: [(time: Double, value: USDAFieldValue, order: Int)] = []
                var order = 0

                for frameKey in rawObject.keys {
                    let frame = Self.jsParseFloat(frameKey)
                    if frame.isNaN {
                        continue
                    }

                    let parsedValue =
                        Self.parseAttributeValue(
                            valueType: valueType,
                            rawValue: rawObject[frameKey],
                        ) ?? .undefined
                    samples.append((time: frame, value: parsedValue, order: order))
                    order += 1
                }

                samples.sort { first, second in
                    if first.time == second.time {
                        return first.order < second.order
                    }
                    return first.time < second.time
                }

                var fields = USDASpecFields()
                fields.timeSamples = USDATimeSamples(
                    times: samples.map { $0.time },
                    values: samples.map { $0.value },
                )
                fields.typeName = valueType
                specsByPath[attrPath] = USDASpec(specType: .attribute, fields: fields)
            } else {
                let parsedValue = Self.parseAttributeValue(valueType: valueType, rawValue: rawValue)
                let attrPath = path + "." + attrName

                if specsByPath[attrPath] != nil {
                    specsByPath[attrPath]!.fields.default = parsedValue
                    specsByPath[attrPath]!.fields.typeName = valueType
                } else {
                    var fields = USDASpecFields()
                    fields.default = parsedValue
                    fields.typeName = valueType
                    specsByPath[attrPath] = USDASpec(specType: .attribute, fields: fields)
                }
            }
        }
    }

    // MARK: - Attribute parsing

    private static func parseAttributeValue(
        valueType: String,
        rawValue: USDAObject.Value?,
    ) -> USDAFieldValue? {
        guard let rawValue else { return nil }

        let text = jsTrim(jsString(rawValue))

        if valueType.hasSuffix("[]") {
            var result: USDAFieldValue

            let cleaned =
                text
                .replacingOccurrences(of: "(", with: "[")
                .replacingOccurrences(of: ")", with: "]")
            let trimmedCleaned = cleaned.hasSuffix(",") ? String(cleaned.dropLast()) : cleaned

            if let parsed = try? USDAJSONParser.parse(trimmedCleaned) {
                if case .array(let items) = parsed,
                    let firstItem = items.first,
                    case .array = firstItem
                {
                    result = .array(
                        items.flatMap { item -> [USDAFieldValue] in
                            if case .array(let inner) = item {
                                return inner
                            }
                            return [item]
                        }
                    )
                } else {
                    result = parsed
                }
            } else {
                let withoutBrackets =
                    text
                    .replacingOccurrences(of: "[", with: "")
                    .replacingOccurrences(of: "]", with: "")
                let items = jsSplit(withoutBrackets, separator: ",").map { item -> USDAFieldValue in
                    let trimmed = jsTrim(item)
                    let number = jsParseFloat(trimmed)
                    if number.isNaN {
                        return .string(trimmed.replacingOccurrences(of: "\"", with: ""))
                    }
                    return .number(number)
                }
                result = .array(items)
            }

            if valueType.hasPrefix("quat"), case .array(let items) = result {
                result = .array(reorderQuaternionArray(items))
            }

            return result
        }

        if valueType.contains("3") || valueType.contains("2") || valueType.contains("4") {
            let cleaned =
                text
                .replacingOccurrences(of: "(", with: "")
                .replacingOccurrences(of: ")", with: "")
            let values = jsSplit(cleaned, separator: ",").map { item in
                USDAFieldValue.number(jsParseFloat(jsTrim(item)))
            }
            return .array(values)
        }

        if valueType.hasPrefix("quat") {
            let cleaned =
                text
                .replacingOccurrences(of: "(", with: "")
                .replacingOccurrences(of: ")", with: "")
            let values = jsSplit(cleaned, separator: ",").map { item in
                USDAFieldValue.number(jsParseFloat(jsTrim(item)))
            }
            func value(at index: Int) -> USDAFieldValue {
                index < values.count ? values[index] : .undefined
            }
            return .array([value(at: 1), value(at: 2), value(at: 3), value(at: 0)])
        }

        if valueType.contains("matrix") {
            let cleaned =
                text
                .replacingOccurrences(of: "(", with: "")
                .replacingOccurrences(of: ")", with: "")
            let values = jsSplit(cleaned, separator: ",").map { item in
                USDAFieldValue.number(jsParseFloat(jsTrim(item)))
            }
            return .array(values)
        }

        if valueType == "float" || valueType == "double" || valueType == "int" {
            return .number(jsParseFloat(text))
        }

        if valueType == "string" || valueType == "token" {
            return .string(parseString(text))
        }

        if valueType == "asset" {
            return .string(
                text
                    .replacingOccurrences(of: "@", with: "")
                    .replacingOccurrences(of: "\"", with: "")
            )
        }

        return .string(parseString(text))
    }

    private static func reorderQuaternionArray(_ values: [USDAFieldValue]) -> [USDAFieldValue] {
        var result = values
        var index = 0

        while index < result.count {
            let w = result[index]
            while result.count < index + 4 {
                result.append(.undefined)
            }
            let x = result[index + 1]
            let y = result[index + 2]
            let z = result[index + 3]
            result[index] = x
            result[index + 1] = y
            result[index + 2] = z
            result[index + 3] = w
            index += 4
        }

        return result
    }

    private static func parseString(_ string: String) -> String {
        var value = string
        if (value.hasPrefix("\"") && value.hasSuffix("\""))
            || (value.hasPrefix("'") && value.hasSuffix("'"))
        {
            let characters = Array(value)
            if characters.count >= 2 {
                value = String(characters[1..<(characters.count - 1)])
            } else {
                value = ""
            }
        }

        let characters = Array(value)
        var result = ""
        var index = 0

        while index < characters.count {
            if characters[index] == "\\", index + 1 < characters.count {
                let next = characters[index + 1]
                switch next {
                case "n":
                    result += "\n"
                case "t":
                    result += "\t"
                case "r":
                    result += "\r"
                case "\\":
                    result += "\\"
                case "\"":
                    result += "\""
                case "'":
                    result += "'"
                default:
                    result += String(next)
                }
                index += 2
            } else {
                result.append(characters[index])
                index += 1
            }
        }

        return result
    }

    // MARK: - Lookup helpers

    private static func definitionMatch(
        _ key: String,
        regex: NSRegularExpression?,
    ) -> (typeName: String, name: String)? {
        guard let groups = regexGroups(regex, in: key),
            groups.count >= 3,
            let name = groups[2]
        else {
            return nil
        }
        return (groups[1] ?? "", name)
    }

    private static func regexGroups(
        _ regex: NSRegularExpression?,
        in string: String,
    ) -> [String?]? {
        guard let regex else { return nil }
        let nsString = string as NSString
        let range = NSRange(location: 0, length: nsString.length)
        guard let match = regex.firstMatch(in: string, options: [], range: range),
            match.range == range
        else {
            return nil
        }

        return (0..<match.numberOfRanges).map { index in
            let groupRange = match.range(at: index)
            return groupRange.location == NSNotFound ? nil : nsString.substring(with: groupRange)
        }
    }

    private static func isDictionaryNumberKey(_ key: String) -> Bool {
        let characters = Array(key)
        guard !characters.isEmpty else { return false }

        var index = 0
        if characters[0] == "-" {
            index = 1
            guard characters.count > 1 else { return false }
        }

        while index < characters.count {
            let character = characters[index]
            if character != ".", !isASCIIDigit(character) {
                return false
            }
            index += 1
        }

        return true
    }

    private static func jsTruthy(_ value: USDAFieldValue) -> Bool {
        switch value {
        case .undefined, .null:
            return false
        case .bool(let flag):
            return flag
        case .number(let number):
            return number != 0 && !number.isNaN
        case .string(let string):
            return !string.isEmpty
        case .array, .object:
            return true
        }
    }

    private static func jsLength(of value: USDAFieldValue) -> Int? {
        switch value {
        case .array(let items):
            return items.count
        case .string(let string):
            return string.utf16.count
        default:
            return nil
        }
    }

    private static func jsString(_ value: USDAObject.Value) -> String {
        switch value {
        case .string(let string):
            return string
        case .object:
            return "[object Object]"
        }
    }

    // MARK: - Text helpers

    private static func isASCIIDigit(_ character: Character) -> Bool {
        guard character.unicodeScalars.count == 1,
            let scalar = character.unicodeScalars.first
        else {
            return false
        }
        return scalar.value >= 48 && scalar.value <= 57
    }

    private static func isJSWhitespace(_ character: Character) -> Bool {
        character.isWhitespace || character == "\u{FEFF}"
    }

    private static func jsTrim(_ string: String) -> String {
        let characters = Array(string)
        var start = 0
        var end = characters.count

        while start < end, isJSWhitespace(characters[start]) {
            start += 1
        }
        while end > start, isJSWhitespace(characters[end - 1]) {
            end -= 1
        }

        return String(characters[start..<end])
    }

    private static func jsTrimEnd(_ string: String) -> String {
        let characters = Array(string)
        var end = characters.count

        while end > 0, isJSWhitespace(characters[end - 1]) {
            end -= 1
        }

        return String(characters[0..<end])
    }

    private static func jsSplit(_ string: String, separator: Character) -> [String] {
        string.split(separator: separator, omittingEmptySubsequences: false).map(String.init)
    }

    private static func jsParseFloat(_ string: String) -> Double {
        let characters = Array(string)
        var index = 0

        while index < characters.count, isJSWhitespace(characters[index]) {
            index += 1
        }

        let start = index
        var negative = false

        if index < characters.count, characters[index] == "+" || characters[index] == "-" {
            negative = characters[index] == "-"
            index += 1
        }

        let infinity = Array("Infinity")
        if index + infinity.count <= characters.count,
            Array(characters[index..<(index + infinity.count)]) == infinity
        {
            return negative ? -.infinity : .infinity
        }

        var digits = 0
        while index < characters.count, isASCIIDigit(characters[index]) {
            index += 1
            digits += 1
        }

        if index < characters.count, characters[index] == "." {
            index += 1
            while index < characters.count, isASCIIDigit(characters[index]) {
                index += 1
                digits += 1
            }
        }

        if digits == 0 {
            return .nan
        }

        if index < characters.count, characters[index] == "e" || characters[index] == "E" {
            var exponentIndex = index + 1
            if exponentIndex < characters.count,
                characters[exponentIndex] == "+" || characters[exponentIndex] == "-"
            {
                exponentIndex += 1
            }
            var exponentDigits = 0
            while exponentIndex < characters.count, isASCIIDigit(characters[exponentIndex]) {
                exponentIndex += 1
                exponentDigits += 1
            }
            if exponentDigits > 0 {
                index = exponentIndex
            }
        }

        let substring = String(characters[start..<index])
        if let value = Double(substring) {
            return value
        }
        return .nan
    }

    private static func mutateNode(
        at path: [NodePathSegment],
        in root: inout USDAObject,
        _ body: (inout USDAObject) -> Void,
    ) {
        if path.isEmpty {
            body(&root)
            return
        }

        let head = path[0]
        let tail = Array(path.dropFirst())

        switch head {
        case .value(let key):
            var child = root.object(forKey: key) ?? USDAObject()
            mutateNode(at: tail, in: &child, body)
            root.setObject(child, forKey: key)
        case .metadata(let key):
            var child = root.metadata(forKey: key) ?? USDAObject()
            mutateNode(at: tail, in: &child, body)
            root.setMetadata(child, forKey: key)
        }
    }

    private static func object(
        at path: [NodePathSegment],
        in root: USDAObject,
    ) -> USDAObject? {
        if path.isEmpty {
            return root
        }

        let head = path[0]
        let tail = Array(path.dropFirst())

        switch head {
        case .value(let key):
            guard let child = root.object(forKey: key) else { return nil }
            return object(at: tail, in: child)
        case .metadata(let key):
            guard let child = root.metadata(forKey: key) else { return nil }
            return object(at: tail, in: child)
        }
    }
}

private enum USDAJSONError: Error {
    case invalid
}

private struct USDAJSONParser {
    private let characters: [Character]
    private var index = 0

    static func parse(_ text: String) throws -> USDAFieldValue {
        var parser = USDAJSONParser(text)
        parser.skipWhitespace()
        let value = try parser.parseValue()
        parser.skipWhitespace()
        guard parser.index == parser.characters.count else {
            throw USDAJSONError.invalid
        }
        return value
    }

    private init(_ text: String) {
        characters = Array(text)
    }

    private mutating func skipWhitespace() {
        while index < characters.count {
            let character = characters[index]
            if character == " " || character == "\t" || character == "\n" || character == "\r" {
                index += 1
            } else {
                break
            }
        }
    }

    private mutating func parseValue() throws -> USDAFieldValue {
        guard index < characters.count else {
            throw USDAJSONError.invalid
        }

        switch characters[index] {
        case "[":
            return try parseArray()
        case "{":
            return try parseObject()
        case "\"":
            return .string(try parseString())
        case "t":
            try parseLiteral("true")
            return .bool(true)
        case "f":
            try parseLiteral("false")
            return .bool(false)
        case "n":
            try parseLiteral("null")
            return .null
        default:
            return .number(try parseNumber())
        }
    }

    private mutating func parseLiteral(_ literal: String) throws {
        let expected = Array(literal)
        guard index + expected.count <= characters.count else {
            throw USDAJSONError.invalid
        }
        for offset in 0..<expected.count where characters[index + offset] != expected[offset] {
            throw USDAJSONError.invalid
        }
        index += expected.count
    }

    private mutating func parseArray() throws -> USDAFieldValue {
        index += 1
        skipWhitespace()
        var items: [USDAFieldValue] = []

        if index < characters.count, characters[index] == "]" {
            index += 1
            return .array(items)
        }

        while true {
            items.append(try parseValue())
            skipWhitespace()
            guard index < characters.count else {
                throw USDAJSONError.invalid
            }
            if characters[index] == "," {
                index += 1
                skipWhitespace()
            } else if characters[index] == "]" {
                index += 1
                return .array(items)
            } else {
                throw USDAJSONError.invalid
            }
        }
    }

    private mutating func parseObject() throws -> USDAFieldValue {
        index += 1
        skipWhitespace()
        var object: [String: USDAFieldValue] = [:]

        if index < characters.count, characters[index] == "}" {
            index += 1
            return .object(object)
        }

        while true {
            skipWhitespace()
            guard index < characters.count, characters[index] == "\"" else {
                throw USDAJSONError.invalid
            }
            let key = try parseString()
            skipWhitespace()
            guard index < characters.count, characters[index] == ":" else {
                throw USDAJSONError.invalid
            }
            index += 1
            skipWhitespace()
            object[key] = try parseValue()
            skipWhitespace()
            guard index < characters.count else {
                throw USDAJSONError.invalid
            }
            if characters[index] == "," {
                index += 1
            } else if characters[index] == "}" {
                index += 1
                return .object(object)
            } else {
                throw USDAJSONError.invalid
            }
        }
    }

    private mutating func parseString() throws -> String {
        index += 1
        var result = ""

        while index < characters.count {
            let character = characters[index]

            if character == "\"" {
                index += 1
                return result
            }

            if character == "\\" {
                index += 1
                guard index < characters.count else {
                    throw USDAJSONError.invalid
                }
                let escape = characters[index]
                index += 1

                switch escape {
                case "\"":
                    result.append("\"")
                case "\\":
                    result.append("\\")
                case "/":
                    result.append("/")
                case "b":
                    result.append("\u{08}")
                case "f":
                    result.append("\u{0C}")
                case "n":
                    result.append("\n")
                case "r":
                    result.append("\r")
                case "t":
                    result.append("\t")
                case "u":
                    let codeUnit = try parseHexCodeUnit()
                    if (0xD800...0xDBFF).contains(codeUnit),
                        index + 1 < characters.count,
                        characters[index] == "\\",
                        characters[index + 1] == "u"
                    {
                        let savedIndex = index
                        index += 2
                        let low = try parseHexCodeUnit()
                        if (0xDC00...0xDFFF).contains(low) {
                            let combined =
                                0x10000
                                + (UInt32(codeUnit - 0xD800) << 10)
                                + UInt32(low - 0xDC00)
                            if let scalar = UnicodeScalar(combined) {
                                result.unicodeScalars.append(scalar)
                            }
                        } else {
                            index = savedIndex
                            if let scalar = UnicodeScalar(codeUnit) {
                                result.unicodeScalars.append(scalar)
                            }
                        }
                    } else if let scalar = UnicodeScalar(codeUnit) {
                        result.unicodeScalars.append(scalar)
                    }
                default:
                    throw USDAJSONError.invalid
                }
            } else {
                if let scalar = character.unicodeScalars.first, scalar.value < 0x20 {
                    throw USDAJSONError.invalid
                }
                result.append(character)
                index += 1
            }
        }

        throw USDAJSONError.invalid
    }

    private mutating func parseHexCodeUnit() throws -> UInt16 {
        guard index + 4 <= characters.count else {
            throw USDAJSONError.invalid
        }
        var value: UInt16 = 0
        for _ in 0..<4 {
            let character = characters[index]
            index += 1
            guard let digit = character.hexDigitValue else {
                throw USDAJSONError.invalid
            }
            value = value * 16 + UInt16(digit)
        }
        return value
    }

    private mutating func parseNumber() throws -> Double {
        let start = index

        if index < characters.count, characters[index] == "-" {
            index += 1
        }

        guard index < characters.count else {
            throw USDAJSONError.invalid
        }

        if characters[index] == "0" {
            index += 1
            if index < characters.count, characters[index].isNumber {
                throw USDAJSONError.invalid
            }
        } else if asciiDigit(characters[index]) {
            while index < characters.count, asciiDigit(characters[index]) {
                index += 1
            }
        } else {
            throw USDAJSONError.invalid
        }

        if index < characters.count, characters[index] == "." {
            index += 1
            guard index < characters.count, asciiDigit(characters[index]) else {
                throw USDAJSONError.invalid
            }
            while index < characters.count, asciiDigit(characters[index]) {
                index += 1
            }
        }

        if index < characters.count, characters[index] == "e" || characters[index] == "E" {
            index += 1
            if index < characters.count, characters[index] == "+" || characters[index] == "-" {
                index += 1
            }
            guard index < characters.count, asciiDigit(characters[index]) else {
                throw USDAJSONError.invalid
            }
            while index < characters.count, asciiDigit(characters[index]) {
                index += 1
            }
        }

        let substring = String(characters[start..<index])
        guard let value = Double(substring) else {
            throw USDAJSONError.invalid
        }
        return value
    }

    private func asciiDigit(_ character: Character) -> Bool {
        guard character.unicodeScalars.count == 1,
            let scalar = character.unicodeScalars.first
        else {
            return false
        }
        return scalar.value >= 48 && scalar.value <= 57
    }
}
