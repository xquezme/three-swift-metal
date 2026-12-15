import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// Possible shader stages for node builds.
public enum NodeShaderStage: String, Sendable, CaseIterable {
    /// The vertex shader stage.
    case vertex
    /// The fragment shader stage.
    case fragment
    /// The compute stage, reserved for future compute support.
    case compute
}

/// Update timing for a node's update callbacks.
public enum NodeUpdateType: String, Sendable, CaseIterable {
    /// No automatic update.
    case none
    /// Updated once per frame.
    case frame
    /// Updated once per render call.
    case render
    /// Updated once per rendered object.
    case object
}

/// Data type names used by the node system.
public enum NodeType: Sendable {
    /// Boolean type name.
    public static let boolean = "bool"
    /// Integer type name.
    public static let integer = "int"
    /// Unsigned integer type name.
    public static let unsignedInteger = "uint"
    /// CGFloat type name.
    public static let float = "float"
    /// Two-dimensional float vector type name.
    public static let vector2 = "vec2"
    /// Three-dimensional float vector type name.
    public static let vector3 = "vec3"
    /// Four-dimensional float vector type name.
    public static let vector4 = "vec4"
    /// Two-by-two matrix type name.
    public static let matrix2 = "mat2"
    /// Three-by-three matrix type name.
    public static let matrix3 = "mat3"
    /// Four-by-four matrix type name.
    public static let matrix4 = "mat4"
}

/// Storage access qualifiers, reserved for compute and storage nodes.
public enum NodeAccess: String, Sendable, CaseIterable {
    /// Read-only access.
    case readOnly
    /// Write-only access.
    case writeOnly
    /// Read-write access.
    case readWrite
}

/// The build stage currently processed by a node builder.
public enum NodeBuildStage: String, Sendable, CaseIterable {
    /// Prepare output nodes.
    case setup
    /// Analyze the graph.
    case analyze
    /// Generate shader code.
    case generate
}

/// Vector component suffixes accepted by swizzles.
public let vectorComponents = ["x", "y", "z", "w"]

/// Default build stages in execution order.
public let defaultBuildStages: [NodeBuildStage] = [.setup, .analyze, .generate]

/// Default shader stages in execution order.
public let defaultShaderStages: [NodeShaderStage] = [.fragment, .vertex]

/// Computes a stable 53-bit hash from a string.
public func hashString(_ value: String) -> Int {
    var h1: UInt32 = 0xdead_beef
    var h2: UInt32 = 0x41c6_ce57
    for scalar in value.unicodeScalars {
        let ch = UInt32(scalar.value)
        h1 = (h1 ^ ch) &* 2_654_435_761
        h2 = (h2 ^ ch) &* 1_597_334_677
    }
    h1 = (h1 ^ (h1 >> 16)) &* 2_246_822_507
    h1 ^= (h2 ^ (h2 >> 13)) &* 3_266_489_909
    h2 = (h2 ^ (h2 >> 16)) &* 2_246_822_507
    h2 ^= (h1 ^ (h1 >> 13)) &* 3_266_489_909
    return Int(UInt64(4_294_967_296) * UInt64(0x1fffff & h2) + UInt64(h1))
}

/// Computes a stable 53-bit hash from an integer array.
public func hashArray(_ values: [Int]) -> Int {
    var h1: UInt32 = 0xdead_beef
    var h2: UInt32 = 0x41c6_ce57
    for value in values {
        let v = UInt32(truncatingIfNeeded: value)
        h1 = (h1 ^ v) &* 2_654_435_761
        h2 = (h2 ^ v) &* 1_597_334_677
    }
    h1 = (h1 ^ (h1 >> 16)) &* 2_246_822_507
    h1 ^= (h2 ^ (h2 >> 13)) &* 3_266_489_909
    h2 = (h2 ^ (h2 >> 16)) &* 2_246_822_507
    h2 ^= (h1 ^ (h1 >> 13)) &* 3_266_489_909
    return Int(UInt64(4_294_967_296) * UInt64(0x1fffff & h2) + UInt64(h1))
}

/// Computes a stable 53-bit hash from a list of integers.
public func hash(_ params: Int...) -> Int {
    hashArray(params)
}

/// Returns the node data type for a component count.
public func getTypeFromLength(_ length: Int) -> String? {
    switch length {
    case 1: return "float"
    case 2: return "vec2"
    case 3: return "vec3"
    case 4: return "vec4"
    case 9: return "mat3"
    case 16: return "mat4"
    default: return nil
    }
}

/// Returns the number of scalar components for a node type.
public func getLengthFromType(_ type: String) -> Int {
    if type == "float" || type == "int" || type == "uint" || type == "bool" {
        return 1
    }
    if type == "vec2" { return 2 }
    if type == "vec3" || type == "color" { return 3 }
    if type == "vec4" { return 4 }
    if type == "mat2" { return 4 }
    if type == "mat3" { return 9 }
    if type == "mat4" { return 16 }
    if type.hasSuffix("vec2") { return 2 }
    if type.hasSuffix("vec3") { return 3 }
    if type.hasSuffix("vec4") { return 4 }
    return 1
}

/// Returns the scalar component type for a node type.
public func getComponentType(_ type: String) -> String {
    if type.hasPrefix("ivec") || type == "int" { return "int" }
    if type.hasPrefix("uvec") || type == "uint" { return "uint" }
    if type.hasPrefix("bvec") || type == "bool" { return "bool" }
    return "float"
}

/// Returns the MSL-style memory length in four-byte elements.
public func getMemoryLengthFromType(_ type: String) -> Int {
    if type == "mat3" { return 12 }
    if type == "mat4" { return 16 }
    if type == "mat2" { return 4 }
    return max(1, getLengthFromType(type))
}

/// Returns the alignment requirement in four-byte elements.
public func getAlignmentFromType(_ type: String) -> Int {
    if type == "vec2" || type == "ivec2" || type == "uvec2" || type == "bvec2" || type == "mat2" {
        return 2
    }
    if type == "vec3" || type == "vec4" || type == "mat3" || type == "mat4"
        || type.hasSuffix("vec3") || type.hasSuffix("vec4")
    {
        return 4
    }
    return 1
}

/// Infers a node type name from a Swift value.
@MainActor
public func getValueType(_ value: Any?) -> String? {
    guard let value else { return nil }
    if value is Node { return "node" }
    switch value {
    case is Bool: return "bool"
    case is CGFloat, is Double: return "float"
    case is Int, is Int32, is Int64: return "int"
    case is UInt, is UInt32, is UInt64: return "uint"
    case is String: return "string"
    case is Vector2: return "vec2"
    case is Vector3: return "vec3"
    case is Vector4: return "vec4"
    case is Matrix2: return "mat2"
    case is Matrix3: return "mat3"
    case is Matrix4: return "mat4"
    case is Color: return "color"
    case is Texture: return "texture"
    default: return nil
    }
}

/// Returns the sampled value type for a texture.
@MainActor
public func getTextureType(_ texture: Texture) -> String {
    if texture is DepthTexture { return "float" }
    switch texture.format {
    case RGBAFormat:
        return texture.type == UnsignedIntType ? "uvec4" : (texture.type == IntType ? "ivec4" : "vec4")
    case RGBFormat:
        return "vec3"
    case RGFormat:
        return "vec2"
    case RedFormat, AlphaFormat:
        return "float"
    default:
        return "vec4"
    }
}

/// Creates a default Swift value for a node type.
@MainActor
public func getValueFromType(_ type: String, _ params: [Any] = []) -> Any? {
    if params.count == 1 {
        let first = CGFloat(truncatingValue: params[0])
        if type.hasSuffix("vec2") { return Vector2(first, first) }
        if type.hasSuffix("vec3") { return Vector3(first, first, first) }
        if type.hasSuffix("vec4") { return Vector4(first, first, first, first) }
    }
    if type == "color" { return Color(0xffffff) }
    if type.hasSuffix("vec2") { return Vector2() }
    if type.hasSuffix("vec3") { return Vector3() }
    if type.hasSuffix("vec4") { return Vector4() }
    if type == "mat2" { return Matrix2() }
    if type == "mat3" { return Matrix3() }
    if type == "mat4" { return Matrix4() }
    if type == "bool" { return params.first as? Bool ?? false }
    if type == "int" { return params.first as? Int ?? 0 }
    if type == "uint" { return params.first as? UInt ?? 0 }
    if type == "float" { return params.first.map { CGFloat(truncatingValue: $0) } ?? CGFloat(0) }
    if type == "string" { return params.first as? String ?? "" }
    return nil
}

extension CGFloat {
    @MainActor
    init(truncatingValue value: Any) {
        switch value {
        case let value as CGFloat: self = value
        case let value as Double: self = CGFloat(value)
        case let value as Int: self = CGFloat(value)
        case let value as UInt: self = CGFloat(value)
        case let value as Bool: self = value ? 1 : 0
        default: self = 0
        }
    }
}

/// Errors raised while building a node graph.
@ThreeMemberwiseInit
public struct NodeError: Error, LocalizedError, Sendable, Equatable {
    /// The diagnostic message.
    @ThreeInit(label: "_")
    public let message: String
    /// An optional stack trace captured when the error was created.
    @ThreeInit(default: nil)
    public let stackTrace: String?

    public var errorDescription: String? { message }
}

/// Injected native shader code registered with a node builder.
@ThreeMemberwiseInit
public struct NodeCode: Sendable, Equatable {
    /// The code name.
    public let name: String
    /// The node type produced by the code.
    public let type: String
    /// The native shader source.
    @ThreeInit(default: "")
    public var code: String
}

/// Internal cache for data associated with nodes during a build.
@MainActor
public final class NodeCache {
    private static var nextID = 0
    /// The cache identifier.
    public let id: Int
    private var storage: [ObjectIdentifier: Any] = [:]
    /// An optional parent cache consulted on misses.
    public let parent: NodeCache?

    /// Creates a cache with an optional parent.
    public init(parent: NodeCache? = nil) {
        id = NodeCache.nextID
        NodeCache.nextID += 1
        self.parent = parent
    }

    /// Returns cached data for a node.
    public func getData(_ node: Node) -> Any? {
        if let value = storage[ObjectIdentifier(node)] {
            return value
        }
        return parent?.getData(node)
    }

    /// Stores data for a node.
    public func setData(_ node: Node, _ data: Any?) {
        storage[ObjectIdentifier(node)] = data
    }

    /// Removes all cached entries.
    public func clear() {
        storage.removeAll()
    }
}

/// Tracks frame timing and update scheduling for node graphs.
@MainActor
public final class NodeFrame {
    /// The elapsed time in seconds.
    public var time: CGFloat = 0
    /// The active render target supplied by the renderer.
    public var renderTarget: AnyObject?
    /// The active canvas target supplied by the renderer.
    public var canvasTarget: AnyObject?
    /// The renderer adapter bound to this frame.
    public var renderer: (any WebGLNodesRenderer)?
    /// The material being built or rendered.
    public var material: Material?
    /// The active camera.
    public var camera: Object3D?
    /// The active object.
    public var object: Object3D?
    /// The active scene.
    public var scene: Object3D?
    /// The delta time in seconds.
    public var deltaTime: CGFloat = 0
    /// The frame identifier.
    public var frameId: Int = 0
    /// The render identifier.
    public var renderId: Int = 0
    private var updateMap: [ObjectIdentifier: (frame: Int, render: Int)] = [:]
    private var updateBeforeMap: [ObjectIdentifier: (frame: Int, render: Int)] = [:]
    private var updateAfterMap: [ObjectIdentifier: (frame: Int, render: Int)] = [:]

    /// Creates a node frame.
    public init() {}

    /// Advances the frame counters and invokes pending updates.
    public func update() {
        frameId += 1
    }

    /// Invokes a node's update callback according to its update type.
    public func updateNode(_ node: Node) {
        let type = node.getUpdateType(self)
        guard type != .none else { return }
        if type == .frame {
            if updateMap[ObjectIdentifier(node)]?.frame == frameId { return }
            updateMap[ObjectIdentifier(node)] = (frameId, renderId)
        } else if type == .render {
            if updateMap[ObjectIdentifier(node)]?.render == renderId { return }
            updateMap[ObjectIdentifier(node)] = (frameId, renderId)
        }
        node.update(self)
    }

    /// Invokes a node's before-update callback according to its update type.
    public func updateBeforeNode(_ node: Node) {
        let type = node.getUpdateBeforeType(self)
        guard type != .none else { return }
        if type == .frame {
            if updateBeforeMap[ObjectIdentifier(node)]?.frame == frameId { return }
            updateBeforeMap[ObjectIdentifier(node)] = (frameId, renderId)
        } else if type == .render {
            if updateBeforeMap[ObjectIdentifier(node)]?.render == renderId { return }
            updateBeforeMap[ObjectIdentifier(node)] = (frameId, renderId)
        }
        node.updateBefore(self)
    }

    /// Invokes a node's after-update callback according to its update type.
    public func updateAfterNode(_ node: Node) {
        let type = node.getUpdateAfterType(self)
        guard type != .none else { return }
        if type == .frame {
            if updateAfterMap[ObjectIdentifier(node)]?.frame == frameId { return }
            updateAfterMap[ObjectIdentifier(node)] = (frameId, renderId)
        } else if type == .render {
            if updateAfterMap[ObjectIdentifier(node)]?.render == renderId { return }
            updateAfterMap[ObjectIdentifier(node)] = (frameId, renderId)
        }
        node.updateAfter(self)
    }
}

/// Describes an input of a node function.
@ThreeMemberwiseInit
public struct NodeFunctionInput: Sendable, Equatable {
    /// The input type.
    public var type: String
    /// The input name.
    public var name: String
    /// The array element count for array inputs.
    @ThreeInit(default: nil)
    public var count: Int?
    /// The parameter qualifier.
    @ThreeInit(default: "")
    public var qualifier: String
    /// Whether the parameter is constant.
    @ThreeInit(default: false)
    public var isConst: Bool
}

/// Base class for native node functions.
@MainActor
open class NodeFunction {
    /// The return type.
    public let type: String
    /// The function inputs.
    public let inputs: [NodeFunctionInput]
    /// The function name.
    public var name: String
    /// An optional precision qualifier.
    public var precision: String

    /// Creates a node function.
    public init(type: String, inputs: [NodeFunctionInput], name: String = "", precision: String = "") {
        self.type = type
        self.inputs = inputs
        self.name = name
        self.precision = precision
    }

    /// Returns the native shader code for the function.
    open func getCode(_ name: String) -> String {
        ""
    }
}

/// Parses node function source into a `NodeFunction`.
@MainActor
open class NodeParser {
    /// Creates a parser.
    public init() {}

    /// Parses the source into a node function.
    open func parseFunction(_ source: String) throws -> NodeFunction {
        throw NodeError("NodeParser.parseFunction(_:) is not implemented by the base parser.")
    }
}

/// A uniform value registered by a node builder.
@MainActor
public final class NodeUniform {
    /// The uniform name in the shader.
    public var name: String
    /// The node type.
    public var type: String
    /// The node that owns the value.
    public var node: Node?
    /// The current value.
    public var value: Any

    /// Creates a node uniform.
    public init(name: String, type: String, node: Node? = nil, value: Any) {
        self.name = name
        self.type = type
        self.node = node
        self.value = value
    }
}

/// Describes a generated shader variable.
@ThreeMemberwiseInit
public struct NodeVar: Sendable, Equatable {
    /// The variable name in the shader.
    public var name: String
    /// The variable type.
    public var type: String
    /// The array count for array variables.
    @ThreeInit(default: nil)
    public var count: Int?
}

/// Describes an interpolated varying passed between stages.
@ThreeMemberwiseInit
public struct NodeVarying: Sendable, Equatable {
    /// The varying name in the shader.
    public var name: String
    /// The varying type.
    public var type: String
    /// The array count for array varyings.
    @ThreeInit(default: nil)
    public var count: Int?
}

/// Describes a vertex attribute consumed by a shader.
@ThreeMemberwiseInit
public struct NodeAttribute: Sendable, Equatable {
    /// The attribute name in the shader.
    public var name: String
    /// The attribute type.
    public var type: String
}

/// Describes a generated structure type.
@MainActor
public final class StructType {
    /// The structure name.
    public var name: String
    /// The member names and types.
    public var members: [StructMember]
    /// Whether the structure is used as an output structure.
    public var output: Bool

    /// A structure member.
    @ThreeMemberwiseInit
    public struct StructMember: Sendable, Equatable {
        /// The member name.
        public var name: String
        /// The member type.
        public var type: String
    }

    /// Creates a structure type.
    public init(name: String, members: [StructMember], output: Bool = false) {
        self.name = name
        self.members = members
        self.output = output
    }
}

/// Base class for all nodes in a node graph.
@MainActor
open class Node: EventDispatcher {
    private static var nextID = 0

    /// The unique node identifier.
    public let id: Int
    /// The node result type, such as `float` or `vec3`.
    public var nodeType: String?
    /// The update timing of `update(_:)`.
    public var updateType: NodeUpdateType = .none
    /// The update timing of `updateBefore(_:)`.
    public var updateBeforeType: NodeUpdateType = .none
    /// The update timing of `updateAfter(_:)`.
    public var updateAfterType: NodeUpdateType = .none
    /// The node version, incremented by `needsUpdate`.
    public var version = 0
    /// The optional node name.
    public var name = ""
    /// Whether the node is global and declared once.
    public var global = false
    /// Whether parents are tracked during the build.
    public var parents = false
    /// Whether the node can be assigned.
    public var assignable = false
    /// An optional debugging stack trace.
    public var stackTrace: String?
    /// The cached cache key.
    private var cachedCacheKey: Int?
    private var cachedCacheKeyVersion = -1
    private var cachedUUID: String?
    private var updateHandler: ((NodeFrame) -> Void)?
    private var updateBeforeHandler: ((NodeFrame) -> Void)?
    private var updateAfterHandler: ((NodeFrame) -> Void)?

    /// Creates a node with an optional result type.
    public init(_ nodeType: String? = nil) {
        self.id = Node.nextID
        Node.nextID += 1
        self.nodeType = nodeType
        super.init()
    }

    /// Whether this object is a node.
    public var isNode: Bool { true }

    /// The node class name.
    public var type: String { String(describing: Swift.type(of: self)) }

    /// The node UUID, created lazily.
    public var uuid: String {
        if let cachedUUID { return cachedUUID }
        let generated = MathUtils.generateUUID()
        cachedUUID = generated
        return generated
    }

    /// Setting this property to `true` increments the node version.
    public var needsUpdate: Bool {
        get { false }
        set {
            if newValue {
                version += 1
            }
        }
    }

    /// Whether the node allows temporary caching in a variable.
    open func isCacheable(_ builder: NodeBuilder) -> Bool { true }

    /// Returns a custom component of the node cache key.
    open func customCacheKey() -> Int { id }

    /// Returns the child nodes referenced by this node.
    open func childNodes() -> [Node] { [] }

    /// Returns child nodes for traversal.
    public func getChildren() -> [Node] { childNodes() }

    /// Traverses this node and its children in depth-first order.
    public func traverse(_ callback: (Node) -> Void) {
        var visited: Set<ObjectIdentifier> = []
        func visit(_ node: Node) {
            let key = ObjectIdentifier(node)
            if visited.contains(key) { return }
            visited.insert(key)
            callback(node)
            for child in node.childNodes() {
                visit(child)
            }
        }
        visit(self)
    }

    /// Returns the node cache key with optional forced recomputation.
    public func getCacheKey(force: Bool = false) -> Int {
        let shouldForce = force || cachedCacheKeyVersion != version
        if shouldForce || cachedCacheKey == nil {
            var values: [Int] = []
            for child in childNodes() {
                values.append(hashString(child.name))
                values.append(child.getCacheKey(force: shouldForce))
            }
            cachedCacheKey = hash(hashArray(values), customCacheKey())
            cachedCacheKeyVersion = version
        }
        return cachedCacheKey ?? id
    }

    /// Returns the node hash used to share equal nodes.
    open func getHash(_ builder: NodeBuilder) -> String {
        name.isEmpty ? String(id) : "\(name)#\(id)"
    }

    /// Returns an element of an array-like node by index.
    open func element(_ index: Int) -> ArrayElementNode {
        ArrayElementNode(self, index)
    }

    /// Returns an element of an array-like node by index node.
    open func element(_ index: Node) -> ArrayElementNode {
        ArrayElementNode(self, index)
    }

    /// Returns the node scope.
    open func getScope() -> Node { self }

    /// Returns the update type for this node.
    open func getUpdateType(_ frame: NodeFrame? = nil) -> NodeUpdateType { updateType }

    /// Returns the before-update type for this node.
    open func getUpdateBeforeType(_ frame: NodeFrame? = nil) -> NodeUpdateType { updateBeforeType }

    /// Returns the after-update type for this node.
    open func getUpdateAfterType(_ frame: NodeFrame? = nil) -> NodeUpdateType { updateAfterType }

    /// Returns the node result type.
    open func getNodeType(_ builder: NodeBuilder) -> String {
        nodeType ?? "void"
    }

    /// Returns the scalar element type of this node.
    open func getElementType(_ builder: NodeBuilder) -> String {
        getComponentType(getNodeType(builder))
    }

    /// Returns a member type for structures.
    open func getMemberType(_ builder: NodeBuilder, _ name: String) -> String { "void" }

    /// Returns whether this node is global.
    open func isGlobal(_ builder: NodeBuilder) -> Bool { global }

    /// Marks this node as assignable and returns it.
    @discardableResult
    open func toAssignable() -> Self {
        assignable = true
        return self
    }

    /// Installs an update callback and update type.
    @discardableResult
    public func onUpdate(
        _ callback: @escaping @MainActor (NodeFrame) -> Void,
        _ updateType: NodeUpdateType = .frame,
    ) -> Self {
        self.updateType = updateType
        updateHandler = callback
        return self
    }

    /// Installs a per-frame update callback.
    @discardableResult
    public func onFrameUpdate(_ callback: @escaping @MainActor (NodeFrame) -> Void) -> Self {
        onUpdate(callback, .frame)
    }

    /// Installs a per-render update callback.
    @discardableResult
    public func onRenderUpdate(_ callback: @escaping @MainActor (NodeFrame) -> Void) -> Self {
        onUpdate(callback, .render)
    }

    /// Installs a per-object update callback.
    @discardableResult
    public func onObjectUpdate(_ callback: @escaping @MainActor (NodeFrame) -> Void) -> Self {
        onUpdate(callback, .object)
    }

    /// Invokes the node update callback.
    open func update(_ frame: NodeFrame) {
        updateHandler?(frame)
    }

    /// Invokes the node before-update callback.
    open func updateBefore(_ frame: NodeFrame) {
        updateBeforeHandler?(frame)
    }

    /// Invokes the node after-update callback.
    open func updateAfter(_ frame: NodeFrame) {
        updateAfterHandler?(frame)
    }

    /// Prepares output nodes during the setup stage.
    open func setup(_ builder: NodeBuilder) -> Node? { nil }

    /// Analyzes the node graph during the analyze stage.
    open func analyze(_ builder: NodeBuilder, _ output: Node? = nil) {}

    /// Generates the shader snippet for this node.
    ///
    /// Subclasses return an expression in the node's natural type. The builder converts it to a
    /// requested output type and records any compiler diagnostics.
    open func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if let nodeType {
            return builder.generateConst(nodeType)
        }
        builder.recordError("Node.\(type) does not generate shader code.")
        return "0.0"
    }

    /// Builds this node and returns a shader snippet formatted for `outputType`.
    public func build(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let natural = getNodeType(builder)
        if natural == "void" && outputType == nil {
            _ = generate(builder, "void")
            return ""
        }
        let cacheable = isCacheable(builder)
        if cacheable, let cached = builder.cachedSnippet(self, output: outputType) {
            return cached
        }
        let snippet = generate(builder, outputType ?? natural)
        let result = builder.format(snippet, from: natural, to: outputType)
        if cacheable {
            builder.cacheSnippet(self, output: outputType, result)
        }
        return result
    }

    /// Dispatches the `dispose` event.
    public func dispose() {
        dispatchEvent(Event("dispose"))
    }
}
