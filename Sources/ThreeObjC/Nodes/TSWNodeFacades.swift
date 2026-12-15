import CoreGraphics
import Foundation
import ThreeSwift

// MARK: - Enumerations and constants

@objc(TSWNodeShaderStage)
@MainActor
public final class TSWNodeShaderStage: NSObject {
    @objc public static let vertex = NodeShaderStage.vertex.rawValue
    @objc public static let fragment = NodeShaderStage.fragment.rawValue
    @objc public static let compute = NodeShaderStage.compute.rawValue
    @objc public static var all: [String] { NodeShaderStage.allCases.map(\.rawValue) }
}

@objc(TSWNodeUpdateType)
@MainActor
public final class TSWNodeUpdateType: NSObject {
    @objc public static let none = NodeUpdateType.none.rawValue
    @objc public static let frame = NodeUpdateType.frame.rawValue
    @objc public static let render = NodeUpdateType.render.rawValue
    @objc public static let object = NodeUpdateType.object.rawValue
    @objc public static var all: [String] { NodeUpdateType.allCases.map(\.rawValue) }
}

@objc(TSWNodeAccess)
@MainActor
public final class TSWNodeAccess: NSObject {
    @objc public static let readOnly = NodeAccess.readOnly.rawValue
    @objc public static let writeOnly = NodeAccess.writeOnly.rawValue
    @objc public static let readWrite = NodeAccess.readWrite.rawValue
    @objc public static var all: [String] { NodeAccess.allCases.map(\.rawValue) }
}

@objc(TSWNodeBuildStage)
@MainActor
public final class TSWNodeBuildStage: NSObject {
    @objc public static let setup = NodeBuildStage.setup.rawValue
    @objc public static let analyze = NodeBuildStage.analyze.rawValue
    @objc public static let generate = NodeBuildStage.generate.rawValue
    @objc public static var all: [String] { NodeBuildStage.allCases.map(\.rawValue) }
}

@objc(TSWNodeType)
@MainActor
public final class TSWNodeType: NSObject {
    @objc public static let boolean = NodeType.boolean
    @objc public static let integer = NodeType.integer
    @objc public static let unsignedInteger = NodeType.unsignedInteger
    @objc public static let float = NodeType.float
    @objc public static let vector2 = NodeType.vector2
    @objc public static let vector3 = NodeType.vector3
    @objc public static let vector4 = NodeType.vector4
    @objc public static let matrix2 = NodeType.matrix2
    @objc public static let matrix3 = NodeType.matrix3
    @objc public static let matrix4 = NodeType.matrix4
}

@objc(TSWCompatibility)
@MainActor
public final class TSWCompatibility: NSObject {
    @objc(textureCompareConstant) public static let TEXTURE_COMPARE = Compatibility.TEXTURE_COMPARE
    @objc(textureCompareAlias) public static let textureCompare = Compatibility.textureCompare
}

// MARK: - Errors and value types

@objc(TSWNodeError)
@MainActor
public final class TSWNodeError: NSObject {
    let value: NodeError
    init(error: NodeError) {
        value = error
        super.init()
    }
    @objc(initWithMessage:stackTrace:)
    public init(message: String, stackTrace: String?) {
        value = NodeError(message, stackTrace: stackTrace)
        super.init()
    }
    @objc(initWithMessage:)
    public convenience init(message: String) {
        self.init(message: message, stackTrace: nil)
    }
    @objc public var message: String { value.message }
    @objc public var stackTrace: String? { value.stackTrace }
    @objc public var errorDescription: String? { value.errorDescription }
    @objc public var nsError: NSError {
        NSError(domain: "ThreeNodes.NodeError", code: 1, userInfo: [NSLocalizedDescriptionKey: value.message])
    }
}

@objc(TSWNodeCode)
@MainActor
public final class TSWNodeCode: NSObject {
    var value: NodeCode
    init(value: NodeCode) {
        self.value = value
        super.init()
    }
    @objc(initWithName:type:code:)
    public init(name: String, type: String, code: String) {
        value = NodeCode(name: name, type: type, code: code)
        super.init()
    }
    @objc(initWithName:type:)
    public convenience init(name: String, type: String) {
        self.init(name: name, type: type, code: "")
    }
    @objc public var name: String { value.name }
    @objc public var type: String { value.type }
    @objc public var code: String {
        get { value.code }
        set { value.code = newValue }
    }
}

@objc(TSWNodeFunctionInput)
@MainActor
public final class TSWNodeFunctionInput: NSObject {
    var value: NodeFunctionInput
    init(value: NodeFunctionInput) {
        self.value = value
        super.init()
    }
    @objc(initWithType:name:count:qualifier:isConst:)
    public init(type: String, name: String, count: Int, qualifier: String, isConst: Bool) {
        value = NodeFunctionInput(
            type: type,
            name: name,
            count: count,
            qualifier: qualifier,
            isConst: isConst,
        )
        super.init()
    }
    @objc(initWithType:name:qualifier:isConst:)
    public convenience init(type: String, name: String, qualifier: String, isConst: Bool) {
        self.init(value: NodeFunctionInput(type: type, name: name, qualifier: qualifier, isConst: isConst))
    }
    @objc public var type: String {
        get { value.type }
        set { value.type = newValue }
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var count: Int { value.count ?? 0 }
    @objc public var hasCount: Bool { value.count != nil }
    @objc(setCount:) public func setCount(_ count: Int) { value.count = count }
    @objc public func clearCount() { value.count = nil }
    @objc public var qualifier: String {
        get { value.qualifier }
        set { value.qualifier = newValue }
    }
    @objc public var isConst: Bool {
        get { value.isConst }
        set { value.isConst = newValue }
    }
}

@objc(TSWNodeVar)
@MainActor
public final class TSWNodeVar: NSObject {
    var value: NodeVar
    init(value: NodeVar) {
        self.value = value
        super.init()
    }
    @objc(initWithName:type:count:)
    public init(name: String, type: String, count: Int) {
        value = NodeVar(name: name, type: type, count: count)
        super.init()
    }
    @objc(initWithName:type:)
    public convenience init(name: String, type: String) {
        self.init(name: name, type: type, count: 0)
        value.count = nil
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var type: String {
        get { value.type }
        set { value.type = newValue }
    }
    @objc public var count: Int { value.count ?? 0 }
    @objc public var hasCount: Bool { value.count != nil }
    @objc(setCount:) public func setCount(_ count: Int) { value.count = count }
    @objc public func clearCount() { value.count = nil }
}

@objc(TSWNodeVarying)
@MainActor
public final class TSWNodeVarying: NSObject {
    var value: NodeVarying
    init(value: NodeVarying) {
        self.value = value
        super.init()
    }
    @objc(initWithName:type:count:)
    public init(name: String, type: String, count: Int) {
        value = NodeVarying(name: name, type: type, count: count)
        super.init()
    }
    @objc(initWithName:type:)
    public convenience init(name: String, type: String) {
        self.init(name: name, type: type, count: 0)
        value.count = nil
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var type: String {
        get { value.type }
        set { value.type = newValue }
    }
    @objc public var count: Int { value.count ?? 0 }
    @objc public var hasCount: Bool { value.count != nil }
    @objc(setCount:) public func setCount(_ count: Int) { value.count = count }
    @objc public func clearCount() { value.count = nil }
}

@objc(TSWNodeAttribute)
@MainActor
public final class TSWNodeAttribute: NSObject {
    var value: NodeAttribute
    init(value: NodeAttribute) {
        self.value = value
        super.init()
    }
    @objc(initWithName:type:)
    public init(name: String, type: String) {
        value = NodeAttribute(name: name, type: type)
        super.init()
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var type: String {
        get { value.type }
        set { value.type = newValue }
    }
}

@objc(TSWStructMember)
@MainActor
public final class TSWStructMember: NSObject {
    var value: StructType.StructMember
    init(value: StructType.StructMember) {
        self.value = value
        super.init()
    }
    @objc(initWithName:type:)
    public init(name: String, type: String) {
        value = StructType.StructMember(name: name, type: type)
        super.init()
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var type: String {
        get { value.type }
        set { value.type = newValue }
    }
}

@objc(TSWStructType)
@MainActor
public final class TSWStructType: NSObject {
    let value: StructType
    init(value: StructType) {
        self.value = value
        super.init()
    }
    @objc(initWithName:members:output:)
    public init(name: String, members: [TSWStructMember], output: Bool) {
        value = StructType(name: name, members: members.map(\.value), output: output)
        super.init()
    }
    @objc(initWithName:members:)
    public convenience init(name: String, members: [TSWStructMember]) {
        self.init(name: name, members: members, output: false)
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var members: [TSWStructMember] {
        get { value.members.map(TSWStructMember.init(value:)) }
        set { value.members = newValue.map(\.value) }
    }
    @objc public var output: Bool {
        get { value.output }
        set { value.output = newValue }
    }
}

@objc(TSWNodeBuiltinUniforms)
@MainActor
public final class TSWNodeBuiltinUniforms: NSObject {
    var value: NodeBuiltinUniforms
    init(value: NodeBuiltinUniforms) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        value = NodeBuiltinUniforms()
        super.init()
    }
    @objc(initWithModelMatrix:modelViewMatrix:projectionMatrix:viewMatrix:normalMatrix:cameraPosition:)
    public init(
        modelMatrix: TSWMatrix4?,
        modelViewMatrix: TSWMatrix4?,
        projectionMatrix: TSWMatrix4?,
        viewMatrix: TSWMatrix4?,
        normalMatrix: TSWMatrix3?,
        cameraPosition: TSWVector3?,
    ) {
        value = NodeBuiltinUniforms(
            modelMatrix: modelMatrix?.value,
            modelViewMatrix: modelViewMatrix?.value,
            projectionMatrix: projectionMatrix?.value,
            viewMatrix: viewMatrix?.value,
            normalMatrix: normalMatrix?.value,
            cameraPosition: cameraPosition?.value,
        )
        super.init()
    }
    @objc public var modelMatrix: TSWMatrix4 {
        get { TSWMatrix4(value: value.modelMatrix) }
        set { value.modelMatrix = newValue.value }
    }
    @objc public var modelViewMatrix: TSWMatrix4 {
        get { TSWMatrix4(value: value.modelViewMatrix) }
        set { value.modelViewMatrix = newValue.value }
    }
    @objc public var projectionMatrix: TSWMatrix4 {
        get { TSWMatrix4(value: value.projectionMatrix) }
        set { value.projectionMatrix = newValue.value }
    }
    @objc public var viewMatrix: TSWMatrix4 {
        get { TSWMatrix4(value: value.viewMatrix) }
        set { value.viewMatrix = newValue.value }
    }
    @objc public var normalMatrix: TSWMatrix3 {
        get { TSWMatrix3(value: value.normalMatrix) }
        set { value.normalMatrix = newValue.value }
    }
    @objc public var cameraPosition: TSWVector3 {
        get { TSWVector3(value: value.cameraPosition) }
        set { value.cameraPosition = newValue.value }
    }
}

@objc(TSWNodeUniformField)
@MainActor
public final class TSWNodeUniformField: NSObject {
    let value: NodeUniformField
    init(value: NodeUniformField) {
        self.value = value
        super.init()
    }
    @objc(initWithName:type:offset:size:alignment:)
    public init(name: String, type: String, offset: Int, size: Int, alignment: Int) {
        value = NodeUniformField(name: name, type: type, offset: offset, size: size, alignment: alignment)
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var type: String { value.type }
    @objc public var offset: Int { value.offset }
    @objc public var size: Int { value.size }
    @objc public var alignment: Int { value.alignment }
}

@objc(TSWNodeUniformLayout)
@MainActor
public final class TSWNodeUniformLayout: NSObject {
    let value: NodeUniformLayout
    init(value: NodeUniformLayout) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        value = NodeUniformLayout(types: [])
        super.init()
    }
    @objc(initWithNames:types:)
    public init(names: [String], types: [String]) {
        let entries = zip(names, types).map { (name: $0.0, type: $0.1) }
        value = NodeUniformLayout(types: entries)
        super.init()
    }
    @objc public var fields: [TSWNodeUniformField] {
        value.fields.map(TSWNodeUniformField.init(value:))
    }
    @objc public var size: Int { value.size }
}

@objc(TSWNodeUniformBinding)
@MainActor
public final class TSWNodeUniformBinding: NSObject {
    let value: NodeUniformBinding
    init(value: NodeUniformBinding) {
        self.value = value
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var type: String { value.type }
    @objc public var offset: Int { value.offset }
    @objc public var size: Int { value.size }
    @objc public var node: TSWUniformNode? { value.node.map(TSWUniformNode.init(uniformNode:)) }
    @objc public var builtinName: String? { value.builtinName }
}

@objc(TSWNodeTextureBinding)
@MainActor
public final class TSWNodeTextureBinding: NSObject {
    let value: NodeTextureBinding
    init(value: NodeTextureBinding) {
        self.value = value
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var samplerName: String { value.samplerName }
    @objc public var index: Int { value.index }
    @objc public var node: TSWTextureNode { TSWTextureNode(textureNode: value.node) }
    @objc public var stages: [String] { value.stages.map(\.rawValue).sorted() }
    @objc(stageCount) public var stageCount: Int { value.stages.count }
    @objc(hasStage:) public func hasStage(_ stage: String) -> Bool {
        guard let stage = NodeShaderStage(rawValue: stage) else { return false }
        return value.stages.contains(stage)
    }
}

@objc(TSWNodeShaderProgram)
@MainActor
public final class TSWNodeShaderProgram: NSObject {
    let value: NodeShaderProgram
    init(value: NodeShaderProgram) {
        self.value = value
        super.init()
    }
    @objc public var source: String { value.source }
    @objc public var vertexFunction: String { value.vertexFunction }
    @objc public var fragmentFunction: String { value.fragmentFunction }
    @objc public var uniforms: [TSWNodeUniformBinding] {
        value.uniforms.map(TSWNodeUniformBinding.init(value:))
    }
    @objc public var uniformLayout: TSWNodeUniformLayout { TSWNodeUniformLayout(value: value.uniformLayout) }
    @objc public var textures: [TSWNodeTextureBinding] {
        value.textures.map(TSWNodeTextureBinding.init(value:))
    }
    @objc public var usesColorAttribute: Bool { value.usesColorAttribute }
    @objc public var errors: [TSWNodeError] { value.errors.map(TSWNodeError.init(error:)) }
    @objc(packUniformBytes:)
    public func packUniformBytes(_ builtins: TSWNodeBuiltinUniforms) -> Data {
        Data(value.packUniformBytes(builtins.value))
    }
}

// MARK: - Core node model

@objc(TSWNodeCache)
@MainActor
public final class TSWNodeCache: NSObject {
    let value: NodeCache
    init(value: NodeCache) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        value = NodeCache()
        super.init()
    }
    @objc(initWithParent:)
    public init(parent: TSWNodeCache) {
        value = NodeCache(parent: parent.value)
        super.init()
    }
    @objc public var id: Int { value.id }
    @objc public var parent: TSWNodeCache? { value.parent.map(TSWNodeCache.init(value:)) }
    @objc public func getData(_ node: TSWNode) -> Any? { value.getData(node.wrappedNode) }
    @objc(setData:forNode:)
    public func setData(_ data: Any?, for node: TSWNode) { value.setData(node.wrappedNode, data) }
    @objc public func clear() { value.clear() }
}

@objc(TSWNodeFrame)
@MainActor
public final class TSWNodeFrame: NSObject {
    let value: NodeFrame
    init(value: NodeFrame) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        value = NodeFrame()
        super.init()
    }
    @objc public var time: CGFloat {
        get { value.time }
        set { value.time = newValue }
    }
    @objc public var deltaTime: CGFloat {
        get { value.deltaTime }
        set { value.deltaTime = newValue }
    }
    @objc public var frameId: Int {
        get { value.frameId }
        set { value.frameId = newValue }
    }
    @objc public var renderId: Int {
        get { value.renderId }
        set { value.renderId = newValue }
    }
    @objc public func update() { value.update() }
    @objc(updateNode:) public func updateNode(_ node: TSWNode) { value.updateNode(node.wrappedNode) }
    @objc(updateBeforeNode:) public func updateBeforeNode(_ node: TSWNode) { value.updateBeforeNode(node.wrappedNode) }
    @objc(updateAfterNode:) public func updateAfterNode(_ node: TSWNode) { value.updateAfterNode(node.wrappedNode) }
    @objc public var renderer: TSWWebGLNodesRenderer? {
        get { value.renderer.map(TSWWebGLNodesRenderer.init(value:)) }
        set { value.renderer = newValue?.value }
    }
    @objc public var material: TSWMaterial? {
        get { value.material.map { TSWMaterial(material: $0) } }
        set { value.material = newValue?.material }
    }
    @objc public var camera: TSWObject3D? {
        get { value.camera.map(TSWObject3D.init(object:)) }
        set { value.camera = newValue?.object }
    }
    @objc public var object: TSWObject3D? {
        get { value.object.map(TSWObject3D.init(object:)) }
        set { value.object = newValue?.object }
    }
    @objc public var scene: TSWObject3D? {
        get { value.scene.map(TSWObject3D.init(object:)) }
        set { value.scene = newValue?.object }
    }
}

@objc(TSWNodeFunction)
@MainActor
public class TSWNodeFunction: NSObject {
    let value: NodeFunction
    init(value: NodeFunction) {
        self.value = value
        super.init()
    }
    @objc(initWithType:inputs:name:precision:)
    public init(type: String, inputs: [TSWNodeFunctionInput], name: String, precision: String) {
        value = NodeFunction(type: type, inputs: inputs.map(\.value), name: name, precision: precision)
        super.init()
    }
    @objc(initWithType:inputs:)
    public convenience init(type: String, inputs: [TSWNodeFunctionInput]) {
        self.init(value: NodeFunction(type: type, inputs: inputs.map(\.value)))
    }
    @objc public var type: String { value.type }
    @objc public var inputs: [TSWNodeFunctionInput] { value.inputs.map(TSWNodeFunctionInput.init(value:)) }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var precision: String {
        get { value.precision }
        set { value.precision = newValue }
    }
    @objc(getCodeWithName:) public func getCode(_ name: String) -> String { value.getCode(name) }
}

@objc(TSWNodeParser)
@MainActor
public class TSWNodeParser: NSObject {
    let value: NodeParser
    init(value: NodeParser) {
        self.value = value
        super.init()
    }
    @objc public override init() {
        value = NodeParser()
        super.init()
    }
    @objc(parseFunction:error:)
    public func parseFunction(_ source: String) throws -> TSWNodeFunction {
        TSWNodeFunction(value: try value.parseFunction(source))
    }
}

@objc(TSWNodeUniform)
@MainActor
public final class TSWNodeUniform: NSObject {
    let uniform: NodeUniform
    init(value: NodeUniform) {
        self.uniform = value
        super.init()
    }
    @objc(initWithName:type:node:value:)
    public init(name: String, type: String, node: TSWNode?, value: Any) {
        uniform = NodeUniform(name: name, type: type, node: node?.wrappedNode, value: value)
        super.init()
    }
    @objc(initWithName:type:value:)
    public convenience init(name: String, type: String, value: Any) {
        self.init(name: name, type: type, node: nil, value: value)
    }
    @objc public var name: String {
        get { uniform.name }
        set { uniform.name = newValue }
    }
    @objc public var type: String {
        get { uniform.type }
        set { uniform.type = newValue }
    }
    @objc public var node: TSWNode? {
        get { uniform.node.map(TSWNode.init(node:)) }
        set { uniform.node = newValue?.wrappedNode }
    }
    @objc public var value: Any {
        get { uniform.value }
        set { uniform.value = newValue }
    }
}

@objc(TSWNode)
@MainActor
public class TSWNode: NSObject {
    let wrappedNode: Node

    init(node: Node) {
        self.wrappedNode = node
        super.init()
    }

    @objc(initWithNodeType:)
    public init(nodeType: String?) {
        wrappedNode = Node(nodeType)
        super.init()
    }

    @objc public override init() {
        wrappedNode = Node()
        super.init()
    }

    @objc public var id: Int { wrappedNode.id }
    @objc public var nodeType: String? {
        get { wrappedNode.nodeType }
        set { wrappedNode.nodeType = newValue }
    }
    @objc public var updateType: String {
        get { wrappedNode.updateType.rawValue }
        set { wrappedNode.updateType = NodeUpdateType(rawValue: newValue) ?? .none }
    }
    @objc public var updateBeforeType: String {
        get { wrappedNode.updateBeforeType.rawValue }
        set { wrappedNode.updateBeforeType = NodeUpdateType(rawValue: newValue) ?? .none }
    }
    @objc public var updateAfterType: String {
        get { wrappedNode.updateAfterType.rawValue }
        set { wrappedNode.updateAfterType = NodeUpdateType(rawValue: newValue) ?? .none }
    }
    @objc public var version: Int {
        get { wrappedNode.version }
        set { wrappedNode.version = newValue }
    }
    @objc public var name: String {
        get { wrappedNode.name }
        set { wrappedNode.name = newValue }
    }
    @objc public var global: Bool {
        get { wrappedNode.global }
        set { wrappedNode.global = newValue }
    }
    @objc public var parents: Bool {
        get { wrappedNode.parents }
        set { wrappedNode.parents = newValue }
    }
    @objc public var assignable: Bool {
        get { wrappedNode.assignable }
        set { wrappedNode.assignable = newValue }
    }
    @objc public var stackTrace: String? {
        get { wrappedNode.stackTrace }
        set { wrappedNode.stackTrace = newValue }
    }
    @objc public var isNode: Bool { wrappedNode.isNode }
    @objc public var type: String { wrappedNode.type }
    @objc public var uuid: String { wrappedNode.uuid }
    @objc public var needsUpdate: Bool {
        get { wrappedNode.needsUpdate }
        set { wrappedNode.needsUpdate = newValue }
    }

    @objc(isCacheableWithBuilder:) public func isCacheable(_ builder: TSWNodeBuilder) -> Bool {
        wrappedNode.isCacheable(builder.builder)
    }
    @objc public func customCacheKey() -> Int { wrappedNode.customCacheKey() }
    @objc public func childNodes() -> [TSWNode] { wrappedNode.childNodes().map(TSWNode.init(node:)) }
    @objc public func getChildren() -> [TSWNode] { wrappedNode.getChildren().map(TSWNode.init(node:)) }
    @objc(traverse:) public func traverse(_ callback: @escaping (TSWNode) -> Void) {
        wrappedNode.traverse { callback(TSWNode(node: $0)) }
    }
    @objc(getCacheKeyWithForce:) public func getCacheKey(force: Bool) -> Int {
        wrappedNode.getCacheKey(force: force)
    }
    @objc public func getCacheKey() -> Int { wrappedNode.getCacheKey() }
    @objc(getHashWithBuilder:) public func getHash(_ builder: TSWNodeBuilder) -> String {
        wrappedNode.getHash(builder.builder)
    }
    @objc public func getScope() -> TSWNode { TSWNode(node: wrappedNode.getScope()) }
    @objc(getUpdateTypeWithFrame:) public func getUpdateType(_ frame: TSWNodeFrame?) -> String {
        wrappedNode.getUpdateType(frame?.value).rawValue
    }
    @objc(getUpdateBeforeTypeWithFrame:) public func getUpdateBeforeType(_ frame: TSWNodeFrame?) -> String {
        wrappedNode.getUpdateBeforeType(frame?.value).rawValue
    }
    @objc(getUpdateAfterTypeWithFrame:) public func getUpdateAfterType(_ frame: TSWNodeFrame?) -> String {
        wrappedNode.getUpdateAfterType(frame?.value).rawValue
    }
    @objc(getNodeTypeWithBuilder:) public func getNodeType(_ builder: TSWNodeBuilder) -> String {
        wrappedNode.getNodeType(builder.builder)
    }
    @objc(getElementTypeWithBuilder:) public func getElementType(_ builder: TSWNodeBuilder) -> String {
        wrappedNode.getElementType(builder.builder)
    }
    @objc(getMemberTypeWithBuilder:name:) public func getMemberType(
        _ builder: TSWNodeBuilder,
        _ name: String,
    ) -> String {
        wrappedNode.getMemberType(builder.builder, name)
    }
    @objc(isGlobalWithBuilder:) public func isGlobal(_ builder: TSWNodeBuilder) -> Bool {
        wrappedNode.isGlobal(builder.builder)
    }

    @discardableResult
    @objc(onUpdate:updateType:)
    public func onUpdate(_ callback: @escaping (TSWNodeFrame) -> Void, updateType: String) -> TSWNode {
        _ = wrappedNode.onUpdate(
            { frame in callback(TSWNodeFrame(value: frame)) },
            NodeUpdateType(rawValue: updateType) ?? .frame,
        )
        return self
    }
    @discardableResult
    @objc(onFrameUpdate:) public func onFrameUpdate(_ callback: @escaping (TSWNodeFrame) -> Void) -> TSWNode {
        _ = wrappedNode.onFrameUpdate { frame in callback(TSWNodeFrame(value: frame)) }
        return self
    }
    @discardableResult
    @objc(onRenderUpdate:) public func onRenderUpdate(_ callback: @escaping (TSWNodeFrame) -> Void) -> TSWNode {
        _ = wrappedNode.onRenderUpdate { frame in callback(TSWNodeFrame(value: frame)) }
        return self
    }
    @discardableResult
    @objc(onObjectUpdate:) public func onObjectUpdate(_ callback: @escaping (TSWNodeFrame) -> Void) -> TSWNode {
        _ = wrappedNode.onObjectUpdate { frame in callback(TSWNodeFrame(value: frame)) }
        return self
    }

    @objc(update:) public func update(_ frame: TSWNodeFrame) { wrappedNode.update(frame.value) }
    @objc(updateBefore:) public func updateBefore(_ frame: TSWNodeFrame) { wrappedNode.updateBefore(frame.value) }
    @objc(updateAfter:) public func updateAfter(_ frame: TSWNodeFrame) { wrappedNode.updateAfter(frame.value) }
    @objc(setupWithBuilder:) public func setup(_ builder: TSWNodeBuilder) -> TSWNode? {
        wrappedNode.setup(builder.builder).map(TSWNode.init(node:))
    }
    @objc(analyzeWithBuilder:output:) public func analyze(_ builder: TSWNodeBuilder, output: TSWNode?) {
        wrappedNode.analyze(builder.builder, output?.wrappedNode)
    }
    @objc(generateWithBuilder:outputType:) public func generate(
        _ builder: TSWNodeBuilder,
        _ outputType: String?,
    ) -> String {
        wrappedNode.generate(builder.builder, outputType)
    }
    @objc(buildWithBuilder:outputType:) public func build(_ builder: TSWNodeBuilder, _ outputType: String?) -> String {
        wrappedNode.build(builder.builder, outputType)
    }
    @objc public func dispose() { wrappedNode.dispose() }
}

@MainActor
extension TSWNode {
    @objc(addNode:) public func add(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.add(other.wrappedNode)) }
    @objc(addScalar:) public func add(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.add(value)) }
    @objc(subNode:) public func sub(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.sub(other.wrappedNode)) }
    @objc(subScalar:) public func sub(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.sub(value)) }
    @objc(mulNode:) public func mul(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.mul(other.wrappedNode)) }
    @objc(mulScalar:) public func mul(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.mul(value)) }
    @objc(divNode:) public func div(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.div(other.wrappedNode)) }
    @objc(divScalar:) public func div(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.div(value)) }
    @objc(modNode:) public func mod(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.mod(other.wrappedNode)) }
    @objc(modScalar:) public func mod(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.mod(value)) }
    @objc public func negate() -> TSWNode { TSWNode(node: wrappedNode.negate()) }
    @objc(equalNode:) public func equal(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.equal(other.wrappedNode))
    }
    @objc(notEqualNode:) public func notEqual(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.notEqual(other.wrappedNode))
    }
    @objc(lessThanNode:) public func lessThan(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.lessThan(other.wrappedNode))
    }
    @objc(greaterThanNode:) public func greaterThan(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.greaterThan(other.wrappedNode))
    }
    @objc(lessThanEqualNode:) public func lessThanEqual(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.lessThanEqual(other.wrappedNode))
    }
    @objc(greaterThanEqualNode:) public func greaterThanEqual(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.greaterThanEqual(other.wrappedNode))
    }
    @objc(andNode:) public func and(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.and(other.wrappedNode)) }
    @objc(orNode:) public func or(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.or(other.wrappedNode)) }
    @objc public func not() -> TSWNode { TSWNode(node: wrappedNode.not()) }
    @objc(assign:) public func assign(_ source: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.assign(source.wrappedNode))
    }
    @objc(assignScalar:) public func assign(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.assign(value)) }
    @objc(addAssign:) public func addAssign(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.addAssign(other.wrappedNode))
    }
    @objc(subAssign:) public func subAssign(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.subAssign(other.wrappedNode))
    }
    @objc(mulAssign:) public func mulAssign(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.mulAssign(other.wrappedNode))
    }
    @objc(divAssign:) public func divAssign(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.divAssign(other.wrappedNode))
    }
    @objc public func abs() -> TSWNode { TSWNode(node: wrappedNode.abs()) }
    @objc public func sign() -> TSWNode { TSWNode(node: wrappedNode.sign()) }
    @objc public func floor() -> TSWNode { TSWNode(node: wrappedNode.floor()) }
    @objc public func ceil() -> TSWNode { TSWNode(node: wrappedNode.ceil()) }
    @objc public func fract() -> TSWNode { TSWNode(node: wrappedNode.fract()) }
    @objc public func sqrt() -> TSWNode { TSWNode(node: wrappedNode.sqrt()) }
    @objc public func inverseSqrt() -> TSWNode { TSWNode(node: wrappedNode.inverseSqrt()) }
    @objc public func sin() -> TSWNode { TSWNode(node: wrappedNode.sin()) }
    @objc public func cos() -> TSWNode { TSWNode(node: wrappedNode.cos()) }
    @objc public func tan() -> TSWNode { TSWNode(node: wrappedNode.tan()) }
    @objc public func asin() -> TSWNode { TSWNode(node: wrappedNode.asin()) }
    @objc public func acos() -> TSWNode { TSWNode(node: wrappedNode.acos()) }
    @objc public func atan() -> TSWNode { TSWNode(node: wrappedNode.atan()) }
    @objc(atanNode:) public func atan(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.atan(other.wrappedNode))
    }
    @objc public func exp() -> TSWNode { TSWNode(node: wrappedNode.exp()) }
    @objc public func exp2() -> TSWNode { TSWNode(node: wrappedNode.exp2()) }
    @objc public func log() -> TSWNode { TSWNode(node: wrappedNode.log()) }
    @objc public func log2() -> TSWNode { TSWNode(node: wrappedNode.log2()) }
    @objc public func round() -> TSWNode { TSWNode(node: wrappedNode.round()) }
    @objc public func trunc() -> TSWNode { TSWNode(node: wrappedNode.trunc()) }
    @objc public func reciprocal() -> TSWNode { TSWNode(node: wrappedNode.reciprocal()) }
    @objc public func oneMinus() -> TSWNode { TSWNode(node: wrappedNode.oneMinus()) }
    @objc public func degrees() -> TSWNode { TSWNode(node: wrappedNode.degrees()) }
    @objc public func radians() -> TSWNode { TSWNode(node: wrappedNode.radians()) }
    @objc public func normalize() -> TSWNode { TSWNode(node: wrappedNode.normalize()) }
    @objc public func length() -> TSWNode { TSWNode(node: wrappedNode.length()) }
    @objc public func lengthSq() -> TSWNode { TSWNode(node: wrappedNode.lengthSq()) }
    @objc(distanceTo:) public func distance(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.distance(other.wrappedNode))
    }
    @objc(dot:) public func dot(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.dot(other.wrappedNode)) }
    @objc(cross:) public func cross(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.cross(other.wrappedNode)) }
    @objc(powNode:) public func pow(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.pow(other.wrappedNode)) }
    @objc(powScalar:) public func pow(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.pow(value)) }
    @objc(mixWithNode:factorNode:) public func mix(_ other: TSWNode, _ t: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.mix(other.wrappedNode, t.wrappedNode))
    }
    @objc(mixWithNode:factorScalar:) public func mix(_ other: TSWNode, _ t: CGFloat) -> TSWNode {
        TSWNode(node: wrappedNode.mix(other.wrappedNode, t))
    }
    @objc(clampLowNode:highNode:) public func clamp(_ low: TSWNode, _ high: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.clamp(low.wrappedNode, high.wrappedNode))
    }
    @objc(clampLow:high:) public func clamp(_ low: CGFloat, _ high: CGFloat) -> TSWNode {
        TSWNode(node: wrappedNode.clamp(low, high))
    }
    @objc public func saturate() -> TSWNode { TSWNode(node: wrappedNode.saturate()) }
    @objc(minNode:) public func min(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.min(other.wrappedNode)) }
    @objc(minScalar:) public func min(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.min(value)) }
    @objc(maxNode:) public func max(_ other: TSWNode) -> TSWNode { TSWNode(node: wrappedNode.max(other.wrappedNode)) }
    @objc(maxScalar:) public func max(_ value: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.max(value)) }
    @objc(stepEdgeNode:) public func step(_ edge: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.step(edge.wrappedNode))
    }
    @objc(stepEdgeScalar:) public func step(_ edge: CGFloat) -> TSWNode { TSWNode(node: wrappedNode.step(edge)) }
    @objc(smoothstepLow:high:) public func smoothstep(_ low: TSWNode, _ high: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.smoothstep(low.wrappedNode, high.wrappedNode))
    }
    @objc(reflectNormal:) public func reflect(_ normal: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.reflect(normal.wrappedNode))
    }
    @objc(refractNormal:eta:) public func refract(_ normal: TSWNode, _ eta: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.refract(normal.wrappedNode, eta.wrappedNode))
    }
    @objc(differenceWithNode:) public func difference(_ other: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.difference(other.wrappedNode))
    }
    @objc public func all() -> TSWNode { TSWNode(node: wrappedNode.all()) }
    @objc public func any() -> TSWNode { TSWNode(node: wrappedNode.any()) }
    @objc public func dFdx() -> TSWNode { TSWNode(node: wrappedNode.dFdx()) }
    @objc public func dFdy() -> TSWNode { TSWNode(node: wrappedNode.dFdy()) }
    @objc public func fwidth() -> TSWNode { TSWNode(node: wrappedNode.fwidth()) }
    @objc public func transpose() -> TSWNode { TSWNode(node: wrappedNode.transpose()) }
    @objc public func determinant() -> TSWNode { TSWNode(node: wrappedNode.determinant()) }
    @objc public func inverse() -> TSWNode { TSWNode(node: wrappedNode.inverse()) }
    @objc(faceForwardViewDir:normal:) public func faceForward(_ viewDir: TSWNode, _ ref: TSWNode) -> TSWNode {
        TSWNode(node: wrappedNode.faceForward(viewDir.wrappedNode, ref.wrappedNode))
    }
    @objc public func toFloat() -> TSWNode { TSWNode(node: wrappedNode.toFloat()) }
    @objc public func toInt() -> TSWNode { TSWNode(node: wrappedNode.toInt()) }
    @objc public func toUint() -> TSWNode { TSWNode(node: wrappedNode.toUint()) }
    @objc public func toBool() -> TSWNode { TSWNode(node: wrappedNode.toBool()) }
    @objc public func toVec2() -> TSWNode { TSWNode(node: wrappedNode.toVec2()) }
    @objc public func toVec3() -> TSWNode { TSWNode(node: wrappedNode.toVec3()) }
    @objc public func toVec4() -> TSWNode { TSWNode(node: wrappedNode.toVec4()) }
    @objc public func toColor() -> TSWNode { TSWNode(node: wrappedNode.toColor()) }
    @objc(toVarNamed:) public func toVar(_ name: String?) -> TSWVarNode { TSWVarNode(node: wrappedNode.toVar(name)) }
    @objc public func toVar() -> TSWVarNode { TSWVarNode(node: wrappedNode.toVar()) }
    @objc(toConstNamed:) public func toConst(_ name: String?) -> TSWVarNode {
        TSWVarNode(node: wrappedNode.toConst(name))
    }
    @objc public func toConst() -> TSWVarNode { TSWVarNode(node: wrappedNode.toConst()) }
    @objc(toVaryingNamed:) public func toVarying(_ name: String) -> TSWVaryingNode {
        TSWVaryingNode(node: wrappedNode.toVarying(name))
    }
    @objc(selectIfTrue:elseNode:) public func select(_ ifTrue: TSWNode, _ elseNode: TSWNode?) -> TSWConditionalNode {
        TSWConditionalNode(node: wrappedNode.select(ifTrue.wrappedNode, elseNode?.wrappedNode))
    }
    @objc(splitComponents:) public func split(_ components: String) -> TSWSplitNode {
        TSWSplitNode(node: wrappedNode.split(components))
    }
    @objc(getMember:) public func member(_ name: String) -> TSWMemberNode {
        TSWMemberNode(node: wrappedNode.get(name))
    }
    @objc public var x: TSWNode { TSWNode(node: wrappedNode.x) }
    @objc public var y: TSWNode { TSWNode(node: wrappedNode.y) }
    @objc public var z: TSWNode { TSWNode(node: wrappedNode.z) }
    @objc public var w: TSWNode { TSWNode(node: wrappedNode.w) }
    @objc public var xy: TSWNode { TSWNode(node: wrappedNode.xy) }
    @objc public var xyz: TSWNode { TSWNode(node: wrappedNode.xyz) }
    @objc public var rgb: TSWNode { TSWNode(node: wrappedNode.rgb) }
    @objc public var rgba: TSWNode { TSWNode(node: wrappedNode.rgba) }
    @objc public var st: TSWNode { TSWNode(node: wrappedNode.st) }
}

// MARK: - Builder

@objc(TSWNodeBuilder)
@MainActor
public final class TSWNodeBuilder: NSObject {
    let builder: NodeBuilder
    init(builder: NodeBuilder) {
        self.builder = builder
        super.init()
    }
    @objc public override init() {
        builder = NodeBuilder()
        super.init()
    }
    @objc(initWithMaterial:geometry:)
    public init(material: TSWMaterial?, geometry: TSWGeometry?) {
        builder = NodeBuilder(material: material?.material, geometry: geometry?.geometry)
        super.init()
    }
    @objc public var material: TSWMaterial? {
        get { builder.material.map { TSWMaterial(material: $0) } }
        set { builder.material = newValue?.material }
    }
    @objc public var geometry: TSWGeometry? {
        get { builder.geometry.map(TSWGeometry.init(geometry:)) }
        set { builder.geometry = newValue?.geometry }
    }
    @objc public var shaderStage: String { builder.shaderStage.rawValue }
    @objc public var buildStage: String {
        get { builder.buildStage.rawValue }
        set { builder.buildStage = NodeBuildStage(rawValue: newValue) ?? .generate }
    }
    @objc public var errors: [TSWNodeError] { builder.errors.map(TSWNodeError.init(error:)) }
    @objc public func mslType(_ type: String) -> String? { builder.mslType(type) }
    @objc public func getTypeLength(_ type: String) -> Int { builder.getTypeLength(type) }
    @objc public func isVector(_ type: String) -> Bool { builder.isVector(type) }
    @objc public func isMatrix(_ type: String) -> Bool { builder.isMatrix(type) }
    @objc public func isScalar(_ type: String) -> Bool { builder.isScalar(type) }
    @objc public func getComponentType(_ type: String) -> String { builder.getComponentType(type) }
    @objc public func getVectorType(_ type: String) -> String { builder.getVectorType(type) }
    @objc(changeComponentType:componentType:) public func changeComponentType(
        _ type: String,
        _ componentType: String,
    ) -> String {
        builder.changeComponentType(type, componentType)
    }
    @objc public func getElementType(_ type: String) -> String { builder.getElementType(type) }
    @objc(formatSnippet:from:to:) public func format(_ snippet: String, from: String, to: String?) -> String {
        builder.format(snippet, from: from, to: to)
    }
    @objc public func floatLiteral(_ value: CGFloat) -> String { builder.floatLiteral(value) }
    @objc public func generateConst(_ type: String) -> String { builder.generateConst(type) }
    @objc(generateConstType:value:) public func generateConst(_ type: String, value: Any?) -> String {
        builder.generateConst(type, value)
    }
    @objc(recordError:) public func recordError(_ message: String) { builder.recordError(message) }
    @objc(addLine:) public func addLine(_ code: String) { builder.addLine(code) }
    @objc public var codeLines: [String] { builder.codeLines }
    @objc(hasGeometryAttribute:) public func hasGeometryAttribute(_ name: String) -> Bool {
        builder.hasGeometryAttribute(name)
    }
    @objc public var hasColorAttribute: Bool { builder.hasColorAttribute }
    @objc(builtinUniformName:type:) public func builtinUniform(_ name: String, type: String) -> String {
        builder.builtinUniform(name, type: type)
    }
    @objc(registerUniform:) public func registerUniform(_ node: TSWUniformNode) -> String {
        builder.registerUniform(node.uniformNode)
    }
    @objc(attributeSnippetName:type:) public func attributeSnippet(_ name: String, type: String) -> String {
        builder.attributeSnippet(name, type: type)
    }
    @objc public func sanitizeIdentifier(_ name: String) -> String { builder.sanitizeIdentifier(name) }
    @objc(propertyName:type:) public func propertyName(_ name: String, type: String) -> String {
        builder.propertyName(name, type: type)
    }
    @objc(buildNode:outputType:) public func build(_ node: TSWNode, _ outputType: String?) -> String {
        builder.build(node.wrappedNode, outputType)
    }
    @discardableResult
    @objc public func build() -> TSWNodeShaderProgram? {
        builder.build().map(TSWNodeShaderProgram.init(value:))
    }

    @objc public var scene: TSWObject3D? {
        get { builder.scene.map(TSWObject3D.init(object:)) }
        set { builder.scene = newValue?.object }
    }
    @objc public var camera: TSWObject3D? {
        get { builder.camera.map(TSWObject3D.init(object:)) }
        set { builder.camera = newValue?.object }
    }
    @objc public var fogNode: TSWNode? {
        get { builder.fogNode.map(TSWNode.init(node:)) }
        set { builder.fogNode = newValue?.wrappedNode }
    }
    @objc public var environmentNode: TSWNode? {
        get { builder.environmentNode.map(TSWNode.init(node:)) }
        set { builder.environmentNode = newValue?.wrappedNode }
    }
    @objc public var lightsNode: TSWNode? {
        get { builder.lightsNode.map(TSWNode.init(node:)) }
        set { builder.lightsNode = newValue?.wrappedNode }
    }
    @objc public var context: TSWWebGLNodeBuilderContext {
        get { TSWWebGLNodeBuilderContext(value: builder.context) }
        set { builder.context = newValue.value }
    }
    @objc public var uniforms: TSWWebGLNodeBuilderUniforms {
        get { TSWWebGLNodeBuilderUniforms(value: builder.uniforms) }
        set { builder.uniforms = newValue.value }
    }
    @objc public var uniformGroups: [String: TSWWebGLNodeBuilderUniformGroup] {
        get { builder.uniformGroups.mapValues(TSWWebGLNodeBuilderUniformGroup.init(value:)) }
        set { builder.uniformGroups = newValue.mapValues(\.value) }
    }
    @objc public var updateNodes: [TSWNode] {
        get { builder.updateNodes.map(TSWNode.init(node:)) }
        set { builder.updateNodes = newValue.map(\.wrappedNode) }
    }
    @objc public var updateBeforeNodes: [TSWNode] {
        get { builder.updateBeforeNodes.map(TSWNode.init(node:)) }
        set { builder.updateBeforeNodes = newValue.map(\.wrappedNode) }
    }
    @objc public var bufferAttributes: [TSWWebGLNodeBufferAttribute] {
        get { builder.bufferAttributes.map(TSWWebGLNodeBufferAttribute.init(value:)) }
        set { builder.bufferAttributes = newValue.map(\.value) }
    }
    @objc public var program: TSWNodeShaderProgram? {
        builder.program.map(TSWNodeShaderProgram.init(value:))
    }
    @objc public var programWrapper: TSWWebGLNodeProgram? {
        builder.programWrapper.map(TSWWebGLNodeProgram.init(value:))
    }
    @objc public var outputNode: TSWNode? {
        get { builder.outputNode.map(TSWNode.init(node:)) }
        set { builder.outputNode = newValue?.wrappedNode }
    }
    @objc public var metalSource: String {
        get { builder.metalSource }
        set { builder.metalSource = newValue }
    }
    @objc public var vertexShader: String {
        get { builder.vertexShader }
        set { builder.vertexShader = newValue }
    }
    @objc public var fragmentShader: String {
        get { builder.fragmentShader }
        set { builder.fragmentShader = newValue }
    }
    @objc(addNode:) public func addNode(_ node: TSWNode) {
        builder.addNode(node.wrappedNode)
    }
    @objc(registerBufferAttribute:) public func registerBufferAttribute(_ node: TSWBufferAttributeNode) {
        builder.registerBufferAttribute(node.bufferAttributeNode)
    }
    @objc(getUniformBufferName:shaderStage:)
    public func getUniformBufferName(_ uniform: TSWWebGLNodeBuilderUniform, _ shaderStage: String) -> String {
        builder.getUniformBufferName(uniform.value, NodeShaderStage(rawValue: shaderStage) ?? .vertex)
    }
}

// MARK: - Materials

@objc(TSWNodeMaterial)
@MainActor
public class TSWNodeMaterial: TSWMaterial {
    var nodeMaterial: NodeMaterial { material as! NodeMaterial }

    public override init() {
        super.init(material: NodeMaterial())
    }

    init(nodeMaterial: NodeMaterial) {
        super.init(material: nodeMaterial)
    }

    @objc(initWithColorNode:opacityNode:)
    public convenience init(colorNode: TSWNode?, opacityNode: TSWNode?) {
        self.init(nodeMaterial: NodeMaterial(colorNode: colorNode?.wrappedNode, opacityNode: opacityNode?.wrappedNode))
    }

    @objc public var isNodeMaterial: Bool { nodeMaterial.isNodeMaterial }
    @objc public var fogEnabled: Bool {
        get { nodeMaterial.fog }
        set { nodeMaterial.fog = newValue }
    }
    @objc public var lights: Bool {
        get { nodeMaterial.lights }
        set { nodeMaterial.lights = newValue }
    }
    @objc public var colorNode: TSWNode? {
        get { nodeMaterial.colorNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.colorNode = newValue?.wrappedNode }
    }
    @objc public var opacityNode: TSWNode? {
        get { nodeMaterial.opacityNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.opacityNode = newValue?.wrappedNode }
    }
    @objc public var normalNode: TSWNode? {
        get { nodeMaterial.normalNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.normalNode = newValue?.wrappedNode }
    }
    @objc public var positionNode: TSWNode? {
        get { nodeMaterial.positionNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.positionNode = newValue?.wrappedNode }
    }
    @objc public var fragmentNode: TSWNode? {
        get { nodeMaterial.fragmentNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.fragmentNode = newValue?.wrappedNode }
    }
    @objc public var vertexNode: TSWNode? {
        get { nodeMaterial.vertexNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.vertexNode = newValue?.wrappedNode }
    }
    @objc public var contextNode: TSWContextNode? {
        get { nodeMaterial.contextNode.map(TSWContextNode.init(contextNode:)) }
        set { nodeMaterial.contextNode = newValue?.contextNode }
    }
    @objc public var alphaTestNode: TSWNode? {
        get { nodeMaterial.alphaTestNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.alphaTestNode = newValue?.wrappedNode }
    }
    @objc public var maskNode: TSWNode? {
        get { nodeMaterial.maskNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.maskNode = newValue?.wrappedNode }
    }
    @objc public var aoNode: TSWNode? {
        get { nodeMaterial.aoNode.map(TSWNode.init(node:)) }
        set { nodeMaterial.aoNode = newValue?.wrappedNode }
    }
    @objc public var color: TSWColor {
        get { TSWColor(value: nodeMaterial.color) }
        set { nodeMaterial.color = newValue.value }
    }
    @objc public var map: TSWTexture? {
        get { nodeMaterial.map.map(TSWTexture.init(texture:)) }
        set { nodeMaterial.map = newValue?.texture }
    }
    @objc public var latestBuilder: TSWNodeBuilder? {
        get { nodeMaterial.latestBuilder.map(TSWNodeBuilder.init(builder:)) }
        set { nodeMaterial.latestBuilder = newValue?.builder }
    }
    @objc public func customProgramCacheKey() -> String {
        nodeMaterial.customProgramCacheKey()
    }
    @objc(buildShaderProgramAndReturnError:)
    public func buildShaderProgram() throws -> TSWNodeShaderProgram {
        TSWNodeShaderProgram(value: try nodeMaterial.buildShaderProgram())
    }
    @objc(buildShaderProgramWithGeometry:error:)
    public func buildShaderProgram(geometry: TSWGeometry) throws -> TSWNodeShaderProgram {
        TSWNodeShaderProgram(value: try nodeMaterial.buildShaderProgram(geometry: geometry.geometry))
    }
}

@objc(TSWMeshBasicNodeMaterial)
@MainActor
public final class TSWMeshBasicNodeMaterial: TSWNodeMaterial {
    public override init() {
        super.init(nodeMaterial: MeshBasicNodeMaterial())
    }
    @objc(initWithColorNode:opacityNode:)
    public init(colorNode: TSWNode?, opacityNode: TSWNode?) {
        let material = MeshBasicNodeMaterial()
        material.colorNode = colorNode?.wrappedNode
        material.opacityNode = opacityNode?.wrappedNode
        super.init(nodeMaterial: material)
    }
}

// MARK: - TSL

@objc(TSWTSL)
@MainActor
public final class TSWTSL: NSObject {
    @objc(pi) public static var PI: TSWConstNode { TSWConstNode(constNode: TSL.PI) }
    @objc(twoPi) public static var TWO_PI: TSWConstNode { TSWConstNode(constNode: TSL.TWO_PI) }
    @objc(halfPi) public static var HALF_PI: TSWConstNode { TSWConstNode(constNode: TSL.HALF_PI) }
    @objc(epsilon) public static var EPSILON: TSWConstNode { TSWConstNode(constNode: TSL.EPSILON) }
    @objc(infinity) public static var INFINITY: TSWConstNode { TSWConstNode(constNode: TSL.INFINITY) }
}
