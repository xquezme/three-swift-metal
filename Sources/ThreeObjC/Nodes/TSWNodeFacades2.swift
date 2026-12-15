import CoreGraphics
import Foundation
import ThreeSwift

// MARK: - Input and vector nodes

@objc(TSWInputNode)
@MainActor
public class TSWInputNode: TSWNode {
    var inputNode: InputNode { wrappedNode as! InputNode }

    init(inputNode: InputNode) {
        super.init(node: inputNode)
    }

    @objc(initWithValue:)
    public convenience init(value: Any) {
        self.init(inputNode: InputNode(value))
    }

    @objc(initWithValue:nodeType:)
    public init(value: Any, nodeType: String?) {
        super.init(node: InputNode(value, nodeType: nodeType))
    }

    @objc public var value: Any {
        get { inputNode.value }
        set { inputNode.value = newValue }
    }
    @objc public var precision: String? {
        get { inputNode.precision }
        set { inputNode.precision = newValue }
    }
    @discardableResult
    @objc(setPrecisionValue:) public func setPrecision(_ precision: String?) -> TSWInputNode {
        _ = inputNode.setPrecision(precision)
        return self
    }
    @objc(getInputTypeWithBuilder:) public func getInputType(_ builder: TSWNodeBuilder) -> String {
        inputNode.getInputType(builder.builder)
    }
}

@objc(TSWConstNode)
@MainActor
public class TSWConstNode: TSWNode {
    var constNode: ConstNode { wrappedNode as! ConstNode }

    init(constNode: ConstNode) {
        super.init(node: constNode)
    }

    @objc(initWithValue:)
    public convenience init(value: Any) {
        self.init(constNode: ConstNode(value))
    }

    @objc(initWithValue:nodeType:)
    public init(value: Any, nodeType: String?) {
        super.init(node: ConstNode(value, nodeType: nodeType))
    }

    @objc public var value: Any {
        get { constNode.value }
        set { constNode.value = newValue }
    }
    @objc public var precision: String? {
        get { constNode.precision }
        set { constNode.precision = newValue }
    }
    @objc public var isConstNode: Bool { constNode.isConstNode }
    @objc public var isWeak: Bool {
        get { constNode.isWeak }
        set { constNode.isWeak = newValue }
    }
    @objc(constNodeWithFloat:)
    public static func floatConst(_ value: CGFloat) -> TSWConstNode {
        TSWConstNode(constNode: ConstNode.float(value))
    }
}

@objc(TSWFloatNode)
@MainActor
public final class TSWFloatNode: TSWConstNode {
    init(floatNode: FloatNode) {
        super.init(constNode: floatNode)
    }
    @objc(initWithFloat:) public init(value: CGFloat) {
        super.init(constNode: FloatNode(value))
    }
    @objc public var floatValue: CGFloat { (constNode.value as? CGFloat) ?? 0 }
}

@objc(TSWIntNode)
@MainActor
public final class TSWIntNode: TSWConstNode {
    init(intNode: IntNode) {
        super.init(constNode: intNode)
    }
    @objc(initWithInt:) public init(value: Int) {
        super.init(constNode: IntNode(value))
    }
    @objc public var intValue: Int { (constNode.value as? Int) ?? 0 }
}

@objc(TSWUIntNode)
@MainActor
public final class TSWUIntNode: TSWConstNode {
    init(uintNode: UIntNode) {
        super.init(constNode: uintNode)
    }
    @objc(initWithUnsignedInteger:) public init(value: Int) {
        super.init(constNode: UIntNode(UInt(Swift.max(0, value))))
    }
    @objc public var unsignedIntegerValue: Int {
        Int((constNode.value as? UInt) ?? 0)
    }
}

@objc(TSWBoolNode)
@MainActor
public final class TSWBoolNode: TSWConstNode {
    init(boolNode: BoolNode) {
        super.init(constNode: boolNode)
    }
    @objc(initWithBool:) public init(value: Bool) {
        super.init(constNode: BoolNode(value))
    }
    @objc public var boolValue: Bool { (constNode.value as? Bool) ?? false }
}

@objc(TSWColorNode)
@MainActor
public final class TSWColorNode: TSWConstNode {
    init(colorNode: ColorNode) {
        super.init(constNode: colorNode)
    }
    @objc(initWithColor:) public init(color: TSWColor) {
        super.init(constNode: ColorNode(color.value))
    }
    @objc(initWithHex:) public init(hex: Int) {
        super.init(constNode: ColorNode(hex))
    }
    @objc(initWithRed:green:blue:) public init(red: CGFloat, green: CGFloat, blue: CGFloat) {
        super.init(constNode: ColorNode(r: red, g: green, b: blue))
    }
}

@objc(TSWMatrix3Node)
@MainActor
public final class TSWMatrix3Node: TSWConstNode {
    init(matrix3Node: Matrix3Node) {
        super.init(constNode: matrix3Node)
    }
    @objc(initWithMatrix3:) public init(matrix: TSWMatrix3) {
        super.init(constNode: Matrix3Node(matrix.value))
    }
}

@objc(TSWMatrix4Node)
@MainActor
public final class TSWMatrix4Node: TSWConstNode {
    init(matrix4Node: Matrix4Node) {
        super.init(constNode: matrix4Node)
    }
    @objc(initWithMatrix4:) public init(matrix: TSWMatrix4) {
        super.init(constNode: Matrix4Node(matrix.value))
    }
}

@objc(TSWVector2Node)
@MainActor
public final class TSWVector2Node: TSWNode {
    var vectorNode: Vector2Node { wrappedNode as! Vector2Node }
    init(vectorNode: Vector2Node) {
        super.init(node: vectorNode)
    }
    @objc(initWithVector2:) public init(value: TSWVector2) {
        super.init(node: Vector2Node(value.value))
    }
    @objc(initWithComponents:) public init(components: [TSWNode]) {
        super.init(node: Vector2Node(components.map(\.wrappedNode)))
    }
    @objc(initWithXNode:yNode:) public convenience init(x: TSWNode, y: TSWNode) {
        self.init(components: [x, y])
    }
    @objc public var value: TSWVector2? {
        vectorNode.value.map(TSWVector2.init(value:))
    }
    @objc public var components: [TSWNode] {
        vectorNode.components.map(TSWNode.init(node:))
    }
}

@objc(TSWVector3Node)
@MainActor
public final class TSWVector3Node: TSWNode {
    var vectorNode: Vector3Node { wrappedNode as! Vector3Node }
    init(vectorNode: Vector3Node) {
        super.init(node: vectorNode)
    }
    @objc(initWithVector3:) public init(value: TSWVector3) {
        super.init(node: Vector3Node(value.value))
    }
    @objc(initWithColor:) public init(color: TSWColor) {
        super.init(node: Vector3Node(color: color.value))
    }
    @objc(initWithComponents:) public init(components: [TSWNode]) {
        super.init(node: Vector3Node(components.map(\.wrappedNode)))
    }
    @objc(initWithXNode:yNode:zNode:) public convenience init(x: TSWNode, y: TSWNode, z: TSWNode) {
        self.init(components: [x, y, z])
    }
    @objc public var value: TSWVector3? {
        vectorNode.value.map(TSWVector3.init(value:))
    }
    @objc public var components: [TSWNode] {
        vectorNode.components.map(TSWNode.init(node:))
    }
}

@objc(TSWVector4Node)
@MainActor
public final class TSWVector4Node: TSWNode {
    var vectorNode: Vector4Node { wrappedNode as! Vector4Node }
    init(vectorNode: Vector4Node) {
        super.init(node: vectorNode)
    }
    @objc(initWithVector4:) public init(value: TSWVector4) {
        super.init(node: Vector4Node(value.value))
    }
    @objc(initWithComponents:) public init(components: [TSWNode]) {
        super.init(node: Vector4Node(components.map(\.wrappedNode)))
    }
    @objc(initWithXNode:yNode:zNode:wNode:) public convenience init(x: TSWNode, y: TSWNode, z: TSWNode, w: TSWNode) {
        self.init(components: [x, y, z, w])
    }
    @objc public var value: TSWVector4? {
        vectorNode.value.map(TSWVector4.init(value:))
    }
    @objc public var components: [TSWNode] {
        vectorNode.components.map(TSWNode.init(node:))
    }
}

// MARK: - Uniform and variable nodes

@objc(TSWUniformGroupNode)
@MainActor
public final class TSWUniformGroupNode: TSWNode {
    var uniformGroupNode: UniformGroupNode { wrappedNode as! UniformGroupNode }
    init(uniformGroupNode: UniformGroupNode) {
        super.init(node: uniformGroupNode)
    }
    @objc(initWithName:shared:order:updateType:)
    public init(name: String, shared: Bool, order: Int, updateType: String?) {
        super.init(
            node: UniformGroupNode(
                name: name,
                shared: shared,
                order: order,
                updateType: updateType.flatMap(NodeUpdateType.init(rawValue:)),
            )
        )
    }
    @objc public var groupName: String { uniformGroupNode.groupName }
    @objc public var shared: Bool { uniformGroupNode.shared }
    @objc public var order: Int { uniformGroupNode.order }
}

@objc(TSWUniformGroups)
@MainActor
public final class TSWUniformGroups: NSObject {
    @objc public static var frame: TSWUniformGroupNode { TSWUniformGroupNode(uniformGroupNode: UniformGroups.frame) }
    @objc public static var render: TSWUniformGroupNode { TSWUniformGroupNode(uniformGroupNode: UniformGroups.render) }
    @objc public static var object: TSWUniformGroupNode { TSWUniformGroupNode(uniformGroupNode: UniformGroups.object) }
}

@objc(TSWUniformNode)
@MainActor
public class TSWUniformNode: TSWInputNode {
    var uniformNode: UniformNode { wrappedNode as! UniformNode }
    init(uniformNode: UniformNode) {
        super.init(inputNode: uniformNode)
    }
    @objc(initWithUniformValue:)
    public convenience init(uniformValue: Any) {
        self.init(uniformNode: UniformNode(uniformValue))
    }
    @objc(initWithUniformValue:nodeType:)
    public init(uniformValue: Any, nodeType: String?) {
        super.init(inputNode: UniformNode(uniformValue, nodeType: nodeType))
    }
    @objc(initWithUniformValue:nodeType:group:)
    public init(uniformValue: Any, nodeType: String?, group: TSWUniformGroupNode?) {
        super.init(inputNode: UniformNode(uniformValue, nodeType: nodeType, group: group?.uniformGroupNode))
    }
    @objc public var isUniformNode: Bool { uniformNode.isUniformNode }
    @objc public var uniformName: String {
        get { uniformNode.uniformName }
        set { uniformNode.uniformName = newValue }
    }
    @objc public var groupNode: TSWUniformGroupNode {
        get { TSWUniformGroupNode(uniformGroupNode: uniformNode.groupNode) }
        set { uniformNode.groupNode = newValue.uniformGroupNode }
    }
    @discardableResult
    @objc(assignUniformName:) public func setName(_ name: String) -> TSWUniformNode {
        _ = uniformNode.setName(name)
        return self
    }
    @discardableResult
    @objc(setGroup:) public func setGroup(_ group: TSWUniformGroupNode) -> TSWUniformNode {
        _ = uniformNode.setGroup(group.uniformGroupNode)
        return self
    }
    @objc public func getGroup() -> TSWUniformGroupNode {
        TSWUniformGroupNode(uniformGroupNode: uniformNode.getGroup())
    }
    @objc(setUniformValue:) public func setValue(_ value: Any) { uniformNode.setValue(value) }
    @objc public func getValue() -> Any { uniformNode.getValue() }
}

@objc(TSWVarNode)
@MainActor
public final class TSWVarNode: TSWNode {
    var varNode: VarNode { wrappedNode as! VarNode }
    init(varNode: VarNode) {
        super.init(node: varNode)
    }
    override init(node: Node) {
        super.init(node: node)
    }
    @objc(initWithNode:name:readOnly:)
    public init(node wrapped: TSWNode, name: String?, readOnly: Bool) {
        super.init(node: VarNode(wrapped.wrappedNode, name: name, readOnly: readOnly))
    }
    @objc(initWithNode:)
    public convenience init(node wrapped: TSWNode) {
        self.init(node: wrapped, name: nil, readOnly: false)
    }
    @objc public var node: TSWNode { TSWNode(node: varNode.node) }
    @objc public var variableName: String? {
        get { varNode.variableName }
        set { varNode.variableName = newValue }
    }
    @objc public var readOnly: Bool { varNode.readOnly }
    @objc public var isVarNode: Bool { varNode.isVarNode }
}

@objc(TSWAssignNode)
@MainActor
public final class TSWAssignNode: TSWNode {
    var assignNode: AssignNode { wrappedNode as! AssignNode }
    init(assignNode: AssignNode) {
        super.init(node: assignNode)
    }
    @objc(initWithTargetNode:sourceNode:)
    public init(target: TSWNode, source: TSWNode) {
        super.init(node: AssignNode(target.wrappedNode, source.wrappedNode))
    }
    @objc public var targetNode: TSWNode { TSWNode(node: assignNode.targetNode) }
    @objc public var sourceNode: TSWNode { TSWNode(node: assignNode.sourceNode) }
    @objc public var isAssignNode: Bool { assignNode.isAssignNode }
}

@objc(TSWVaryingNode)
@MainActor
public final class TSWVaryingNode: TSWNode {
    var varyingNode: VaryingNode { wrappedNode as! VaryingNode }
    init(varyingNode: VaryingNode) {
        super.init(node: varyingNode)
    }
    override init(node: Node) {
        super.init(node: node)
    }
    @objc(initWithNode:name:)
    public init(node wrapped: TSWNode, name: String) {
        super.init(node: VaryingNode(wrapped.wrappedNode, name: name))
    }
    @objc(initWithNode:)
    public convenience init(node wrapped: TSWNode) {
        self.init(node: wrapped, name: "")
    }
    @objc public var node: TSWNode { TSWNode(node: varyingNode.node) }
    @objc public var varyingName: String {
        get { varyingNode.varyingName }
        set { varyingNode.varyingName = newValue }
    }
}

@objc(TSWConvertNode)
@MainActor
public final class TSWConvertNode: TSWNode {
    var convertNode: ConvertNode { wrappedNode as! ConvertNode }
    init(convertNode: ConvertNode) {
        super.init(node: convertNode)
    }
    @objc(initWithNode:convertTo:)
    public init(node wrapped: TSWNode, convertTo: String) {
        super.init(node: ConvertNode(wrapped.wrappedNode, convertTo: convertTo))
    }
    @objc public var node: TSWNode { TSWNode(node: convertNode.node) }
    @objc public var convertTo: String { convertNode.convertTo }
}

@objc(TSWTempNode)
@MainActor
public final class TSWTempNode: TSWNode {
    var tempNode: TempNode { wrappedNode as! TempNode }
    init(tempNode: TempNode) {
        super.init(node: tempNode)
    }
    @objc(initWithTempNodeType:)
    public init(tempNodeType: String?) {
        super.init(node: TempNode(tempNodeType))
    }
    @objc(initTempNode:)
    public convenience init(tempNode: Bool) {
        self.init(tempNodeType: nil)
    }
}

@objc(TSWPropertyNode)
@MainActor
public final class TSWPropertyNode: TSWNode {
    var propertyNode: PropertyNode { wrappedNode as! PropertyNode }
    init(propertyNode: PropertyNode) {
        super.init(node: propertyNode)
    }
    @objc(initWithPropertyType:name:varying:placeholderNode:)
    public init(propertyType: String, name: String?, varying: Bool, placeholderNode: TSWNode?) {
        super.init(
            node: PropertyNode(
                nodeType: propertyType,
                name: name,
                varying: varying,
                placeholderNode: placeholderNode?.wrappedNode,
            )
        )
    }
    @objc(initWithPropertyType:name:)
    public convenience init(propertyType: String, name: String?) {
        self.init(propertyType: propertyType, name: name, varying: false, placeholderNode: nil)
    }
    @objc public var varying: Bool { propertyNode.varying }
    @objc public var placeholderNode: TSWNode? {
        propertyNode.placeholderNode.map(TSWNode.init(node:))
    }
    @objc public var propertyNameHint: String? { propertyNode.propertyNameHint }
}

@objc(TSWParameterNode)
@MainActor
public final class TSWParameterNode: TSWNode {
    var parameterNode: ParameterNode { wrappedNode as! ParameterNode }
    init(parameterNode: ParameterNode) {
        super.init(node: parameterNode)
    }
    @objc(initWithType:name:)
    public init(type: String, name: String) {
        super.init(node: ParameterNode(type: type, name: name))
    }
}

@objc(TSWBypassNode)
@MainActor
public final class TSWBypassNode: TSWNode {
    var bypassNode: BypassNode { wrappedNode as! BypassNode }
    init(bypassNode: BypassNode) {
        super.init(node: bypassNode)
    }
    @objc(initWithSideEffectNode:valueNode:)
    public init(sideEffect: TSWNode, value: TSWNode) {
        super.init(node: BypassNode(sideEffect.wrappedNode, value.wrappedNode))
    }
    @objc public var sideEffectNode: TSWNode { TSWNode(node: bypassNode.sideEffectNode) }
    @objc public var valueNode: TSWNode { TSWNode(node: bypassNode.valueNode) }
}

@objc(TSWStackNode)
@MainActor
public final class TSWStackNode: TSWNode {
    var stackNode: StackNode { wrappedNode as! StackNode }
    init(stackNode: StackNode) {
        super.init(node: stackNode)
    }
    @objc(initWithParent:)
    public init(parent: TSWStackNode?) {
        super.init(node: StackNode(parent: parent?.stackNode))
    }
    @objc public override init() {
        super.init(node: StackNode())
    }
    @objc public var nodes: [TSWNode] {
        get { stackNode.nodes.map(TSWNode.init(node:)) }
        set { stackNode.nodes = newValue.map(\.wrappedNode) }
    }
    @objc public var outputNode: TSWNode? {
        get { stackNode.outputNode.map(TSWNode.init(node:)) }
        set { stackNode.outputNode = newValue?.wrappedNode }
    }
    @objc public var parent: TSWStackNode? {
        get { stackNode.parent.map(TSWStackNode.init(stackNode:)) }
        set { stackNode.parent = newValue?.stackNode }
    }
    @discardableResult
    @objc(addToStack:) public func addToStack(_ node: TSWNode) -> TSWStackNode {
        _ = stackNode.addToStack(node.wrappedNode)
        return self
    }
    @discardableResult
    @objc(addNodesToStack:) public func addToStack(_ nodes: [TSWNode]) -> TSWStackNode {
        _ = stackNode.addToStack(nodes.map(\.wrappedNode))
        return self
    }
}

@objc(TSWContextNode)
@MainActor
public final class TSWContextNode: TSWNode {
    var contextNode: ContextNode { wrappedNode as! ContextNode }
    init(contextNode: ContextNode) {
        super.init(node: contextNode)
    }
    @objc(initWithNode:contextValues:)
    public init(node wrapped: TSWNode, contextValues: [String: Any]) {
        super.init(node: ContextNode(wrapped.wrappedNode, contextValues))
    }
    @objc(initWithNode:)
    public convenience init(node wrapped: TSWNode) {
        self.init(node: wrapped, contextValues: [:])
    }
    @objc public var node: TSWNode { TSWNode(node: contextNode.node) }
    @objc public var contextValues: [String: Any] {
        get { contextNode.contextValues }
        set { contextNode.contextValues = newValue }
    }
}

@objc(TSWSubBuildNode)
@MainActor
public final class TSWSubBuildNode: TSWNode {
    var subBuildNode: SubBuildNode { wrappedNode as! SubBuildNode }
    init(subBuildNode: SubBuildNode) {
        super.init(node: subBuildNode)
    }
    @objc(initWithNode:name:nodeType:)
    public init(node wrapped: TSWNode, name: String, nodeType: String?) {
        super.init(node: SubBuildNode(wrapped.wrappedNode, name: name, nodeType: nodeType))
    }
    @objc(initWithNode:name:)
    public convenience init(node wrapped: TSWNode, name: String) {
        self.init(node: wrapped, name: name, nodeType: nil)
    }
    @objc public var node: TSWNode { TSWNode(node: subBuildNode.node) }
    @objc public var subBuildName: String { subBuildNode.subBuildName }
}

@objc(TSWStructTypeNode)
@MainActor
public final class TSWStructTypeNode: TSWNode {
    var structTypeNode: StructTypeNode { wrappedNode as! StructTypeNode }
    init(structTypeNode: StructTypeNode) {
        super.init(node: structTypeNode)
    }
    @objc(initWithMembersLayout:name:)
    public init(membersLayout: [TSWStructMember], name: String?) {
        super.init(node: StructTypeNode(membersLayout.map(\.value), name: name))
    }
    @objc(initWithMembersLayout:)
    public convenience init(membersLayout: [TSWStructMember]) {
        self.init(membersLayout: membersLayout, name: nil)
    }
    @objc public var membersLayout: [TSWStructMember] {
        structTypeNode.membersLayout.map(TSWStructMember.init(value:))
    }
    @objc public var structName: String? {
        get { structTypeNode.structName }
        set { structTypeNode.structName = newValue }
    }
}

@objc(TSWStructNode)
@MainActor
public final class TSWStructNode: TSWNode {
    var structNode: StructNode { wrappedNode as! StructNode }
    init(structNode: StructNode) {
        super.init(node: structNode)
    }
    @objc(initWithStructTypeNode:values:)
    public init(structTypeNode: TSWStructTypeNode, values: [String: TSWNode]) {
        super.init(
            node: StructNode(
                structTypeNode.structTypeNode,
                values: values.mapValues(\.wrappedNode),
            )
        )
    }
    @objc(initWithStructTypeNode:positionalValues:)
    public init(structTypeNode: TSWStructTypeNode, positionalValues: [TSWNode]) {
        super.init(
            node: StructNode(
                structTypeNode.structTypeNode,
                values: positionalValues.map(\.wrappedNode),
            )
        )
    }
    @objc public var structTypeNode: TSWStructTypeNode {
        TSWStructTypeNode(structTypeNode: structNode.structTypeNode)
    }
    @objc public var values: [String: TSWNode] {
        structNode.values.mapValues(TSWNode.init(node:))
    }
}

@objc(TSWOutputStructNode)
@MainActor
public final class TSWOutputStructNode: TSWNode {
    var outputStructNode: OutputStructNode { wrappedNode as! OutputStructNode }
    init(outputStructNode: OutputStructNode) {
        super.init(node: outputStructNode)
    }
    @objc(initWithMembers:)
    public init(members: [TSWNode]) {
        super.init(node: OutputStructNode(members.map(\.wrappedNode)))
    }
    @objc public var members: [TSWNode] {
        outputStructNode.members.map(TSWNode.init(node:))
    }
    @objc public var isOutputStructNode: Bool { outputStructNode.isOutputStructNode }
}

// MARK: - Accessor nodes

@objc(TSWAttributeNode)
@MainActor
public class TSWAttributeNode: TSWNode {
    var attributeNode: AttributeNode { wrappedNode as! AttributeNode }
    init(attributeNode: AttributeNode) {
        super.init(node: attributeNode)
    }
    @objc(initWithAttributeName:nodeType:)
    public init(attributeName: String, nodeType: String?) {
        super.init(node: AttributeNode(attributeName, nodeType: nodeType))
    }
    @objc(initWithAttributeName:)
    public convenience init(attributeName: String) {
        self.init(attributeName: attributeName, nodeType: nil)
    }
    @objc public var attributeName: String {
        get { attributeNode.attributeName }
        set { attributeNode.attributeName = newValue }
    }
}

@objc(TSWVertexColorNode)
@MainActor
public final class TSWVertexColorNode: TSWAttributeNode {
    init(vertexColorNode: VertexColorNode) {
        super.init(attributeNode: vertexColorNode)
    }
    @objc(initWithIndex:) public init(index: Int) {
        super.init(attributeNode: VertexColorNode(index))
    }
    @objc public var index: Int { (wrappedNode as! VertexColorNode).index }
}

@objc(TSWTextureNode)
@MainActor
public final class TSWTextureNode: TSWUniformNode {
    var textureNode: TextureNode { wrappedNode as! TextureNode }
    init(textureNode: TextureNode) {
        super.init(uniformNode: textureNode)
    }
    @objc(initWithTexture:uvNode:levelNode:biasNode:)
    public init(texture: TSWTexture?, uvNode: TSWNode?, levelNode: TSWNode?, biasNode: TSWNode?) {
        super.init(
            uniformNode: TextureNode(
                texture?.texture,
                uvNode: uvNode?.wrappedNode,
                levelNode: levelNode?.wrappedNode,
                biasNode: biasNode?.wrappedNode,
            )
        )
    }
    @objc(initWithTexture:)
    public convenience init(texture: TSWTexture?) {
        self.init(texture: texture, uvNode: nil, levelNode: nil, biasNode: nil)
    }
    @objc public var texture: TSWTexture? {
        get { textureNode.texture.map(TSWTexture.init(texture:)) }
        set { textureNode.texture = newValue?.texture }
    }
    @objc public var uvNode: TSWNode {
        get { TSWNode(node: textureNode.uvNode) }
        set { textureNode.uvNode = newValue.wrappedNode }
    }
    @objc public var levelNode: TSWNode? {
        get { textureNode.levelNode.map(TSWNode.init(node:)) }
        set { textureNode.levelNode = newValue?.wrappedNode }
    }
    @objc public var biasNode: TSWNode? {
        get { textureNode.biasNode.map(TSWNode.init(node:)) }
        set { textureNode.biasNode = newValue?.wrappedNode }
    }
    @objc public var isTextureNode: Bool { textureNode.isTextureNode }
    @objc public var is3D: Bool {
        get { textureNode.is3D }
        set { textureNode.is3D = newValue }
    }
}

@objc(TSWUVNode)
@MainActor
public final class TSWUVNode: TSWNode {
    var uvNode: UVNode { wrappedNode as! UVNode }
    init(uvNode: UVNode) {
        super.init(node: uvNode)
    }
    @objc(initWithIndex:) public init(index: Int) {
        super.init(node: UVNode(index))
    }
    @objc public override init() {
        super.init(node: UVNode())
    }
    @objc public var index: Int { uvNode.index }
}

@objc(TSWPositionNode)
@MainActor
public final class TSWPositionNode: TSWNode {
    @objc public static let geometry = PositionNode.Scope.geometry.rawValue
    @objc public static let local = PositionNode.Scope.local.rawValue
    @objc public static let world = PositionNode.Scope.world.rawValue
    @objc public static let view = PositionNode.Scope.view.rawValue
    @objc public static let worldDirection = PositionNode.Scope.worldDirection.rawValue
    @objc public static let viewDirection = PositionNode.Scope.viewDirection.rawValue

    var positionNode: PositionNode { wrappedNode as! PositionNode }
    init(positionNode: PositionNode) {
        super.init(node: positionNode)
    }
    @objc(initWithScope:) public init(scope: String) {
        super.init(node: PositionNode(PositionNode.Scope(rawValue: scope) ?? .geometry))
    }
    @objc public var scope: String { positionNode.scope.rawValue }
}

@objc(TSWNormalNode)
@MainActor
public final class TSWNormalNode: TSWNode {
    @objc public static let geometry = NormalNode.Scope.geometry.rawValue
    @objc public static let local = NormalNode.Scope.local.rawValue
    @objc public static let view = NormalNode.Scope.view.rawValue
    @objc public static let world = NormalNode.Scope.world.rawValue

    var normalNode: NormalNode { wrappedNode as! NormalNode }
    init(normalNode: NormalNode) {
        super.init(node: normalNode)
    }
    @objc(initWithScope:) public init(scope: String) {
        super.init(node: NormalNode(NormalNode.Scope(rawValue: scope) ?? .geometry))
    }
    @objc public var scope: String { normalNode.scope.rawValue }
}

@objc(TSWFrontFacingNode)
@MainActor
public final class TSWFrontFacingNode: TSWNode {
    init(frontFacingNode: FrontFacingNode) {
        super.init(node: frontFacingNode)
    }
    @objc public override init() {
        super.init(node: FrontFacingNode())
    }
}

@objc(TSWCameraNode)
@MainActor
public final class TSWCameraNode: TSWNode {
    @objc public static let position = CameraNode.Scope.position.rawValue
    @objc public static let viewMatrix = CameraNode.Scope.viewMatrix.rawValue
    @objc public static let projectionMatrix = CameraNode.Scope.projectionMatrix.rawValue
    @objc public static let normalMatrix = CameraNode.Scope.normalMatrix.rawValue

    var cameraNode: CameraNode { wrappedNode as! CameraNode }
    init(cameraNode: CameraNode) {
        super.init(node: cameraNode)
    }
    @objc(initWithScope:) public init(scope: String) {
        super.init(node: CameraNode(CameraNode.Scope(rawValue: scope) ?? .position))
    }
    @objc public var scope: String { cameraNode.scope.rawValue }
}

@objc(TSWModelNode)
@MainActor
public final class TSWModelNode: TSWNode {
    @objc public static let worldMatrix = ModelNode.Scope.worldMatrix.rawValue
    @objc public static let viewMatrix = ModelNode.Scope.viewMatrix.rawValue
    @objc public static let normalMatrix = ModelNode.Scope.normalMatrix.rawValue
    @objc public static let position = ModelNode.Scope.position.rawValue
    @objc public static let direction = ModelNode.Scope.direction.rawValue
    @objc public static let scale = ModelNode.Scope.scale.rawValue
    @objc public static let viewPosition = ModelNode.Scope.viewPosition.rawValue

    var modelNode: ModelNode { wrappedNode as! ModelNode }
    init(modelNode: ModelNode) {
        super.init(node: modelNode)
    }
    @objc(initWithScope:) public init(scope: String) {
        super.init(node: ModelNode(ModelNode.Scope(rawValue: scope) ?? .worldMatrix))
    }
    @objc public var scope: String { modelNode.scope.rawValue }
}

// MARK: - Math and control nodes

@objc(TSWOperatorNode)
@MainActor
public final class TSWOperatorNode: TSWNode {
    var operatorNode: OperatorNode { wrappedNode as! OperatorNode }
    init(operatorNode: OperatorNode) {
        super.init(node: operatorNode)
    }
    @objc(initWithOp:aNode:bNode:extra:)
    public init(op: String, aNode: TSWNode, bNode: TSWNode?, extra: [TSWNode]) {
        super.init(node: OperatorNode(op, aNode.wrappedNode, bNode?.wrappedNode, extra.map(\.wrappedNode)))
    }
    @objc(initWithOp:aNode:bNode:)
    public convenience init(op: String, aNode: TSWNode, bNode: TSWNode?) {
        self.init(op: op, aNode: aNode, bNode: bNode, extra: [])
    }
    @objc public var op: String { operatorNode.op }
    @objc public var operands: [TSWNode] {
        get { operatorNode.operands.map(TSWNode.init(node:)) }
        set { operatorNode.operands = newValue.map(\.wrappedNode) }
    }
    @objc public var isOperatorNode: Bool { operatorNode.isOperatorNode }
}

@objc(TSWMathNode)
@MainActor
public final class TSWMathNode: TSWNode {
    @objc(methodAll) public static let all = MathNode.all
    @objc(methodAny) public static let any = MathNode.any
    @objc(methodRadians) public static let radians = MathNode.radians
    @objc(methodDegrees) public static let degrees = MathNode.degrees
    @objc(methodExp) public static let exp = MathNode.exp
    @objc(methodExp2) public static let exp2 = MathNode.exp2
    @objc(methodLog) public static let log = MathNode.log
    @objc(methodLog2) public static let log2 = MathNode.log2
    @objc(methodSqrt) public static let sqrt = MathNode.sqrt
    @objc(methodInverseSqrt) public static let inverseSqrt = MathNode.inverseSqrt
    @objc(methodFloor) public static let floor = MathNode.floor
    @objc(methodCeil) public static let ceil = MathNode.ceil
    @objc(methodNormalize) public static let normalize = MathNode.normalize
    @objc(methodFract) public static let fract = MathNode.fract
    @objc(methodSin) public static let sin = MathNode.sin
    @objc(methodSinh) public static let sinh = MathNode.sinh
    @objc(methodCos) public static let cos = MathNode.cos
    @objc(methodCosh) public static let cosh = MathNode.cosh
    @objc(methodTan) public static let tan = MathNode.tan
    @objc(methodTanh) public static let tanh = MathNode.tanh
    @objc(methodAsin) public static let asin = MathNode.asin
    @objc(methodAsinh) public static let asinh = MathNode.asinh
    @objc(methodAcos) public static let acos = MathNode.acos
    @objc(methodAcosh) public static let acosh = MathNode.acosh
    @objc(methodAtan) public static let atan = MathNode.atan
    @objc(methodAtanh) public static let atanh = MathNode.atanh
    @objc(methodAbs) public static let abs = MathNode.abs
    @objc(methodSign) public static let sign = MathNode.sign
    @objc(methodLength) public static let length = MathNode.length
    @objc(methodNegate) public static let negate = MathNode.negate
    @objc(methodOneMinus) public static let oneMinus = MathNode.oneMinus
    @objc(methodDFdx) public static let dFdx = MathNode.dFdx
    @objc(methodDFdy) public static let dFdy = MathNode.dFdy
    @objc(methodRound) public static let round = MathNode.round
    @objc(methodReciprocal) public static let reciprocal = MathNode.reciprocal
    @objc(methodTrunc) public static let trunc = MathNode.trunc
    @objc(methodFwidth) public static let fwidth = MathNode.fwidth
    @objc(methodTranspose) public static let transpose = MathNode.transpose
    @objc(methodDeterminant) public static let determinant = MathNode.determinant
    @objc(methodInverse) public static let inverse = MathNode.inverse
    @objc(methodMin) public static let min = MathNode.min
    @objc(methodMax) public static let max = MathNode.max
    @objc(methodStep) public static let step = MathNode.step
    @objc(methodReflect) public static let reflect = MathNode.reflect
    @objc(methodDistance) public static let distance = MathNode.distance
    @objc(methodDifference) public static let difference = MathNode.difference
    @objc(methodDot) public static let dot = MathNode.dot
    @objc(methodCross) public static let cross = MathNode.cross
    @objc(methodPow) public static let pow = MathNode.pow
    @objc(methodTransformDirection) public static let transformDirection = MathNode.transformDirection
    @objc(methodMix) public static let mix = MathNode.mix
    @objc(methodClamp) public static let clamp = MathNode.clamp
    @objc(methodSaturate) public static let saturate = MathNode.saturate
    @objc(methodRefract) public static let refract = MathNode.refract
    @objc(methodSmoothstep) public static let smoothstep = MathNode.smoothstep
    @objc(methodFaceForward) public static let faceForward = MathNode.faceForward

    var mathNode: MathNode { wrappedNode as! MathNode }
    init(mathNode: MathNode) {
        super.init(node: mathNode)
    }
    @objc(initWithMethod:aNode:bNode:cNode:extra:)
    public init(method: String, aNode: TSWNode, bNode: TSWNode?, cNode: TSWNode?, extra: [TSWNode]) {
        super.init(
            node: MathNode(
                method,
                aNode.wrappedNode,
                bNode?.wrappedNode,
                cNode?.wrappedNode,
                extra: extra.map(\.wrappedNode),
            )
        )
    }
    @objc(initWithMethod:aNode:bNode:cNode:)
    public convenience init(method: String, aNode: TSWNode, bNode: TSWNode?, cNode: TSWNode?) {
        self.init(method: method, aNode: aNode, bNode: bNode, cNode: cNode, extra: [])
    }
    @objc public var method: String { mathNode.method }
    @objc public var operands: [TSWNode] { mathNode.operands.map(TSWNode.init(node:)) }
    @objc public var isMathNode: Bool { mathNode.isMathNode }
}

@objc(TSWConditionalNode)
@MainActor
public final class TSWConditionalNode: TSWNode {
    var conditionalNode: ConditionalNode { wrappedNode as! ConditionalNode }
    init(conditionalNode: ConditionalNode) {
        super.init(node: conditionalNode)
    }
    override init(node: Node) {
        super.init(node: node)
    }
    @objc(initWithCondNode:ifNode:elseNode:)
    public init(condNode: TSWNode, ifNode: TSWNode, elseNode: TSWNode?) {
        super.init(node: ConditionalNode(condNode.wrappedNode, ifNode.wrappedNode, elseNode?.wrappedNode))
    }
    @objc(initWithCondNode:ifNode:)
    public convenience init(condNode: TSWNode, ifNode: TSWNode) {
        self.init(condNode: condNode, ifNode: ifNode, elseNode: nil)
    }
    @objc public var condNode: TSWNode { TSWNode(node: conditionalNode.condNode) }
    @objc public var ifNode: TSWNode { TSWNode(node: conditionalNode.ifNode) }
    @objc public var elseNode: TSWNode? { conditionalNode.elseNode.map(TSWNode.init(node:)) }
}

@objc(TSWSplitNode)
@MainActor
public final class TSWSplitNode: TSWNode {
    var splitNode: SplitNode { wrappedNode as! SplitNode }
    init(splitNode: SplitNode) {
        super.init(node: splitNode)
    }
    override init(node: Node) {
        super.init(node: node)
    }
    @objc(initWithNode:components:)
    public init(node wrapped: TSWNode, components: String) {
        super.init(node: SplitNode(wrapped.wrappedNode, components: components))
    }
    @objc(initWithNode:)
    public convenience init(node wrapped: TSWNode) {
        self.init(node: wrapped, components: "x")
    }
    @objc public var node: TSWNode { TSWNode(node: splitNode.node) }
    @objc public var components: String { splitNode.components }
}

@objc(TSWMemberNode)
@MainActor
public final class TSWMemberNode: TSWNode {
    var memberNode: MemberNode { wrappedNode as! MemberNode }
    init(memberNode: MemberNode) {
        super.init(node: memberNode)
    }
    override init(node: Node) {
        super.init(node: node)
    }
    @objc(initWithNode:memberName:)
    public init(node wrapped: TSWNode, memberName: String) {
        super.init(node: MemberNode(wrapped.wrappedNode, memberName))
    }
    @objc public var node: TSWNode { TSWNode(node: memberNode.node) }
    @objc public var memberName: String { memberNode.memberName }
}

@objc(TSWLoopNode)
@MainActor
public final class TSWLoopNode: TSWNode {
    var loopNode: LoopNode { wrappedNode as! LoopNode }
    init(loopNode: LoopNode) {
        super.init(node: loopNode)
    }
    @objc(initWithCount:name:body:)
    public init(count: Int, name: String, body: @escaping (TSWNode, TSWNodeBuilder) -> Void) {
        super.init(
            node: LoopNode(count, name: name) { node, builder in
                body(TSWNode(node: node), TSWNodeBuilder(builder: builder))
            }
        )
    }
    @objc(initWithCount:body:)
    public convenience init(count: Int, body: @escaping (TSWNode, TSWNodeBuilder) -> Void) {
        self.init(count: count, name: "i", body: body)
    }
    @objc(initWithStart:end:name:condition:body:)
    public init(
        start: Int,
        end: Int,
        name: String,
        condition: String,
        body: @escaping (TSWNode, TSWNodeBuilder) -> Void,
    ) {
        super.init(
            node: LoopNode(start: start, end: end, name: name, condition: condition) { node, builder in
                body(TSWNode(node: node), TSWNodeBuilder(builder: builder))
            }
        )
    }
    @objc(initWithStartNode:endNode:name:condition:body:)
    public init(
        startNode: TSWNode?,
        endNode: TSWNode?,
        name: String,
        condition: String,
        body: @escaping (TSWNode, TSWNodeBuilder) -> Void,
    ) {
        super.init(
            node: LoopNode(
                startNode: startNode?.wrappedNode,
                endNode: endNode?.wrappedNode,
                name: name,
                condition: condition,
            ) { node, builder in
                body(TSWNode(node: node), TSWNodeBuilder(builder: builder))
            }
        )
    }
    @objc(initWithWhileCondition:body:)
    public init(whileCondition: TSWNode, body: @escaping (TSWNodeBuilder) -> Void) {
        super.init(
            node: LoopNode(while: whileCondition.wrappedNode) { builder in
                body(TSWNodeBuilder(builder: builder))
            }
        )
    }
    @objc public var indexName: String { loopNode.indexName }
    @objc public var startNode: TSWNode? {
        get { loopNode.startNode.map(TSWNode.init(node:)) }
        set { loopNode.startNode = newValue?.wrappedNode }
    }
    @objc public var endNode: TSWNode? {
        get { loopNode.endNode.map(TSWNode.init(node:)) }
        set { loopNode.endNode = newValue?.wrappedNode }
    }
    @objc public var condition: String {
        get { loopNode.condition }
        set { loopNode.condition = newValue }
    }
    @objc public var whileCondition: TSWNode? {
        get { loopNode.whileCondition.map(TSWNode.init(node:)) }
        set { loopNode.whileCondition = newValue?.wrappedNode }
    }
}

@objc(TSWIfNode)
@MainActor
public final class TSWIfNode: TSWNode {
    var ifNode: IfNode { wrappedNode as! IfNode }
    init(ifNode: IfNode) {
        super.init(node: ifNode)
    }
    @objc(initWithConditionNode:body:)
    public init(conditionNode: TSWNode, body: @escaping (TSWNodeBuilder) -> Void) {
        super.init(
            node: IfNode(conditionNode.wrappedNode) { builder in
                body(TSWNodeBuilder(builder: builder))
            }
        )
    }
    @objc(initWithConditionNode:body:elseBody:)
    public init(
        conditionNode: TSWNode,
        body: @escaping (TSWNodeBuilder) -> Void,
        elseBody: @escaping (TSWNodeBuilder) -> Void,
    ) {
        super.init(
            node: IfNode(
                conditionNode.wrappedNode,
                { builder in body(TSWNodeBuilder(builder: builder)) },
                else: { builder in elseBody(TSWNodeBuilder(builder: builder)) },
            )
        )
    }
    @objc public var conditionNode: TSWNode { TSWNode(node: ifNode.conditionNode) }
    @discardableResult
    @objc(elseDo:) public func elseDo(_ body: @escaping (TSWNodeBuilder) -> Void) -> TSWIfNode {
        _ = ifNode.elseDo { builder in body(TSWNodeBuilder(builder: builder)) }
        return self
    }
}

@objc(TSWExpressionNode)
@MainActor
public final class TSWExpressionNode: TSWNode {
    var expressionNode: ExpressionNode { wrappedNode as! ExpressionNode }
    init(expressionNode: ExpressionNode) {
        super.init(node: expressionNode)
    }
    @objc(initWithExpression:type:isConst:)
    public init(expression: String, type: String, isConst: Bool) {
        super.init(node: ExpressionNode(expression, type: type, isConst: isConst))
    }
    @objc(initWithExpression:)
    public convenience init(expression: String) {
        self.init(expression: expression, type: "float", isConst: false)
    }
    @objc public var expression: String {
        get { expressionNode.expression }
        set { expressionNode.expression = newValue }
    }
    @objc public var isConst: Bool {
        get { expressionNode.isConst }
        set { expressionNode.isConst = newValue }
    }
}

@objc(TSWDiscardNode)
@MainActor
public final class TSWDiscardNode: TSWNode {
    init(discardNode: DiscardNode) {
        super.init(node: discardNode)
    }
    @objc public override init() {
        super.init(node: DiscardNode())
    }
}

@objc(TSWCodeNode)
@MainActor
public class TSWCodeNode: TSWNode {
    var codeNode: CodeNode { wrappedNode as! CodeNode }
    init(codeNode: CodeNode) {
        super.init(node: codeNode)
    }
    @objc(initWithCode:includes:language:)
    public init(code: String, includes: [TSWNode], language: String) {
        super.init(node: CodeNode(code, includes: includes.map(\.wrappedNode), language: language))
    }
    @objc(initWithCode:)
    public convenience init(code: String) {
        self.init(code: code, includes: [], language: "")
    }
    @objc public var code: String {
        get { codeNode.code }
        set { codeNode.code = newValue }
    }
    @objc public var includes: [TSWNode] {
        get { codeNode.includes.map(TSWNode.init(node:)) }
        set { codeNode.includes = newValue.map(\.wrappedNode) }
    }
    @objc public var language: String {
        get { codeNode.language }
        set { codeNode.language = newValue }
    }
}

@objc(TSWFunctionNode)
@MainActor
public final class TSWFunctionNode: TSWNode {
    var functionNode: FunctionNode { wrappedNode as! FunctionNode }
    init(functionNode: FunctionNode) {
        super.init(node: functionNode)
    }
    @objc(initWithName:inputs:returnType:nativeCode:)
    public init(name: String, inputs: [TSWNodeFunctionInput], returnType: String, nativeCode: String?) {
        super.init(
            node: FunctionNode(
                name: name,
                inputs: inputs.map(\.value),
                returnType: returnType,
                nativeCode: nativeCode,
            )
        )
    }
    @objc(initWithName:inputs:returnType:)
    public convenience init(name: String, inputs: [TSWNodeFunctionInput], returnType: String) {
        self.init(name: name, inputs: inputs, returnType: returnType, nativeCode: nil)
    }
    @objc(initWithName:inputs:returnType:body:)
    public init(
        name: String,
        inputs: [TSWNodeFunctionInput],
        returnType: String,
        body: @escaping ([TSWNode], TSWNodeBuilder) -> TSWNode,
    ) {
        super.init(
            node: FunctionNode(
                name: name,
                inputs: inputs.map(\.value),
                returnType: returnType,
            ) { nodes, builder in
                body(nodes.map(TSWNode.init(node:)), TSWNodeBuilder(builder: builder)).wrappedNode
            }
        )
    }
    @objc(nativeName:inputNames:inputTypes:returnType:code:)
    public static func native(
        name: String,
        inputNames: [String],
        inputTypes: [String],
        returnType: String,
        code: String,
    ) -> TSWFunctionNode {
        let inputs = Array(zip(inputNames, inputTypes))
        return TSWFunctionNode(
            functionNode: FunctionNode.native(name, inputs: inputs, returnType: returnType, code: code)
        )
    }
    @objc public var code: String {
        get { functionNode.code }
        set { functionNode.code = newValue }
    }
    @objc public var includes: [TSWNode] {
        get { functionNode.includes.map(TSWNode.init(node:)) }
        set { functionNode.includes = newValue.map(\.wrappedNode) }
    }
    @objc public var language: String { functionNode.language }
    @objc public var returnType: String {
        get { functionNode.returnType }
        set { functionNode.returnType = newValue }
    }
    @objc public var inputs: [TSWNodeFunctionInput] {
        get { functionNode.inputs.map(TSWNodeFunctionInput.init(value:)) }
        set { functionNode.inputs = newValue.map(\.value) }
    }
    @objc public var nativeCode: String? {
        get { functionNode.nativeCode }
        set { functionNode.nativeCode = newValue }
    }
    @objc public var hasBodyBuilder: Bool { functionNode.bodyBuilder != nil }
    @objc public func call(_ arguments: [TSWNode]) -> TSWFunctionCallNode {
        TSWFunctionCallNode(functionCallNode: functionNode.call(arguments.map(\.wrappedNode)))
    }
    @objc(callWithNamedArguments:)
    public func callNamed(_ arguments: [String: TSWNode]) -> TSWFunctionCallNode {
        TSWFunctionCallNode(functionCallNode: functionNode.call(arguments.mapValues(\.wrappedNode)))
    }
}

@objc(TSWFunctionCallNode)
@MainActor
public final class TSWFunctionCallNode: TSWNode {
    var functionCallNode: FunctionCallNode { wrappedNode as! FunctionCallNode }
    init(functionCallNode: FunctionCallNode) {
        super.init(node: functionCallNode)
    }
    @objc(initWithFunctionNode:arguments:parameters:)
    public init(functionNode: TSWFunctionNode, arguments: [TSWNode], parameters: [String: TSWNode]) {
        super.init(
            node: FunctionCallNode(
                functionNode.functionNode,
                arguments: arguments.map(\.wrappedNode),
                parameters: parameters.mapValues(\.wrappedNode),
            )
        )
    }
    @objc(initWithFunctionNode:arguments:)
    public convenience init(functionNode: TSWFunctionNode, arguments: [TSWNode]) {
        self.init(functionNode: functionNode, arguments: arguments, parameters: [:])
    }
    @objc public var functionNode: TSWFunctionNode {
        TSWFunctionNode(functionNode: functionCallNode.functionNode)
    }
    @objc public var arguments: [TSWNode] {
        functionCallNode.arguments.map(TSWNode.init(node:))
    }
    @objc public var parameters: [String: TSWNode] {
        get { functionCallNode.parameters.mapValues(TSWNode.init(node:)) }
        set { functionCallNode.parameters = newValue.mapValues(\.wrappedNode) }
    }
    @discardableResult
    @objc(setCallParameters:) public func setParameters(_ parameters: [String: TSWNode]) -> TSWFunctionCallNode {
        _ = functionCallNode.setParameters(parameters.mapValues(\.wrappedNode))
        return self
    }
    @objc public func getParameters() -> [String: TSWNode] {
        functionCallNode.getParameters().mapValues(TSWNode.init(node:))
    }
}

// MARK: - Buffer attribute and raymarching nodes

@objc(TSWBufferAttributeNode)
@MainActor
public final class TSWBufferAttributeNode: TSWNode {
    var bufferAttributeNode: BufferAttributeNode { wrappedNode as! BufferAttributeNode }
    init(bufferAttributeNode: BufferAttributeNode) {
        super.init(node: bufferAttributeNode)
    }
    @objc(initWithAttributeName:attribute:nodeType:)
    public init(attributeName: String, attribute: TSWBufferAttribute, nodeType: String?) {
        super.init(node: BufferAttributeNode(attributeName, attribute: attribute.attribute, nodeType: nodeType))
    }
    @objc(initWithAttributeName:attribute:)
    public convenience init(attributeName: String, attribute: TSWBufferAttribute) {
        self.init(attributeName: attributeName, attribute: attribute, nodeType: nil)
    }
    @objc public var attributeName: String { bufferAttributeNode.attributeName }
    @objc public var attribute: TSWBufferAttribute? {
        (bufferAttributeNode.attribute as? BufferAttribute).map(TSWBufferAttribute.init(attribute:))
    }
    @objc public var attributeNodeType: String? { bufferAttributeNode.attributeNodeType }
}

@objc(TSWRaymarchingBoxSample)
@MainActor
public final class TSWRaymarchingBoxSample: NSObject {
    let value: RaymarchingBoxSample
    init(value: RaymarchingBoxSample) {
        self.value = value
        super.init()
    }
    @objc(initWithPositionRay:stepSize:)
    public init(positionRay: TSWNode, stepSize: TSWNode) {
        value = RaymarchingBoxSample(positionRay: positionRay.wrappedNode, stepSize: stepSize.wrappedNode)
        super.init()
    }
    @objc public var positionRay: TSWNode { TSWNode(node: value.positionRay) }
    @objc public var stepSize: TSWNode { TSWNode(node: value.stepSize) }
}

@objc(TSWRaymarchingBoxNode)
@MainActor
public final class TSWRaymarchingBoxNode: TSWNode {
    var raymarchingBoxNode: RaymarchingBoxNode { wrappedNode as! RaymarchingBoxNode }
    init(raymarchingBoxNode: RaymarchingBoxNode) {
        super.init(node: raymarchingBoxNode)
    }
    @objc(initWithSteps:callback:)
    public init(steps: TSWNode, callback: @escaping (TSWRaymarchingBoxSample, TSWNodeBuilder) -> Void) {
        super.init(
            node: RaymarchingBoxNode(steps: steps.wrappedNode) { sample, builder in
                callback(
                    TSWRaymarchingBoxSample(value: sample),
                    TSWNodeBuilder(builder: builder),
                )
            }
        )
    }
    @objc public var steps: TSWNode { TSWNode(node: raymarchingBoxNode.steps) }
}
