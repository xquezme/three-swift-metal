import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Base class for nodes that hold a Swift input value.
@MainActor
open class InputNode: Node {
    /// The current input value.
    public var value: Any
    /// An optional shader precision qualifier.
    public var precision: String?

    /// Creates an input node from a Swift value and optional type.
    public init(_ value: Any, nodeType: String? = nil) {
        self.value = value
        super.init(nodeType)
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    open override func getNodeType(_ builder: NodeBuilder) -> String {
        if let nodeType { return nodeType }
        return getValueType(value) ?? "float"
    }

    /// Returns the input type used for bindings.
    open func getInputType(_ builder: NodeBuilder) -> String {
        getNodeType(builder)
    }

    /// Sets the shader precision.
    @discardableResult
    public func setPrecision(_ precision: String?) -> Self {
        self.precision = precision
        return self
    }
}

/// A constant value embedded directly into generated shader code.
@MainActor
open class ConstNode: InputNode {
    /// Whether this object is a constant node.
    public var isConstNode: Bool { true }
    /// Whether the constant is an implicit number that adapts to operands.
    public var isWeak = false

    /// Creates a constant node.
    public override init(_ value: Any, nodeType: String? = nil) {
        super.init(value, nodeType: nodeType)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let numeric = type == "float" || type == "int" || type == "uint"
        if numeric, let outputType, outputType == "float" || outputType == "int" || outputType == "uint" {
            return builder.generateConst(outputType, value)
        }
        return builder.generateConst(type, value)
    }

    /// Creates a float constant.
    @MainActor
    public static func float(_ value: CGFloat) -> ConstNode {
        ConstNode(value, nodeType: "float")
    }
}

/// A node holding a single-precision float constant.
@MainActor
public final class FloatNode: ConstNode {
    /// Creates a float node.
    public init(_ value: CGFloat) {
        super.init(value, nodeType: "float")
    }
}

/// A node holding an integer constant.
@MainActor
public final class IntNode: ConstNode {
    /// Creates an integer node.
    public init(_ value: Int) {
        super.init(value, nodeType: "int")
    }
}

/// A node holding an unsigned integer constant.
@MainActor
public final class UIntNode: ConstNode {
    /// Creates an unsigned integer node.
    public init(_ value: UInt) {
        super.init(value, nodeType: "uint")
    }
}

/// A node holding a boolean constant.
@MainActor
public final class BoolNode: ConstNode {
    /// Creates a boolean node.
    public init(_ value: Bool) {
        super.init(value, nodeType: "bool")
    }
}

/// A node holding a color constant.
@MainActor
public final class ColorNode: ConstNode {
    /// Creates a color node from a color value.
    public init(_ color: Color) {
        super.init(color, nodeType: "color")
    }

    /// Creates a color node from a hexadecimal sRGB color.
    public init(_ hex: Int) {
        super.init(Color(hex), nodeType: "color")
    }

    /// Creates a color node from linear RGB components.
    public init(r: CGFloat, g: CGFloat, b: CGFloat) {
        super.init(Color(r, g, b), nodeType: "color")
    }
}

/// A two-component vector node built from a constant or component nodes.
@MainActor
public final class Vector2Node: Node {
    /// The constant value, when the node was created from a value.
    public let value: Vector2?
    /// The component nodes, when the node was created from nodes.
    public let components: [Node]

    /// Creates a vector node from a value.
    public init(_ value: Vector2) {
        self.value = value
        components = []
        super.init("vec2")
    }

    /// Creates a vector node from components.
    public init(_ components: [Node]) {
        value = nil
        self.components = components
        super.init("vec2")
    }

    /// Creates a vector node from two scalar nodes.
    public convenience init(_ x: Node, _ y: Node) {
        self.init([x, y])
    }

    override public func childNodes() -> [Node] { components }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if let value { return builder.generateConst("vec2", value) }
        return NodeComponentCode.construct("vec2", components: components, builder: builder)
    }
}

/// A three-component vector node built from a constant or component nodes.
@MainActor
public final class Vector3Node: Node {
    /// The constant value, when the node was created from a value.
    public let value: Vector3?
    /// The component nodes, when the node was created from nodes.
    public let components: [Node]

    /// Creates a vector node from a value.
    public init(_ value: Vector3) {
        self.value = value
        components = []
        super.init("vec3")
    }

    /// Creates a vector node from a color.
    public init(color: Color) {
        self.value = Vector3(color.r, color.g, color.b)
        components = []
        super.init("vec3")
    }

    /// Creates a vector node from components.
    public init(_ components: [Node]) {
        value = nil
        self.components = components
        super.init("vec3")
    }

    /// Creates a vector node from three scalar nodes.
    public convenience init(_ x: Node, _ y: Node, _ z: Node) {
        self.init([x, y, z])
    }

    override public func childNodes() -> [Node] { components }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if let value { return builder.generateConst("vec3", value) }
        return NodeComponentCode.construct("vec3", components: components, builder: builder)
    }
}

/// A four-component vector node built from a constant or component nodes.
@MainActor
public final class Vector4Node: Node {
    /// The constant value, when the node was created from a value.
    public let value: Vector4?
    /// The component nodes, when the node was created from nodes.
    public let components: [Node]

    /// Creates a vector node from a value.
    public init(_ value: Vector4) {
        self.value = value
        components = []
        super.init("vec4")
    }

    /// Creates a vector node from components.
    public init(_ components: [Node]) {
        value = nil
        self.components = components
        super.init("vec4")
    }

    /// Creates a vector node from four scalar nodes.
    public convenience init(_ x: Node, _ y: Node, _ z: Node, _ w: Node) {
        self.init([x, y, z, w])
    }

    override public func childNodes() -> [Node] { components }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if let value { return builder.generateConst("vec4", value) }
        return NodeComponentCode.construct("vec4", components: components, builder: builder)
    }
}

/// Shared helper for vector constructor snippets.
@MainActor
enum NodeComponentCode {
    static func construct(_ type: String, components: [Node], builder: NodeBuilder) -> String {
        guard let msl = builder.mslType(type) else { return builder.generateConst(type) }
        let targetComponent = builder.getComponentType(type)
        if components.count == 1 {
            let component = components[0]
            let componentType = component.getNodeType(builder)
            if builder.getTypeLength(componentType) == builder.getTypeLength(type) {
                return builder.format(builder.build(component), from: componentType, to: type)
            }
            if builder.getTypeLength(componentType) == 1 {
                return "\(msl)(\(builder.build(component, targetComponent)))"
            }
        }
        var args: [String] = []
        var totalLength = 0
        for component in components {
            let typeOfComponent = component.getNodeType(builder)
            let length = builder.getTypeLength(typeOfComponent)
            let target = length == 1 ? targetComponent : typeOfComponent
            args.append(builder.build(component, target))
            totalLength += length
        }
        let expected = builder.getTypeLength(type)
        if totalLength == 1 && components.count == 1 {
            return "\(msl)(\(args[0]))"
        }
        if totalLength < expected {
            for _ in totalLength..<expected {
                args.append(zeroLiteral(for: targetComponent))
            }
        }
        return "\(msl)(\(args.joined(separator: ", ")))"
    }

    private static func zeroLiteral(for componentType: String) -> String {
        switch componentType {
        case "int": return "0"
        case "uint": return "0u"
        case "bool": return "false"
        default: return "0.0f"
        }
    }
}

/// A typed vector constructor node.
@MainActor
final class TypedVectorNode: Node {
    /// The vector type name.
    let valueType: String
    /// The component nodes.
    let components: [Node]

    /// Creates a typed vector node.
    init(_ type: String, _ components: [Node]) {
        self.valueType = type
        self.components = components
        super.init(type)
    }

    override func childNodes() -> [Node] { components }

    override func getNodeType(_ builder: NodeBuilder) -> String { valueType }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        NodeComponentCode.construct(valueType, components: components, builder: builder)
    }
}

/// A matrix constructor node built from column vector nodes.
@MainActor
final class MatrixConstructorNode: Node {
    /// The matrix type name.
    let valueType: String
    /// The columns of the matrix.
    let columns: [Node]

    /// Creates a matrix constructor node.
    init(_ type: String, columns: [Node]) {
        self.valueType = type
        self.columns = columns
        super.init(type)
    }

    override func childNodes() -> [Node] { columns }

    override func getNodeType(_ builder: NodeBuilder) -> String { valueType }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let msl = builder.mslType(valueType) ?? "float3x3"
        let columnType = "vec3"
        let args = columns.map { builder.build($0, columnType) }
        return "\(msl)(\(args.joined(separator: ", ")))"
    }
}

/// A 3x3 matrix constant node.
@MainActor
public final class Matrix3Node: ConstNode {
    /// Creates a matrix node from a matrix value.
    public init(_ matrix: Matrix3) {
        super.init(matrix, nodeType: "mat3")
    }
}

/// A 4x4 matrix constant node.
@MainActor
public final class Matrix4Node: ConstNode {
    /// Creates a matrix node from a matrix value.
    public init(_ matrix: Matrix4) {
        super.init(matrix, nodeType: "mat4")
    }
}

/// A uniform node whose value is packed into the material constant buffer.
@MainActor
open class UniformNode: InputNode {
    /// Whether this object is a uniform node.
    public var isUniformNode: Bool { true }
    /// The optional debug name of the uniform.
    public var uniformName: String = ""
    /// The uniform group this node belongs to.
    public var groupNode: UniformGroupNode

    /// Creates a uniform node.
    public init(_ value: Any, nodeType: String? = nil, group: UniformGroupNode? = nil) {
        self.groupNode = group ?? UniformGroups.object
        super.init(value, nodeType: nodeType ?? UniformNode.inferType(value))
    }

    private static func inferType(_ value: Any) -> String? {
        if let value = value as? Int {
            _ = value
            return "float"
        }
        if let value = value as? UInt {
            _ = value
            return "float"
        }
        return getValueType(value)
    }

    /// Sets the debug name.
    @discardableResult
    public func setName(_ name: String) -> Self {
        uniformName = name
        self.name = name
        return self
    }

    /// Sets the uniform group.
    @discardableResult
    public func setGroup(_ group: UniformGroupNode) -> Self {
        groupNode = group
        return self
    }

    /// Returns the uniform group.
    public func getGroup() -> UniformGroupNode {
        groupNode
    }

    /// Sets the uniform value.
    public func setValue(_ value: Any) {
        self.value = value
    }

    /// Returns the uniform value.
    public func getValue() -> Any {
        value
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let nodeType { return nodeType }
        return getValueType(value) ?? "float"
    }

    override public func getHash(_ builder: NodeBuilder) -> String {
        "\(uniformName)#\(id)"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let field = builder.registerUniform(self)
        let type = getNodeType(builder)
        if type == "bool" {
            return "(u.\(field) != 0)"
        }
        return "u.\(field)"
    }
}

/// A group of uniform nodes that share update timing.
@MainActor
public final class UniformGroupNode: Node {
    /// The group name.
    public let groupName: String
    /// Whether the group is shared.
    public let shared: Bool
    /// The group ordering.
    public let order: Int

    /// Creates a uniform group.
    public init(name: String, shared: Bool = false, order: Int = 1, updateType: NodeUpdateType? = nil) {
        self.groupName = name
        self.shared = shared
        self.order = order
        super.init("void")
        if let updateType {
            self.updateType = updateType
        }
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "void" }
}

/// Shared uniform group definitions.
@MainActor
public enum UniformGroups {
    /// Shared frame-updated uniforms.
    public static let frame = UniformGroupNode(name: "frame", shared: true, order: 0, updateType: .frame)
    /// Shared render-updated uniforms.
    public static let render = UniformGroupNode(name: "render", shared: true, order: 0, updateType: .render)
    /// Object-scoped uniforms.
    public static let object = UniformGroupNode(name: "object", shared: false, order: 1, updateType: .object)
}

/// Creates a uniform group.
@MainActor
public func uniformGroup(_ name: String, order: Int = 1, updateType: NodeUpdateType? = nil) -> UniformGroupNode {
    UniformGroupNode(name: name, shared: false, order: order, updateType: updateType)
}

/// Creates a shared uniform group.
@MainActor
public func sharedUniformGroup(_ name: String, order: Int = 0, updateType: NodeUpdateType? = nil) -> UniformGroupNode {
    UniformGroupNode(name: name, shared: true, order: order, updateType: updateType)
}

/// Returns the shared frame uniform group.
@MainActor
public func frameGroup() -> UniformGroupNode { UniformGroups.frame }

/// Returns the shared render uniform group.
@MainActor
public func renderGroup() -> UniformGroupNode { UniformGroups.render }

/// Returns the object uniform group.
@MainActor
public func objectGroup() -> UniformGroupNode { UniformGroups.object }

/// A node that declares its wrapped node in a shader variable.
@MainActor
public final class VarNode: Node {
    /// The wrapped node.
    public let node: Node
    /// An optional variable name.
    public var variableName: String?
    /// Whether the variable is read-only.
    public let readOnly: Bool
    /// Whether this object is a variable node.
    public var isVarNode: Bool { true }

    /// Creates a variable node.
    public init(_ node: Node, name: String? = nil, readOnly: Bool = false) {
        self.node = node
        self.variableName = name
        self.readOnly = readOnly
        super.init()
        global = true
        parents = true
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [node] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        node.getNodeType(builder)
    }

    override public func getElementType(_ builder: NodeBuilder) -> String {
        node.getElementType(builder)
    }

    override public func getMemberType(_ builder: NodeBuilder, _ name: String) -> String {
        node.getMemberType(builder, name)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        if type == "void" {
            return builder.build(node, "void")
        }
        let initial = builder.build(node, type)
        let name = builder.declareVariable(
            key: ObjectIdentifier(self),
            suggestedName: variableName,
            type: type,
            readOnly: readOnly,
            initial: initial,
        )
        return name
    }
}

/// Assigns a source node value to a target node.
@MainActor
public final class AssignNode: Node {
    /// The assignment target.
    public let targetNode: Node
    /// The assigned value.
    public let sourceNode: Node
    /// Whether this object is an assign node.
    public var isAssignNode: Bool { true }

    /// Creates an assign node.
    public init(_ targetNode: Node, _ sourceNode: Node) {
        self.targetNode = targetNode
        self.sourceNode = sourceNode
        super.init()
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [targetNode, sourceNode] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        targetNode.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let targetType = targetNode.getNodeType(builder)
        let target = builder.build(targetNode, targetType)
        let source = builder.build(sourceNode, targetType)
        builder.addLine("\(target) = \(source);")
        return target
    }
}

/// A node whose value is interpolated between the vertex and fragment stages.
@MainActor
public final class VaryingNode: Node {
    /// The node computed in the vertex stage.
    public let node: Node
    /// The varying field name.
    public var varyingName: String

    /// Creates a varying node.
    public init(_ node: Node, name: String = "") {
        self.node = node
        self.varyingName = name
        super.init()
        self.name = name
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [node] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        node.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        if builder.shaderStage == .vertex {
            let snippet = builder.build(node, type)
            builder.setVaryingSnippet(for: self, snippet: snippet)
            return snippet
        }
        let name = builder.varyingName(for: self)
        return builder.format("in.\(name)", from: type, to: outputType)
    }
}

/// Converts a node to another node type.
@MainActor
public final class ConvertNode: Node {
    /// The wrapped node.
    public let node: Node
    /// The target type or overloaded type list.
    public let convertTo: String

    /// Creates a convert node.
    public init(_ node: Node, convertTo: String) {
        self.node = node
        self.convertTo = convertTo
        super.init()
    }

    override public func childNodes() -> [Node] { [node] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        let requestType = node.getNodeType(builder)
        let parts = convertTo.split(separator: "|").map(String.init)
        var selected = parts.first ?? convertTo
        for part in parts where builder.getTypeLength(requestType) == builder.getTypeLength(part) {
            selected = part
            break
        }
        return selected
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        return builder.build(node, type)
    }
}

/// Base class for nodes that generate a default value when nothing else is set.
@MainActor
open class TempNode: Node {
    /// Creates a temporary node.
    public override init(_ nodeType: String? = nil) {
        super.init(nodeType)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.generateConst(getNodeType(builder))
    }
}

/// A named property variable shared across the node graph.
@MainActor
public final class PropertyNode: Node {
    /// Whether the property is interpolated as a varying.
    public let varying: Bool
    /// An optional placeholder node providing the initial value.
    public let placeholderNode: Node?
    /// The property debug name.
    public let propertyNameHint: String?

    /// Creates a property node.
    public init(
        nodeType: String,
        name: String? = nil,
        varying: Bool = false,
        placeholderNode: Node? = nil,
    ) {
        self.varying = varying
        self.placeholderNode = placeholderNode
        self.propertyNameHint = name
        super.init(nodeType)
        if let name { self.name = name }
    }

    /// Creates a property node with positional parameters.
    public convenience init(_ nodeType: String, _ name: String? = nil, _ placeholderNode: Node? = nil) {
        self.init(nodeType: nodeType, name: name, varying: false, placeholderNode: placeholderNode)
    }

    override public func childNodes() -> [Node] {
        placeholderNode.map { [$0] } ?? []
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let nodeType { return nodeType }
        return placeholderNode?.getNodeType(builder) ?? "void"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if let placeholderNode {
            return builder.build(placeholderNode, getNodeType(builder))
        }
        let type = getNodeType(builder)
        if type == "void" { return "" }
        let name = propertyNameHint ?? "\(type)Property\(id)"
        return builder.propertyName(name, type: type)
    }
}

/// A placeholder variable supplied as a function parameter.
@MainActor
public final class ParameterNode: Node {
    private let typeName: String
    private let parameterName: String

    /// Creates a parameter node.
    public init(type: String, name: String) {
        self.typeName = type
        self.parameterName = name
        super.init(type)
    }

    /// Creates a parameter node with positional parameters.
    public convenience init(_ type: String, _ name: String) {
        self.init(type: type, name: name)
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        nodeType ?? typeName
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.sanitizeIdentifier(parameterName)
    }
}

/// A node that carries out a side-effect node before evaluating another.
@MainActor
public final class BypassNode: Node {
    /// The node evaluated for its side effects.
    public let sideEffectNode: Node
    /// The value-producing node.
    public let valueNode: Node

    /// Creates a bypass node.
    public init(_ sideEffectNode: Node, _ valueNode: Node) {
        self.sideEffectNode = sideEffectNode
        self.valueNode = valueNode
        super.init()
    }

    override public func childNodes() -> [Node] { [sideEffectNode, valueNode] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        valueNode.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        _ = builder.build(sideEffectNode, "void")
        return builder.build(valueNode, getNodeType(builder))
    }
}

/// Manages an ordered list of statement nodes.
@MainActor
public final class StackNode: Node {
    /// The nodes added to the stack.
    public var nodes: [Node] = []
    /// An optional output node.
    public var outputNode: Node?
    /// An optional parent stack.
    public weak var parent: StackNode?

    /// Creates a stack node.
    public init(parent: StackNode? = nil) {
        self.parent = parent
        super.init("void")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    /// Adds a node to the stack.
    @discardableResult
    public func addToStack(_ node: Node) -> Self {
        nodes.append(node)
        return self
    }

    /// Adds nodes to the stack.
    @discardableResult
    public func addToStack(_ nodes: [Node]) -> Self {
        self.nodes.append(contentsOf: nodes)
        return self
    }

    override public func childNodes() -> [Node] {
        nodes + (outputNode.map { [$0] } ?? [])
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        outputNode?.getNodeType(builder) ?? nodeType ?? "void"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        for node in nodes {
            _ = builder.build(node, "void")
        }
        if let outputNode {
            return builder.build(outputNode, outputType ?? outputNode.getNodeType(builder))
        }
        return ""
    }
}

/// Overrides builder context while evaluating a wrapped node.
@MainActor
public final class ContextNode: Node {
    /// The wrapped node.
    public let node: Node
    /// Context overrides applied while building the wrapped node.
    public var contextValues: [String: Any]

    /// Creates a context node.
    public init(_ node: Node, _ contextValues: [String: Any] = [:]) {
        self.node = node
        self.contextValues = contextValues
        super.init()
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [node] }

    override public func getScope() -> Node { node.getScope() }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        node.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.build(node, outputType ?? getNodeType(builder))
    }
}

/// Names a sub-build region for debugging and caching boundaries.
@MainActor
public final class SubBuildNode: Node {
    /// The wrapped node.
    public let node: Node
    /// The sub-build name.
    public let subBuildName: String

    /// Creates a sub-build node.
    public init(_ node: Node, name: String, nodeType: String? = nil) {
        self.node = node
        self.subBuildName = name
        super.init(nodeType)
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [node] }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        nodeType ?? node.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.build(node, outputType ?? getNodeType(builder))
    }
}

/// Describes a structure layout used by `StructNode`.
@MainActor
public final class StructTypeNode: Node {
    /// The member layout in declaration order.
    public let membersLayout: [StructType.StructMember]
    /// An optional structure name.
    public var structName: String?

    /// Creates a struct type node.
    public init(_ membersLayout: [StructType.StructMember], name: String? = nil) {
        self.membersLayout = membersLayout
        self.structName = name
        super.init("struct")
        self.name = name ?? ""
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        builder.registerStruct(
            key: ObjectIdentifier(self),
            suggestedName: structName,
            fields: membersLayout.map { ($0.name, $0.type) },
        )
    }

    override public func getMemberType(_ builder: NodeBuilder, _ name: String) -> String {
        membersLayout.first(where: { $0.name == name })?.type ?? "void"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        getNodeType(builder)
    }
}

/// Constructs a value of a generated structure type.
@MainActor
public final class StructNode: Node {
    /// The structure type node.
    public let structTypeNode: StructTypeNode
    /// The member values keyed by member name.
    public let values: [String: Node]

    /// Creates a struct node.
    public init(_ structTypeNode: StructTypeNode, values: [String: Node]) {
        self.structTypeNode = structTypeNode
        self.values = values
        super.init()
    }

    /// Creates a struct node from positional values.
    public convenience init(_ structTypeNode: StructTypeNode, values: [Node]) {
        var dictionary: [String: Node] = [:]
        for (index, member) in structTypeNode.membersLayout.enumerated() where index < values.count {
            dictionary[member.name] = values[index]
        }
        self.init(structTypeNode, values: dictionary)
    }

    override public func childNodes() -> [Node] {
        structTypeNode.membersLayout.compactMap { values[$0.name] } + [structTypeNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        structTypeNode.getNodeType(builder)
    }

    override public func getMemberType(_ builder: NodeBuilder, _ name: String) -> String {
        structTypeNode.getMemberType(builder, name)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let typeName = getNodeType(builder)
        let variable = builder.declareVariable(
            key: ObjectIdentifier(self),
            suggestedName: "structValue",
            type: typeName,
            readOnly: false,
            initial: "\(typeName){}",
        )
        for member in structTypeNode.membersLayout {
            let snippet: String
            if let value = values[member.name] {
                snippet = builder.build(value, member.type)
            } else {
                snippet = builder.generateConst(member.type)
            }
            builder.addLine("\(variable).\(member.name) = \(snippet);")
        }
        return variable
    }
}

/// Packs multiple fragment outputs into an output structure.
@MainActor
public final class OutputStructNode: Node {
    /// The output member nodes.
    public let members: [Node]
    /// Whether this object is an output struct node.
    public var isOutputStructNode: Bool { true }

    /// Creates an output struct node.
    public init(_ members: [Node]) {
        self.members = members
        super.init()
    }

    /// Creates an output struct node with variadic members.
    public convenience init(_ members: Node...) {
        self.init(members)
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { members }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "OutputType" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let fields = members.enumerated().map { index, node in
            (name: "m\(index)", type: node.getNodeType(builder))
        }
        let typeName = builder.registerStruct(
            key: ObjectIdentifier(self),
            suggestedName: "NodeOutputStruct",
            fields: fields,
        )
        let variable = builder.declareVariable(
            key: ObjectIdentifier(self),
            suggestedName: "nodeOutput",
            type: typeName,
            readOnly: false,
            initial: "\(typeName){}",
        )
        for (index, node) in members.enumerated() {
            let snippet = builder.build(node, fields[index].type)
            builder.addLine("\(variable).m\(index) = \(snippet);")
        }
        return variable
    }
}
