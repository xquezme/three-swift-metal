import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeTextures

// MARK: - Constants and value helpers

private let materialXDefaultDocumentColorSpace = "lin_rec709"
private let materialXIdentityMat3Values: [CGFloat] = [1, 0, 0, 0, 1, 0, 0, 0, 1]
private let materialXIdentityMat4Values: [CGFloat] = [
    1, 0, 0, 0,
    0, 1, 0, 0,
    0, 0, 1, 0,
    0, 0, 0, 1,
]
private let materialXMatrixInverseEpsilon: CGFloat = 1e-8
private let materialXOutputChannels: [String: Int] = [
    "outx": 0, "outr": 0,
    "outy": 1, "outg": 1,
    "outz": 2, "outb": 2,
    "outw": 3, "outa": 3,
]
private let materialXBooleanOperatorOps: Set<String> = [
    "&&", "||", "^^", "!", "==", "!=", "<", ">", "<=", ">=",
]
private let materialXScalarTypes: Set<String> = ["boolean", "integer", "float"]
private let materialXThreeComponentTypes: Set<String> = [
    "vector2", "vector3", "vector4", "color3", "color4",
]

private func materialXNodePath(name: String?, parentPath: String) -> String {
    if parentPath.isEmpty {
        return name ?? ""
    }
    return parentPath + "/" + (name ?? "null")
}

private func materialXParseValueVector(_ value: String) -> [CGFloat] {
    value.split { character in
        character == "," || character == "|" || character.isWhitespace
    }.map { part in
        CGFloat(String(part)) ?? CGFloat.nan
    }
}

@MainActor
private func materialXCreateMatrixNode(size: Int, values: [CGFloat]) -> Node? {
    let expectedLength = size * size
    guard values.count == expectedLength else { return nil }
    var reordered: [CGFloat] = []
    reordered.reserveCapacity(expectedLength)
    for row in 0..<size {
        for column in 0..<size {
            reordered.append(values[column * size + row])
        }
    }
    if size == 3 {
        return mat3(
            Matrix3(
                reordered[0],
                reordered[1],
                reordered[2],
                reordered[3],
                reordered[4],
                reordered[5],
                reordered[6],
                reordered[7],
                reordered[8],
            )
        )
    }
    return mat4(
        Matrix4(
            reordered[0],
            reordered[1],
            reordered[2],
            reordered[3],
            reordered[4],
            reordered[5],
            reordered[6],
            reordered[7],
            reordered[8],
            reordered[9],
            reordered[10],
            reordered[11],
            reordered[12],
            reordered[13],
            reordered[14],
            reordered[15],
        )
    )
}

@MainActor
private func materialXCreateMatrixNodeFromRowMajor(size: Int, values: [CGFloat]) -> Node? {
    guard values.count == size * size else { return nil }
    if size == 3 {
        return mat3(
            Matrix3(
                values[0],
                values[1],
                values[2],
                values[3],
                values[4],
                values[5],
                values[6],
                values[7],
                values[8],
            )
        )
    }
    return mat4(
        Matrix4(
            values[0],
            values[1],
            values[2],
            values[3],
            values[4],
            values[5],
            values[6],
            values[7],
            values[8],
            values[9],
            values[10],
            values[11],
            values[12],
            values[13],
            values[14],
            values[15],
        )
    )
}

private func materialXHasDefaultValue(_ input: MaterialXNodeDefInput) -> Bool {
    guard let value = input.value else { return false }
    return !value.isEmpty || input.type == "string"
}

@MainActor
private func materialXCreateStringNode(_ value: String) -> Node {
    ConstNode(value, nodeType: "string")
}

@MainActor
private func materialXCreateValueNode(type: String?, value: String) -> Node {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    switch type {
    case "boolean":
        let normalized = trimmed.lowercased()
        return bool(normalized == "true" || normalized == "1")
    case "matrix33":
        if let node = materialXCreateMatrixNode(size: 3, values: materialXParseValueVector(trimmed)) {
            return node
        }
        return mat3()
    case "matrix44":
        if let node = materialXCreateMatrixNode(size: 4, values: materialXParseValueVector(trimmed)) {
            return node
        }
        return mat4()
    case "string", "filename":
        return materialXCreateStringNode(trimmed)
    case "integer":
        let values = materialXParseValueVector(trimmed)
        let first = values.first ?? 0
        return int(first.isFinite ? Int(first) : 0)
    case "float":
        let values = materialXParseValueVector(trimmed)
        return float(values.first ?? 0)
    case "vector2":
        let values = materialXParseValueVector(trimmed)
        if values.count >= 2 { return vec2(values[0], values[1]) }
        if let first = values.first { return vec2(first, first) }
        return vec2()
    case "vector3":
        let values = materialXParseValueVector(trimmed)
        if values.count >= 3 { return vec3(values[0], values[1], values[2]) }
        if let first = values.first { return vec3(first, first, first) }
        return vec3()
    case "color3":
        let values = materialXParseValueVector(trimmed)
        if values.count >= 3 { return color(values[0], values[1], values[2]) }
        if let first = values.first { return color(first, first, first) }
        return color(0, 0, 0)
    case "vector4", "color4":
        let values = materialXParseValueVector(trimmed)
        if values.count >= 4 { return vec4(values[0], values[1], values[2], values[3]) }
        if values.count == 3 { return vec4(values[0], values[1], values[2], 0) }
        if let first = values.first { return vec4(first, first, first, first) }
        return vec4()
    default:
        return float(0)
    }
}

@MainActor
private func materialXElementNode(_ node: Node, _ index: Int) -> Node {
    let components = ["x", "y", "z", "w"]
    let safeIndex = max(0, min(index, components.count - 1))
    return SplitNode(node, components: components[safeIndex])
}

@MainActor
private func materialXToVec3Channels(_ node: Node) -> Node {
    vec3(
        materialXElementNode(node, 0),
        materialXElementNode(node, 1),
        materialXElementNode(node, 2),
    )
}

@MainActor
private func materialXZeroNodeForType(_ type: String?) -> Node {
    switch type {
    case "vector2": return vec2(0, 0)
    case "vector3", "color3": return vec3(0, 0, 0)
    case "vector4", "color4": return vec4(0, 0, 0, 0)
    default: return float(0)
    }
}

@MainActor
private func materialXToTextureDefaultNode(_ node: Node, type: String?) -> Node {
    switch type {
    case "vector2":
        return vec4(
            materialXElementNode(node, 0),
            materialXElementNode(node, 1),
            float(0),
            float(1),
        )
    case "vector3", "color3":
        return vec4(
            materialXElementNode(node, 0),
            materialXElementNode(node, 1),
            materialXElementNode(node, 2),
            float(1),
        )
    case "vector4", "color4":
        return ConvertNode(node, convertTo: "vec4")
    default:
        return vec4(node, float(0), float(0), float(1))
    }
}

@MainActor
private func materialXStringValue(_ node: Node?) -> String? {
    guard let node else { return nil }
    if let constant = node as? ConstNode, let value = constant.value as? String {
        return value
    }
    return nil
}

@MainActor
private func materialXConstantNumber(_ value: Any?) -> CGFloat? {
    switch value {
    case let value as CGFloat: return value
    case let value as Double: return CGFloat(value)
    case let value as Int: return CGFloat(value)
    case let value as UInt: return CGFloat(value)
    case let value as Bool: return value ? 1 : 0
    case let value as NSNumber: return value.doubleValue
    default: return nil
    }
}

@MainActor
private func materialXGetConstNumber(_ node: Node?) -> CGFloat? {
    guard let node else { return nil }
    if let constant = node as? ConstNode {
        return materialXConstantNumber(constant.value)
    }
    if let convert = node as? ConvertNode {
        return materialXGetConstNumber(convert.node)
    }
    if let vector = node as? Vector2Node, let value = vector.value {
        return abs(value.x - value.y) <= 1e-6 ? value.x : nil
    }
    if let vector = node as? Vector3Node, let value = vector.value {
        return (abs(value.x - value.y) <= 1e-6 && abs(value.y - value.z) <= 1e-6) ? value.x : nil
    }
    if let vector = node as? Vector4Node, let value = vector.value {
        let equalXYZ = abs(value.x - value.y) <= 1e-6 && abs(value.y - value.z) <= 1e-6
        return equalXYZ ? value.x : nil
    }
    return nil
}

@MainActor
private func materialXGetConstInt(_ node: Node?) -> Int? {
    guard let number = materialXGetConstNumber(node) else { return nil }
    return Int(number)
}

@MainActor
private func materialXIsMeaningfulNode(_ node: Node?, target: CGFloat = 0) -> Bool {
    guard let node else { return false }
    guard let number = materialXGetConstNumber(node) else { return true }
    return abs(number - target) > 1e-6
}

@MainActor
private func materialXIsEffectivelyZero(_ node: Node?) -> Bool {
    guard let node else { return true }
    guard let number = materialXGetConstNumber(node) else { return false }
    return abs(number) <= 1e-6
}

@MainActor
private func materialXToBooleanNode(_ node: Node) -> Node {
    if node.nodeType == "bool" { return node }
    if let operatorNode = node as? OperatorNode, materialXBooleanOperatorOps.contains(operatorNode.op) {
        return node
    }
    if let constant = node as? ConstNode {
        if let value = constant.value as? Bool { return bool(value) }
        if let number = materialXConstantNumber(constant.value) { return bool(number != 0) }
        if let value = constant.value as? String {
            let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return bool(normalized == "true" || normalized == "1")
        }
    }
    return node.notEqual(float(0))
}

@MainActor
private func materialXNormalizeSpaceName(_ value: String?, fallback: String = "world") -> String {
    guard let value else { return fallback }
    let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if normalized.isEmpty { return fallback }
    if normalized == "world" { return "world" }
    if normalized == "object" || normalized == "model" { return "object" }
    return fallback
}

@MainActor
private func materialXFlipUvY(_ uvNode: Node) -> Node {
    vec2(materialXElementNode(uvNode, 0), float(1).sub(materialXElementNode(uvNode, 1)))
}

@MainActor
private func materialXIdentityUv(_ uvNode: Node) -> Node {
    uvNode
}

@MainActor
private func materialXFlipUvYSpace(_ uvNode: Node) -> Node {
    materialXFlipUvY(uvNode)
}

@MainActor
private func materialXIdentityUvSpace(_ uvNode: Node) -> Node {
    materialXIdentityUv(uvNode)
}

@MainActor
private func materialXViewDirection(_ space: String?) -> Node {
    let outputSpace = materialXNormalizeSpaceName(space, fallback: "world")
    let worldDirection = positionWorld().sub(cameraPosition()).normalize()
    if outputSpace == "world" {
        return worldDirection
    }
    return worldDirection.mul(MaterialXMatrix3FromMatrix4Node(modelWorldMatrix())).normalize()
}

@MainActor
private func materialXGeomPropNode(_ name: String, helper: @escaping MaterialXUVSpaceFunction) -> Node? {
    if let range = name.range(of: #"^UV(\d+)$"#, options: .regularExpression) {
        let digits = name[range].dropFirst(2)
        if let index = Int(digits) {
            return helper(uv(index))
        }
    }
    switch name {
    case "Pobject": return positionLocal()
    case "Pworld": return positionWorld()
    case "Nobject": return normalLocal()
    case "Nworld": return normalWorld()
    case "Tobject": return attribute("tangent", "vec3")
    case "Tworld": return attribute("tangent", "vec3")
    case "Bobject": return attribute("bitangent", "vec3")
    case "Bworld": return attribute("bitangent", "vec3")
    case "Vworld": return materialXViewDirection("world")
    default: return nil
    }
}

@MainActor
private func materialXIsSvgURI(_ uri: String) -> Bool {
    uri.range(of: #"\.svg(?:$|[?#])"#, options: [.regularExpression, .caseInsensitive]) != nil
}

@MainActor
private func materialXInvertConstantMatrixValues(_ values: [CGFloat], size: Int) -> [CGFloat]? {
    guard values.count == size * size else { return nil }
    if size == 3 {
        var matrix = Matrix3()
        matrix.elements = values
        if abs(matrix.determinant()) < materialXMatrixInverseEpsilon { return nil }
        matrix.invert()
        matrix.transpose()
        return matrix.elements
    }
    if size == 4 {
        var matrix = Matrix4()
        matrix.elements = values
        if abs(matrix.determinant()) < materialXMatrixInverseEpsilon { return nil }
        matrix.invert()
        matrix.transpose()
        return matrix.elements
    }
    return nil
}

private func materialXOutputChannel(_ outputName: String?) -> Int {
    guard let outputName else { return 0 }
    return materialXOutputChannels[outputName] ?? 0
}

private func materialXIsChannelOutput(_ outputName: String?) -> Bool {
    guard let outputName else { return false }
    return materialXOutputChannels[outputName] != nil
}

@MainActor
private func materialXSrgbTextureToLinRec709(_ node: Node) -> Node {
    func convertChannel(_ channel: Node) -> Node {
        let above = channel.greaterThan(float(0.04045))
        let linearSegment = channel.div(12.92)
        let powSegment = max(channel.add(float(0.055)), float(0)).div(1.055).pow(2.4)
        return above.select(powSegment, linearSegment)
    }
    return vec3(
        convertChannel(materialXElementNode(node, 0)),
        convertChannel(materialXElementNode(node, 1)),
        convertChannel(materialXElementNode(node, 2)),
    )
}

@MainActor
private func materialXApplySurfaceUnlitColorSpace(_ node: Node) -> Node {
    materialXSrgbTextureToLinRec709(node)
}

// MARK: - Public callback types

/// Resolves a texture URI through an archive, or returns `nil` when the URI is not archived.
public typealias MaterialXArchiveURIResolver = @MainActor (String) -> String?

/// Builds a TSL node for a MaterialX node before the built-in node library runs.
public typealias MaterialXNodeResolver = @MainActor (MaterialXNode, String?) -> Node?

/// Validates the node interfaces of a MaterialX XML tree.
public typealias MaterialXInterfaceValidator = (MaterialXXMLNode, MaterialXLog) -> Void

/// Maps a UV node into bottom-left UV space.
public typealias MaterialXUVSpaceFunction = @MainActor @Sendable (Node) -> Node

/// Returns the texture coordinate node for a UV set index.
public typealias MaterialXTexcoordFunction = @MainActor @Sendable (Int) -> Node

/// Returns the geometric property node for a MaterialX geometric property name.
public typealias MaterialXGeomPropFunction = @MainActor @Sendable (String) -> Node?

/// Combines a UV scale, a UV offset, and a UV node.
public typealias MaterialXTransformUVFunction = @MainActor @Sendable (Node, Node, Node) -> Node

/// Computes three rotated and scaled hextile samples.
public typealias MaterialXHextileCoordFunction =
    @MainActor @Sendable (Node, Node, Node, Node, Node, Node, Node) -> (
        coords: [Node], ddx: [Node], ddy: [Node], weights: Node
    )

/// Computes hextile blend weights.
public typealias MaterialXHextileBlendFunction = @MainActor @Sendable (Node, Node, Node) -> Node

/// Inverts a constant matrix and returns its values in literal order.
public typealias MaterialXMatrixInvertFunction = @MainActor @Sendable ([CGFloat], Int) -> [CGFloat]?

/// Compiles a MaterialX node category into a TSL node.
public typealias MaterialXCompileHandler =
    @MainActor @Sendable (MaterialXNode, String?, MaterialXCompileContext) -> Node?
@ThreeMemberwiseInit

// MARK: - Compile context

/// A node function registered in the MaterialX node library.
@MainActor
public struct MaterialXLibraryNode {
    /// The node category name.
    public let name: String
    /// The ordered input names.
    public let params: [String]
    /// Whether the node function receives the MaterialX node as its final argument.
    @ThreeInit(default: false)
    public let usesNode: Bool
    /// The node function.
    public let nodeFunc: @MainActor @Sendable ([Node], MaterialXNode?) -> Node
}

/// Shared node compilation context for a MaterialX document.
///
/// ```js
/// const uvNode = compileContext.getTexcoordNode( 0 );
/// ```
///
/// ```swift
/// let uvNode = compileContext.getTexcoordNode(0)
/// ```
@MainActor
public final class MaterialXCompileContext {
    /// Compile handlers keyed by MaterialX node category.
    public var compileRegistry: [String: MaterialXCompileHandler]
    /// Node library entries keyed by MaterialX node category.
    public var nodeLibrary: [String: MaterialXLibraryNode]
    /// Maps a UV node into bottom-left UV space.
    public var mxToBottomLeftUvSpace: MaterialXUVSpaceFunction
    /// Maps a UV node from bottom-left UV space.
    public var mxFromBottomLeftUvSpace: MaterialXUVSpaceFunction
    /// Returns the texture coordinate node for an index.
    public var getTexcoordNode: MaterialXTexcoordFunction
    /// Returns the geometric property node for a name.
    public var getGeomPropNode: MaterialXGeomPropFunction
    /// Combines a UV scale, a UV offset, and a UV node.
    public var mxTransformUv: MaterialXTransformUVFunction
    /// Computes three hextile samples.
    public var mxHextileCoord: MaterialXHextileCoordFunction
    /// Computes hextile blend weights.
    public var mxHextileComputeBlendWeights: MaterialXHextileBlendFunction
    /// Inverts a constant matrix.
    public var invertConstantMatrixValues: MaterialXMatrixInvertFunction
    /// The identity matrix values for a 3x3 matrix.
    public var identityMat3Values: [CGFloat] = materialXIdentityMat3Values
    /// The identity matrix values for a 4x4 matrix.
    public var identityMat4Values: [CGFloat] = materialXIdentityMat4Values

    /// Creates a compile context for a UV space.
    ///
    /// ```js
    /// const context = createMaterialXCompileContext( 'top-left' );
    /// ```
    ///
    /// ```swift
    /// let context = MaterialXCompileContext(uvSpace: "top-left")
    /// ```
    public init(
        uvSpace: String = "bottom-left",
        compileRegistry: [String: MaterialXCompileHandler]? = nil,
        nodeLibrary: [String: MaterialXLibraryNode] = [:],
    ) {
        let helper: MaterialXUVSpaceFunction =
            uvSpace == "top-left"
            ? materialXFlipUvYSpace
            : materialXIdentityUvSpace
        self.compileRegistry = compileRegistry ?? MaterialXNodeCompiler.makeRegistry()
        self.nodeLibrary = nodeLibrary
        self.mxToBottomLeftUvSpace = helper
        self.mxFromBottomLeftUvSpace = helper
        self.getTexcoordNode = { index in helper(uv(index)) }
        self.getGeomPropNode = { name in materialXGeomPropNode(name, helper: helper) }
        self.mxTransformUv = { scale, offset, uvNode in uvNode.mul(scale).add(offset) }
        self.mxHextileCoord = { coord, rotation, rotationRange, scale, scaleRange, offset, offsetRange in
            ThreeNodes.mxHextileCoord(
                coord: coord,
                rotation: rotation,
                rotationRange: rotationRange,
                scale: scale,
                scaleRange: scaleRange,
                offset: offset,
                offsetRange: offsetRange,
            )
        }
        self.mxHextileComputeBlendWeights = { luminanceWeights, tileWeights, falloff in
            ThreeNodes.mxHextileComputeBlendWeights(
                luminanceWeights: luminanceWeights,
                tileWeights: tileWeights,
                falloff: falloff,
            )
        }
        self.invertConstantMatrixValues = { values, size in
            materialXInvertConstantMatrixValues(values, size: size)
        }
        self.identityMat3Values = materialXIdentityMat3Values
        self.identityMat4Values = materialXIdentityMat4Values
    }

    /// Applies the registered color space function for a source and target color space.
    public func colorSpaceFunction(source: String?, target: String?) -> MaterialXUVSpaceFunction? {
        guard let source, !source.isEmpty, let target, !target.isEmpty else { return nil }
        if "mx_\(source)_to_\(target)" == "mx_srgb_texture_to_lin_rec709" {
            return { node in materialXApplySurfaceUnlitColorSpace(node) }
        }
        return nil
    }
}

/// Texture addressing modes for the U and V axes.
@ThreeMemberwiseInit
public struct MaterialXTextureAddressModes: Sendable, Equatable {
    /// The horizontal addressing mode.
    @ThreeInit(default: "periodic")
    public var u: String
    /// The vertical addressing mode.
    @ThreeInit(default: "periodic")
    public var v: String
}

// MARK: - Scope

/// The evaluation scope of one MaterialX node instance.
///
/// ```js
/// const scope = document.getScope( nodeX );
/// ```
///
/// ```swift
/// let scope = document.getScope(nodeX)
/// ```
@MainActor
public final class MaterialXScope {
    /// The node instance that owns the scope.
    public let instance: MaterialXNode
    /// The node definition of the instance.
    public let nodeDef: MaterialXNodeDef
    /// The implementation nodegraph.
    public let graph: MaterialXNode
    /// The enclosing scope.
    public let parent: MaterialXScope?
    /// Cached TSL nodes keyed by MaterialX node.
    public var nodes: [MaterialXNode: Node] = [:]
    /// Nested scopes keyed by node instance.
    public var childScopes: [MaterialXNode: MaterialXScope] = [:]

    /// Creates a scope.
    public init(
        instance: MaterialXNode,
        nodeDef: MaterialXNodeDef,
        graph: MaterialXNode,
        parent: MaterialXScope?,
    ) {
        self.instance = instance
        self.nodeDef = nodeDef
        self.graph = graph
        self.parent = parent
    }
}

// MARK: - Node

/// One MaterialX XML node in a parsed document.
///
/// ```js
/// const node = document.parseNode( nodeXML );
/// const color = node.getNode();
/// ```
///
/// ```swift
/// let node = document.parseNode(nodeXML)
/// let color = node.getNode()
/// ```
@MainActor
public final class MaterialXNode: Hashable {
    /// The document that owns the node.
    public let materialX: MaterialXDocument
    /// The source XML node.
    public let nodeXML: MaterialXXMLNode
    /// The document path of the node.
    public let nodePath: String
    /// The parent node.
    public weak var parent: MaterialXNode?
    /// The cached default TSL node.
    public var node: Node?
    /// Child nodes in document order.
    public var children: [MaterialXNode] = []
    private var cachedNodeDef: MaterialXNodeDef?
    private var nodeDefResolved = false

    /// Creates a MaterialX node.
    ///
    /// ```js
    /// const node = new MaterialXNode( document, nodeXML, 'materials' );
    /// ```
    ///
    /// ```swift
    /// let node = MaterialXNode(materialX: document, nodeXML: nodeXML, nodePath: "materials")
    /// ```
    public init(materialX: MaterialXDocument, nodeXML: MaterialXXMLNode, nodePath: String = "") {
        self.materialX = materialX
        self.nodeXML = nodeXML
        self.nodePath = materialXNodePath(name: nodeXML.getAttribute("name"), parentPath: nodePath)
    }

    /// Compares two nodes by object identity.
    public nonisolated static func == (lhs: MaterialXNode, rhs: MaterialXNode) -> Bool {
        lhs === rhs
    }

    /// Hashes the object identity of the node.
    public nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }

    /// The XML element name.
    public var element: String { nodeXML.element }

    /// The referenced nodegraph attribute.
    public var nodeGraph: String? { getAttribute("nodegraph") }

    /// The referenced node name attribute.
    public var nodeName: String? { getAttribute("nodename") }

    /// The interface input name attribute.
    public var interfaceName: String? { getAttribute("interfacename") }

    /// The output name attribute.
    public var output: String? { getAttribute("output") }

    /// The node name attribute.
    public var name: String? { getAttribute("name") }

    /// The node type attribute.
    public var type: String? { getAttribute("type") }

    /// The node value attribute.
    public var value: String? { getAttribute("value") }

    /// Returns the enclosing nodegraph, or `nil`.
    public func getNodeGraph() -> MaterialXNode? {
        var nodeX: MaterialXNode? = self
        while let current = nodeX {
            if current.element == "nodegraph" { return current }
            nodeX = current.parent
        }
        return nil
    }

    /// Returns the root document node.
    public func getRoot() -> MaterialXNode {
        var nodeX = self
        while let parent = nodeX.parent {
            nodeX = parent
        }
        return nodeX
    }

    /// The document path of the node this node references.
    public var referencePath: String? {
        var referencePath: String?
        if let nodeGraph, let output {
            referencePath = nodeGraph + "/" + output
        } else if nodeName != nil || interfaceName != nil {
            let graphNode = getNodeGraph()
            let scopedReference = nodeName ?? interfaceName
            if let graphNode, let scopedReference {
                referencePath = graphNode.nodePath + "/" + scopedReference
            } else if let nodeName {
                referencePath = nodeName
            }
        }
        return referencePath
    }

    /// Whether the node has a reference path.
    public var hasReference: Bool { referencePath != nil }

    /// Returns the referenced node, or `nil`.
    public func getReferencedNode() -> MaterialXNode? {
        if let nodeGraph {
            guard let graph = materialX.getMaterialXNode(nodeGraph) else { return nil }
            if let output {
                return graph.getChildByName(output)
            }
            return graph.children.first { $0.element == "output" }
        }
        guard let referencePath else { return nil }
        return materialX.getMaterialXNode(referencePath)
    }

    /// Whether the node is a constant input.
    public var isConst: Bool {
        element == "input" && value != nil && type != "filename"
    }

    /// The resolved node definition, or `nil` when the category is unknown.
    public var nodeDef: MaterialXNodeDef? {
        if !nodeDefResolved {
            nodeDefResolved = true
            cachedNodeDef = MaterialXNodeDefs.resolveNodeDef(
                nodeXML,
                documentNodeDefs: materialX.getDocumentNodeDefs(),
            )
        }
        return cachedNodeDef
    }

    /// Returns whether the node definition declares an output with the given name.
    public func hasDeclaredOutput(_ name: String?) -> Bool {
        guard let name, let nodeDef else { return false }
        return nodeDef.outputs[name] != nil
    }

    /// Returns the declared type of a node definition input.
    public func getNodeDefInputType(_ name: String) -> String? {
        nodeDef?.inputs[name]?.type
    }

    /// Returns the default node for a node definition input.
    public func getDefaultInputNode(_ name: String) -> Node? {
        guard let input = nodeDef?.inputs[name] else { return nil }
        if let geomprop = input.defaultgeomprop {
            return materialX.compileContext.getGeomPropNode(geomprop)
        }
        guard materialXHasDefaultValue(input), let value = input.value else { return nil }
        return materialXCreateValueNode(type: input.type, value: value)
    }

    /// Returns defaults for all node definition inputs that have constant values.
    public func getDefaultInputNodes() -> [String: Node] {
        var nodes: [String: Node] = [:]
        guard let nodeDef else { return nodes }
        for (name, input) in nodeDef.inputs {
            if input.defaultgeomprop != nil || !materialXHasDefaultValue(input) { continue }
            nodes[name] = materialXCreateValueNode(type: input.type, value: input.value ?? "")
        }
        return nodes
    }

    /// Returns the color space conversion function for this texture.
    public func getColorSpaceNode() -> MaterialXUVSpaceFunction? {
        var csSource = getValueInput().getAttribute("colorspace")
        if csSource == nil || csSource?.isEmpty == true {
            csSource = getAttribute("colorspace")
        }
        let csTarget = getRoot().getAttribute("colorspace")
        guard let csSource, !csSource.isEmpty, let csTarget, !csTarget.isEmpty else { return nil }
        return materialX.compileContext.colorSpaceFunction(source: csSource, target: csTarget)
    }

    /// Reports an unsupported node category.
    public func logUnsupportedNode() {
        materialX.log.add(
            MaterialXLogCodes.unsupportedNode,
            message: "Unsupported MaterialX node category \"\(element)\" on \"\(name ?? "")\".",
            nodeName: name,
        )
    }

    /// Returns the address mode for a texture input.
    public func getTextureAddressMode(_ inputName: String) -> String {
        if declaresInput(inputName) == false { return "periodic" }
        let rawNode = getNodeByName(inputName)
        let rawMode = materialXStringValue(rawNode) ?? getChildByName(inputName)?.getValue()
        if let mode = MaterialXUtils.resolveTextureAddressMode(rawMode) {
            return mode
        }
        let description = rawMode ?? ""
        materialX.log.add(
            MaterialXLogCodes.invalidValue,
            message:
                "Unsupported texture address mode \"\(description)\" on input \"\(inputName)\". Expected constant, clamp, periodic, or mirror.",
            nodeName: name,
        )
        return "periodic"
    }

    /// Returns the U and V texture address modes.
    public func getTextureAddressModes() -> MaterialXTextureAddressModes {
        MaterialXTextureAddressModes(
            u: getTextureAddressMode("uaddressmode"),
            v: getTextureAddressMode("vaddressmode"),
        )
    }

    /// Follows an interface name binding to its source input.
    public func getValueInput() -> MaterialXNode {
        guard interfaceName != nil else { return self }
        if let boundInput = materialX.getInterfaceInput(self) {
            return boundInput
        }
        return self
    }

    /// Loads the texture referenced by this input and returns its texture node.
    public func getTexture() -> TextureNode? {
        let valueInput = getValueInput()
        if valueInput.getValue() == "" { return nil }
        let filePrefix = valueInput.getRecursiveAttribute("fileprefix") ?? ""
        let sourceURI = filePrefix + (valueInput.value ?? "")
        let resolvedURI = materialX.resolveTextureURI(sourceURI)
        let svgTexture = materialXIsSvgURI(resolvedURI)
        let textureSourceNode = parent ?? self
        let addressModes = textureSourceNode.getTextureAddressModes()
        let textureCacheKey = "\(resolvedURI)|\(addressModes.u)|\(addressModes.v)"
        if let cached = materialX.textureCache[textureCacheKey] {
            return cached
        }

        var loader: Loader = svgTexture ? materialX.imageLoader : materialX.textureLoader
        var textureURL = resolvedURI
        if !resolvedURI.isEmpty && !svgTexture {
            if let handler = materialX.manager.getHandler(resolvedURI) {
                loader = handler
                textureURL = LoaderUtils.resolveURL(resolvedURI, materialX.path)
            }
        }

        let textureNode = texture(Texture())
        let wrapS = MaterialXUtils.TEXTURE_ADDRESS_MODE_WRAPPING[addressModes.u] ?? RepeatWrapping
        let wrapT = MaterialXUtils.TEXTURE_ADDRESS_MODE_WRAPPING[addressModes.v] ?? RepeatWrapping
        textureNode.texture?.wrapS = wrapS
        textureNode.texture?.wrapT = wrapT
        textureNode.texture?.flipY = false
        materialX.textureCache[textureCacheKey] = textureNode

        let nodeName = name
        let resolvedURICopy = resolvedURI
        let materialX = materialX
        let pending = Task { @MainActor in
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                let completion = MaterialXLoadingCompletion(continuation)
                loader.load(
                    textureURL,
                    { imageData in
                        Task { @MainActor in
                            if let loadedTexture = imageData as? Texture {
                                let cloned = loadedTexture.clone()
                                cloned.wrapS = wrapS
                                cloned.wrapT = wrapT
                                if !(loadedTexture is CompressedTexture) {
                                    cloned.flipY = !loadedTexture.flipY
                                }
                                textureNode.texture = cloned
                                textureNode.value = cloned
                            } else if let image = imageData as? ImageSource {
                                textureNode.texture?.image = image
                            }
                            textureNode.texture?.needsUpdate = true
                            completion.complete()
                        }
                    },
                    nil,
                    { _ in
                        Task { @MainActor in
                            materialX.log.add(
                                MaterialXLogCodes.textureLoadFailed,
                                message: "Failed to load texture \"\(resolvedURICopy)\".",
                                nodeName: nodeName,
                            )
                            completion.complete()
                        }
                    },
                )
            }
        }
        materialX.pendingResources.append(pending)
        return textureNode
    }

    /// Returns a converter from a node to the given MaterialX type.
    public func getClassFromType(_ type: String?) -> MaterialXNodeConverter? {
        guard let type else { return nil }
        let convertTo: String
        switch type {
        case "integer": convertTo = "int"
        case "float": convertTo = "float"
        case "vector2": convertTo = "vec2"
        case "vector3": convertTo = "vec3"
        case "vector4", "color4": convertTo = "vec4"
        case "color3": convertTo = "color"
        case "matrix33": convertTo = "mat3"
        case "matrix44": convertTo = "mat4"
        case "boolean": return nil
        default: return nil
        }
        return { node in ConvertNode(node, convertTo: convertTo) }
    }

    /// Converts a node to a boolean node.
    public func toBooleanNode(_ node: Node) -> Node {
        materialXToBooleanNode(node)
    }

    /// Builds the TSL node for this MaterialX node.
    ///
    /// ```js
    /// const node = nodeX.getNode( 'out' );
    /// ```
    ///
    /// ```swift
    /// let node = nodeX.getNode(out: "out")
    /// ```
    public func getNode(out: String? = nil) -> Node {
        let cacheDefaultOutput = out == nil
        if cacheDefaultOutput, let cachedNode = materialX.getCachedNode(self) {
            return cachedNode
        }

        var node: Node?
        var implemented = false

        if element == "separate2" || element == "separate3" || element == "separate4" {
            let inNode = getNodeByName("in") ?? float(0)
            return materialXElementNode(inNode, materialXOutputChannel(out))
        }

        let type = type
        let channelRequested = element != "input" && materialXIsChannelOutput(out) && hasDeclaredOutput(out) == false

        if isConst {
            node = materialXCreateValueNode(type: type, value: getValue())
        } else if hasReference {
            var requestedOutput = out
            if element == "output", let output, out == nil { requestedOutput = output }
            if element == "input", nodeGraph != nil, self.output != nil {
                requestedOutput = nil
            }
            let interfaceNode = interfaceName != nil ? materialX.getInterfaceNode(self) : nil
            let referenceNode = interfaceNode == nil ? materialX.getMaterialXNode(referencePath ?? "") : nil
            if let interfaceNode {
                node = interfaceNode
            } else if let referenceNode {
                node = referenceNode.getNode(out: requestedOutput)
            } else {
                materialX.log.add(
                    MaterialXLogCodes.missingReference,
                    message: "Missing MaterialX reference \"\(referencePath ?? "")\" from \"\(name ?? "")\".",
                    nodeName: name,
                )
                node = float(0)
            }
        } else if element == "input", let geomprop = getAttribute("defaultgeomprop") {
            node = materialX.compileContext.getGeomPropNode(geomprop)
        } else {
            let resolvedNode = materialX.nodeResolver?(self, out)
            implemented = resolvedNode == nil && materialX.getScope(self) != nil
            if let resolvedNode {
                node = resolvedNode
            } else if implemented {
                node = materialX.compileImplementation(self, out: channelRequested ? nil : out)
            } else {
                node = materialXCompileNodeFromRegistry(self, out: out, context: materialX.compileContext)
            }
        }

        if node == nil {
            logUnsupportedNode()
            node = float(0)
        }

        if channelRequested, let currentNode = node {
            node = materialXElementNode(currentNode, materialXOutputChannel(out))
        }

        let resolvedType = channelRequested ? "float" : type
        if resolvedType == "boolean", let currentNode = node {
            node = toBooleanNode(currentNode)
        } else if resolvedType == "string" {
            if let currentNode = node, materialXStringValue(currentNode) != nil {
                node = currentNode
            } else {
                node = materialXCreateStringNode(getValue())
            }
        } else if let currentNode = node {
            if let nodeToTypeClass = getClassFromType(resolvedType) {
                node = nodeToTypeClass(currentNode)
            } else if let resolvedType, resolvedType != "multioutput" {
                materialX.log.add(
                    MaterialXLogCodes.invalidValue,
                    message: "Unexpected type \"\(resolvedType)\" on node \"\(name ?? "")\".",
                    nodeName: name,
                )
                node = float(0)
            }
        }

        if let node {
            node.name = name ?? ""
        }
        if cacheDefaultOutput, let node {
            materialX.setCachedNode(self, node: node)
        }
        return node ?? float(0)
    }

    /// Returns the first child node with the given name.
    public func getChildByName(_ name: String) -> MaterialXNode? {
        children.first { $0.name == name }
    }

    /// Returns the TSL nodes for all children keyed by input name.
    public func getNodes() -> [String: Node?] {
        var nodes: [String: Node?] = [:]
        for input in children {
            nodes[input.name ?? ""] = input.getNode(out: input.output)
        }
        return nodes
    }

    /// Returns the input types of all children keyed by input name.
    public func getInputTypes() -> [String: String?] {
        var types: [String: String?] = [:]
        for input in children {
            types[input.name ?? ""] = input.type
        }
        return types
    }

    /// Returns whether this node declares an input with the given name.
    public func declaresInput(_ name: String) -> Bool {
        getChildByName(name) != nil || nodeDef == nil || nodeDef?.inputs[name] != nil
    }

    /// Returns the TSL node for an input by name.
    public func getNodeByName(_ name: String) -> Node? {
        if let child = getChildByName(name) {
            return child.getNode(out: child.output)
        }
        if declaresInput(name) == false {
            materialX.log.add(
                MaterialXLogCodes.unknownInput,
                message:
                    "\"\(element)\" reads input \"\(name)\", which nodedef \"\(nodeDef?.name ?? "")\" does not declare. Using fallback 0.",
                nodeName: name,
            )
            return float(0)
        }
        return getDefaultInputNode(name)
    }

    /// Returns input nodes in the requested order.
    public func getNodesByNames(_ names: String...) -> [Node?] {
        names.map { getNodeByName($0) }
    }

    /// Returns input nodes for an array of names.
    public func getNodesByNames(_ names: [String]) -> [Node?] {
        names.map { getNodeByName($0) }
    }

    /// Returns the trimmed value attribute.
    public func getValue() -> String {
        (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Returns the value attribute parsed as a vector.
    public func getVector() -> [CGFloat] {
        materialXParseValueVector(getValue())
    }

    /// Returns an attribute value by name.
    public func getAttribute(_ name: String) -> String? {
        let value = nodeXML.getAttribute(name)
        if value == nil && element == "materialx" && name == "colorspace" {
            return materialXDefaultDocumentColorSpace
        }
        return value
    }

    /// Returns an attribute value from this node or its ancestors.
    public func getRecursiveAttribute(_ name: String) -> String? {
        if let attribute = nodeXML.getAttribute(name) {
            return attribute
        }
        return parent?.getRecursiveAttribute(name)
    }

    /// Applies this node as a surface or shader input to a material.
    public func setMaterial(_ material: NodeMaterial, out: String? = nil) {
        if element == "input" || element == "output" {
            if let shader = getReferencedNode() {
                shader.setMaterial(material, out: nodeGraph != nil ? nil : (output ?? out))
            }
            return
        }
        if materialX.setImplementationMaterial(self, material: material, out: out) {
            return
        }
        if materialXApplySurfaceMapping(self, to: material) {
            return
        }
        logUnsupportedNode()
    }

    /// Builds a basic material from a standalone nodegraph.
    public func toNodeGraphMaterial() -> MeshBasicNodeMaterial {
        let material = MeshBasicNodeMaterial()
        material.name = name ?? ""
        for nodeX in children.reversed() where nodeX.name == "out" {
            material.colorNode = nodeX.getNode()
            break
        }
        return material
    }

    /// Resolves the surface shader node through reference and implementation chains.
    public func resolveSurfaceShaderNode(_ nodeX: MaterialXNode?) -> MaterialXNode? {
        var visited: Set<ObjectIdentifier> = []
        var shader = nodeX
        var out: String?
        while let current = shader, current.element == "input" || current.element == "output" {
            let identifier = ObjectIdentifier(current)
            if visited.contains(identifier) { return nil }
            visited.insert(identifier)
            out = current.nodeGraph != nil ? nil : current.output
            shader = current.getReferencedNode()
        }
        guard let shader else { return nil }
        return materialX.resolveImplementationShader(shader, out: out)
    }

    /// Builds a surface material for a surfacematerial node.
    public func toSurfaceMaterial() -> NodeMaterial {
        let surfaceShader = resolveSurfaceShaderNode(getChildByName("surfaceshader"))
        let material: NodeMaterial =
            surfaceShader?.nodeDef?.name == "ND_surface_unlit"
            ? MeshBasicNodeMaterial()
            : NodeMaterial()
        material.name = name ?? ""

        for nodeX in children {
            if nodeX.name == "backsurfaceshader" {
                if nodeX.hasReference || nodeX.nodeGraph != nil {
                    materialX.log.add(
                        MaterialXLogCodes.ignoredSurfaceInput,
                        message:
                            "surfacematerial input \"backsurfaceshader\" is currently ignored in MaterialX translation.",
                        nodeName: name,
                    )
                }
                continue
            }
            let shaderProperties = resolveSurfaceShaderNode(nodeX)
            if shaderProperties == nil {
                materialX.log.add(
                    MaterialXLogCodes.missingReference,
                    message:
                        "Missing MaterialX reference \"\(nodeX.referencePath ?? nodeX.nodeName ?? "(unknown)")\" from \"\(nodeX.name ?? "")\".",
                    nodeName: nodeX.name,
                )
                continue
            }
            nodeX.setMaterial(material)
        }
        return material
    }

    /// Builds materials for all surfacematerial children or standalone nodegraphs.
    public func toMaterials(materialName: String? = nil) -> [String: NodeMaterial] {
        var materials: [String: NodeMaterial] = [:]
        let surfaceMaterials = children.filter { $0.element == "surfacematerial" }
        var selectedSurfaceMaterials = surfaceMaterials
        if let materialName, !materialName.isEmpty {
            selectedSurfaceMaterials = surfaceMaterials.filter { $0.name == materialName }
            if selectedSurfaceMaterials.isEmpty {
                materialX.log.add(
                    MaterialXLogCodes.missingMaterial,
                    message: "Could not find surfacematerial named \"\(materialName)\".",
                )
            }
        }
        for nodeX in selectedSurfaceMaterials {
            let material = nodeX.toSurfaceMaterial()
            materials[material.name] = material
        }
        if materials.isEmpty {
            for nodeX in children {
                if nodeX.element == "nodegraph",
                    nodeX.getAttribute("nodedef") == nil,
                    materialX.implementationGraphNodes.contains(nodeX) == false
                {
                    let material = nodeX.toNodeGraphMaterial()
                    materials[material.name] = material
                }
            }
        }
        return materials
    }

    /// Adds a child node.
    public func add(_ materialXNode: MaterialXNode) {
        materialXNode.parent = self
        children.append(materialXNode)
    }
}

/// Converts a TSL node to a MaterialX type.
public typealias MaterialXNodeConverter = @MainActor @Sendable (Node) -> Node

/// Builds a matrix node from column nodes.
@MainActor
private final class MaterialXMatrixConstructorNode: Node {
    private let columns: [Node]
    private let size: Int

    init(columns: [Node], size: Int) {
        self.columns = columns
        self.size = size
        super.init(size == 3 ? "mat3" : "mat4")
    }

    override func childNodes() -> [Node] { columns }

    override func getNodeType(_ builder: NodeBuilder) -> String { size == 3 ? "mat3" : "mat4" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let columnType = size == 3 ? "vec3" : "vec4"
        let matrixType = size == 3 ? "float3x3" : "float4x4"
        let args = columns.map { builder.build($0, columnType) }
        return "\(matrixType)(\(args.joined(separator: ", ")))"
    }
}

/// Converts a mat4 node to a mat3 node by taking its upper-left three columns.
@MainActor
private final class MaterialXMatrix3FromMatrix4Node: Node {
    private let matrix: Node

    init(_ matrix: Node) {
        self.matrix = matrix
        super.init("mat3")
    }

    override func childNodes() -> [Node] { [matrix] }

    override func getNodeType(_ builder: NodeBuilder) -> String { "mat3" }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let snippet = builder.build(matrix, "mat4")
        return "float3x3((\(snippet))[0].xyz, (\(snippet))[1].xyz, (\(snippet))[2].xyz)"
    }
}
@ThreeMemberwiseInit

// MARK: - Parse options and result

/// Options used while parsing a MaterialX document.
@MainActor
public struct MaterialXParseOptions {
    /// Validates node interfaces before translation.
    @ThreeInit(default: nil)
    public var interfaceValidator: MaterialXInterfaceValidator?
    /// Builds TSL nodes for MaterialX nodes before the built-in library.
    @ThreeInit(default: nil)
    public var nodeResolver: MaterialXNodeResolver?
}
@ThreeMemberwiseInit

/// The result of parsing a MaterialX document.
@MainActor
public struct MaterialXParseResult {
    /// Materials keyed by material name.
    @ThreeInit(default: [:])
    public var materials: [String: NodeMaterial]
    /// All diagnostic log entries.
    @ThreeInit(default: [])
    public var log: [MaterialXLogEntry]
    /// Error log entries.
    @ThreeInit(default: [])
    public var errors: [MaterialXLogEntry]
    /// Warning log entries.
    @ThreeInit(default: [])
    public var warnings: [MaterialXLogEntry]
}

// MARK: - Node tree building

@MainActor
private func materialXBuildNodeTree(
    _ nodeXML: MaterialXXMLNode,
    materialX: MaterialXDocument,
    parentPath: String = "",
) -> MaterialXNode {
    let materialXNode = MaterialXNode(materialX: materialX, nodeXML: nodeXML, nodePath: parentPath)
    if !materialXNode.nodePath.isEmpty {
        materialX.addMaterialXNode(materialXNode)
    }
    for childNodeXML in nodeXML.children {
        let childNode = materialXBuildNodeTree(
            childNodeXML,
            materialX: materialX,
            parentPath: materialXNode.nodePath,
        )
        materialXNode.add(childNode)
    }
    return materialXNode
}

// MARK: - Document

/// The parsed MaterialX document graph and its translation state.
///
/// ```js
/// const document = new MaterialXDocument( manager, path, log, null, 'bottom-left' );
/// const result = document.parse( text );
/// ```
///
/// ```swift
/// let document = MaterialXDocument(manager: manager, path: path, log: log)
/// let result = try document.parse(text)
/// ```
@MainActor
public final class MaterialXDocument {
    /// The loading manager used for textures.
    public let manager: LoadingManager
    /// The base resource path.
    public let path: String
    /// The diagnostic log.
    public let log: MaterialXLog
    /// Resolves texture URIs through an archive.
    public var archiveResolver: MaterialXArchiveURIResolver?
    /// The UV space used by the document textures.
    public let uvSpace: String
    /// Parsed nodes keyed by document path.
    public var nodesXLib: [String: MaterialXNode] = [:]
    /// The image loader for SVG textures.
    public let imageLoader: ImageLoader
    /// The bitmap loader for regular textures.
    public let textureLoader: ImageBitmapLoader
    /// Cached texture nodes keyed by URI and address modes.
    public var textureCache: [String: TextureNode] = [:]
    /// Pending texture loading tasks.
    public var pendingResources: [Task<Void, Never>] = []
    /// Host node resolver.
    public var nodeResolver: MaterialXNodeResolver?
    /// Cached document node definitions.
    public var documentNodeDefs: [String: MaterialXNodeDef]?
    /// Implementation nodegraphs keyed by node definition name.
    public var implementationGraphs: [String: MaterialXNode] = [:]
    /// Nodegraphs that implement document node definitions.
    public var implementationGraphNodes: Set<MaterialXNode> = []
    /// The active evaluation scope.
    public var scope: MaterialXScope?
    /// Root evaluation scopes keyed by node instance.
    public var rootScopes: [MaterialXNode: MaterialXScope] = [:]
    /// The shared node compilation context.
    public let compileContext: MaterialXCompileContext

    /// Creates a MaterialX document.
    ///
    /// ```js
    /// const document = new MaterialXDocument( manager, 'textures/', log );
    /// ```
    ///
    /// ```swift
    /// let document = MaterialXDocument(manager: manager, path: "textures/", log: log)
    /// ```
    public init(
        manager: LoadingManager? = nil,
        path: String = "",
        log: MaterialXLog = MaterialXLog(),
        archiveResolver: MaterialXArchiveURIResolver? = nil,
        uvSpace: String = "bottom-left",
    ) {
        let resolvedManager = manager ?? DefaultLoadingManager
        self.manager = resolvedManager
        self.path = path
        self.log = log
        self.archiveResolver = archiveResolver

        let normalizedUvSpace: String
        if uvSpace == "bottom-left" || uvSpace == "top-left" {
            normalizedUvSpace = uvSpace
        } else {
            log.add(
                MaterialXLogCodes.invalidValue,
                message: "Unsupported MaterialX uvSpace \"\(uvSpace)\". Expected \"bottom-left\" or \"top-left\".",
            )
            normalizedUvSpace = "bottom-left"
        }
        self.uvSpace = normalizedUvSpace

        let imageLoader = ImageLoader(resolvedManager)
        imageLoader.setPath(path)
        self.imageLoader = imageLoader
        let textureLoader = ImageBitmapLoader(resolvedManager)
        textureLoader.setOptions(ImageBitmapOptions(imageOrientation: "none"))
        textureLoader.setPath(path)
        self.textureLoader = textureLoader
        self.compileContext = MaterialXCompileContext(uvSpace: normalizedUvSpace)
    }

    /// Resolves a texture URI through the archive resolver when one exists.
    public func resolveTextureURI(_ uri: String) -> String {
        if let archiveResolver, let archiveURI = archiveResolver(uri), !archiveURI.isEmpty {
            return archiveURI
        }
        return uri
    }

    /// Indexes implementation nodegraphs declared in the document.
    public func indexImplementations(_ rootNode: MaterialXNode) {
        for nodeX in rootNode.children {
            let nodeDefName = nodeX.getAttribute("nodedef")
            let graphName = nodeX.element == "implementation" ? nodeX.getAttribute("nodegraph") : nil
            let graph: MaterialXNode?
            if nodeX.element == "nodegraph" && nodeDefName != nil {
                graph = nodeX
            } else if let graphName {
                graph = getMaterialXNode(graphName)
            } else {
                graph = nil
            }
            guard let graph else { continue }
            implementationGraphNodes.insert(graph)
            let key = nodeDefName ?? ""
            if implementationGraphs[key] == nil {
                implementationGraphs[key] = graph
            }
        }
    }

    /// Returns the evaluation scope for a node instance.
    public func getScope(_ materialXNode: MaterialXNode) -> MaterialXScope? {
        guard let nodeDef = materialXNode.nodeDef, let graph = implementationGraphs[nodeDef.name] else {
            return nil
        }
        var parentScope = scope
        while let parent = parentScope {
            if parent.graph === graph {
                log.add(
                    MaterialXLogCodes.invalidValue,
                    message: "The nodegraph of \"\(materialXNode.element)\" uses the node it implements.",
                    nodeName: materialXNode.name,
                )
                return nil
            }
            parentScope = parent.parent
        }

        let scopes = scope?.childScopes
        if var scopes {
            if let existing = scopes[materialXNode] {
                return existing
            }
            let newScope = MaterialXScope(
                instance: materialXNode,
                nodeDef: nodeDef,
                graph: graph,
                parent: scope,
            )
            scopes[materialXNode] = newScope
            // Dictionaries are value types. Store the updated dictionary back into the parent.
            if let currentScope = scope {
                currentScope.childScopes = scopes
            } else {
                rootScopes = scopes
            }
            return newScope
        }

        if let existing = rootScopes[materialXNode] {
            return existing
        }
        let newScope = MaterialXScope(
            instance: materialXNode,
            nodeDef: nodeDef,
            graph: graph,
            parent: nil,
        )
        rootScopes[materialXNode] = newScope
        return newScope
    }

    /// Runs a callback with the given evaluation scope active.
    public func withScope<T>(_ scope: MaterialXScope?, _ callback: () -> T) -> T {
        let previous = self.scope
        self.scope = scope
        defer { self.scope = previous }
        return callback()
    }

    /// Returns whether a node belongs to the active implementation graph.
    public func isInScope(_ materialXNode: MaterialXNode) -> Bool {
        guard let scope else { return false }
        var parent = materialXNode.parent
        while let current = parent {
            if current === scope.graph { return true }
            parent = current.parent
        }
        return false
    }

    /// Returns the cached TSL node for a MaterialX node.
    public func getCachedNode(_ materialXNode: MaterialXNode) -> Node? {
        if isInScope(materialXNode), let scope {
            return scope.nodes[materialXNode]
        }
        return materialXNode.node
    }

    /// Sets the cached TSL node for a MaterialX node.
    public func setCachedNode(_ materialXNode: MaterialXNode, node: Node) {
        if isInScope(materialXNode), let scope {
            scope.nodes[materialXNode] = node
        } else {
            materialXNode.node = node
        }
    }

    /// Returns the graph output node for an output selector.
    public func getGraphOutput(scope: MaterialXScope, out: String?) -> MaterialXNode? {
        let name = out ?? outputNamesInDeclarationOrder(scope.nodeDef).first
        guard let name else { return nil }
        return scope.graph.children.first { $0.element == "output" && $0.name == name }
    }

    private func outputNamesInDeclarationOrder(_ nodeDef: MaterialXNodeDef) -> [String] {
        if let definitionNode = getMaterialXNode(nodeDef.name) {
            var names: [String] = []
            if let type = definitionNode.type, type != "multioutput" {
                names.append("out")
            }
            for child in definitionNode.children where child.element == "output" {
                if let name = child.name, !names.contains(name) {
                    names.append(name)
                }
            }
            if !names.isEmpty {
                return names
            }
        }
        return Array(nodeDef.outputs.keys)
    }

    /// Compiles an implementation nodegraph for a node instance.
    public func compileImplementation(_ materialXNode: MaterialXNode, out: String?) -> Node? {
        guard let scope = getScope(materialXNode) else { return nil }
        guard let output = getGraphOutput(scope: scope, out: out) else {
            log.add(
                MaterialXLogCodes.missingReference,
                message: "Missing output \"\(out ?? "out")\" in the nodegraph of \"\(materialXNode.name ?? "")\".",
                nodeName: materialXNode.name,
            )
            return float(0)
        }
        return withScope(scope) { output.getNode() }
    }

    /// Applies an implementation graph shader to a material.
    public func setImplementationMaterial(
        _ materialXNode: MaterialXNode,
        material: NodeMaterial,
        out: String? = nil,
    ) -> Bool {
        guard let scope = getScope(materialXNode) else { return false }
        let output = getGraphOutput(scope: scope, out: out)
        var shaderNode: MaterialXNode?
        if let output, output.hasReference, let referencePath = output.referencePath {
            shaderNode = getMaterialXNode(referencePath)
        }
        guard let shaderNode else {
            log.add(
                MaterialXLogCodes.missingReference,
                message:
                    "Missing shader output \"\(out ?? "out")\" in the nodegraph of \"\(materialXNode.name ?? "")\".",
                nodeName: materialXNode.name,
            )
            return true
        }
        withScope(scope) {
            shaderNode.setMaterial(material, out: output?.output)
        }
        return true
    }

    /// Resolves the surface shader node of an implementation graph.
    public func resolveImplementationShader(_ materialXNode: MaterialXNode, out: String? = nil) -> MaterialXNode? {
        guard let scope = getScope(materialXNode) else { return materialXNode }
        let output = getGraphOutput(scope: scope, out: out)
        return withScope(scope) {
            materialXNode.resolveSurfaceShaderNode(output)
        }
    }

    /// Resolves an interface name to the node instance input.
    public func getInterfaceInput(_ materialXNode: MaterialXNode) -> MaterialXNode? {
        if isInScope(materialXNode) == false {
            let graphInput = getMaterialXNode(materialXNode.referencePath ?? "")
            if let graphInput, graphInput !== materialXNode {
                return graphInput
            }
            return nil
        }
        guard let scope, let name = materialXNode.interfaceName else { return nil }
        if let input = scope.instance.getChildByName(name) {
            return withScope(scope.parent) {
                input.getValueInput()
            }
        }
        let declaration = getMaterialXNode(scope.nodeDef.name)
        return declaration?.getChildByName(name)
    }

    /// Resolves an interface name to the node instance input node.
    public func getInterfaceNode(_ materialXNode: MaterialXNode) -> Node? {
        if isInScope(materialXNode) == false { return nil }
        guard let scope, let name = materialXNode.interfaceName else { return nil }
        if let input = scope.instance.getChildByName(name) {
            return withScope(scope.parent) {
                input.getNode(out: input.output)
            }
        }
        return withScope(nil) {
            scope.instance.getDefaultInputNode(name)
        }
    }

    /// Waits for all pending texture resources.
    ///
    /// ```js
    /// await document.waitForResources();
    /// ```
    ///
    /// ```swift
    /// await document.waitForResources()
    /// ```
    public func waitForResources() async {
        let tasks = pendingResources
        for task in tasks {
            await task.value
        }
    }

    /// Registers a MaterialX node in the document node map.
    public func addMaterialXNode(_ materialXNode: MaterialXNode) {
        nodesXLib[materialXNode.nodePath] = materialXNode
    }

    /// Returns a parsed node by path components.
    public func getMaterialXNode(_ names: String...) -> MaterialXNode? {
        getMaterialXNode(names)
    }

    /// Returns a parsed node by path components.
    public func getMaterialXNode(_ names: [String]) -> MaterialXNode? {
        nodesXLib[names.joined(separator: "/")]
    }

    /// Converts document node definitions to the standard library registry format.
    public func getDocumentNodeDefs() -> [String: MaterialXNodeDef] {
        if let documentNodeDefs { return documentNodeDefs }
        var nodeDefs: [String: MaterialXNodeDef] = [:]
        for nodeX in nodesXLib.values where nodeX.element == "nodedef" {
            guard let name = nodeX.name else { continue }
            let node = nodeX.getAttribute("node") ?? ""
            let version = nodeX.getAttribute("version")
            let isDefault = nodeX.getAttribute("isdefaultversion") == "true"
            var inputs: [String: MaterialXNodeDefInput] = [:]
            var outputs: [String: String] = [:]
            if let outputType = nodeX.type, outputType != "multioutput" {
                outputs["out"] = outputType
            }
            for child in nodeX.children {
                if child.element == "output" {
                    if let outputName = child.name {
                        outputs[outputName] = child.type ?? ""
                    }
                } else if child.element == "input" {
                    let input = MaterialXNodeDefInput(
                        type: child.type ?? "",
                        value: child.value,
                        defaultgeomprop: {
                            let geomprop = child.getAttribute("defaultgeomprop")
                            return geomprop?.isEmpty == true ? nil : geomprop
                        }(),
                    )
                    inputs[child.name ?? ""] = input
                }
            }
            nodeDefs[name] = MaterialXNodeDef(
                name: name,
                node: node,
                version: version,
                isdefaultversion: isDefault,
                inputs: inputs,
                outputs: outputs,
            )
        }
        documentNodeDefs = nodeDefs
        return nodeDefs
    }

    /// Parses an XML node and its descendants into a MaterialX node tree.
    public func parseNode(_ nodeXML: MaterialXXMLNode, nodePath: String = "") -> MaterialXNode {
        materialXBuildNodeTree(nodeXML, materialX: self, parentPath: nodePath)
    }

    /// Parses XML text into a MaterialX node tree.
    private func materialXParseText(_ text: String) throws -> MaterialXNode {
        let xmlRoot = try parseMaterialXText(
            text,
            createNode: { childNodeXML, childNodePath in
                MaterialXXMLNode(
                    element: childNodeXML.element,
                    attributes: childNodeXML.attributes,
                    nodePath: materialXNodePath(
                        name: childNodeXML.getAttribute("name"),
                        parentPath: childNodePath,
                    ),
                )
            },
            addNode: { _ in },
        )
        return materialXBuildNodeTree(xmlRoot, materialX: self, parentPath: "")
    }

    /// Parses a MaterialX document and returns its materials and diagnostics.
    ///
    /// ```js
    /// const { materials, log, errors, warnings } = document.parse( text );
    /// ```
    ///
    /// ```swift
    /// let result = try document.parse(text)
    /// let materials = result.materials
    /// ```
    public func parse(
        _ text: String,
        materialName: String? = nil,
        options: MaterialXParseOptions = MaterialXParseOptions(),
    ) throws -> MaterialXParseResult {
        nodeResolver = options.nodeResolver
        documentNodeDefs = nil

        let rootNode = try materialXParseText(text)

        indexImplementations(rootNode)

        if let interfaceValidator = options.interfaceValidator {
            interfaceValidator(rootNode.nodeXML, log)
        }

        let materials = rootNode.toMaterials(materialName: materialName)
        return MaterialXParseResult(
            materials: materials,
            log: log.entries,
            errors: log.errors,
            warnings: log.warnings,
        )
    }
}

// MARK: - Texture loading support

@MainActor
private final class MaterialXLoadingCompletion {
    private var continuation: CheckedContinuation<Void, Never>?

    init(_ continuation: CheckedContinuation<Void, Never>) {
        self.continuation = continuation
    }

    func complete() {
        continuation?.resume()
        continuation = nil
    }
}

// MARK: - Node compilation

@MainActor
private func materialXCompileNodeFromRegistry(
    _ nodeX: MaterialXNode,
    out: String?,
    context: MaterialXCompileContext,
) -> Node? {
    if let handler = context.compileRegistry[nodeX.element] {
        return handler(nodeX, out, context)
    }
    if let conditional = MaterialXNodeCompiler.compileBooleanConditional(nodeX) {
        return conditional
    }
    return MaterialXNodeCompiler.compileLibrary(nodeX, out: out, context: context)
}

@MainActor
private enum MaterialXNodeCompiler {
    static let supportedCategories: [String] = [
        "constant", "convert", "add", "subtract", "multiply", "divide", "modulo",
        "power", "atan2", "abs", "absval", "sign", "floor", "ceil", "round", "trunc",
        "fract", "sin", "cos", "tan", "asin", "acos", "sqrt", "ln", "log", "exp",
        "min", "max", "clamp", "mix", "invert", "normalize", "magnitude", "dot",
        "dotproduct", "crossproduct", "distance", "safepower", "contrast", "saturate",
        "extract", "combine2", "combine3", "combine4", "ifgreater", "ifgreatereq",
        "ifequal", "and", "logical_and", "or", "logical_or", "xor", "logical_xor",
        "not", "logical_not", "remap", "range", "smoothstep", "luminance",
        "texcoord", "position", "normal", "normalmap", "image", "tiledimage",
        "triplanarprojection", "viewdirection", "transformmatrix", "invertmatrix",
        "creatematrix", "transpose", "determinant", "transformnormal", "transformvector",
        "transformpoint", "facingratio", "circle", "checkerboard",
        "hextiledimage", "hextilednormalmap",
    ]

    static func makeRegistry() -> [String: MaterialXCompileHandler] {
        var registry: [String: MaterialXCompileHandler] = [:]
        let handler: MaterialXCompileHandler = { nodeX, out, context in
            MaterialXNodeCompiler.compile(nodeX, out: out, context: context)
        }
        for category in supportedCategories {
            registry[category] = handler
        }
        return registry
    }

    static func compileBooleanConditional(_ nodeX: MaterialXNode) -> Node? {
        guard nodeX.type == "boolean" else { return nil }
        guard nodeX.element == "ifgreater" || nodeX.element == "ifgreatereq" || nodeX.element == "ifequal" else {
            return nil
        }
        let value1 = required(nodeX, "value1")
        let value2 = required(nodeX, "value2")
        if nodeX.element == "ifgreater" { return value1.greaterThan(value2) }
        if nodeX.element == "ifgreatereq" { return value1.greaterThanEqual(value2) }
        return value1.equal(value2)
    }

    static func compileLibrary(
        _ nodeX: MaterialXNode,
        out: String?,
        context: MaterialXCompileContext,
    ) -> Node? {
        guard let element = context.nodeLibrary[nodeX.element] else { return nil }
        var args: [Node] = []
        for name in element.params {
            if let value = nodeX.getNodeByName(name) {
                args.append(value)
            } else {
                nodeX.materialX.log.add(
                    MaterialXLogCodes.invalidValue,
                    message:
                        "Missing input \"\(name)\" for node \"\(nodeX.name ?? nodeX.element)\" (\(nodeX.element)) and no nodedef default. Using fallback 0.",
                    nodeName: nodeX.name,
                )
                args.append(float(0))
            }
        }
        return element.nodeFunc(args, element.usesNode ? nodeX : nil)
    }

    static func required(_ nodeX: MaterialXNode, _ name: String) -> Node {
        if let node = nodeX.getNodeByName(name) { return node }
        nodeX.materialX.log.add(
            MaterialXLogCodes.invalidValue,
            message:
                "Missing input \"\(name)\" for node \"\(nodeX.name ?? nodeX.element)\" (\(nodeX.element)) and no nodedef default. Using fallback 0.",
            nodeName: nodeX.name,
        )
        return float(0)
    }

    static func required(_ nodeX: MaterialXNode, _ names: String...) -> [Node] {
        names.map { required(nodeX, $0) }
    }

    static func compile(_ nodeX: MaterialXNode, out: String?, context: MaterialXCompileContext) -> Node? {
        switch nodeX.element {
        case "constant":
            return nodeX.getNodeByName("value")
        case "convert":
            return compileConvert(nodeX)
        case "add":
            let values = required(nodeX, "in1", "in2")
            return values[0].add(values[1])
        case "subtract":
            let values = required(nodeX, "in1", "in2")
            return values[0].sub(values[1])
        case "multiply":
            let values = required(nodeX, "in1", "in2")
            return values[0].mul(values[1])
        case "divide":
            let values = required(nodeX, "in1", "in2")
            return values[0].div(values[1])
        case "modulo":
            let values = required(nodeX, "in1", "in2")
            return values[0].sub(values[1].mul(values[0].div(values[1]).floor()))
        case "power":
            let values = required(nodeX, "in1", "in2")
            return pow(values[0], values[1])
        case "atan2":
            let values = required(nodeX, "iny", "inx")
            return atan(values[0], values[1])
        case "abs", "absval":
            return abs(required(nodeX, "in"))
        case "sign":
            return sign(required(nodeX, "in"))
        case "floor":
            return floor(required(nodeX, "in"))
        case "ceil":
            return ceil(required(nodeX, "in"))
        case "round":
            return round(required(nodeX, "in"))
        case "trunc":
            return trunc(required(nodeX, "in"))
        case "fract":
            return fract(required(nodeX, "in"))
        case "sin":
            return sin(required(nodeX, "in"))
        case "cos":
            return cos(required(nodeX, "in"))
        case "tan":
            return tan(required(nodeX, "in"))
        case "asin":
            return asin(required(nodeX, "in"))
        case "acos":
            return acos(required(nodeX, "in"))
        case "sqrt":
            return sqrt(required(nodeX, "in"))
        case "ln", "log":
            return log(required(nodeX, "in"))
        case "exp":
            return exp(required(nodeX, "in"))
        case "min":
            let values = required(nodeX, "in1", "in2")
            return min(values[0], values[1])
        case "max":
            let values = required(nodeX, "in1", "in2")
            return max(values[0], values[1])
        case "clamp":
            let values = required(nodeX, "in", "low", "high")
            return min(max(values[0], values[1]), values[2])
        case "mix":
            let values = required(nodeX, "bg", "fg", "mix")
            return mix(values[0], values[1], values[2])
        case "invert":
            let values = required(nodeX, "in", "amount")
            return values[1].sub(values[0])
        case "normalize":
            let input = required(nodeX, "in")
            let zeroNode = materialXZeroNodeForType(nodeX.type)
            let lengthSquared = input.dot(input)
            let safeLengthSquared = max(lengthSquared, float(1e-8))
            let normalized = input.mul(float(1).div(safeLengthSquared.sqrt()))
            return abs(lengthSquared).lessThan(float(1e-8)).select(zeroNode, normalized)
        case "magnitude":
            return required(nodeX, "in").length()
        case "dot":
            return required(nodeX, "in")
        case "dotproduct":
            let values = required(nodeX, "in1", "in2")
            return values[0].dot(values[1])
        case "crossproduct":
            let values = required(nodeX, "in1", "in2")
            return cross(values[0], values[1])
        case "distance":
            let values = required(nodeX, "in1", "in2")
            return distance(values[0], values[1])
        case "safepower":
            let values = required(nodeX, "in1", "in2")
            return abs(values[0]).pow(values[1]).mul(sign(values[0]))
        case "contrast":
            let values = required(nodeX, "in", "amount", "pivot")
            return values[0].sub(values[2]).mul(values[1]).add(values[2])
        case "saturate":
            let values = required(nodeX, "in", "amount")
            let input = vec3(values[0])
            let luminance = input.dot(vec3(0.2126, 0.7152, 0.0722))
            return mix(vec3(luminance), input, values[1])
        case "extract":
            let input = required(nodeX, "in")
            let index = materialXGetConstInt(nodeX.getNodeByName("index")) ?? 0
            return materialXElementNode(input, index)
        case "combine2":
            let values = required(nodeX, "in1", "in2")
            return vec2(values[0], values[1])
        case "combine3":
            let values = required(nodeX, "in1", "in2", "in3")
            return vec3(values[0], values[1], values[2])
        case "combine4":
            let values = required(nodeX, "in1", "in2", "in3", "in4")
            return vec4(values[0], values[1], values[2], values[3])
        case "ifgreater", "ifgreatereq", "ifequal":
            if let conditional = compileBooleanConditional(nodeX) {
                return conditional
            }
            let value1 = required(nodeX, "value1")
            let value2 = required(nodeX, "value2")
            let in1 = required(nodeX, "in1")
            let in2 = required(nodeX, "in2")
            let condition: Node
            if nodeX.element == "ifgreater" {
                condition = value1.greaterThan(value2)
            } else if nodeX.element == "ifgreatereq" {
                condition = value1.greaterThanEqual(value2)
            } else {
                condition = value1.equal(value2)
            }
            return condition.select(in1, in2)
        case "and", "logical_and":
            let values = required(nodeX, "in1", "in2")
            return nodeX.toBooleanNode(values[0]).and(nodeX.toBooleanNode(values[1]))
        case "or", "logical_or":
            let values = required(nodeX, "in1", "in2")
            return nodeX.toBooleanNode(values[0]).or(nodeX.toBooleanNode(values[1]))
        case "xor", "logical_xor":
            let values = required(nodeX, "in1", "in2")
            return nodeX.toBooleanNode(values[0]).xor(nodeX.toBooleanNode(values[1]))
        case "not", "logical_not":
            return nodeX.toBooleanNode(required(nodeX, "in")).not()
        case "remap":
            return compileRemap(nodeX)
        case "range":
            return compileRange(nodeX)
        case "smoothstep":
            return compileSmoothStep(nodeX)
        case "luminance":
            let input = required(nodeX, "in")
            let coefficients = required(nodeX, "lumacoeffs")
            return input.dot(coefficients)
        case "texcoord":
            let indexNode = nodeX.getChildByName("index")
            let index = indexNode.flatMap { Int($0.getValue()) } ?? 0
            return context.getTexcoordNode(index)
        case "position":
            return compileSpaceInput(nodeX, objectNode: positionLocal(), worldNode: positionWorld())
        case "normal":
            return normalize(compileSpaceInput(nodeX, objectNode: normalLocal(), worldNode: normalWorld()))
        case "normalmap":
            return compileNormalMap(nodeX)
        case "image":
            return compileImageLike(nodeX, context: context)
        case "tiledimage":
            return compileTiledImage(nodeX, context: context)
        case "triplanarprojection":
            return compileTriplanarProjection(nodeX, context: context)
        case "hextiledimage", "hextilednormalmap":
            return compileHexTiledTexture(nodeX, context: context, category: nodeX.element)
        case "viewdirection":
            let space = materialXStringValue(nodeX.getNodeByName("space"))
            return materialXViewDirection(space)
        case "transformmatrix":
            return compileTransformMatrix(nodeX)
        case "invertmatrix":
            return compileInvertMatrix(nodeX, context: context)
        case "creatematrix":
            return compileCreateMatrix(nodeX)
        case "transpose":
            return transpose(required(nodeX, "in"))
        case "determinant":
            return determinant(required(nodeX, "in"))
        case "transformnormal":
            return compileTransformNormal(nodeX)
        case "transformvector":
            return compileTransformVector(nodeX)
        case "transformpoint":
            return compileTransformPoint(nodeX)
        case "facingratio":
            return compileFacingRatio(nodeX)
        case "circle":
            return compileCircle(nodeX)
        case "checkerboard":
            return compileCheckerboard(nodeX)
        default:
            return nil
        }
    }

    static func compileConvert(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let inputElement = nodeX.getChildByName("in")
        let inputType =
            (inputElement?.type?.isEmpty == false ? inputElement?.type : nil) ?? nodeX.getNodeDefInputType("in")
        let targetType = nodeX.type

        if targetType == "boolean" {
            return nodeX.toBooleanNode(input)
        }
        if inputType == "boolean" {
            let mask = nodeX.toBooleanNode(input).select(float(1), float(0))
            if let targetType, materialXThreeComponentTypes.contains(targetType) {
                let componentCount = MaterialXUtils.getComponentCountForType(targetType)
                var components: [Node] = []
                for _ in 0..<componentCount { components.append(mask) }
                return makeVectorNode(type: targetType, components: components)
            }
            return convertToType(targetType, mask)
        }
        if let inputType, materialXScalarTypes.contains(inputType),
            let targetType, materialXThreeComponentTypes.contains(targetType)
        {
            let componentCount = MaterialXUtils.getComponentCountForType(targetType)
            var components: [Node] = []
            for _ in 0..<componentCount { components.append(input) }
            return makeVectorNode(type: targetType, components: components)
        }
        if let inputType, materialXThreeComponentTypes.contains(inputType),
            let targetType, materialXScalarTypes.contains(targetType)
        {
            return convertToType(targetType, materialXElementNode(input, 0))
        }
        return convertToType(targetType, input)
    }

    static func makeVectorNode(type: String, components: [Node]) -> Node {
        switch type {
        case "vector2":
            return vec2(components[0], components[1])
        case "vector3":
            return vec3(components[0], components[1], components[2])
        case "color3":
            return color(vec3(components[0], components[1], components[2]))
        default:
            return vec4(components[0], components[1], components[2], components[3])
        }
    }

    static func convertToType(_ type: String?, _ node: Node) -> Node {
        guard let type else { return float(node) }
        switch type {
        case "integer": return int(node)
        case "float": return float(node)
        case "vector2": return vec2(node)
        case "vector3": return vec3(node)
        case "vector4", "color4": return vec4(node)
        case "color3": return color(node)
        case "matrix33": return mat3(node)
        case "matrix44": return mat4(node)
        case "boolean": return node.notEqual(float(0))
        default: return float(node)
        }
    }

    static func compileRemap(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "inlow", "inhigh", "outlow", "outhigh")
        let denominator = values[2].sub(values[1])
        let isDegenerate = abs(denominator).lessThan(float(1e-8))
        let safeDenominator = isDegenerate.select(float(1), denominator)
        let remapped = values[0].sub(values[1]).div(safeDenominator).mul(values[4].sub(values[3])).add(values[3])
        return isDegenerate.select(values[3], remapped)
    }

    static func compileRange(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "inlow", "inhigh", "outlow", "outhigh", "gamma")
        let doClamp = required(nodeX, "doclamp")
        let denominator = values[2].sub(values[1])
        let isDegenerate = abs(denominator).lessThan(float(1e-8))
        let safeDenominator = isDegenerate.select(float(1), denominator)
        let normalized = values[0].sub(values[1]).div(safeDenominator)
        let reciprocalGamma = float(1).div(values[5])
        let gammaApplied = pow(abs(normalized), reciprocalGamma).mul(sign(normalized))
        let remapped = gammaApplied.mul(values[4].sub(values[3])).add(values[3])
        let result = isDegenerate.select(values[3], remapped)
        let clamped = min(max(result, values[3]), values[4])
        return nodeX.toBooleanNode(doClamp).select(clamped, result)
    }

    static func compileSmoothStep(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "low", "high")
        let input = values[0]
        let low = values[1]
        let high = values[2]
        let range = high.sub(low)
        let safeRange = max(abs(range), float(1e-6))
        let t = input.sub(low).div(safeRange).clamp(float(0), float(1))
        let hermite = t.mul(t).mul(float(3).sub(float(2).mul(t)))
        let fallback = step(high, input)
        let useFallback = step(high, low)
        return mix(hermite, fallback, useFallback)
    }

    static func compileSpaceInput(_ nodeX: MaterialXNode, objectNode: Node, worldNode: Node) -> Node {
        let space = materialXNormalizeSpaceName(materialXStringValue(nodeX.getNodeByName("space")), fallback: "object")
        return space == "world" ? worldNode : objectNode
    }

    static func compileNormalMap(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "in", "scale", "normal", "tangent", "bitangent")
        return materialXNormalMapNodes(
            input: values[0],
            scale: values[1],
            normal: values[2],
            tangent: values[3],
            bitangent: values[4],
        )
    }

    static func materialXNormalMapNodes(
        input: Node,
        scale: Node,
        normal: Node,
        tangent: Node,
        bitangent: Node,
    ) -> Node {
        let mapValue = materialXToVec3Channels(input)
        let decoded = mapValue.mul(2).sub(vec3(1, 1, 1))
        let safeValue = mapValue.dot(mapValue).equal(0).select(vec3(0, 0, 1), decoded)
        let scaleX = materialXElementNode(scale, 0)
        let scaleY = materialXElementNode(scale, 1)
        let blended = tangent.mul(materialXElementNode(safeValue, 0).mul(scaleX))
            .add(bitangent.mul(materialXElementNode(safeValue, 1).mul(scaleY)))
            .add(normal.mul(materialXElementNode(safeValue, 2)))
        return normalize(blended)
    }

    static func compileHexTiledTexture(
        _ nodeX: MaterialXNode,
        context: MaterialXCompileContext,
        category: String,
    ) -> Node {
        let file = nodeX.getChildByName("file")
        if file == nil {
            nodeX.materialX.log.add(
                MaterialXLogCodes.invalidValue,
                message: "Texture node \"\(nodeX.name ?? nodeX.element)\" is missing required input \"file\".",
                nodeName: nodeX.name,
            )
            if category == "hextilednormalmap" {
                return normalize(nodeX.getNodeByName("normal") ?? normalWorld())
            }
            return vec4(0, 0, 0, 1)
        }
        let textureFile = file?.getTexture()
        guard let textureFile else {
            if category == "hextilednormalmap" {
                return normalize(nodeX.getNodeByName("normal") ?? normalWorld())
            }
            return vec4(0, 0, 0, 1)
        }
        let uvNode = required(nodeX, "texcoord")
        let tiling = required(nodeX, "tiling")
        let rotation = required(nodeX, "rotation")
        let rotationRange = required(nodeX, "rotationrange")
        let scale = required(nodeX, "scale")
        let scaleRange = required(nodeX, "scalerange")
        let offset = required(nodeX, "offset")
        let offsetRange = required(nodeX, "offsetrange")
        let falloff = required(nodeX, "falloff")

        let transformedUv = context.mxFromBottomLeftUvSpace(uvNode.mul(tiling))
        let tileData = context.mxHextileCoord(
            transformedUv,
            rotation,
            rotationRange,
            scale,
            scaleRange,
            offset,
            offsetRange,
        )
        let textureValue = textureFile.texture ?? Texture()
        var samples: [Node] = []
        for coordinate in tileData.coords {
            let sampled: Node = texture(textureValue, coordinate)
            samples.append(applyTextureColorSpace(sampled, file: file))
        }
        let c0 = materialXToVec3Channels(samples[0])
        let c1 = materialXToVec3Channels(samples[1])
        let c2 = materialXToVec3Channels(samples[2])
        let cw: Node
        if category == "hextilednormalmap" {
            cw = vec3(1, 1, 1)
        } else {
            let falloffContrast = required(nodeX, "falloffcontrast")
            let lumaCoeffs = required(nodeX, "lumacoeffs")
            let weight = falloffContrast.mul(0.5)
            cw = mix(
                vec3(1, 1, 1),
                vec3(c0.dot(lumaCoeffs), c1.dot(lumaCoeffs), c2.dot(lumaCoeffs)),
                vec3(weight, weight, weight),
            )
        }
        let blendWeights = context.mxHextileComputeBlendWeights(cw, tileData.weights, falloff)
        let alphaWeights = context.mxHextileComputeBlendWeights(vec3(1, 1, 1), tileData.weights, falloff)
        let blendedRgb = materialXElementNode(blendWeights, 0).mul(c0)
            .add(materialXElementNode(blendWeights, 1).mul(c1))
            .add(materialXElementNode(blendWeights, 2).mul(c2))
        let blendedAlpha = materialXElementNode(alphaWeights, 0).mul(materialXElementNode(samples[0], 3))
            .add(materialXElementNode(alphaWeights, 1).mul(materialXElementNode(samples[1], 3)))
            .add(materialXElementNode(alphaWeights, 2).mul(materialXElementNode(samples[2], 3)))
        let blended = vec4(blendedRgb, blendedAlpha)

        if category == "hextilednormalmap" {
            var normalSample: Node = blended
            if let flipG = nodeX.getNodeByName("flip_g") {
                let flipped = vec4(
                    materialXElementNode(blended, 0),
                    float(1).sub(materialXElementNode(blended, 1)),
                    materialXElementNode(blended, 2),
                    materialXElementNode(blended, 3),
                )
                normalSample = nodeX.toBooleanNode(flipG).select(flipped, blended)
            }
            let strength = required(nodeX, "strength")
            let normal = required(nodeX, "normal")
            let tangent = required(nodeX, "tangent")
            let bitangent = required(nodeX, "bitangent")
            return materialXNormalMapNodes(
                input: materialXToVec3Channels(normalSample),
                scale: strength,
                normal: normal,
                tangent: tangent,
                bitangent: bitangent,
            )
        }
        return blended
    }

    struct TextureInputs {
        let file: MaterialXNode?
        let uvNode: Node
        let textureFile: TextureNode?
        let defaultNode: Node
        let addressModes: MaterialXTextureAddressModes
    }

    static func getTextureInputs(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> TextureInputs {
        let file = nodeX.getChildByName("file")
        let uvNode = nodeX.getNodeByName("texcoord") ?? context.getTexcoordNode(0)
        let textureFile = file?.getTexture()
        let defaultNode = required(nodeX, "default")
        let addressModes = nodeX.getTextureAddressModes()
        return TextureInputs(
            file: file,
            uvNode: uvNode,
            textureFile: textureFile,
            defaultNode: defaultNode,
            addressModes: addressModes,
        )
    }

    static func sampleTexture(
        _ textureFile: TextureNode?,
        uvNode: Node,
        context: MaterialXCompileContext,
        fallback: Node,
        addressModes: MaterialXTextureAddressModes?,
        defaultNode: Node,
    ) -> Node {
        guard let textureFile else { return fallback }
        let textureUvNode = context.mxFromBottomLeftUvSpace(uvNode)
        let sampled: Node = texture(textureFile.texture ?? Texture(), textureUvNode)
        guard let addressModes else { return sampled }
        var outsideBounds: Node?
        if addressModes.u == "constant" {
            let u = materialXElementNode(textureUvNode, 0)
            outsideBounds = u.lessThan(float(0)).or(u.greaterThan(float(1)))
        }
        if addressModes.v == "constant" {
            let v = materialXElementNode(textureUvNode, 1)
            let vOutsideBounds = v.lessThan(float(0)).or(v.greaterThan(float(1)))
            if let existing = outsideBounds {
                outsideBounds = existing.or(vOutsideBounds)
            } else {
                outsideBounds = vOutsideBounds
            }
        }
        if let outsideBounds {
            return outsideBounds.select(defaultNode, sampled)
        }
        return sampled
    }

    static func applyTextureColorSpace(_ node: Node, file: MaterialXNode?) -> Node {
        guard let file, let colorSpaceNode = file.getColorSpaceNode() else { return node }
        return colorSpaceNode(node)
    }

    static func compileImageLike(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node {
        let inputs = getTextureInputs(nodeX, context: context)
        let textureDefault = materialXToTextureDefaultNode(inputs.defaultNode, type: nodeX.type)
        let sampled = sampleTexture(
            inputs.textureFile,
            uvNode: inputs.uvNode,
            context: context,
            fallback: textureDefault,
            addressModes: inputs.addressModes,
            defaultNode: textureDefault,
        )
        return applyTextureColorSpace(sampled, file: inputs.file)
    }

    static func compileTiledImage(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node {
        let inputs = getTextureInputs(nodeX, context: context)
        let textureDefault = materialXToTextureDefaultNode(inputs.defaultNode, type: nodeX.type)
        guard inputs.textureFile != nil else { return textureDefault }
        let uvTiling = required(nodeX, "uvtiling")
        let uvOffset = required(nodeX, "uvoffset")
        let transformedUv = context.mxTransformUv(uvTiling, uvOffset, inputs.uvNode)
        let sampled = sampleTexture(
            inputs.textureFile,
            uvNode: transformedUv,
            context: context,
            fallback: textureDefault,
            addressModes: inputs.addressModes,
            defaultNode: textureDefault,
        )
        return applyTextureColorSpace(sampled, file: inputs.file)
    }

    static func compileTriplanarProjection(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node {
        let position = required(nodeX, "position")
        let normal = required(nodeX, "normal")
        let upAxis = required(nodeX, "upaxis")
        let blend = required(nodeX, "blend")
        let defaultNode = required(nodeX, "default")
        let textureDefault = materialXToTextureDefaultNode(defaultNode, type: nodeX.type)

        let x = materialXElementNode(position, 0)
        let y = materialXElementNode(position, 1)
        let z = materialXElementNode(position, 2)
        let xUp = upAxis.equal(int(0))
        let zUp = upAxis.equal(int(2))
        let texcoords: [(String, Node)] = [
            ("filex", zUp.select(vec2(y, z), vec2(z, y))),
            ("filey", xUp.select(vec2(z, x), vec2(x, z))),
            ("filez", xUp.select(vec2(y.negate(), x), vec2(x, y))),
        ]
        let fourChannels = nodeX.type == "color4" || nodeX.type == "vector4"
        var samples: [Node] = []
        for (fileInput, texcoord) in texcoords {
            let file = nodeX.getChildByName(fileInput)
            let textureFile = (file != nil && file?.getValue() != "") ? file?.getTexture() : nil
            let sample = sampleTexture(
                textureFile,
                uvNode: texcoord,
                context: context,
                fallback: textureDefault,
                addressModes: nil,
                defaultNode: textureDefault,
            )
            let colorSpaceAdjusted = applyTextureColorSpace(sample, file: file)
            samples.append(fourChannels ? colorSpaceAdjusted : materialXToVec3Channels(colorSpaceAdjusted))
        }
        let absNormal = abs(normalize(normal))
        let weights = pow(
            absNormal.div(absNormal.dot(vec3(1, 1, 1))),
            float(1).div(clamp(blend, float(0.03), float(1))),
        )
        let normalizedWeights = weights.div(weights.dot(vec3(1, 1, 1)))
        return samples[0].mul(materialXElementNode(normalizedWeights, 0))
            .add(samples[1].mul(materialXElementNode(normalizedWeights, 1)))
            .add(samples[2].mul(materialXElementNode(normalizedWeights, 2)))
    }

    static func compileTransformMatrix(_ nodeX: MaterialXNode) -> Node {
        let inputType = nodeX.getNodeDefInputType("in")
        let matrixType = nodeX.getNodeDefInputType("mat")
        let inNode = required(nodeX, "in")
        let matrixNode = required(nodeX, "mat")
        if inputType == "vector2" {
            let transformed = matrixNode.mul(
                vec3(materialXElementNode(inNode, 0), materialXElementNode(inNode, 1), 1)
            )
            return vec2(materialXElementNode(transformed, 0), materialXElementNode(transformed, 1))
        }
        if inputType == "vector3" && matrixType == "matrix33" {
            return matrixNode.mul(
                vec3(
                    materialXElementNode(inNode, 0),
                    materialXElementNode(inNode, 1),
                    materialXElementNode(inNode, 2),
                )
            )
        }
        if inputType == "vector3" {
            let transformed = matrixNode.mul(
                vec4(
                    materialXElementNode(inNode, 0),
                    materialXElementNode(inNode, 1),
                    materialXElementNode(inNode, 2),
                    float(1),
                )
            )
            return vec3(
                materialXElementNode(transformed, 0),
                materialXElementNode(transformed, 1),
                materialXElementNode(transformed, 2),
            )
        }
        return matrixNode.mul(
            vec4(
                materialXElementNode(inNode, 0),
                materialXElementNode(inNode, 1),
                materialXElementNode(inNode, 2),
                materialXElementNode(inNode, 3),
            )
        )
    }

    static func compileCreateMatrix(_ nodeX: MaterialXNode) -> Node {
        if nodeX.type == "matrix44" {
            let vector3Input = nodeX.getNodeDefInputType("in1") == "vector3"
            func toVec4(_ name: String, _ w: CGFloat) -> Node {
                let input = required(nodeX, name)
                if vector3Input {
                    return vec4(
                        materialXElementNode(input, 0),
                        materialXElementNode(input, 1),
                        materialXElementNode(input, 2),
                        float(w),
                    )
                }
                return input
            }
            let in1 = toVec4("in1", 0)
            let in2 = toVec4("in2", 0)
            let in3 = toVec4("in3", 0)
            let in4 = toVec4("in4", 1)
            return MaterialXMatrixConstructorNode(columns: [in1, in2, in3, in4], size: 4)
        }
        let in1 = required(nodeX, "in1")
        let in2 = required(nodeX, "in2")
        let in3 = required(nodeX, "in3")
        return MaterialXMatrixConstructorNode(columns: [in1, in2, in3], size: 3)
    }

    static func compileInvertMatrix(_ nodeX: MaterialXNode, context: MaterialXCompileContext) -> Node? {
        let inputNode = nodeX.getChildByName("in")
        let matrixType = inputNode?.type
        let isMatrixType = matrixType == "matrix33" || matrixType == "matrix44"
        if let inputNode, inputNode.isConst, isMatrixType, let matrixType {
            let size = matrixType == "matrix33" ? 3 : 4
            let identityValues = size == 3 ? context.identityMat3Values : context.identityMat4Values
            let matrixValues = inputNode.getVector()
            if let invertedValues = context.invertConstantMatrixValues(matrixValues, size) {
                return materialXCreateMatrixNodeFromRowMajor(size: size, values: invertedValues)
            }
            nodeX.materialX.log.add(
                MaterialXLogCodes.invalidValue,
                message: "Matrix input for \"\(nodeX.name ?? nodeX.element)\" is singular; using identity fallback.",
                nodeName: nodeX.name,
            )
            return materialXCreateMatrixNodeFromRowMajor(size: size, values: identityValues)
        }
        let inNode = required(nodeX, "in")
        if isMatrixType {
            return inverse(inNode)
        }
        return inNode
    }

    static func compileTransformNormal(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let from = materialXNormalizeSpaceName(
            materialXStringValue(nodeX.getNodeByName("fromspace")),
            fallback: "world",
        )
        let to = materialXNormalizeSpaceName(materialXStringValue(nodeX.getNodeByName("tospace")), fallback: "world")
        let normal = vec3(input)
        if from == to { return normalize(normal) }
        if from == "object" && to == "world" {
            return normalize(normal.mul(ConvertNode(modelNormalMatrix(), convertTo: "mat3")))
        }
        return normalize(normal.mul(MaterialXMatrix3FromMatrix4Node(modelWorldMatrix())))
    }

    static func compileTransformVector(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let from = materialXNormalizeSpaceName(
            materialXStringValue(nodeX.getNodeByName("fromspace")),
            fallback: "world",
        )
        let to = materialXNormalizeSpaceName(materialXStringValue(nodeX.getNodeByName("tospace")), fallback: "world")
        let vector = vec3(input)
        if from == to { return vector }
        if from == "object" && to == "world" {
            return vector.mul(MaterialXMatrix3FromMatrix4Node(modelWorldMatrix()))
        }
        return vector
    }

    static func compileTransformPoint(_ nodeX: MaterialXNode) -> Node {
        let input = required(nodeX, "in")
        let from = materialXNormalizeSpaceName(
            materialXStringValue(nodeX.getNodeByName("fromspace")),
            fallback: "world",
        )
        let to = materialXNormalizeSpaceName(materialXStringValue(nodeX.getNodeByName("tospace")), fallback: "world")
        let point = vec3(input)
        if from == to { return point }
        let point4 = vec4(point, 1)
        let matrix =
            from == "object" && to == "world"
            ? modelWorldMatrix()
            : inverse(modelWorldMatrix())
        let transformed = matrix.mul(point4)
        return vec3(
            materialXElementNode(transformed, 0),
            materialXElementNode(transformed, 1),
            materialXElementNode(transformed, 2),
        )
    }

    static func compileViewDirection(_ nodeX: MaterialXNode) -> Node {
        materialXViewDirection(materialXStringValue(nodeX.getNodeByName("space")))
    }

    static func compileFacingRatio(_ nodeX: MaterialXNode) -> Node {
        let viewdirection = required(nodeX, "viewdirection")
        let normal = required(nodeX, "normal")
        let faceforward = nodeX.toBooleanNode(required(nodeX, "faceforward"))
        let invert = nodeX.toBooleanNode(required(nodeX, "invert"))
        let cosine = viewdirection.dot(normal)
        let facing = faceforward.select(abs(cosine), cosine.mul(-1))
        return invert.select(float(1).sub(facing), facing)
    }

    static func compileCircle(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "texcoord", "center", "radius")
        let delta = values[0].sub(values[1])
        let distanceSquared = delta.dot(delta)
        let radiusSquared = values[2].mul(values[2])
        return distanceSquared.greaterThan(radiusSquared).select(float(0), float(1))
    }

    static func compileCheckerboard(_ nodeX: MaterialXNode) -> Node {
        let values = required(nodeX, "color1", "color2", "uvtiling", "uvoffset", "texcoord")
        let tiledUv = values[4].mul(values[2]).sub(values[3])
        let checkerMix = floor(tiledUv).dot(vec2(1, 1)).sub(float(2).mul(floor(tiledUv).dot(vec2(1, 1)).div(2)))
        return mix(values[1], values[0], checkerMix)
    }
}

// MARK: - Surface mapping

@MainActor
private func materialXApplySurfaceMapping(_ nodeX: MaterialXNode, to material: NodeMaterial) -> Bool {
    switch nodeX.element {
    case "surface_unlit":
        materialXApplySurfaceUnlit(nodeX, to: material)
        return true
    case "standard_surface":
        materialXApplyStandardSurface(nodeX, to: material)
        return true
    case "gltf_pbr":
        materialXApplyGltfPbr(nodeX, to: material)
        return true
    case "open_pbr_surface":
        materialXApplyOpenPbr(nodeX, to: material)
        return true
    case "displacement":
        materialXApplyDisplacement(nodeX, to: material)
        return true
    default:
        return false
    }
}

@MainActor
private func materialXAuthoredNodes(_ nodeX: MaterialXNode) -> [String: Node] {
    var authored: [String: Node] = [:]
    for (name, value) in nodeX.getNodes() {
        if let value {
            authored[name] = value
        }
    }
    return authored
}

@MainActor
private func materialXMergedInputNodes(_ nodeX: MaterialXNode) -> [String: Node] {
    var inputs = nodeX.getDefaultInputNodes()
    for (name, value) in materialXAuthoredNodes(nodeX) {
        inputs[name] = value
    }
    return inputs
}

@MainActor
private func materialXInputValue(_ inputs: [String: Node], _ name: String, fallback: Node) -> Node {
    inputs[name] ?? fallback
}

@MainActor
private func materialXSetTransmissionFlags(
    _ material: NodeMaterial,
    transmissionNode: Node?,
    opacityNode: Node?,
    allowOpacityTransparency: Bool = true,
) {
    if allowOpacityTransparency && materialXIsMeaningfulNode(opacityNode, target: 1) {
        material.transparent = true
    }
    if materialXIsMeaningfulNode(transmissionNode) {
        material.side = DoubleSide
        material.transparent = true
    }
}

@MainActor
private func materialXApplySurfaceUnlit(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let inputs = materialXMergedInputNodes(nodeX)
    let emission = materialXInputValue(inputs, "emission", fallback: float(0))
    let emissionColor = materialXInputValue(inputs, "emission_color", fallback: vec3(0, 0, 0))
    let opacity = materialXInputValue(inputs, "opacity", fallback: float(1))
    material.colorNode = emissionColor.mul(emission).mul(opacity)

    if materialXIsMeaningfulNode(inputs["opacity"], target: 1) || materialXIsMeaningfulNode(inputs["transmission"]) {
        let transmission = materialXInputValue(inputs, "transmission", fallback: float(0))
        let transmissionColor = materialXInputValue(inputs, "transmission_color", fallback: vec3(1, 1, 1))
        let transparency = mix(vec3(1, 1, 1), transmissionColor.mul(transmission), opacity)
        material.opacityNode = float(1).sub(transparency.dot(vec3(1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0)))
        material.transparent = true
        material.blending = CustomBlending
        material.blendEquation = AddEquation
        material.blendSrc = OneFactor
        material.blendDst = OneMinusSrcAlphaFactor
    }
}

@MainActor
private func materialXApplyStandardSurface(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let inputs = materialXMergedInputNodes(nodeX)
    let authored = materialXAuthoredNodes(nodeX)
    let base = materialXInputValue(inputs, "base", fallback: float(1))
    let baseColor = materialXInputValue(inputs, "base_color", fallback: vec3(0.8, 0.8, 0.8))
    let coat = inputs["coat"]
    let coatEnabled = materialXIsMeaningfulNode(coat)
    let sheenEnabled = materialXIsMeaningfulNode(inputs["sheen"])
    let transmission = inputs["transmission"]
    let transmissionEnabled = materialXIsMeaningfulNode(transmission)
    let thinFilmEnabled = materialXIsMeaningfulNode(inputs["thin_film_thickness"])

    var colorNode: Node = base.mul(baseColor)
    if coatEnabled {
        colorNode = colorNode.mul(materialXInputValue(inputs, "coat_color", fallback: vec3(1, 1, 1)))
    }
    if transmissionEnabled {
        colorNode = mix(
            colorNode,
            materialXInputValue(inputs, "transmission_color", fallback: vec3(1, 1, 1)),
            transmission ?? float(0),
        )
    }
    let opacityNode = materialXElementNode(materialXInputValue(inputs, "opacity", fallback: float(1)), 0)

    material.colorNode = colorNode
    if materialXIsMeaningfulNode(opacityNode, target: 1) {
        material.opacityNode = opacityNode
    }
    if let normal = authored["normal"] {
        material.normalNode = normal
    }
    if let coatNormal = authored["coat_normal"] {
        material.userData["materialx.coatNormal"] = coatNormal
    }
    if transmissionEnabled {
        material.side = DoubleSide
        material.transparent = true
    }
    if sheenEnabled || coatEnabled || thinFilmEnabled {
        material.userData["materialx.surface"] = nodeX.element
    }
    if !materialXIsEffectivelyZero(inputs["emission"]), let emission = inputs["emission"],
        let emissionColor = inputs["emission_color"]
    {
        material.userData["materialx.emission"] = emissionColor.mul(emission)
    }
    materialXSetTransmissionFlags(material, transmissionNode: transmission, opacityNode: opacityNode)
}

@MainActor
private func materialXApplyGltfPbr(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let inputs = materialXMergedInputNodes(nodeX)
    let authored = materialXAuthoredNodes(nodeX)
    let alphaModeLiteral = materialXGetConstNumber(inputs["alpha_mode"])
    let alphaMode = alphaModeLiteral == nil ? 2 : Int((alphaModeLiteral ?? 2).rounded())
    let isAlphaMaskMode = alphaMode == 1
    let isAlphaBlendMode = alphaMode == 2
    let alpha = materialXInputValue(inputs, "alpha", fallback: float(1))
    let opacityNode = alphaMode == 0 ? float(1) : alpha
    let transmission = inputs["transmission"]
    let transmissionEnabled = materialXIsMeaningfulNode(transmission)
    let clearcoatEnabled = materialXIsMeaningfulNode(inputs["clearcoat"])
    let clearcoat = inputs["clearcoat"]
    let clearcoatRoughness = inputs["clearcoat_roughness"]
    let clearcoatNormal = authored["clearcoat_normal"]
    let iridescenceEnabled = materialXIsMeaningfulNode(inputs["iridescence"])
    let iridescence = inputs["iridescence"]
    let iridescenceIOR = inputs["iridescence_ior"]
    let iridescenceThickness = inputs["iridescence_thickness"]

    material.colorNode = materialXInputValue(inputs, "base_color", fallback: vec4(1, 1, 1, 1))
    if let roughness = materialXGetConstNumber(inputs["roughness"]) {
        material.userData["materialx.roughness"] = roughness
    }
    if let metalness = materialXGetConstNumber(inputs["metallic"]) {
        material.userData["materialx.metalness"] = metalness
    }
    if let occlusion = inputs["occlusion"] {
        material.aoNode = occlusion
    }
    if materialXIsMeaningfulNode(opacityNode, target: 1) {
        material.opacityNode = opacityNode
    }
    if isAlphaMaskMode {
        if let cutoff = inputs["alpha_cutoff"] {
            material.alphaTestNode = cutoff
            if let value = materialXGetConstNumber(cutoff) {
                material.alphaTest = value
            }
        }
    }
    if clearcoatEnabled {
        material.userData["materialx.clearcoat"] = clearcoat as Any
        if let clearcoatRoughness { material.userData["materialx.clearcoatRoughness"] = clearcoatRoughness }
        if let clearcoatNormal { material.userData["materialx.clearcoatNormal"] = clearcoatNormal }
    }
    if iridescenceEnabled {
        if let iridescence { material.userData["materialx.iridescence"] = iridescence }
        if let iridescenceIOR { material.userData["materialx.iridescenceIOR"] = iridescenceIOR }
        if let iridescenceThickness { material.userData["materialx.iridescenceThickness"] = iridescenceThickness }
    }
    if let normal = authored["normal"] {
        material.normalNode = normal
    }
    if transmissionEnabled { material.side = DoubleSide }
    if isAlphaBlendMode || materialXIsMeaningfulNode(opacityNode, target: 1) || transmissionEnabled {
        material.transparent = true
    }
    materialXSetTransmissionFlags(
        material,
        transmissionNode: transmission,
        opacityNode: opacityNode,
        allowOpacityTransparency: isAlphaBlendMode,
    )
}

@MainActor
private func materialXApplyOpenPbr(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let inputs = materialXMergedInputNodes(nodeX)
    let authored = materialXAuthoredNodes(nodeX)
    let baseWeight = materialXInputValue(inputs, "base_weight", fallback: float(1))
    let baseColor = materialXInputValue(inputs, "base_color", fallback: vec3(1, 1, 1))
    material.colorNode = baseWeight.mul(baseColor)
    if let roughness = materialXGetConstNumber(inputs["specular_roughness"]) {
        material.userData["materialx.roughness"] = roughness
    }
    if let metalness = materialXGetConstNumber(inputs["base_metalness"]) {
        material.userData["materialx.metalness"] = metalness
    }
    if let opacity = inputs["geometry_opacity"] {
        if materialXIsMeaningfulNode(opacity, target: 1) {
            material.opacityNode = opacity
            material.transparent = true
        }
    }
    if let normal = authored["geometry_normal"] {
        material.normalNode = normal
    }
    if let coatNormal = authored["geometry_coat_normal"] {
        material.userData["materialx.coatNormal"] = coatNormal
    }
    let transmissionEnabled = materialXIsMeaningfulNode(inputs["transmission_weight"])
    if transmissionEnabled {
        material.transparent = true
        material.side = DoubleSide
    }
    if materialXIsMeaningfulNode(inputs["fuzz_weight"]) {
        material.userData["materialx.fuzzWeight"] = inputs["fuzz_weight"] as Any
    }
    if materialXIsMeaningfulNode(inputs["coat_weight"]) {
        material.userData["materialx.coatWeight"] = inputs["coat_weight"] as Any
    }
    if materialXIsMeaningfulNode(inputs["thin_film_weight"]) {
        material.userData["materialx.thinFilmWeight"] = inputs["thin_film_weight"] as Any
    }
    if !materialXIsEffectivelyZero(inputs["emission_luminance"]) {
        material.userData["materialx.emissionColor"] = inputs["emission_luminance"] as Any
    }
}

@MainActor
private func materialXApplyDisplacement(_ nodeX: MaterialXNode, to material: NodeMaterial) {
    let inputs = materialXMergedInputNodes(nodeX)
    let displacement = materialXInputValue(inputs, "displacement", fallback: float(0))
    if materialXIsEffectivelyZero(displacement) { return }
    let scale = materialXInputValue(inputs, "scale", fallback: float(1))
    let inputType = nodeX.getNodeDefInputType("displacement") ?? nodeX.getChildByName("displacement")?.type
    let offset: Node
    if inputType == "vector3" {
        let vector = vec3(displacement).mul(scale)
        offset = normalLocal().normalize().mul(materialXElementNode(vector, 2))
    } else {
        offset = normalLocal().normalize().mul(float(displacement).mul(scale))
    }
    material.positionNode = positionLocal().add(offset)
}
