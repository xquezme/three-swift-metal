import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects

/// An error raised while parsing or loading a TSL graph.
///
/// ```js
/// loader.load( 'tsl-graphs.json', onLoad, onProgress, ( error ) => console.error( error ) );
/// ```
///
/// ```swift
/// do {
///     let applier = try await loader.loadAsync("tsl-graphs.json")
///     applier.apply(scene)
/// } catch {
///     print(error.localizedDescription)
/// }
/// ```
@ThreeMemberwiseInit
public struct TSLGraphLoaderError: Error, LocalizedError, Sendable, Equatable {
    /// The diagnostic message.
    @ThreeInit(label: "_")
    public let message: String

    /// The localized error description.
    public var errorDescription: String? { message }
}

/// A function that applies one parsed TSL graph to a node material.
///
/// ```js
/// const tslGraphFns = loader.parseMaterials( json.materials );
/// tslGraphFns[ 'mat_4-basic' ]( material );
/// ```
///
/// ```swift
/// let tslGraphFns = try loader.parseMaterials(materials)
/// tslGraphFns["mat_4-basic"]?(material)
/// ```
public typealias TSLGraphMaterialFunction = @MainActor (NodeMaterial) -> Void
@ThreeMemberwiseInit

/// Applies parsed TSL graph functions to scene materials.
///
/// The applier reads `material.userData["graphId"]` and calls the matching graph function.
///
/// ```js
/// const applier = loader.parse( json );
/// applier.apply( scene );
/// ```
///
/// ```swift
/// let applier = try loader.parse(json)
/// applier.apply(scene)
/// ```
@MainActor
public struct TSLGraphLoaderApplier {
    /// The graph functions keyed by graph identifier.
    @ThreeInit(default: [:])
    public let tslGraphFns: [String: TSLGraphMaterialFunction]

    /// Traverses the scene and applies each matching graph to mesh materials.
    ///
    /// ```js
    /// applier.apply( scene );
    /// ```
    ///
    /// ```swift
    /// applier.apply(scene)
    /// ```
    public func apply(_ scene: Object3D) {
        scene.traverse { object in
            guard let mesh = object as? Mesh else { return }
            let materials = mesh.materialArray ?? [mesh.material]
            for case let material as NodeMaterial in materials {
                guard let graphId = Self.graphId(of: material) else { continue }
                guard let function = tslGraphFns[graphId] else { continue }
                function(material)
                material.needsUpdate = true
            }
        }
    }

    private static func graphId(of material: NodeMaterial) -> String? {
        if let value = material.userData["graphId"] as? String, !value.isEmpty {
            return value
        }
        if let value = material.userData["graphId"] as? Int {
            return String(value)
        }
        if let value = material.userData["graphId"] as? NSNumber {
            return value.stringValue
        }
        return nil
    }
}

/// Loads and parses TSL graph JSON files and stores graph data persistently.
///
/// The loader parses the generated linear JavaScript graph format into native node
/// expressions. It applies assignments to `NodeMaterial` instances.
///
/// ```js
/// const loader = new TSLGraphLoader();
/// loader.load( 'tsl-graphs.json', ( applier ) => applier.apply( scene ) );
/// ```
///
/// ```swift
/// let loader = TSLGraphLoader()
/// loader.load("tsl-graphs.json") { applier in
///     applier.apply(scene)
/// }
/// ```
@MainActor
public final class TSLGraphLoader {
    private static let storagePrefix = "tsl-graph"
    private static let storageCodeKey = "tsl-graph-code"

    /// The user defaults used for persistent graph and code storage.
    public static var storage: UserDefaults = .standard

    /// The loading manager used by the loader.
    public var manager: LoadingManager

    /// The base path prepended to loaded URLs.
    public var path: String = ""

    /// The request headers sent with HTTP requests.
    public var requestHeader: [String: String] = [:]

    private var activeTask: Task<Void, Never>?

    /// Creates a graph loader with an optional loading manager.
    public init(_ manager: LoadingManager? = nil) {
        self.manager = manager ?? DefaultLoadingManager
    }

    // MARK: - Loading

    /// Starts loading a graph file and passes the parsed applier to `onLoad`.
    ///
    /// ```js
    /// loader.load( 'tsl-graphs.json', ( applier ) => applier.apply( scene ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("tsl-graphs.json") { applier in
    ///     applier.apply(scene)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((TSLGraphLoaderApplier) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        activeTask?.cancel()
        activeTask = Task { @MainActor in
            do {
                let applier = try await loadAsync(url, onProgress)
                if Task.isCancelled { return }
                onLoad?(applier)
            } catch {
                if Task.isCancelled { return }
                onError?(error)
            }
        }
    }

    /// Loads a graph file asynchronously and returns the parsed applier.
    ///
    /// ```js
    /// const applier = await loader.loadAsync( 'tsl-graphs.json' );
    /// applier.apply( scene );
    /// ```
    ///
    /// ```swift
    /// let applier = try await loader.loadAsync("tsl-graphs.json")
    /// applier.apply(scene)
    /// ```
    public func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> TSLGraphLoaderApplier {
        let combined = path + url
        let resolved = manager.resolveURL(combined)
        manager.itemStart(resolved)
        do {
            let data = try await Self.readData(
                from: resolved,
                requestHeader: requestHeader,
            )
            onProgress?(
                Loader.Progress(
                    loaded: Double(data.count),
                    total: Double(data.count),
                    lengthComputable: false,
                )
            )
            let object: Any
            do {
                object = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            } catch {
                throw TSLGraphLoaderError(
                    "TSLGraphLoader: Unable to parse JSON response: \(error.localizedDescription)"
                )
            }
            guard let json = object as? [String: Any] else {
                throw TSLGraphLoaderError("TSLGraphLoader: Root JSON value must be an object.")
            }
            let applier = try parse(json)
            manager.itemEnd(resolved)
            return applier
        } catch {
            manager.itemError(resolved)
            manager.itemEnd(resolved)
            throw error
        }
    }

    /// Sets the base path prepended to loaded URLs.
    ///
    /// ```js
    /// loader.setPath( 'assets/' );
    /// ```
    ///
    /// ```swift
    /// loader.setPath("assets/")
    /// ```
    @discardableResult
    public func setPath(_ path: String) -> Self {
        self.path = path
        return self
    }

    /// Sets the request headers sent with HTTP requests.
    ///
    /// ```js
    /// loader.setRequestHeader( { 'X-Token': 'abc' } );
    /// ```
    ///
    /// ```swift
    /// loader.setRequestHeader(["X-Token": "abc"])
    /// ```
    @discardableResult
    public func setRequestHeader(_ headers: [String: String]) -> Self {
        requestHeader = headers
        return self
    }

    /// Cancels an active `load` request.
    ///
    /// ```js
    /// loader.abort();
    /// ```
    ///
    /// ```swift
    /// loader.abort()
    /// ```
    @discardableResult
    public func abort() -> Self {
        activeTask?.cancel()
        activeTask = nil
        return self
    }

    private static func readData(
        from resolved: String,
        requestHeader: [String: String],
    ) async throws -> Data {
        if let url = URL(string: resolved), let scheme = url.scheme?.lowercased() {
            if scheme == "file" {
                return try Data(contentsOf: url)
            }
            if scheme == "http" || scheme == "https" {
                var request = URLRequest(url: url)
                for (name, value) in requestHeader {
                    request.setValue(value, forHTTPHeaderField: name)
                }
                let (data, response) = try await URLSession.shared.data(for: request)
                if let http = response as? HTTPURLResponse,
                    !(200..<300).contains(http.statusCode)
                {
                    throw TSLGraphLoaderError(
                        "TSLGraphLoader: Request failed with status \(http.statusCode)."
                    )
                }
                return data
            }
        }
        let url = URL(fileURLWithPath: resolved)
        return try Data(contentsOf: url)
    }

    // MARK: - Parsing

    /// Parses one material graph entry and returns its apply function.
    ///
    /// ```js
    /// const tslGraphFns = loader.parseMaterial( json.material );
    /// ```
    ///
    /// ```swift
    /// let function = try loader.parseMaterial(materialJSON)
    /// function(material)
    /// ```
    public func parseMaterial(_ json: [String: Any]) throws -> TSLGraphMaterialFunction {
        try parseMaterialFunction(json, name: "tslGraph")
    }

    /// Parses a map of material graph entries and returns apply functions keyed by name.
    ///
    /// ```js
    /// const tslGraphFns = loader.parseMaterials( json.materials );
    /// ```
    ///
    /// ```swift
    /// let functions = try loader.parseMaterials(materialsJSON)
    /// ```
    public func parseMaterials(_ json: [String: Any]) throws -> [String: TSLGraphMaterialFunction] {
        var result: [String: TSLGraphMaterialFunction] = [:]
        for (name, value) in json {
            guard let materialJSON = value as? [String: Any] else {
                throw TSLGraphLoaderError("TSLGraph: Material \(name) is not an object.")
            }
            result[name] = try parseMaterialFunction(materialJSON, name: name)
        }
        return result
    }

    /// Parses a graph JSON document and returns an applier.
    ///
    /// The parser accepts a single `material`, a `materials` map, or an import
    /// document with `codes` and `graphs`.
    ///
    /// ```js
    /// const applier = loader.parse( json );
    /// applier.apply( scene );
    /// ```
    ///
    /// ```swift
    /// let applier = try loader.parse(json)
    /// applier.apply(scene)
    /// ```
    public func parse(_ json: [String: Any]) throws -> TSLGraphLoaderApplier {
        if let material = json["material"] as? [String: Any],
            let code = material["code"] as? String,
            !code.isEmpty
        {
            let function = try parseMaterialFunction(material, name: "tslGraph")
            return TSLGraphLoaderApplier(tslGraphFns: ["tslGraph": function])
        }
        if let materials = json["materials"] as? [String: Any] {
            let functions = try parseMaterials(materials)
            return TSLGraphLoaderApplier(tslGraphFns: functions)
        }
        if json["codes"] != nil && json["graphs"] != nil {
            guard let codes = json["codes"] as? [String: Any],
                let materials = codes["materials"] as? [String: Any]
            else {
                throw TSLGraphLoaderError("TSLGraphLoader: Invalid import file structure.")
            }
            let functions = try parseMaterials(materials)
            _ = try TSLGraphLoader.setGraphs(json)
            return TSLGraphLoaderApplier(tslGraphFns: functions)
        }
        throw TSLGraphLoaderError("TSLGraphLoader: Invalid import file structure.")
    }

    private func parseMaterialFunction(
        _ json: [String: Any],
        name: String,
    ) throws -> TSLGraphMaterialFunction {
        guard let code = json["code"] as? String else {
            throw TSLGraphLoaderError("TSLGraph: Material \(name) has no code.")
        }
        Self.validateImports(json)
        var lexer = TSLGraphLexer(code)
        let tokens = try lexer.tokenize()
        let parser = TSLGraphCodeParser(tokens: tokens, materialName: name)
        let settings = try parser.parse()
        let program = TSLGraphMaterialProgram(settings: settings)
        return { material in
            program.apply(to: material)
        }
    }

    private static func validateImports(_ json: [String: Any]) {
        guard let imports = json["imports"] as? [[String: Any]] else { return }
        for entry in imports {
            guard let from = entry["from"] as? String else { continue }
            let names = entry["imports"] as? [String] ?? []
            if from == "three/tsl" {
                for imported in names where !TSLGraphCatalog.tslNames.contains(imported) {
                    ThreeCore.error("TSLGraph: Import \(imported) not found in \(from).")
                }
            } else if from == "three" {
                for imported in names where !TSLGraphCatalog.threeNames.contains(imported) {
                    ThreeCore.error("TSLGraph: Import \(imported) not found in \(from).")
                }
            } else {
                ThreeCore.error("TSLGraph: Library \(from) not found.")
            }
        }
    }

    // MARK: - Persistent storage

    /// Whether any material codes are stored.
    ///
    /// ```js
    /// const hasGraphs = TSLGraphLoader.hasGraphs;
    /// ```
    ///
    /// ```swift
    /// let hasGraphs = TSLGraphLoader.hasGraphs
    /// ```
    public static var hasGraphs: Bool {
        let codes = getCodes()
        guard let materials = codes["materials"] as? [String: Any] else { return false }
        return !materials.isEmpty
    }

    /// Returns the stored material codes.
    ///
    /// ```js
    /// const codes = TSLGraphLoader.getCodes();
    /// ```
    ///
    /// ```swift
    /// let codes = TSLGraphLoader.getCodes()
    /// ```
    public static func getCodes() -> [String: Any] {
        guard let raw = storage.string(forKey: storageCodeKey) else {
            return ["materials": [String: Any]()]
        }
        guard let data = raw.data(using: .utf8),
            let object = try? JSONSerialization.jsonObject(with: data),
            let dictionary = object as? [String: Any]
        else {
            ThreeCore.error("TSLGraph: Invalid code JSON in storage, ignoring.")
            return ["materials": [String: Any]()]
        }
        return dictionary
    }

    /// Stores the material codes.
    ///
    /// ```js
    /// TSLGraphLoader.setCodes( codes );
    /// ```
    ///
    /// ```swift
    /// TSLGraphLoader.setCodes(codes)
    /// ```
    public static func setCodes(_ codes: [String: Any]) {
        guard let raw = encodeJSON(codes) else {
            ThreeCore.error("TSLGraph: Codes are not valid JSON.")
            return
        }
        storage.set(raw, forKey: storageCodeKey)
    }

    /// Stores one graph under `tsl-graph:<id>`.
    ///
    /// ```js
    /// TSLGraphLoader.setGraph( 'mat_4-basic', graphData );
    /// ```
    ///
    /// ```swift
    /// TSLGraphLoader.setGraph("mat_4-basic", graphData)
    /// ```
    public static func setGraph(_ graphId: String, _ graphData: Any) {
        guard let raw = encodeJSON(graphData) else {
            ThreeCore.error("TSLGraph: Graph \(graphId) is not valid JSON.")
            return
        }
        storage.set(raw, forKey: storageKey(graphId))
    }

    /// Returns the stored graph for an identifier, or `nil` when absent.
    ///
    /// ```js
    /// const graph = TSLGraphLoader.getGraph( 'mat_4-basic' );
    /// ```
    ///
    /// ```swift
    /// let graph = TSLGraphLoader.getGraph("mat_4-basic")
    /// ```
    public static func getGraph(_ graphId: String) -> Any? {
        guard let raw = storage.string(forKey: storageKey(graphId)) else { return nil }
        guard let data = raw.data(using: .utf8) else {
            ThreeCore.error("TSLGraph: Invalid graph JSON in storage, ignoring.")
            return nil
        }
        do {
            return try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
        } catch {
            ThreeCore.error("TSLGraph: Invalid graph JSON in storage, ignoring.")
            return nil
        }
    }

    /// Removes one stored graph.
    ///
    /// ```js
    /// TSLGraphLoader.deleteGraph( 'mat_4-basic' );
    /// ```
    ///
    /// ```swift
    /// TSLGraphLoader.deleteGraph("mat_4-basic")
    /// ```
    public static func deleteGraph(_ graphId: String) {
        storage.removeObject(forKey: storageKey(graphId))
    }

    /// Replaces all stored graphs and codes from an import document.
    ///
    /// ```js
    /// TSLGraphLoader.setGraphs( json );
    /// ```
    ///
    /// ```swift
    /// try TSLGraphLoader.setGraphs(json)
    /// ```
    @discardableResult
    public static func setGraphs(_ json: [String: Any]) throws -> [String: Any] {
        guard let codes = json["codes"] as? [String: Any],
            let graphs = json["graphs"] as? [String: Any]
        else {
            throw TSLGraphLoaderError("TSLGraphLoader: Invalid import file structure.")
        }
        clearGraphs()
        for (graphId, graphData) in graphs {
            setGraph(graphId, graphData)
        }
        setCodes(codes)
        return json
    }

    /// Removes all stored graph entries and codes.
    ///
    /// ```js
    /// TSLGraphLoader.clearGraphs();
    /// ```
    ///
    /// ```swift
    /// TSLGraphLoader.clearGraphs()
    /// ```
    public static func clearGraphs() {
        let keys = storage.dictionaryRepresentation().keys.filter {
            $0.hasPrefix(storagePrefix)
        }
        for key in keys {
            storage.removeObject(forKey: key)
        }
    }

    private static func storageKey(_ graphId: String) -> String {
        "\(storagePrefix):\(graphId)"
    }

    private static func encodeJSON(_ value: Any) -> String? {
        guard JSONSerialization.isValidJSONObject(value),
            let data = try? JSONSerialization.data(withJSONObject: value),
            let raw = String(data: data, encoding: .utf8)
        else {
            return nil
        }
        return raw
    }
}

// MARK: - Material program

private enum TSLGraphBoolProperty {
    case transparent
    case depthWrite
    case depthTest
    case toneMapped
    case vertexColors
    case visible
    case fog
    case lights

    init?(name: String) {
        switch name {
        case "transparent": self = .transparent
        case "depthWrite": self = .depthWrite
        case "depthTest": self = .depthTest
        case "toneMapped": self = .toneMapped
        case "vertexColors": self = .vertexColors
        case "visible": self = .visible
        case "fog": self = .fog
        case "lights": self = .lights
        default: return nil
        }
    }
}

private enum TSLGraphFloatProperty {
    case alphaTest
    case opacity

    init?(name: String) {
        switch name {
        case "alphaTest": self = .alphaTest
        case "opacity": self = .opacity
        default: return nil
        }
    }
}

private enum TSLGraphSetting {
    case node(property: String, node: Node)
    case boolean(property: TSLGraphBoolProperty, value: Bool)
    case float(property: TSLGraphFloatProperty, value: CGFloat)
    case side(Side)
    case name(String)
}

@MainActor
private struct TSLGraphMaterialProgram {
    let settings: [TSLGraphSetting]

    func apply(to material: NodeMaterial) {
        for setting in settings {
            switch setting {
            case .node(let property, let node):
                switch property {
                case "colorNode": material.colorNode = node
                case "opacityNode": material.opacityNode = node
                case "normalNode": material.normalNode = node
                case "positionNode": material.positionNode = node
                case "fragmentNode": material.fragmentNode = node
                case "vertexNode": material.vertexNode = node
                case "alphaTestNode": material.alphaTestNode = node
                case "maskNode": material.maskNode = node
                case "aoNode": material.aoNode = node
                case "emissiveNode", "roughnessNode", "metalnessNode":
                    material.userData["tslGraph.\(property)"] = node
                default:
                    break
                }
            case .boolean(let property, let value):
                switch property {
                case .transparent: material.transparent = value
                case .depthWrite: material.depthWrite = value
                case .depthTest: material.depthTest = value
                case .toneMapped: material.toneMapped = value
                case .vertexColors: material.vertexColors = value
                case .visible: material.visible = value
                case .fog: material.fog = value
                case .lights: material.lights = value
                }
            case .float(let property, let value):
                switch property {
                case .alphaTest: material.alphaTest = value
                case .opacity: material.opacity = value
                }
            case .side(let side):
                material.side = side
            case .name(let name):
                material.name = name
            }
        }
    }
}

// MARK: - Catalog

private enum TSLGraphCatalog {
    static let nodeIdentifiers: Set<String> = [
        "time",
        "normalWorld",
        "normalLocal",
        "normalView",
        "normalGeometry",
        "normalFlat",
        "positionWorld",
        "positionLocal",
        "positionGeometry",
        "positionView",
        "positionWorldDirection",
        "positionViewDirection",
        "frontFacing",
        "cameraPosition",
        "cameraViewMatrix",
        "cameraProjectionMatrix",
        "cameraNormalMatrix",
        "modelWorldMatrix",
        "modelViewMatrix",
        "modelNormalMatrix",
        "modelPosition",
        "modelDirection",
        "modelScale",
        "modelViewPosition",
        "projectionMatrix",
        "viewMatrix",
    ]

    static let constants: Set<String> = [
        "PI", "TWO_PI", "HALF_PI", "EPSILON", "INFINITY",
    ]

    static let functionNames: Set<String> = [
        "float", "int", "uint", "bool",
        "vec2", "vec3", "vec4", "color",
        "uv", "attribute", "convert", "split", "varying",
        "select", "cond",
        "add", "sub", "mul", "div", "mod",
        "mix", "clamp", "saturate", "min", "max", "step", "smoothstep",
        "abs", "sign", "floor", "ceil", "fract", "sqrt", "inverseSqrt",
        "sin", "cos", "tan", "asin", "acos", "atan",
        "sinh", "cosh", "tanh", "exp", "exp2", "log", "log2",
        "round", "trunc", "reciprocal", "oneMinus", "negate",
        "degrees", "radians", "normalize", "length", "lengthSq",
        "distance", "dot", "cross", "pow", "pow2", "pow3", "pow4",
        "reflect", "refract", "difference", "all", "any",
        "dFdx", "dFdy", "fwidth", "transpose", "determinant", "inverse",
        "faceForward", "transformDirection",
        "triNoise3D", "mx_fractal_noise_float", "mx_worley_noise_float",
    ]

    static let tslNames: Set<String> =
        nodeIdentifiers
        .union(functionNames)
        .union(constants)

    static let threeNames: Set<String> = [
        "Color", "Vector2", "Vector3", "Vector4",
        "Matrix2", "Matrix3", "Matrix4", "Quaternion",
        "Material", "Mesh", "NodeMaterial",
        "FrontSide", "BackSide", "DoubleSide",
        "NoBlending", "NormalBlending", "AdditiveBlending",
        "SubtractiveBlending", "MultiplyBlending",
    ]

    static let nodeNodeProperties: Set<String> = [
        "colorNode", "opacityNode", "normalNode", "positionNode",
        "fragmentNode", "vertexNode", "alphaTestNode", "maskNode", "aoNode",
        "emissiveNode", "roughnessNode", "metalnessNode",
    ]

    static let swizzles: Set<String> = [
        "x", "y", "z", "w",
        "r", "g", "b", "a",
        "xy", "xz", "yz", "xyz", "rgb", "rgba", "st",
    ]

    static let threeConstants: Set<String> = [
        "FrontSide", "BackSide", "DoubleSide",
        "NoBlending", "NormalBlending", "AdditiveBlending",
        "SubtractiveBlending", "MultiplyBlending",
    ]
}

// MARK: - Values

private enum TSLGraphValue {
    case node(Node)
    case number(Double)
    case string(String)
    case boolean(Bool)
    case null
    case symbol(String)

    var kindDescription: String {
        switch self {
        case .node: return "a node"
        case .number: return "a number"
        case .string: return "a string"
        case .boolean: return "a boolean"
        case .null: return "null"
        case .symbol: return "a symbol"
        }
    }
}

@MainActor
private func tslGraphAsNode(_ value: TSLGraphValue, function: String) throws -> Node {
    switch value {
    case .node(let node):
        return node
    case .number(let number):
        return float(CGFloat(number))
    case .boolean(let boolean):
        return bool(boolean)
    case .string, .symbol, .null:
        throw TSLGraphLoaderError(
            "TSLGraph: Function \(function) does not accept \(value.kindDescription)."
        )
    }
}

// MARK: - Lexer

private enum TSLGraphTokenKind {
    case identifier(String)
    case number(Double)
    case string(String)
    case symbol(String)
    case end
}

private struct TSLGraphToken {
    let kind: TSLGraphTokenKind
    let offset: Int
}

private struct TSLGraphLexer {
    private let characters: [Character]
    private var index = 0

    init(_ source: String) {
        characters = Array(source)
    }

    mutating func tokenize() throws -> [TSLGraphToken] {
        var tokens: [TSLGraphToken] = []
        while true {
            try skipTrivia()
            guard index < characters.count else { break }
            let start = index
            let character = characters[index]
            if Self.isIdentifierStart(character) {
                var text = ""
                while index < characters.count, Self.isIdentifierPart(characters[index]) {
                    text.append(characters[index])
                    index += 1
                }
                tokens.append(TSLGraphToken(kind: .identifier(text), offset: start))
            } else if Self.isDigit(character)
                || (character == "." && index + 1 < characters.count
                    && Self.isDigit(characters[index + 1]))
            {
                let value = try scanNumber()
                tokens.append(TSLGraphToken(kind: .number(value), offset: start))
            } else if character == "\"" || character == "'" {
                let value = try scanString(quote: character)
                tokens.append(TSLGraphToken(kind: .string(value), offset: start))
            } else if let symbol = scanSymbol() {
                tokens.append(TSLGraphToken(kind: .symbol(symbol), offset: start))
            } else {
                throw TSLGraphLoaderError(
                    "TSLGraph: Unexpected character \"\(character)\" at offset \(start)."
                )
            }
        }
        tokens.append(TSLGraphToken(kind: .end, offset: index))
        return tokens
    }

    private static func isDigit(_ character: Character) -> Bool {
        character >= "0" && character <= "9"
    }

    private static func isIdentifierStart(_ character: Character) -> Bool {
        character == "_" || character == "$" || character.isLetter
    }

    private static func isIdentifierPart(_ character: Character) -> Bool {
        character == "_" || character == "$" || character.isLetter || isDigit(character)
    }

    private mutating func skipTrivia() throws {
        while index < characters.count {
            let character = characters[index]
            if character.isWhitespace {
                index += 1
                continue
            }
            if character == "/", index + 1 < characters.count {
                let next = characters[index + 1]
                if next == "/" {
                    index += 2
                    while index < characters.count, characters[index] != "\n" {
                        index += 1
                    }
                    continue
                }
                if next == "*" {
                    index += 2
                    var closed = false
                    while index + 1 < characters.count {
                        if characters[index] == "*" && characters[index + 1] == "/" {
                            index += 2
                            closed = true
                            break
                        }
                        index += 1
                    }
                    if !closed {
                        throw TSLGraphLoaderError("TSLGraph: Unterminated block comment.")
                    }
                    continue
                }
            }
            break
        }
    }

    private mutating func scanNumber() throws -> Double {
        var text = ""
        if characters[index] == "0", index + 1 < characters.count {
            let next = characters[index + 1]
            if next == "x" || next == "X" {
                index += 2
                var digits = ""
                while index < characters.count, Self.isHexDigit(characters[index]) {
                    digits.append(characters[index])
                    index += 1
                }
                guard let value = UInt64(digits, radix: 16) else {
                    throw TSLGraphLoaderError("TSLGraph: Invalid hexadecimal number \"0x\(digits)\".")
                }
                return Double(value)
            }
        }
        while index < characters.count, Self.isDigit(characters[index]) {
            text.append(characters[index])
            index += 1
        }
        if index < characters.count, characters[index] == "." {
            text.append(".")
            index += 1
            while index < characters.count, Self.isDigit(characters[index]) {
                text.append(characters[index])
                index += 1
            }
        }
        if index < characters.count, characters[index] == "e" || characters[index] == "E" {
            var exponent = String(characters[index])
            var probe = index + 1
            if probe < characters.count, characters[probe] == "+" || characters[probe] == "-" {
                exponent.append(characters[probe])
                probe += 1
            }
            if probe < characters.count, Self.isDigit(characters[probe]) {
                while probe < characters.count, Self.isDigit(characters[probe]) {
                    exponent.append(characters[probe])
                    probe += 1
                }
                index = probe
                text.append(exponent)
            }
        }
        if text.hasPrefix(".") {
            text = "0" + text
        }
        guard let value = Double(text) else {
            throw TSLGraphLoaderError("TSLGraph: Invalid number \"\(text)\".")
        }
        return value
    }

    private static func isHexDigit(_ character: Character) -> Bool {
        isDigit(character) || (character >= "a" && character <= "f")
            || (character >= "A" && character <= "F")
    }

    private mutating func scanString(quote: Character) throws -> String {
        index += 1
        var result = ""
        while index < characters.count {
            let character = characters[index]
            index += 1
            if character == quote {
                return result
            }
            if character == "\\" {
                guard index < characters.count else { break }
                let escaped = characters[index]
                index += 1
                switch escaped {
                case "n": result.append("\n")
                case "r": result.append("\r")
                case "t": result.append("\t")
                case "b": result.append("\u{0008}")
                case "f": result.append("\u{000C}")
                case "\\": result.append("\\")
                case "\"": result.append("\"")
                case "'": result.append("'")
                case "/": result.append("/")
                case "u":
                    if index + 4 <= characters.count {
                        let hex = String(characters[index..<(index + 4)])
                        if let scalar = UInt32(hex, radix: 16),
                            let unicode = UnicodeScalar(scalar)
                        {
                            result.append(Character(unicode))
                            index += 4
                        } else {
                            result.append("\\u")
                        }
                    } else {
                        result.append("\\u")
                    }
                default:
                    result.append(escaped)
                }
            } else {
                result.append(character)
            }
        }
        throw TSLGraphLoaderError("TSLGraph: Unterminated string literal.")
    }

    private mutating func scanSymbol() -> String? {
        let single = "(){}[],.;=+-*/%!<>?:&|~"
        if index + 1 < characters.count {
            let pair = String([characters[index], characters[index + 1]])
            if ["<=", ">=", "==", "!=", "&&", "||", "<<", ">>"].contains(pair) {
                index += 2
                return pair
            }
        }
        let character = characters[index]
        guard single.contains(character) else { return nil }
        index += 1
        return String(character)
    }
}

// MARK: - Parser

@MainActor
private final class TSLGraphCodeParser {
    private let tokens: [TSLGraphToken]
    private let materialName: String
    private var position = 0
    private var variables: [String: TSLGraphValue] = [:]
    private var settings: [TSLGraphSetting] = []

    private static let binaryPrecedence: [String: Int] = [
        "||": 1, "&&": 2,
        "|": 3, "^": 4, "&": 5,
        "==": 6, "!=": 6,
        "<": 7, ">": 7, "<=": 7, ">=": 7,
        "<<": 8, ">>": 8,
        "+": 9, "-": 9,
        "*": 10, "/": 10, "%": 10,
    ]

    init(tokens: [TSLGraphToken], materialName: String) {
        self.tokens = tokens
        self.materialName = materialName
    }

    func parse() throws -> [TSLGraphSetting] {
        try parseHeader()
        while !isAtEnd {
            if peekSymbol("}") {
                advance()
                break
            }
            try parseStatement()
        }
        return settings
    }

    // MARK: Token helpers

    private var current: TSLGraphToken {
        tokens[position]
    }

    private var isAtEnd: Bool {
        if case .end = current.kind { return true }
        return false
    }

    @discardableResult
    private func advance() -> TSLGraphToken {
        let token = tokens[position]
        if position < tokens.count - 1 {
            position += 1
        }
        return token
    }

    private func peekSymbol(_ symbol: String) -> Bool {
        if case .symbol(let value) = current.kind {
            return value == symbol
        }
        return false
    }

    private func peekSymbolValue() -> String? {
        if case .symbol(let value) = current.kind {
            return value
        }
        return nil
    }

    private func matchSymbol(_ symbol: String) -> Bool {
        guard peekSymbol(symbol) else { return false }
        advance()
        return true
    }

    private func expectSymbol(_ symbol: String) throws {
        guard matchSymbol(symbol) else {
            throw fail("Expected \"\(symbol)\" but found \(describe(current)).")
        }
    }

    private func expectIdentifier() throws -> String {
        if case .identifier(let value) = current.kind {
            advance()
            return value
        }
        throw fail("Expected an identifier but found \(describe(current)).")
    }

    private func describe(_ token: TSLGraphToken) -> String {
        switch token.kind {
        case .identifier(let value): return "\"\(value)\""
        case .number(let value): return "number \(value)"
        case .string(let value): return "string \"\(value)\""
        case .symbol(let value): return "\"\(value)\""
        case .end: return "end of code"
        }
    }

    private func fail(_ message: String) -> TSLGraphLoaderError {
        TSLGraphLoaderError("TSLGraph: \(materialName): \(message)")
    }

    // MARK: Statements

    private func parseHeader() throws {
        let keyword = try expectIdentifier()
        guard keyword == "function" else {
            throw fail("Expected a function declaration.")
        }
        _ = try expectIdentifier()
        try expectSymbol("(")
        _ = try expectIdentifier()
        try expectSymbol(")")
        try expectSymbol("{")
    }

    private func parseStatement() throws {
        if matchSymbol(";") { return }
        if case .identifier(let keyword) = current.kind {
            switch keyword {
            case "const", "let", "var":
                advance()
                let name = try expectIdentifier()
                try expectSymbol("=")
                let value = try parseExpression()
                _ = matchSymbol(";")
                variables[name] = value
                return
            case "return":
                advance()
                try skipReturnExpression()
                return
            case "material":
                advance()
                try expectSymbol(".")
                let property = try expectIdentifier()
                try expectSymbol("=")
                let value = try parseExpression()
                _ = matchSymbol(";")
                try recordAssignment(property: property, value: value)
                return
            default:
                throw fail("Unsupported statement \"\(keyword)\".")
            }
        }
        throw fail("Unexpected token \(describe(current)).")
    }

    private func skipReturnExpression() throws {
        var depth = 0
        while !isAtEnd {
            if depth == 0, peekSymbol(";") {
                advance()
                return
            }
            if depth == 0, peekSymbol("}") {
                return
            }
            if peekSymbol("{") {
                depth += 1
                advance()
                continue
            }
            if peekSymbol("}") {
                depth -= 1
                advance()
                continue
            }
            advance()
        }
    }

    private func recordAssignment(property: String, value: TSLGraphValue) throws {
        if TSLGraphCatalog.nodeNodeProperties.contains(property) {
            let node = try tslGraphAsNode(value, function: "material.\(property)")
            settings.append(.node(property: property, node: node))
            return
        }
        if let boolProperty = TSLGraphBoolProperty(name: property) {
            let result: Bool
            switch value {
            case .boolean(let boolean):
                result = boolean
            case .number(let number):
                result = number != 0
            default:
                throw fail("Property \(property) requires a boolean.")
            }
            settings.append(.boolean(property: boolProperty, value: result))
            return
        }
        if let floatProperty = TSLGraphFloatProperty(name: property) {
            guard case .number(let number) = value else {
                throw fail("Property \(property) requires a number.")
            }
            settings.append(.float(property: floatProperty, value: CGFloat(number)))
            return
        }
        if property == "side" {
            guard let side = Self.parseSide(value) else {
                throw fail("Property side requires FrontSide, BackSide, or DoubleSide.")
            }
            settings.append(.side(side))
            return
        }
        if property == "name" {
            guard case .string(let name) = value else {
                throw fail("Property name requires a string.")
            }
            settings.append(.name(name))
            return
        }
        let message = "TSLGraph: Unsupported material property \(property)."
        ThreeCore.error(message)
        throw TSLGraphLoaderError(message)
    }

    private static func parseSide(_ value: TSLGraphValue) -> Side? {
        switch value {
        case .number(let number):
            switch Int(number) {
            case 0: return .front
            case 1: return .back
            case 2: return .double
            default: return nil
            }
        case .string(let string):
            switch string {
            case "FrontSide", "front": return .front
            case "BackSide", "back": return .back
            case "DoubleSide", "double": return .double
            default: return nil
            }
        default:
            return nil
        }
    }

    // MARK: Expressions

    private func parseExpression() throws -> TSLGraphValue {
        try parseBinary(minimumPrecedence: 0)
    }

    private func parseBinary(minimumPrecedence: Int) throws -> TSLGraphValue {
        var left = try parseUnary()
        while let symbol = peekSymbolValue(),
            let precedence = Self.binaryPrecedence[symbol],
            precedence >= minimumPrecedence
        {
            advance()
            let right = try parseBinary(minimumPrecedence: precedence + 1)
            left = try applyBinary(symbol, left: left, right: right)
        }
        return left
    }

    private func parseUnary() throws -> TSLGraphValue {
        if let symbol = peekSymbolValue(), symbol == "-" || symbol == "+" || symbol == "!" {
            advance()
            let operand = try parseUnary()
            switch symbol {
            case "-":
                switch operand {
                case .number(let number): return .number(-number)
                case .node(let node): return .node(node.negate())
                default: throw fail("Invalid operand for unary minus.")
                }
            case "+":
                return operand
            case "!":
                switch operand {
                case .boolean(let boolean): return .boolean(!boolean)
                case .node(let node): return .node(node.not())
                default: throw fail("Invalid operand for logical not.")
                }
            default:
                break
            }
        }
        return try parsePostfix()
    }

    private func parsePostfix() throws -> TSLGraphValue {
        var value = try parsePrimary()
        while true {
            if peekSymbol(".") {
                advance()
                let property = try expectIdentifier()
                if matchSymbol("(") {
                    let args = try parseArguments()
                    value = try invokeMethod(on: value, name: property, args: args)
                } else {
                    value = try propertyAccess(value, property)
                }
            } else {
                break
            }
        }
        return value
    }

    private func parsePrimary() throws -> TSLGraphValue {
        switch current.kind {
        case .identifier(let name):
            advance()
            if matchSymbol("(") {
                let args = try parseArguments()
                return try invokeFunction(name, args)
            }
            if let value = variables[name] {
                return value
            }
            if let value = try resolveGlobalIdentifier(name) {
                return value
            }
            let message = "TSLGraph: Unsupported identifier \(name)."
            ThreeCore.error(message)
            throw TSLGraphLoaderError(message)
        case .number(let number):
            advance()
            return .number(number)
        case .string(let string):
            advance()
            return .string(string)
        case .symbol("("):
            advance()
            let value = try parseExpression()
            try expectSymbol(")")
            return value
        case .symbol("{"):
            try skipBalanced(open: "{", close: "}")
            return .null
        case .symbol("["):
            try skipBalanced(open: "[", close: "]")
            return .null
        default:
            throw fail("Unexpected token \(describe(current)).")
        }
    }

    private func skipBalanced(open: String, close: String) throws {
        var depth = 0
        while !isAtEnd {
            if peekSymbol(open) {
                depth += 1
                advance()
                continue
            }
            if peekSymbol(close) {
                depth -= 1
                advance()
                if depth == 0 { return }
                continue
            }
            advance()
        }
        throw fail("Unterminated \(open) block.")
    }

    private func parseArguments() throws -> [TSLGraphValue] {
        var args: [TSLGraphValue] = []
        if matchSymbol(")") { return args }
        while true {
            args.append(try parseExpression())
            if matchSymbol(")") { return args }
            try expectSymbol(",")
            if matchSymbol(")") { return args }
        }
    }

    private func applyBinary(
        _ symbol: String,
        left: TSLGraphValue,
        right: TSLGraphValue,
    ) throws -> TSLGraphValue {
        if case .number(let a) = left, case .number(let b) = right {
            switch symbol {
            case "+": return .number(a + b)
            case "-": return .number(a - b)
            case "*": return .number(a * b)
            case "/": return .number(a / b)
            case "%": return .number(a.truncatingRemainder(dividingBy: b))
            case "==": return .boolean(a == b)
            case "!=": return .boolean(a != b)
            case "<": return .boolean(a < b)
            case ">": return .boolean(a > b)
            case "<=": return .boolean(a <= b)
            case ">=": return .boolean(a >= b)
            default: break
            }
        }
        let a = try tslGraphAsNode(left, function: "operator \(symbol)")
        let b = try tslGraphAsNode(right, function: "operator \(symbol)")
        switch symbol {
        case "+": return .node(a.add(b))
        case "-": return .node(a.sub(b))
        case "*": return .node(a.mul(b))
        case "/": return .node(a.div(b))
        case "%": return .node(a.mod(b))
        case "==": return .node(a.equal(b))
        case "!=": return .node(a.notEqual(b))
        case "<": return .node(a.lessThan(b))
        case ">": return .node(a.greaterThan(b))
        case "<=": return .node(a.lessThanEqual(b))
        case ">=": return .node(a.greaterThanEqual(b))
        case "&&": return .node(a.and(b))
        case "||": return .node(a.or(b))
        case "<<": return .node(a.shiftLeft(b))
        case ">>": return .node(a.shiftRight(b))
        case "&": return .node(a.bitAnd(b))
        case "|": return .node(a.bitOr(b))
        case "^": return .node(a.bitXor(b))
        default:
            throw fail("Unsupported operator \"\(symbol)\".")
        }
    }

    private func propertyAccess(_ value: TSLGraphValue, _ property: String) throws -> TSLGraphValue {
        switch value {
        case .node(let node):
            guard TSLGraphCatalog.swizzles.contains(property) else {
                throw fail("Unsupported node property \"\(property)\".")
            }
            return .node(SplitNode(node, components: property))
        case .symbol("THREE"):
            guard TSLGraphCatalog.threeConstants.contains(property) else {
                throw fail("Unsupported THREE constant \"\(property)\".")
            }
            return .string(property)
        case .symbol("Math"):
            switch property {
            case "PI": return .number(Double.pi)
            case "E": return .number(Double(M_E))
            default: throw fail("Unsupported Math constant \"\(property)\".")
            }
        case .string(let string):
            if property == "length" { return .number(Double(string.count)) }
            throw fail("Unsupported string property \"\(property)\".")
        default:
            throw fail("Unsupported property access \".\(property)\".")
        }
    }

    private func resolveGlobalIdentifier(_ name: String) throws -> TSLGraphValue? {
        switch name {
        case "true": return .boolean(true)
        case "false": return .boolean(false)
        case "null": return .null
        case "THREE": return .symbol("THREE")
        case "Math": return .symbol("Math")
        case "PI": return .node(TSL.PI)
        case "TWO_PI": return .node(TSL.TWO_PI)
        case "HALF_PI": return .node(TSL.HALF_PI)
        case "EPSILON": return .node(TSL.EPSILON)
        case "INFINITY": return .node(TSL.INFINITY)
        case "time": return .node(tslGraphTimeNode)
        case "normalWorld": return .node(normalWorld())
        case "normalLocal": return .node(normalLocal())
        case "normalView": return .node(normalView())
        case "normalGeometry": return .node(normalGeometry())
        case "normalFlat": return .node(normalFlat())
        case "positionWorld": return .node(positionWorld())
        case "positionLocal": return .node(positionLocal())
        case "positionGeometry": return .node(positionGeometry())
        case "positionView": return .node(positionView())
        case "positionWorldDirection": return .node(positionWorldDirection())
        case "positionViewDirection": return .node(positionViewDirection())
        case "frontFacing": return .node(frontFacing())
        case "cameraPosition": return .node(cameraPosition())
        case "cameraViewMatrix": return .node(cameraViewMatrix())
        case "cameraProjectionMatrix": return .node(cameraProjectionMatrix())
        case "cameraNormalMatrix": return .node(cameraNormalMatrix())
        case "modelWorldMatrix": return .node(modelWorldMatrix())
        case "modelViewMatrix": return .node(modelViewMatrix())
        case "modelNormalMatrix": return .node(modelNormalMatrix())
        case "modelPosition": return .node(modelPosition())
        case "modelDirection": return .node(modelDirection())
        case "modelScale": return .node(modelScale())
        case "modelViewPosition": return .node(modelViewPosition())
        case "projectionMatrix": return .node(projectionMatrix())
        case "viewMatrix": return .node(viewMatrix())
        default: return nil
        }
    }

    // MARK: Function calls

    private func invokeMethod(
        on base: TSLGraphValue,
        name: String,
        args: [TSLGraphValue],
    ) throws -> TSLGraphValue {
        guard case .node(let node) = base else {
            throw fail("Method \(name) requires a node receiver.")
        }
        return try invokeFunction(name, [.node(node)] + args)
    }

    private func invokeFunction(_ name: String, _ args: [TSLGraphValue]) throws -> TSLGraphValue {
        if args.isEmpty, let resolved = try resolveGlobalIdentifier(name),
            case .node = resolved
        {
            return resolved
        }
        switch name {
        case "float":
            if args.isEmpty { return .node(float()) }
            guard args.count == 1 else { throw arityError(name, "1") }
            switch args[0] {
            case .node(let node): return .node(float(node))
            case .number(let number): return .node(float(CGFloat(number)))
            case .boolean(let boolean): return .node(float(boolean ? 1 : 0))
            default: throw fail("Function float does not accept \(args[0].kindDescription).")
            }
        case "int":
            if args.isEmpty { return .node(int()) }
            guard args.count == 1 else { throw arityError(name, "1") }
            switch args[0] {
            case .node(let node): return .node(int(node))
            case .number(let number): return .node(int(Int(number)))
            case .boolean(let boolean): return .node(int(boolean ? 1 : 0))
            default: throw fail("Function int does not accept \(args[0].kindDescription).")
            }
        case "uint":
            if args.isEmpty { return .node(uint()) }
            guard args.count == 1 else { throw arityError(name, "1") }
            switch args[0] {
            case .node(let node): return .node(uint(node))
            case .number(let number): return .node(uint(Int(number)))
            case .boolean(let boolean): return .node(uint(boolean ? 1 : 0))
            default: throw fail("Function uint does not accept \(args[0].kindDescription).")
            }
        case "bool":
            if args.isEmpty { return .node(bool(false)) }
            guard args.count == 1 else { throw arityError(name, "1") }
            switch args[0] {
            case .node(let node): return .node(bool(node))
            case .number(let number): return .node(bool(number != 0))
            case .boolean(let boolean): return .node(bool(boolean))
            default: throw fail("Function bool does not accept \(args[0].kindDescription).")
            }
        case "vec2":
            if args.isEmpty { return .node(vec2()) }
            if args.count == 1 {
                switch args[0] {
                case .node(let node): return .node(vec2(node))
                case .number(let number):
                    let value = CGFloat(number)
                    return .node(vec2(value, value))
                case .boolean(let boolean):
                    let value: CGFloat = boolean ? 1 : 0
                    return .node(vec2(value, value))
                default: throw fail("Function vec2 does not accept \(args[0].kindDescription).")
                }
            }
            let values = try nodeArguments(args, count: 2, name)
            return .node(vec2(values[0], values[1]))
        case "vec3":
            if args.isEmpty { return .node(vec3()) }
            if args.count == 1 {
                switch args[0] {
                case .node(let node): return .node(vec3(node))
                case .number(let number):
                    let value = CGFloat(number)
                    return .node(vec3(value, value, value))
                case .boolean(let boolean):
                    let value: CGFloat = boolean ? 1 : 0
                    return .node(vec3(value, value, value))
                default: throw fail("Function vec3 does not accept \(args[0].kindDescription).")
                }
            }
            let values = try nodeArguments(args, count: 3, name)
            return .node(vec3(values[0], values[1], values[2]))
        case "vec4":
            if args.isEmpty { return .node(vec4()) }
            if args.count == 1 {
                switch args[0] {
                case .node(let node): return .node(vec4(node))
                case .number(let number):
                    let value = CGFloat(number)
                    return .node(vec4(value, value, value, value))
                case .boolean(let boolean):
                    let value: CGFloat = boolean ? 1 : 0
                    return .node(vec4(value, value, value, value))
                default: throw fail("Function vec4 does not accept \(args[0].kindDescription).")
                }
            }
            if args.count == 2 {
                let values = try nodeArguments(args, count: 2, name)
                return .node(vec4(values[0], values[1]))
            }
            let values = try nodeArguments(args, count: 4, name)
            return .node(vec4(values[0], values[1], values[2], values[3]))
        case "color":
            return try invokeColor(args)
        case "uv":
            if args.isEmpty { return .node(uv()) }
            guard args.count == 1, case .number(let index) = args[0] else {
                throw fail("Function uv expects one numeric channel index.")
            }
            return .node(uv(Int(index)))
        case "attribute":
            guard let first = args.first, case .string(let attributeName) = first else {
                throw fail("Function attribute expects a string name.")
            }
            let type: String?
            if args.count > 1 {
                guard case .string(let string) = args[1] else {
                    throw fail("Function attribute expects a string type.")
                }
                type = string
            } else {
                type = nil
            }
            return .node(attribute(attributeName, type))
        case "convert":
            guard args.count == 2,
                let node = try? tslGraphAsNode(args[0], function: name),
                case .string(let types) = args[1]
            else {
                throw fail("Function convert expects a node and a type string.")
            }
            return .node(convert(node, types))
        case "split":
            guard args.count == 2,
                let node = try? tslGraphAsNode(args[0], function: name),
                case .string(let components) = args[1]
            else {
                throw fail("Function split expects a node and a component string.")
            }
            return .node(split(node, components))
        case "varying":
            guard !args.isEmpty, args.count <= 2,
                let node = try? tslGraphAsNode(args[0], function: name)
            else {
                throw fail("Function varying expects a node and an optional name.")
            }
            if args.count == 2 {
                guard case .string(let varyingName) = args[1] else {
                    throw fail("Function varying expects a string name.")
                }
                return .node(varying(node, varyingName))
            }
            return .node(varying(node))
        case "select", "cond":
            guard args.count == 2 || args.count == 3 else {
                throw arityError(name, "2 or 3")
            }
            let values = try nodeArguments(args, count: args.count, name)
            if values.count == 3 {
                return .node(select(values[0], values[1], values[2]))
            }
            return .node(select(values[0], values[1]))
        case "add":
            let values = try nodeArguments(args, atLeast: 2, name)
            let result = values.dropFirst().reduce(values[0]) { $0.add($1) }
            return .node(result)
        case "sub":
            let values = try nodeArguments(args, count: 2, name)
            return .node(values[0].sub(values[1]))
        case "mul":
            let values = try nodeArguments(args, atLeast: 2, name)
            let result = values.dropFirst().reduce(values[0]) { $0.mul($1) }
            return .node(result)
        case "div":
            let values = try nodeArguments(args, count: 2, name)
            return .node(values[0].div(values[1]))
        case "mod":
            let values = try nodeArguments(args, count: 2, name)
            return .node(values[0].mod(values[1]))
        case "mix":
            let values = try nodeArguments(args, count: 3, name)
            return .node(mix(values[0], values[1], values[2]))
        case "clamp":
            let values = try nodeArguments(args, count: 3, name)
            return .node(clamp(values[0], values[1], values[2]))
        case "saturate":
            return .node(saturate(try oneNode(args, name)))
        case "min":
            let values = try nodeArguments(args, atLeast: 2, name)
            let result = values.dropFirst().reduce(values[0]) { min($0, $1) }
            return .node(result)
        case "max":
            let values = try nodeArguments(args, atLeast: 2, name)
            let result = values.dropFirst().reduce(values[0]) { max($0, $1) }
            return .node(result)
        case "step":
            let values = try nodeArguments(args, count: 2, name)
            return .node(step(values[0], values[1]))
        case "smoothstep":
            let values = try nodeArguments(args, count: 3, name)
            return .node(smoothstep(values[0], values[1], values[2]))
        case "abs":
            return .node(abs(try oneNode(args, name)))
        case "sign":
            return .node(sign(try oneNode(args, name)))
        case "floor":
            return .node(floor(try oneNode(args, name)))
        case "ceil":
            return .node(ceil(try oneNode(args, name)))
        case "fract":
            return .node(fract(try oneNode(args, name)))
        case "sqrt":
            return .node(sqrt(try oneNode(args, name)))
        case "inverseSqrt":
            return .node(inverseSqrt(try oneNode(args, name)))
        case "sin":
            return .node(sin(try oneNode(args, name)))
        case "cos":
            return .node(cos(try oneNode(args, name)))
        case "tan":
            return .node(tan(try oneNode(args, name)))
        case "asin":
            return .node(asin(try oneNode(args, name)))
        case "acos":
            return .node(acos(try oneNode(args, name)))
        case "atan":
            if args.count == 2 {
                let values = try nodeArguments(args, count: 2, name)
                return .node(atan(values[0], values[1]))
            }
            return .node(atan(try oneNode(args, name)))
        case "sinh":
            return .node(sinh(try oneNode(args, name)))
        case "cosh":
            return .node(cosh(try oneNode(args, name)))
        case "tanh":
            return .node(tanh(try oneNode(args, name)))
        case "exp":
            return .node(exp(try oneNode(args, name)))
        case "exp2":
            return .node(exp2(try oneNode(args, name)))
        case "log":
            return .node(log(try oneNode(args, name)))
        case "log2":
            return .node(log2(try oneNode(args, name)))
        case "round":
            return .node(round(try oneNode(args, name)))
        case "trunc":
            return .node(trunc(try oneNode(args, name)))
        case "reciprocal":
            return .node(reciprocal(try oneNode(args, name)))
        case "oneMinus":
            return .node(oneMinus(try oneNode(args, name)))
        case "negate":
            return .node(negate(try oneNode(args, name)))
        case "degrees":
            return .node(degrees(try oneNode(args, name)))
        case "radians":
            return .node(radians(try oneNode(args, name)))
        case "normalize":
            return .node(normalize(try oneNode(args, name)))
        case "length":
            return .node(length(try oneNode(args, name)))
        case "lengthSq":
            return .node(lengthSq(try oneNode(args, name)))
        case "distance":
            let values = try nodeArguments(args, count: 2, name)
            return .node(distance(values[0], values[1]))
        case "dot":
            let values = try nodeArguments(args, count: 2, name)
            return .node(dot(values[0], values[1]))
        case "cross":
            let values = try nodeArguments(args, count: 2, name)
            return .node(cross(values[0], values[1]))
        case "pow":
            let values = try nodeArguments(args, count: 2, name)
            return .node(pow(values[0], values[1]))
        case "pow2":
            return .node(pow2(try oneNode(args, name)))
        case "pow3":
            return .node(pow3(try oneNode(args, name)))
        case "pow4":
            return .node(pow4(try oneNode(args, name)))
        case "reflect":
            let values = try nodeArguments(args, count: 2, name)
            return .node(reflect(values[0], values[1]))
        case "refract":
            let values = try nodeArguments(args, count: 3, name)
            return .node(refract(values[0], values[1], values[2]))
        case "difference":
            let values = try nodeArguments(args, count: 2, name)
            return .node(difference(values[0], values[1]))
        case "all":
            return .node(all(try oneNode(args, name)))
        case "any":
            return .node(any(try oneNode(args, name)))
        case "dFdx":
            return .node(dFdx(try oneNode(args, name)))
        case "dFdy":
            return .node(dFdy(try oneNode(args, name)))
        case "fwidth":
            return .node(fwidth(try oneNode(args, name)))
        case "transpose":
            return .node(transpose(try oneNode(args, name)))
        case "determinant":
            return .node(determinant(try oneNode(args, name)))
        case "inverse":
            return .node(inverse(try oneNode(args, name)))
        case "faceForward":
            let values = try nodeArguments(args, count: 3, name)
            return .node(faceForward(values[0], values[1], values[2]))
        case "transformDirection":
            let values = try nodeArguments(args, count: 2, name)
            return .node(transformDirection(values[0], values[1]))
        case "triNoise3D":
            let values = try nodeArguments(args, count: 3, name)
            return .node(tslGraphTriNoise3D.call(values))
        case "mx_fractal_noise_float":
            guard args.count >= 1, args.count <= 5 else {
                throw arityError(name, "1 to 5")
            }
            let position = try typedArgument(args[0], type: "vec3", function: name)
            let octaves =
                args.count > 1
                ? try typedArgument(args[1], type: "int", function: name) : int(3)
            let lacunarity =
                args.count > 2
                ? try typedArgument(args[2], type: "float", function: name) : float(2)
            let diminish =
                args.count > 3
                ? try typedArgument(args[3], type: "float", function: name) : float(0.5)
            let amplitude =
                args.count > 4
                ? try typedArgument(args[4], type: "float", function: name) : float(1)
            return .node(
                tslGraphFractalNoiseFloat.call([
                    position, octaves, lacunarity, diminish, amplitude,
                ])
            )
        case "mx_worley_noise_float":
            guard args.count >= 1, args.count <= 3 else {
                throw arityError(name, "1 to 3")
            }
            let position = try typedArgument(args[0], type: "vec3", function: name)
            let jitter =
                args.count > 1
                ? try typedArgument(args[1], type: "float", function: name) : float(1)
            let style =
                args.count > 2
                ? try typedArgument(args[2], type: "int", function: name) : int(0)
            return .node(tslGraphWorleyNoiseFloat.call([position, jitter, style]))
        default:
            let message = "TSLGraph: Unsupported function \(name)."
            ThreeCore.error(message)
            throw TSLGraphLoaderError(message)
        }
    }

    private func invokeColor(_ args: [TSLGraphValue]) throws -> TSLGraphValue {
        guard !args.isEmpty else { throw arityError("color", "1 or 3") }
        if args.count == 1 {
            switch args[0] {
            case .node(let node):
                return .node(color(node))
            case .number(let number):
                let rounded = number.rounded()
                guard rounded == number, number >= 0 else {
                    throw fail("Function color expects a hex number, string, or node.")
                }
                return .node(color(Int(rounded)))
            case .string(let string):
                return .node(color(Color(string)))
            default:
                throw fail("Function color does not accept \(args[0].kindDescription).")
            }
        }
        if args.count == 3 {
            let allNumbers = args.allSatisfy {
                if case .number = $0 { return true }
                return false
            }
            if allNumbers {
                let values = args.compactMap { value -> CGFloat? in
                    if case .number(let number) = value { return CGFloat(number) }
                    return nil
                }
                return .node(color(values[0], values[1], values[2]))
            }
            let values = try nodeArguments(args, count: 3, "color")
            return .node(color(vec3(values[0], values[1], values[2])))
        }
        throw arityError("color", "1 or 3")
    }

    private func arityError(_ name: String, _ expected: String) -> TSLGraphLoaderError {
        fail("Function \(name) expects \(expected) argument\(expected == "1" ? "" : "s").")
    }

    private func oneNode(_ args: [TSLGraphValue], _ name: String) throws -> Node {
        guard args.count == 1 else {
            throw fail("Function \(name) expects 1 argument.")
        }
        return try tslGraphAsNode(args[0], function: name)
    }

    private func nodeArguments(
        _ args: [TSLGraphValue],
        count: Int,
        _ name: String,
    ) throws -> [Node] {
        guard args.count == count else {
            throw arityError(name, String(count))
        }
        return try args.map { try tslGraphAsNode($0, function: name) }
    }

    private func nodeArguments(
        _ args: [TSLGraphValue],
        atLeast: Int,
        _ name: String,
    ) throws -> [Node] {
        guard args.count >= atLeast else {
            throw fail("Function \(name) expects at least \(atLeast) arguments.")
        }
        return try args.map { try tslGraphAsNode($0, function: name) }
    }

    private func typedArgument(
        _ value: TSLGraphValue,
        type: String,
        function: String,
    ) throws -> Node {
        if case .number(let number) = value {
            switch type {
            case "int": return int(Int(number))
            case "float": return float(CGFloat(number))
            case "bool": return bool(number != 0)
            case "vec2": return vec2(CGFloat(number), CGFloat(number))
            case "vec3": return vec3(CGFloat(number), CGFloat(number), CGFloat(number))
            case "vec4":
                let scalar = CGFloat(number)
                return vec4(scalar, scalar, scalar, scalar)
            default: break
            }
        }
        if case .boolean(let boolean) = value {
            if type == "bool" { return bool(boolean) }
        }
        let node = try tslGraphAsNode(value, function: function)
        switch type {
        case "int": return int(node)
        case "float": return node
        case "bool": return bool(node)
        default: return node
        }
    }
}

// MARK: - Native node functions

@MainActor
private let tslGraphTimeNode: Node = {
    let node = UniformNode(CGFloat(0), nodeType: "float", group: renderGroup())
    node.onRenderUpdate { [weak node] frame in node?.value = frame.time }
    return node
}()

private let tslGraphHashHelpers = """
    uint {name}_rotl32(uint x, int k) {
        return (x << uint(k)) | (x >> uint(32 - k));
    }
    uint {name}_bjmix(uint a, uint b, uint c) {
        a -= c; a ^= {name}_rotl32(c, 4);
        c += b; b -= a; b ^= {name}_rotl32(a, 6);
        a += c; c -= b; c ^= {name}_rotl32(b, 8);
        b += a; a -= c; a ^= {name}_rotl32(c, 16);
        c += b; b -= a; b ^= {name}_rotl32(a, 19);
        a += c; c -= b; c ^= {name}_rotl32(b, 4);
        b += a;
        return uint3(a, b, c);
    }
    uint {name}_bjfinal(uint a, uint b, uint c) {
        c ^= b; c -= {name}_rotl32(b, 14);
        a ^= c; a -= {name}_rotl32(c, 11);
        b ^= a; b -= {name}_rotl32(a, 25);
        c ^= b; c -= {name}_rotl32(b, 16);
        a ^= c; a -= {name}_rotl32(c, 4);
        b ^= a; b -= {name}_rotl32(a, 14);
        c ^= b; c -= {name}_rotl32(b, 24);
        return c;
    }
    uint {name}_hash3(int x, int y, int z) {
        uint seed = 0xdeadbeefu + 12u + 13u;
        return {name}_bjfinal(seed + uint(x), seed + uint(y), seed + uint(z));
    }
    float {name}_bits01(uint bits) {
        return float(bits) / float(0xffffffffu);
    }
    """

private let tslGraphPerlinHelpers =
    tslGraphHashHelpers + """

        float {name}_fade(float t) {
            return t * t * t * (t * (t * 6.0f - 15.0f) + 10.0f);
        }
        float {name}_grad3(uint h, float x, float y, float z) {
            uint masked = h & 15u;
            float u = (masked < 8u) ? x : y;
            float v = (masked < 4u) ? y : (((masked == 12u) || (masked == 14u)) ? x : z);
            return ((masked & 1u) != 0u ? -u : u) + ((masked & 2u) != 0u ? -v : v);
        }
        uint3 {name}_hashvec3(int x, int y, int z) {
            uint h = {name}_hash3(x, y, z);
            return uint3(h & 0xFFu, (h >> 8) & 0xFFu, (h >> 16) & 0xFFu);
        }
        float {name}_p1_3(float3 p) {
            int X = int(floor(p.x));
            int Y = int(floor(p.y));
            int Z = int(floor(p.z));
            float fx = p.x - float(X);
            float fy = p.y - float(Y);
            float fz = p.z - float(Z);
            float u = {name}_fade(fx);
            float v = {name}_fade(fy);
            float w = {name}_fade(fz);
            float v000 = {name}_grad3({name}_hash3(X, Y, Z), fx, fy, fz);
            float v100 = {name}_grad3({name}_hash3(X + 1, Y, Z), fx - 1.0f, fy, fz);
            float v010 = {name}_grad3({name}_hash3(X, Y + 1, Z), fx, fy - 1.0f, fz);
            float v110 = {name}_grad3({name}_hash3(X + 1, Y + 1, Z), fx - 1.0f, fy - 1.0f, fz);
            float v001 = {name}_grad3({name}_hash3(X, Y, Z + 1), fx, fy, fz - 1.0f);
            float v101 = {name}_grad3({name}_hash3(X + 1, Y, Z + 1), fx - 1.0f, fy, fz - 1.0f);
            float v011 = {name}_grad3({name}_hash3(X, Y + 1, Z + 1), fx, fy - 1.0f, fz - 1.0f);
            float v111 = {name}_grad3({name}_hash3(X + 1, Y + 1, Z + 1), fx - 1.0f, fy - 1.0f, fz - 1.0f);
            float result = mix(
                mix(mix(v000, v100, u), mix(v010, v110, u), v),
                mix(mix(v001, v101, u), mix(v011, v111, u), v),
                w
            );
            return 0.9820f * result;
        }
        """

private let tslGraphWorleyHelpers =
    tslGraphHashHelpers + """

        float {name}_cellfloat3(float3 p) {
            int ix = int(floor(p.x));
            int iy = int(floor(p.y));
            int iz = int(floor(p.z));
            return {name}_bits01({name}_hash3(ix, iy, iz));
        }
        float3 {name}_cellvec3(float3 p) {
            int ix = int(floor(p.x));
            int iy = int(floor(p.y));
            int iz = int(floor(p.z));
            uint seed = 0xdeadbeefu + (4u << 2) + 13u;
            uint a = seed + uint(ix);
            uint b = seed + uint(iy);
            uint c = seed + uint(iz);
            uint3 mixed = {name}_bjmix(a, b, c);
            uint h0 = {name}_bjfinal(mixed.x, mixed.y, mixed.z);
            uint h1 = {name}_bjfinal(mixed.x + 1u, mixed.y, mixed.z);
            uint h2 = {name}_bjfinal(mixed.x + 2u, mixed.y, mixed.z);
            return float3({name}_bits01(h0), {name}_bits01(h1), {name}_bits01(h2));
        }
        """

@MainActor
private let tslGraphTriNoise3D: FunctionNode = FunctionNode.native(
    "triNoise3D",
    inputs: [
        ("position", "vec3"),
        ("speed", "float"),
        ("time", "float"),
    ],
    returnType: "float",
    code: """
        float {name}_tri(float x) {
            return abs(fract(x) - 0.5f);
        }
        float3 {name}_tri3(float3 p) {
            return float3(
                {name}_tri(p.z + {name}_tri(p.y)),
                {name}_tri(p.z + {name}_tri(p.x)),
                {name}_tri(p.y + {name}_tri(p.x))
            );
        }
        float {name}(float3 position, float speed, float time) {
            float3 p = position;
            float z = 1.4f;
            float rz = 0.0f;
            float3 bp = p;
            for (int i = 0; i < 4; i++) {
                float3 dg = {name}_tri3(bp * 2.0f);
                p += dg + float3(time * (0.1f * speed));
                bp *= 1.8f;
                z *= 1.5f;
                p *= 1.2f;
                float t = {name}_tri(p.z + {name}_tri(p.x + {name}_tri(p.y)));
                rz += t / z;
                bp += 0.14f;
            }
            return rz;
        }
        """,
)

@MainActor
private let tslGraphFractalNoiseFloat: FunctionNode = FunctionNode.native(
    "mx_fractal_noise_float",
    inputs: [
        ("p", "vec3"),
        ("octaves", "int"),
        ("lacunarity", "float"),
        ("diminish", "float"),
        ("amplitude", "float"),
    ],
    returnType: "float",
    code: tslGraphPerlinHelpers + """

        float {name}(float3 p, int octaves, float lacunarity, float diminish, float amplitude) {
            float result = 0.0f;
            float amp = 1.0f;
            for (int i = 0; i < octaves; i++) {
                result += amp * {name}_p1_3(p);
                amp *= diminish;
                p *= lacunarity;
            }
            return result * amplitude;
        }
        """,
)

@MainActor
private let tslGraphWorleyNoiseFloat: FunctionNode = FunctionNode.native(
    "mx_worley_noise_float",
    inputs: [
        ("position", "vec3"),
        ("jitter", "float"),
        ("style", "int"),
    ],
    returnType: "float",
    code: tslGraphWorleyHelpers + """
        float {name}(float3 position, float jitter, int style) {
            int X = int(floor(position.x));
            int Y = int(floor(position.y));
            int Z = int(floor(position.z));
            float3 localpos = float3(
                position.x - float(X),
                position.y - float(Y),
                position.z - float(Z)
            );
            float sqdist = 1e6f;
            float3 minpos = float3(0.0f);
            for (int x = -1; x <= 1; x++) {
                for (int y = -1; y <= 1; y++) {
                    for (int z = -1; z <= 1; z++) {
                        float3 off = {name}_cellvec3(float3(float(X + x), float(Y + y), float(Z + z)));
                        off = (off - 0.5f) * jitter + 0.5f;
                        float3 cellpos = float3(float(x), float(y), float(z)) + off - localpos;
                        float dist = dot(cellpos, cellpos);
                        if (dist < sqdist) {
                            sqdist = dist;
                            minpos = cellpos;
                        }
                    }
                }
            }
            if (style == 1) {
                sqdist = {name}_cellfloat3(minpos + position);
            } else {
                sqdist = sqrt(sqdist);
            }
            return sqdist;
        }
        """,
)
