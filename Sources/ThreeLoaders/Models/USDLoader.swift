import CoreGraphics
import Foundation
import ImageIO
import ThreeCodecs
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private enum USDToken: Equatable {
    case word(String)
    case number(Double)
    case string(String)
    case asset(String)
    case path(String)
    case symbol(Character)
}

private indirect enum USDValue {
    case string(String)
    case number(Double)
    case bool(Bool)
    case tuple([USDValue])
    case array([USDValue])
    case asset(String)
    case path(String)
    case dictionary([(String, USDValue)])

    var stringValue: String? {
        switch self {
        case .string(let value), .asset(let value), .path(let value):
            return value
        case .number(let value):
            return String(value)
        case .bool(let value):
            return value ? "true" : "false"
        default:
            return nil
        }
    }

    var numberValue: Double? {
        switch self {
        case .number(let value):
            return value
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
        case .number(let value):
            return value != 0
        case .string(let value):
            if value == "true" || value == "1" { return true }
            if value == "false" || value == "0" { return false }
            return nil
        default:
            return nil
        }
    }

    var stringArrayValue: [String] {
        if case .array(let items) = self {
            return items.compactMap(\.stringValue)
        }
        if let value = stringValue {
            return [value]
        }
        return []
    }

    var firstValue: USDValue? {
        if case .dictionary(let pairs) = self {
            return pairs.first?.1
        }
        return self
    }

    func flattenedFloats() -> [CGFloat] {
        var result: [CGFloat] = []
        flattenFloats(into: &result)
        return result
    }

    private func flattenFloats(into result: inout [CGFloat]) {
        switch self {
        case .number(let value):
            result.append(CGFloat(value))
        case .tuple(let items), .array(let items):
            for item in items {
                item.flattenFloats(into: &result)
            }
        case .string(let value):
            if let number = CGFloat(value) {
                result.append(number)
            }
        case .bool(let value):
            result.append(value ? 1 : 0)
        default:
            break
        }
    }
}

private struct USDParser {
    let tokens: [USDToken]
    var index: Int = 0

    init(text: String) throws {
        var tokenizer = USDATokenizer(text: text)
        self.tokens = try tokenizer.tokenize()
    }

    mutating func parseDocument() throws -> (metadata: [String: USDValue], prims: [USDPrim]) {
        var rootMetadata: [String: USDValue] = [:]
        if peekSymbol("(") {
            rootMetadata = try parseMetadata()
        }
        var prims: [USDPrim] = []
        while index < tokens.count {
            guard let token = peekToken() else { break }
            if case .word(let keyword) = token {
                if keyword == "def" || keyword == "over" || keyword == "class" {
                    _ = nextToken()
                    prims.append(try parsePrim(keyword: keyword, parentPath: ""))
                } else {
                    _ = nextToken()
                }
            } else if case .symbol("}") = token {
                _ = nextToken()
            } else {
                _ = nextToken()
            }
        }
        return (rootMetadata, prims)
    }

    private func peekToken() -> USDToken? {
        index < tokens.count ? tokens[index] : nil
    }

    private mutating func nextToken() -> USDToken? {
        guard index < tokens.count else { return nil }
        let token = tokens[index]
        index += 1
        return token
    }

    private func peekSymbol(_ symbol: Character) -> Bool {
        if let token = peekToken(), case .symbol(let value) = token {
            return value == symbol
        }
        return false
    }

    private mutating func consumeSymbol(_ symbol: Character) -> Bool {
        if peekSymbol(symbol) {
            index += 1
            return true
        }
        return false
    }

    private mutating func parsePrim(keyword: String, parentPath: String) throws -> USDPrim {
        var typeName = "Xform"
        var name = ""
        if let first = nextToken() {
            switch first {
            case .word(let value):
                typeName = value
                if let second = nextToken() {
                    switch second {
                    case .string(let value), .word(let value):
                        name = value
                    default:
                        name = "prim_\(index)"
                    }
                }
            case .string(let value):
                name = value
            default:
                name = "prim_\(index)"
            }
        }
        var metadata: [String: USDValue] = [:]
        if peekSymbol("(") {
            metadata = try parseMetadata()
        }
        guard consumeSymbol("{") else {
            throw LoaderError("USDLoader: Missing prim body for \"\(name)\".")
        }
        let path = parentPath + "/" + name
        let prim = USDPrim(typeName: typeName, name: name, path: path)
        prim.metadata = metadata
        prim.keyword = keyword

        while index < tokens.count {
            if consumeSymbol("}") {
                break
            }
            guard let token = peekToken() else { break }
            if case .word(let word) = token {
                if word == "def" || word == "over" || word == "class" {
                    _ = nextToken()
                    prim.children.append(try parsePrim(keyword: word, parentPath: path))
                    continue
                }
                if word == "variantSet" {
                    _ = nextToken()
                    skipVariantSet()
                    continue
                }
                if word == "rel" {
                    _ = nextToken()
                    try parseRelationship(into: prim)
                    continue
                }
            }
            try parseProperty(into: prim)
        }
        return prim
    }

    private mutating func skipVariantSet() {
        while index < tokens.count {
            guard let token = nextToken() else { return }
            if case .symbol("{") = token {
                var depth = 1
                while index < tokens.count, depth > 0 {
                    guard let inner = nextToken() else { return }
                    if case .symbol("{") = inner { depth += 1 }
                    if case .symbol("}") = inner { depth -= 1 }
                }
                return
            }
        }
    }

    private mutating func parseRelationship(into prim: USDPrim) throws {
        var nameTokens: [String] = []
        while index < tokens.count {
            guard let token = peekToken() else { break }
            if case .symbol("=") = token { break }
            if case .symbol("(") = token { break }
            if case .symbol("}") = token { break }
            if let word = tokenWord(token) {
                nameTokens.append(word)
            }
            _ = nextToken()
        }
        let rawName = nameTokens.last ?? ""
        if peekSymbol("(") {
            _ = try parseMetadata()
        }
        var target: String?
        if consumeSymbol("=") {
            let value = try parseValue()
            if case .array(let items) = value {
                target = items.compactMap(\.stringValue).first
            } else {
                target = value.stringValue
            }
            if peekSymbol("(") {
                _ = try parseMetadata()
            }
        }
        let name = rawName.hasSuffix(".connect") ? String(rawName.dropLast(".connect".count)) : rawName
        if let target {
            prim.relationships[name] = stripUSDPropertySuffix(target)
        }
    }

    private mutating func parseProperty(into prim: USDPrim) throws {
        var collected: [USDToken] = []
        var hasValue = false
        var metadata: [String: USDValue] = [:]
        while index < tokens.count {
            guard let token = peekToken() else { break }
            if case .symbol("=") = token {
                _ = nextToken()
                hasValue = true
                break
            }
            if case .symbol("(") = token {
                metadata = try parseMetadata()
                break
            }
            if case .symbol("}") = token {
                break
            }
            collected.append(token)
            _ = nextToken()
        }
        guard let nameToken = collected.last,
            let rawName = tokenWord(nameToken),
            !rawName.isEmpty
        else {
            if !hasValue && metadata.isEmpty && index < tokens.count {
                _ = nextToken()
            }
            return
        }

        var value: USDValue?
        if hasValue {
            let parsed = try parseValue()
            value = parsed.firstValue
            if peekSymbol("(") {
                metadata = try parseMetadata()
            }
        }

        if rawName.hasSuffix(".connect") {
            let base = String(rawName.dropLast(".connect".count))
            if let target = value?.stringValue {
                prim.connections[base] = stripUSDPropertySuffix(target)
            }
            if !metadata.isEmpty {
                prim.propertyMetadata[base] = metadata
            }
            return
        }
        if rawName.hasSuffix(".timeSamples") {
            let base = String(rawName.dropLast(".timeSamples".count))
            if let value {
                prim.attributes[base] = value.firstValue
            }
            if !metadata.isEmpty {
                prim.propertyMetadata[base] = metadata
            }
            return
        }
        if let value {
            prim.attributes[rawName] = value
        }
        if !metadata.isEmpty {
            prim.propertyMetadata[rawName] = metadata
        }
    }

    private mutating func parseMetadata() throws -> [String: USDValue] {
        guard consumeSymbol("(") else { return [:] }
        var result: [String: USDValue] = [:]
        while index < tokens.count {
            if consumeSymbol(")") {
                break
            }
            if consumeSymbol(",") {
                continue
            }
            var keyTokens: [String] = []
            while index < tokens.count {
                guard let token = peekToken() else { break }
                if case .symbol("=") = token { break }
                if case .symbol(")") = token { break }
                if case .symbol("(") = token { break }
                if case .symbol("{") = token { break }
                if let word = tokenWord(token) {
                    keyTokens.append(word)
                }
                _ = nextToken()
            }
            if peekSymbol(")") {
                _ = consumeSymbol(")")
                break
            }
            if !consumeSymbol("=") {
                if index < tokens.count {
                    _ = nextToken()
                }
                continue
            }
            guard let key = keyTokens.last else {
                _ = try parseValue()
                continue
            }
            result[key] = try parseValue()
        }
        return result
    }

    private mutating func parseValue() throws -> USDValue {
        guard let token = nextToken() else {
            throw LoaderError("USDLoader: Unexpected end of USDA value.")
        }
        switch token {
        case .string(let value):
            return .string(value)
        case .number(let value):
            return .number(value)
        case .asset(let value):
            return .asset(value)
        case .path(let value):
            return .path(value)
        case .word(let value):
            if value == "true" { return .bool(true) }
            if value == "false" { return .bool(false) }
            if let number = Double(value) { return .number(number) }
            return .string(value)
        case .symbol("("):
            var items: [USDValue] = []
            while index < tokens.count {
                if consumeSymbol(")") { break }
                if consumeSymbol(",") { continue }
                items.append(try parseValue())
            }
            return .tuple(items)
        case .symbol("["):
            var items: [USDValue] = []
            while index < tokens.count {
                if consumeSymbol("]") { break }
                if consumeSymbol(",") { continue }
                items.append(try parseValue())
            }
            return .array(items)
        case .symbol("{"):
            var pairs: [(String, USDValue)] = []
            while index < tokens.count {
                if consumeSymbol("}") { break }
                if consumeSymbol(",") { continue }
                guard let keyToken = nextToken() else { break }
                let key = tokenWord(keyToken) ?? keyTokenString(keyToken) ?? ""
                guard consumeSymbol(":") else {
                    _ = try parseValue()
                    continue
                }
                let value = try parseValue()
                pairs.append((key, value))
            }
            return .dictionary(pairs)
        case .symbol(let symbol):
            return .string(String(symbol))
        }
    }

    private func tokenWord(_ token: USDToken) -> String? {
        switch token {
        case .word(let value), .string(let value), .asset(let value), .path(let value):
            return value
        case .number(let value):
            return String(value)
        case .symbol:
            return nil
        }
    }

    private func keyTokenString(_ token: USDToken) -> String? {
        switch token {
        case .string(let value), .word(let value), .asset(let value), .path(let value):
            return value
        case .number(let value):
            return String(value)
        case .symbol(let symbol):
            return String(symbol)
        }
    }

    private func stripUSDPropertySuffix(_ value: String) -> String {
        if let dot = value.lastIndex(of: ".") {
            let prefix = value[..<dot]
            if !prefix.isEmpty, prefix.contains("/") {
                return String(prefix)
            }
        }
        return value
    }
}

private struct USDATokenizer {
    let bytes: [UInt8]
    var index: Int = 0

    init(text: String) {
        self.bytes = Array(text.utf8)
    }

    mutating func tokenize() throws -> [USDToken] {
        var tokens: [USDToken] = []
        while index < bytes.count {
            let byte = bytes[index]
            if byte == 0x20 || byte == 0x09 || byte == 0x0A || byte == 0x0D {
                index += 1
                continue
            }
            if byte == 0x23 {
                while index < bytes.count, bytes[index] != 0x0A {
                    index += 1
                }
                continue
            }
            if byte == 0x2F, index + 1 < bytes.count, bytes[index + 1] == 0x2A {
                index += 2
                while index + 1 < bytes.count, !(bytes[index] == 0x2A && bytes[index + 1] == 0x2F) {
                    index += 1
                }
                index = min(index + 2, bytes.count)
                continue
            }
            if byte == 0x22 {
                tokens.append(try readString())
                continue
            }
            if byte == 0x40 {
                tokens.append(.asset(readDelimited(0x40)))
                continue
            }
            if byte == 0x3C {
                index += 1
                var value = ""
                while index < bytes.count, bytes[index] != 0x3E {
                    value.append(Character(UnicodeScalar(bytes[index])))
                    index += 1
                }
                if index < bytes.count { index += 1 }
                tokens.append(.path(value))
                continue
            }
            if let symbol = symbol(for: byte) {
                tokens.append(.symbol(symbol))
                index += 1
                continue
            }
            if isNumberStart() {
                tokens.append(readNumber())
                continue
            }
            tokens.append(.word(readWord()))
        }
        return tokens
    }

    private mutating func readString() throws -> USDToken {
        if index + 2 < bytes.count, bytes[index] == 0x22, bytes[index + 1] == 0x22, bytes[index + 2] == 0x22 {
            index += 3
            var value = ""
            while index + 2 < bytes.count {
                if bytes[index] == 0x22, bytes[index + 1] == 0x22, bytes[index + 2] == 0x22 {
                    index += 3
                    return .string(value)
                }
                value.append(Character(UnicodeScalar(bytes[index])))
                index += 1
            }
            throw LoaderError("USDLoader: Unterminated triple-quoted string.")
        }
        index += 1
        var value = ""
        while index < bytes.count {
            let byte = bytes[index]
            if byte == 0x5C {
                index += 1
                guard index < bytes.count else {
                    throw LoaderError("USDLoader: Unterminated escape sequence.")
                }
                switch bytes[index] {
                case 0x6E: value.append("\n")
                case 0x74: value.append("\t")
                case 0x72: value.append("\r")
                case 0x22: value.append("\"")
                case 0x5C: value.append("\\")
                default: value.append(Character(UnicodeScalar(bytes[index])))
                }
                index += 1
            } else if byte == 0x22 {
                index += 1
                return .string(value)
            } else {
                value.append(Character(UnicodeScalar(byte)))
                index += 1
            }
        }
        throw LoaderError("USDLoader: Unterminated string literal.")
    }

    private mutating func readDelimited(_ delimiter: UInt8) -> String {
        index += 1
        var value = ""
        while index < bytes.count, bytes[index] != delimiter {
            if bytes[index] == 0x5C, index + 1 < bytes.count {
                index += 1
            }
            value.append(Character(UnicodeScalar(bytes[index])))
            index += 1
        }
        if index < bytes.count { index += 1 }
        return value
    }

    private func symbol(for byte: UInt8) -> Character? {
        switch byte {
        case 0x28: return "("
        case 0x29: return ")"
        case 0x5B: return "["
        case 0x5D: return "]"
        case 0x7B: return "{"
        case 0x7D: return "}"
        case 0x3D: return "="
        case 0x2C: return ","
        case 0x3A: return ":"
        case 0x3B: return ";"
        default: return nil
        }
    }

    private func isNumberStart() -> Bool {
        guard index < bytes.count else { return false }
        let byte = bytes[index]
        if byte == 0x2D || byte == 0x2B {
            return index + 1 < bytes.count && isDigit(bytes[index + 1])
        }
        if isDigit(byte) { return true }
        if byte == 0x2E {
            return index + 1 < bytes.count && isDigit(bytes[index + 1])
        }
        return false
    }

    private func isDigit(_ byte: UInt8) -> Bool {
        byte >= 0x30 && byte <= 0x39
    }

    private mutating func readNumber() -> USDToken {
        let start = index
        if index < bytes.count, bytes[index] == 0x2D || bytes[index] == 0x2B {
            index += 1
        }
        var sawExponent = false
        while index < bytes.count {
            let byte = bytes[index]
            if isDigit(byte) || byte == 0x2E {
                index += 1
            } else if byte == 0x65 || byte == 0x45, !sawExponent {
                sawExponent = true
                index += 1
                if index < bytes.count, bytes[index] == 0x2D || bytes[index] == 0x2B {
                    index += 1
                }
            } else {
                break
            }
        }
        let text = String(decoding: bytes[start..<index], as: UTF8.self)
        if let value = Double(text) {
            return .number(value)
        }
        return .word(text)
    }

    private mutating func readWord() -> String {
        let start = index
        while index < bytes.count {
            let byte = bytes[index]
            if byte == 0x20 || byte == 0x09 || byte == 0x0A || byte == 0x0D { break }
            if byte == 0x22 || byte == 0x40 || byte == 0x3C || byte == 0x3E { break }
            if byte == 0x3A {
                index += 1
                continue
            }
            if symbol(for: byte) != nil { break }
            if byte == 0x23 { break }
            if byte == 0x2F, index + 1 < bytes.count, bytes[index + 1] == 0x2A { break }
            index += 1
        }
        if start == index {
            index += 1
            return String(decoding: bytes[start..<index], as: UTF8.self)
        }
        return String(decoding: bytes[start..<index], as: UTF8.self)
    }
}

private final class USDPrim {
    let typeName: String
    let name: String
    let path: String
    var keyword: String = "def"
    var attributes: [String: USDValue] = [:]
    var metadata: [String: USDValue] = [:]
    var propertyMetadata: [String: [String: USDValue]] = [:]
    var connections: [String: String] = [:]
    var relationships: [String: String] = [:]
    var children: [USDPrim] = []

    init(typeName: String, name: String, path: String) {
        self.typeName = typeName
        self.name = name
        self.path = path
    }
}

/// Loads USD, USDA, and USDZ assets.
///
/// ASCII `.usda` layers and `.usdz` packages are parsed into a group hierarchy
/// of mesh prims, transforms, and basic `UsdPreviewSurface` materials. Mesh
/// points, face vertex counts and indices, normals, `primvars:st` UVs, display
/// colors, inherited `material:binding` relationships, and `xformOp` transforms
/// are supported. Textures referenced from a USDZ package are decoded from the
/// archive. Binary `.usdc` crate files are not supported and report a
/// `LoaderError`.
///
/// ```js
/// const loader = new USDLoader();
/// const model = await loader.loadAsync( 'model.usdz' );
/// scene.add( model );
/// ```
///
/// ```swift
/// let loader = USDLoader()
/// let model = try await loader.loadAsync("model.usdz")
/// scene.add(model)
/// ```
@MainActor
open class USDLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a USD asset from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.usdz', ( group ) => scene.add( group ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.usdz") { group in
    ///     scene.add(group)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((Group) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { group in callback(group) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a USD asset asynchronously through the untyped loader interface.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadGroupAsync(url, onProgress: onProgress)
    }

    /// Loads a USD asset asynchronously.
    ///
    /// ```js
    /// const model = await loader.loadAsync( 'model.usdz' );
    /// ```
    ///
    /// ```swift
    /// let model = try await loader.loadAsync("model.usdz")
    /// ```
    public func loadAsync(_ url: String) async throws -> Group {
        try await loadGroupAsync(url, onProgress: nil)
    }

    /// Loads a USD asset asynchronously while reporting progress.
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> Group {
        try await loadGroupAsync(url, onProgress: onProgress)
    }

    /// Parses USDZ or USDA bytes and returns the composed group.
    ///
    /// ```js
    /// const group = loader.parse( arrayBuffer, 'models/usd/' );
    /// ```
    ///
    /// ```swift
    /// let group = try loader.parse(data, "models/usd/")
    /// ```
    public func parse(_ data: Data, _ path: String = "") throws -> Group {
        let bytes = [UInt8](data)
        guard !bytes.isEmpty else {
            throw LoaderError("USDLoader: Input data is empty.")
        }
        if bytes.count >= 8, Array(bytes[0..<8]) == [0x50, 0x58, 0x52, 0x2D, 0x55, 0x53, 0x44, 0x43] {
            throw LoaderError("USDLoader: Binary USDC crate files are not supported; provide an ASCII .usda layer.")
        }
        if bytes.count >= 2, bytes[0] == 0x50, bytes[1] == 0x4B {
            return try parseUSDZ(bytes)
        }
        guard let text = String(data: data, encoding: .utf8) else {
            throw LoaderError("USDLoader: Input is not valid UTF-8 USDA text.")
        }
        return try parseUSDA(text: text, assets: [:], basePath: path)
    }

    /// Parses USDA text and returns the composed group.
    public func parse(_ text: String, _ path: String = "") throws -> Group {
        try parseUSDA(text: text, assets: [:], basePath: path)
    }

    /// Parses USD data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            return try? parse(data, "")
        }
        if let text = data as? String {
            return try? parse(text, "")
        }
        return nil
    }

    private func loadGroupAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> Group {
        var result: Group?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { group in
                    result = group
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("USDLoader: No group was produced for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Group) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let basePath = path.isEmpty ? LoaderUtils.extractUrlBase(url) : path
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("USDLoader: Expected binary USD data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data, basePath))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }

    private func parseUSDA(text: String, assets: [String: Data], basePath: String) throws -> Group {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("#usda") else {
            throw LoaderError("USDLoader: Unsupported USD file format.")
        }
        var parser = try USDParser(text: text)
        let document = try parser.parseDocument()
        let composer = LegacyUSDComposer(
            rootMetadata: document.metadata,
            topPrims: document.prims,
            assets: assets,
            basePath: basePath,
        )
        return try composer.compose()
    }

    private func parseUSDZ(_ bytes: [UInt8]) throws -> Group {
        let archive: ZipArchive
        do {
            archive = try ZipArchive(data: Data(bytes))
        } catch {
            throw LoaderError("USDLoader: Invalid USDZ package: \(error.localizedDescription)")
        }
        var assets: [String: Data] = [:]
        for entry in archive.entries {
            let lower = entry.path.lowercased()
            if lower.hasSuffix(".png") || lower.hasSuffix(".jpg") || lower.hasSuffix(".jpeg")
                || lower.hasSuffix(".avif")
            {
                if let data = try? archive.data(for: entry.path) {
                    assets[entry.path] = data
                }
            }
        }
        guard
            let rootEntry = archive.entries.first(where: { entry in
                let lower = entry.path.lowercased()
                return lower.hasSuffix(".usda") || lower.hasSuffix(".usd") || lower.hasSuffix(".usdc")
            })
        else {
            throw LoaderError("USDLoader: Invalid USDZ package. No USD layer was found.")
        }
        let rootData: Data
        do {
            rootData = try archive.data(for: rootEntry.path)
        } catch {
            throw LoaderError(
                "USDLoader: Failed to read root layer \"\(rootEntry.path)\": \(error.localizedDescription)"
            )
        }
        let rootBytes = [UInt8](rootData)
        if rootEntry.path.lowercased().hasSuffix(".usdc")
            || (rootBytes.count >= 8 && Array(rootBytes[0..<8]) == [0x50, 0x58, 0x52, 0x2D, 0x55, 0x53, 0x44, 0x43])
        {
            throw LoaderError("USDLoader: Binary USDC crate layers are not supported; provide an ASCII .usda layer.")
        }
        guard let text = String(data: rootData, encoding: .utf8) else {
            throw LoaderError("USDLoader: Root layer \"\(rootEntry.path)\" is not valid UTF-8 USDA text.")
        }
        let slash = rootEntry.path.lastIndex(of: "/")
        let basePath = slash.map { String(rootEntry.path[...$0]) } ?? ""
        return try parseUSDA(text: text, assets: assets, basePath: basePath)
    }
}

/// Deprecated alias for `USDLoader`.
///
/// ```js
/// const loader = new USDZLoader();
/// ```
///
/// ```swift
/// let loader = USDZLoader()
/// ```
@MainActor
open class USDZLoader: USDLoader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }
}

@MainActor
private final class LegacyUSDComposer {
    private let rootMetadata: [String: USDValue]
    private let topPrims: [USDPrim]
    private let assets: [String: Data]
    private let basePath: String
    private var allPrims: [String: USDPrim] = [:]
    private var materialCache: [String: Material] = [:]

    init(
        rootMetadata: [String: USDValue],
        topPrims: [USDPrim],
        assets: [String: Data],
        basePath: String,
    ) {
        self.rootMetadata = rootMetadata
        self.topPrims = topPrims
        self.assets = assets
        self.basePath = basePath
    }

    func compose() throws -> Group {
        for prim in topPrims {
            index(prim)
        }
        let group = Group()
        if let defaultPrim = rootMetadata["defaultPrim"]?.stringValue {
            group.name = defaultPrim
        }
        for prim in topPrims where shouldCompose(prim) {
            group.add(try buildObject(prim))
        }
        if let meters = rootMetadata["metersPerUnit"]?.numberValue, meters != 1 {
            let scale = CGFloat(meters)
            group.scale = Vector3(scale, scale, scale)
        }
        if rootMetadata["upAxis"]?.stringValue == "Z" {
            group.rotation = Euler(-CGFloat.pi / 2, 0, 0)
        }
        return group
    }

    private func index(_ prim: USDPrim) {
        allPrims[prim.path] = prim
        for child in prim.children {
            index(child)
        }
    }

    private func shouldCompose(_ prim: USDPrim) -> Bool {
        switch prim.typeName {
        case "Material", "Shader", "NodeGraph", "Renderer", "GeomSubset":
            return false
        default:
            return true
        }
    }

    private func buildObject(_ prim: USDPrim) throws -> Object3D {
        if prim.typeName == "Mesh" || prim.typeName == "Points" {
            let geometry = buildGeometry(prim)
            let material = material(for: prim)
            let mesh = Mesh(geometry, material)
            mesh.name = prim.name
            mesh.userData["usdPath"] = prim.path
            mesh.userData["usdType"] = prim.typeName
            applyTransform(prim, to: mesh)
            return mesh
        }
        let group = Group()
        group.name = prim.name
        group.userData["usdPath"] = prim.path
        group.userData["usdType"] = prim.typeName
        applyTransform(prim, to: group)
        for child in prim.children where shouldCompose(child) {
            group.add(try buildObject(child))
        }
        return group
    }

    private func applyTransform(_ prim: USDPrim, to object: Object3D) {
        var opNames: [String]?
        if let order = prim.attributes["xformOpOrder"] ?? prim.attributes["xformOps"] {
            opNames = order.stringArrayValue
        }
        if opNames == nil {
            let candidates = [
                "xformOp:transform",
                "xformOp:translate",
                "xformOp:translate:pivot",
                "xformOp:rotateXYZ",
                "xformOp:rotateX",
                "xformOp:rotateY",
                "xformOp:rotateZ",
                "xformOp:orient",
                "xformOp:scale",
            ]
            opNames = candidates.filter { prim.attributes[$0] != nil }
        }
        guard let ops = opNames, !ops.isEmpty else { return }
        var matrix = Matrix4()
        for rawOp in ops {
            var name = rawOp
            var invert = false
            if name.hasPrefix("!invert!") {
                invert = true
                name = String(name.dropFirst("!invert!".count))
            }
            guard let value = prim.attributes[name] else { continue }
            let values = value.flattenedFloats()
            var temp = Matrix4()
            switch name {
            case "xformOp:transform":
                guard values.count >= 16 else { continue }
                temp.set(
                    values[0],
                    values[4],
                    values[8],
                    values[12],
                    values[1],
                    values[5],
                    values[9],
                    values[13],
                    values[2],
                    values[6],
                    values[10],
                    values[14],
                    values[3],
                    values[7],
                    values[11],
                    values[15],
                )
            case "xformOp:translate", "xformOp:translate:pivot":
                guard values.count >= 3 else { continue }
                temp.makeTranslation(values[0], values[1], values[2])
            case "xformOp:scale":
                if values.count >= 3 {
                    temp.makeScale(values[0], values[1], values[2])
                } else if values.count == 1 {
                    temp.makeScale(values[0], values[0], values[0])
                } else {
                    continue
                }
            case "xformOp:rotateXYZ":
                guard values.count >= 3 else { continue }
                temp.makeRotationFromEuler(
                    Euler(
                        MathUtils.degToRad(values[0]),
                        MathUtils.degToRad(values[1]),
                        MathUtils.degToRad(values[2]),
                        .zyx,
                    )
                )
            case "xformOp:rotateX":
                guard values.count >= 1 else { continue }
                temp.makeRotationX(MathUtils.degToRad(values[0]))
            case "xformOp:rotateY":
                guard values.count >= 1 else { continue }
                temp.makeRotationY(MathUtils.degToRad(values[0]))
            case "xformOp:rotateZ":
                guard values.count >= 1 else { continue }
                temp.makeRotationZ(MathUtils.degToRad(values[0]))
            case "xformOp:orient":
                guard values.count >= 4 else { continue }
                var quaternion = Quaternion(values[1], values[2], values[3], values[0])
                quaternion.normalize()
                temp.makeRotationFromQuaternion(quaternion)
            default:
                continue
            }
            if invert {
                temp.invert()
            }
            matrix.multiply(temp)
        }
        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3(1, 1, 1)
        matrix.decompose(&position, &quaternion, &scale)
        object.position = position
        object.quaternion = quaternion
        object.scale = scale
    }

    private struct MeshTopology {
        let points: [CGFloat]
        let pointCount: Int
        let indices: [Int]
        let cornerPointIndices: [Int]
        let cornerSourceIndices: [Int]
        let cornerFaceIndices: [Int]
        let faceCount: Int
        let faceVertexCount: Int
    }

    private func topology(for prim: USDPrim) throws -> MeshTopology? {
        guard let pointsValue = prim.attributes["points"] else { return nil }
        let points = pointsValue.flattenedFloats()
        guard !points.isEmpty, points.count % 3 == 0 else { return nil }
        let pointCount = points.count / 3
        guard let indicesValue = prim.attributes["faceVertexIndices"] else {
            return nil
        }
        let faceIndices = indicesValue.flattenedFloats().map { Int($0.rounded()) }
        var cornerPointIndices: [Int] = []
        var cornerSourceIndices: [Int] = []
        var cornerFaceIndices: [Int] = []
        var faceCount = 0
        if let countsValue = prim.attributes["faceVertexCounts"] {
            let counts = countsValue.flattenedFloats().map { Int($0.rounded()) }
            guard counts.reduce(0, +) == faceIndices.count else {
                throw LoaderError("USDLoader: faceVertexCounts do not match faceVertexIndices.")
            }
            var sourceStart = 0
            for (faceIndex, count) in counts.enumerated() {
                guard count >= 3 else {
                    sourceStart += count
                    continue
                }
                for offset in 1..<(count - 1) {
                    cornerPointIndices.append(faceIndices[sourceStart])
                    cornerPointIndices.append(faceIndices[sourceStart + offset])
                    cornerPointIndices.append(faceIndices[sourceStart + offset + 1])
                    cornerSourceIndices.append(sourceStart)
                    cornerSourceIndices.append(sourceStart + offset)
                    cornerSourceIndices.append(sourceStart + offset + 1)
                    cornerFaceIndices.append(faceIndex)
                    cornerFaceIndices.append(faceIndex)
                    cornerFaceIndices.append(faceIndex)
                }
                sourceStart += count
            }
            faceCount = counts.count
        } else {
            guard faceIndices.count % 3 == 0 else {
                throw LoaderError("USDLoader: Face index count is not a multiple of three.")
            }
            for face in 0..<(faceIndices.count / 3) {
                for corner in 0..<3 {
                    let sourceIndex = face * 3 + corner
                    cornerPointIndices.append(faceIndices[sourceIndex])
                    cornerSourceIndices.append(sourceIndex)
                    cornerFaceIndices.append(face)
                }
            }
            faceCount = faceIndices.count / 3
        }
        for index in cornerPointIndices {
            guard index >= 0, index < pointCount else {
                throw LoaderError("USDLoader: faceVertexIndices contains an out-of-range point index.")
            }
        }
        return MeshTopology(
            points: points,
            pointCount: pointCount,
            indices: faceIndices,
            cornerPointIndices: cornerPointIndices,
            cornerSourceIndices: cornerSourceIndices,
            cornerFaceIndices: cornerFaceIndices,
            faceCount: faceCount,
            faceVertexCount: faceIndices.count,
        )
    }

    private func interpolation(
        for prim: USDPrim,
        attribute name: String,
        elements: Int,
        topology: MeshTopology,
    ) -> String {
        if let explicit = prim.propertyMetadata[name]?["interpolation"]?.stringValue {
            return explicit
        }
        if elements == topology.pointCount { return "vertex" }
        if elements == topology.faceVertexCount { return "faceVarying" }
        if elements == topology.faceCount { return "uniform" }
        return "constant"
    }

    private func expansionIndex(
        interpolation: String,
        index: Int,
        cornerPoint: Int,
        cornerSource: Int,
        cornerFace: Int,
        indices: [Int],
    ) -> Int {
        let base: Int
        switch interpolation {
        case "vertex":
            base = cornerPoint
        case "faceVarying":
            base = cornerSource
        case "uniform":
            base = cornerFace
        default:
            base = 0
        }
        if base < indices.count {
            return indices[base]
        }
        return base
    }

    private func buildGeometry(_ prim: USDPrim) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.name = prim.name
        geometry.userData["usdPath"] = prim.path
        guard let topology = try? topology(for: prim) else {
            if let pointsValue = prim.attributes["points"] {
                let points = pointsValue.flattenedFloats()
                if !points.isEmpty {
                    geometry.setAttribute(
                        "position",
                        BufferAttribute(TypedArray(points, kind: .float32), 3),
                    )
                    geometry.computeVertexNormals()
                }
            }
            return geometry
        }

        let triangleCornerCount = topology.cornerPointIndices.count
        var positions: [CGFloat] = []
        positions.reserveCapacity(triangleCornerCount * 3)
        for pointIndex in topology.cornerPointIndices {
            let base = pointIndex * 3
            positions.append(topology.points[base])
            positions.append(topology.points[base + 1])
            positions.append(topology.points[base + 2])
        }
        geometry.setAttribute("position", BufferAttribute(TypedArray(positions, kind: .float32), 3))

        var normals: [CGFloat] = []
        let normalAttribute = prim.attributes["normals"] != nil ? "normals" : "primvars:normals"
        if let normalValue = prim.attributes["normals"] ?? prim.attributes["primvars:normals"] {
            let source = normalValue.flattenedFloats()
            if source.count >= 3, source.count % 3 == 0 {
                let elements = source.count / 3
                let interp = interpolation(
                    for: prim,
                    attribute: normalAttribute,
                    elements: elements,
                    topology: topology,
                )
                let indexName = normalAttribute == "normals" ? "normals:indices" : "primvars:normals:indices"
                let normalIndices = prim.attributes[indexName]?.flattenedFloats().map { Int($0.rounded()) } ?? []
                var expanded = true
                for corner in 0..<triangleCornerCount {
                    let index = expansionIndex(
                        interpolation: interp,
                        index: corner,
                        cornerPoint: topology.cornerPointIndices[corner],
                        cornerSource: topology.cornerSourceIndices[corner],
                        cornerFace: topology.cornerFaceIndices[corner],
                        indices: normalIndices,
                    )
                    guard index >= 0, index < elements else {
                        expanded = false
                        break
                    }
                    normals.append(source[index * 3])
                    normals.append(source[index * 3 + 1])
                    normals.append(source[index * 3 + 2])
                }
                if expanded, normals.count == triangleCornerCount * 3 {
                    geometry.setAttribute("normal", BufferAttribute(TypedArray(normals, kind: .float32), 3))
                } else {
                    normals.removeAll()
                }
            }
        }
        if geometry.getAttribute("normal") == nil {
            let computed = computePointNormals(
                points: topology.points,
                pointCount: topology.pointCount,
                cornerPointIndices: topology.cornerPointIndices,
            )
            var expandedNormals: [CGFloat] = []
            expandedNormals.reserveCapacity(triangleCornerCount * 3)
            for pointIndex in topology.cornerPointIndices {
                expandedNormals.append(computed[pointIndex * 3])
                expandedNormals.append(computed[pointIndex * 3 + 1])
                expandedNormals.append(computed[pointIndex * 3 + 2])
            }
            geometry.setAttribute("normal", BufferAttribute(TypedArray(expandedNormals, kind: .float32), 3))
        }

        let uvName: String?
        if prim.attributes["primvars:st"] != nil {
            uvName = "primvars:st"
        } else if prim.attributes["st"] != nil {
            uvName = "st"
        } else if prim.attributes["primvars:st0"] != nil {
            uvName = "primvars:st0"
        } else {
            uvName = nil
        }
        if let uvName, let uvValue = prim.attributes[uvName] {
            let source = uvValue.flattenedFloats()
            if source.count >= 2, source.count % 2 == 0 {
                let elements = source.count / 2
                let interp = interpolation(
                    for: prim,
                    attribute: uvName,
                    elements: elements,
                    topology: topology,
                )
                let indexName = uvName == "st" ? "st:indices" : "\(uvName):indices"
                let uvIndices = prim.attributes[indexName]?.flattenedFloats().map { Int($0.rounded()) } ?? []
                var uvs: [CGFloat] = []
                uvs.reserveCapacity(triangleCornerCount * 2)
                var valid = true
                for corner in 0..<triangleCornerCount {
                    let index = expansionIndex(
                        interpolation: interp,
                        index: corner,
                        cornerPoint: topology.cornerPointIndices[corner],
                        cornerSource: topology.cornerSourceIndices[corner],
                        cornerFace: topology.cornerFaceIndices[corner],
                        indices: uvIndices,
                    )
                    guard index >= 0, index < elements else {
                        valid = false
                        break
                    }
                    uvs.append(source[index * 2])
                    uvs.append(source[index * 2 + 1])
                }
                if valid, uvs.count == triangleCornerCount * 2 {
                    geometry.setAttribute("uv", BufferAttribute(TypedArray(uvs, kind: .float32), 2))
                }
            }
        }

        if let colorValue = prim.attributes["primvars:displayColor"] {
            let source = colorValue.flattenedFloats()
            if source.count >= 3, source.count % 3 == 0 {
                let elements = source.count / 3
                let interp = interpolation(
                    for: prim,
                    attribute: "primvars:displayColor",
                    elements: elements,
                    topology: topology,
                )
                let indices =
                    prim.attributes["primvars:displayColor:indices"]?
                    .flattenedFloats().map { Int($0.rounded()) } ?? []
                var colors: [CGFloat] = []
                var valid = true
                for corner in 0..<triangleCornerCount {
                    let index = expansionIndex(
                        interpolation: interp,
                        index: corner,
                        cornerPoint: topology.cornerPointIndices[corner],
                        cornerSource: topology.cornerSourceIndices[corner],
                        cornerFace: topology.cornerFaceIndices[corner],
                        indices: indices,
                    )
                    guard index >= 0, index < elements else {
                        valid = false
                        break
                    }
                    colors.append(source[index * 3])
                    colors.append(source[index * 3 + 1])
                    colors.append(source[index * 3 + 2])
                }
                if valid, colors.count == triangleCornerCount * 3 {
                    geometry.setAttribute("color", BufferAttribute(TypedArray(colors, kind: .float32), 3))
                }
            }
        }

        geometry.computeBoundingBox()
        geometry.computeBoundingSphere()
        return geometry
    }

    private func computePointNormals(
        points: [CGFloat],
        pointCount: Int,
        cornerPointIndices: [Int],
    ) -> [CGFloat] {
        var normals = [CGFloat](repeating: 0, count: pointCount * 3)
        var triangle = 0
        while triangle + 2 < cornerPointIndices.count {
            let ia = cornerPointIndices[triangle]
            let ib = cornerPointIndices[triangle + 1]
            let ic = cornerPointIndices[triangle + 2]
            let ax = points[ia * 3]
            let ay = points[ia * 3 + 1]
            let az = points[ia * 3 + 2]
            let bx = points[ib * 3]
            let by = points[ib * 3 + 1]
            let bz = points[ib * 3 + 2]
            let cx = points[ic * 3]
            let cy = points[ic * 3 + 1]
            let cz = points[ic * 3 + 2]
            let e1x = bx - ax
            let e1y = by - ay
            let e1z = bz - az
            let e2x = cx - ax
            let e2y = cy - ay
            let e2z = cz - az
            let nx = e1y * e2z - e1z * e2y
            let ny = e1z * e2x - e1x * e2z
            let nz = e1x * e2y - e1y * e2x
            for index in [ia, ib, ic] {
                normals[index * 3] += nx
                normals[index * 3 + 1] += ny
                normals[index * 3 + 2] += nz
            }
            triangle += 3
        }
        for index in 0..<pointCount {
            let base = index * 3
            let length =
                (normals[base] * normals[base]
                + normals[base + 1] * normals[base + 1]
                + normals[base + 2] * normals[base + 2]).squareRoot()
            if length > 0 {
                normals[base] /= length
                normals[base + 1] /= length
                normals[base + 2] /= length
            } else {
                normals[base] = 0
                normals[base + 1] = 0
                normals[base + 2] = 1
            }
        }
        return normals
    }

    private func materialBinding(for prim: USDPrim) -> USDPrim? {
        var path = prim.path
        while !path.isEmpty {
            if let current = allPrims[path], let target = current.relationships["material:binding"] {
                let resolved = resolvePrimPath(target, relativeTo: path)
                if let materialPrim = allPrims[resolved] {
                    return materialPrim
                }
            }
            if path == "/" { break }
            if let slash = path.lastIndex(of: "/") {
                path = slash == path.startIndex ? "" : String(path[..<slash])
            } else {
                break
            }
        }
        return nil
    }

    private func resolvePrimPath(_ target: String, relativeTo sourcePath: String) -> String {
        var path = target
        if path.hasPrefix("<") && path.hasSuffix(">") {
            path = String(path.dropFirst().dropLast())
        }
        if path.hasPrefix("/") {
            return path
        }
        if path.hasPrefix("./") {
            path = String(path.dropFirst(2))
        }
        let parent: String
        if let slash = sourcePath.lastIndex(of: "/") {
            parent = slash == sourcePath.startIndex ? "/" : String(sourcePath[..<slash])
        } else {
            parent = "/"
        }
        return parent == "/" ? "/\(path)" : "\(parent)/\(path)"
    }

    private func material(for prim: USDPrim) -> Material {
        if let materialPrim = materialBinding(for: prim) {
            if let cached = materialCache[materialPrim.path] {
                return cached
            }
            let material = MeshStandardMaterial()
            material.name = materialPrim.name
            material.userData["usdPath"] = materialPrim.path
            if let shader = previewShader(in: materialPrim) {
                applyPreviewSurface(shader, to: material)
            }
            materialCache[materialPrim.path] = material
            return material
        }
        let material = MeshStandardMaterial()
        if let colorValue = prim.attributes["primvars:displayColor"] {
            let values = colorValue.flattenedFloats()
            if values.count >= 3 {
                var color = Color()
                color.setRGB(values[0], values[1], values[2], LinearSRGBColorSpace)
                material.color = color
            }
        }
        if let opacity = prim.attributes["primvars:displayOpacity"]?.numberValue {
            material.opacity = CGFloat(opacity)
            if opacity < 1 {
                material.transparent = true
            }
        }
        return material
    }

    private func previewShader(in materialPrim: USDPrim) -> USDPrim? {
        if materialPrim.attributes["info:id"]?.stringValue == "UsdPreviewSurface" {
            return materialPrim
        }
        for child in materialPrim.children {
            if let found = previewShader(in: child) {
                return found
            }
        }
        return nil
    }

    private func applyPreviewSurface(_ shader: USDPrim, to material: MeshStandardMaterial) {
        if let connection = shader.connections["inputs:diffuseColor"],
            let texture = textureFromConnection(connection, colorSpace: SRGBColorSpace)
        {
            material.map = texture
        } else if let value = shader.attributes["inputs:diffuseColor"] {
            let values = value.flattenedFloats()
            if values.count >= 3 {
                var color = Color()
                color.setRGB(values[0], values[1], values[2], LinearSRGBColorSpace)
                material.color = color
            }
        }
        if let roughness = shader.attributes["inputs:roughness"]?.numberValue {
            material.roughness = CGFloat(roughness)
        }
        if let metallic = shader.attributes["inputs:metallic"]?.numberValue {
            material.metalness = CGFloat(metallic)
        }
        if let connection = shader.connections["inputs:emissiveColor"] {
            if let texture = textureFromConnection(connection, colorSpace: SRGBColorSpace) {
                material.emissiveMap = texture
            }
        } else if let value = shader.attributes["inputs:emissiveColor"] {
            let values = value.flattenedFloats()
            if values.count >= 3 {
                var emissive = Color()
                emissive.setRGB(values[0], values[1], values[2], LinearSRGBColorSpace)
                material.emissive = emissive
            }
        }
        if let opacity = shader.attributes["inputs:opacity"]?.numberValue
            ?? shader.attributes["inputs:geometry_opacity"]?.numberValue
        {
            material.opacity = CGFloat(opacity)
            if opacity < 1 {
                material.transparent = true
            }
        }
        if let connection = shader.connections["inputs:normal"] {
            material.normalMap = textureFromConnection(connection, colorSpace: NoColorSpace)
        }
        if let doubleSided = shader.attributes["doubleSided"]?.boolValue, doubleSided {
            material.side = DoubleSide
        }
    }

    private func textureFromConnection(_ target: String, colorSpace: ColorSpace) -> Texture? {
        let path =
            target.hasPrefix("<") && target.hasSuffix(">")
            ? String(target.dropFirst().dropLast())
            : target
        guard let targetPrim = allPrims[path] else { return nil }
        guard let fileValue = targetPrim.attributes["inputs:file"] else { return nil }
        guard let filePath = fileValue.stringValue else { return nil }
        if let texture = loadTexture(filePath, colorSpace: colorSpace) {
            return texture
        }
        return nil
    }

    private func loadTexture(_ authoredPath: String, colorSpace: ColorSpace) -> Texture? {
        var clean = authoredPath
        if clean.hasPrefix("@") { clean = String(clean.dropFirst()) }
        if clean.hasSuffix("@") { clean = String(clean.dropLast()) }
        if clean.hasPrefix("./") { clean = String(clean.dropFirst(2)) }
        let candidates = [
            clean,
            basePath + clean,
            basePath.hasSuffix("/") ? basePath + clean : basePath + "/" + clean,
        ]
        var data: Data?
        for candidate in candidates {
            if let found = assets[candidate] {
                data = found
                break
            }
        }
        if data == nil {
            let basename = clean.split(separator: "/").last.map(String.init)
            if let basename {
                for key in assets.keys.sorted() where key.hasSuffix("/" + basename) || key == basename {
                    data = assets[key]
                    break
                }
            }
        }
        guard let data else { return nil }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else { return nil }
        let texture = Texture(.cgImage(image))
        texture.name = clean
        texture.colorSpace = colorSpace
        texture.userData["usdFile"] = clean
        texture.needsUpdate = true
        return texture
    }
}
