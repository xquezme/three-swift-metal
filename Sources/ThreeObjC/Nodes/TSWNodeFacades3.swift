import CoreGraphics
import Foundation
import ThreeSwift

// MARK: - Renderer protocol and adapter

@objc(TSWWebGLNodesRenderer)
@MainActor
public final class TSWWebGLNodesRenderer: NSObject {
    let value: any WebGLNodesRenderer

    init(value: any WebGLNodesRenderer) {
        self.value = value
        super.init()
    }

    @objc public override init() {
        value = WebGLNodeRendererAdapter(rendererObject: nil)
        super.init()
    }

    @objc(initWithRendererAdapter:)
    public convenience init(rendererAdapter: TSWWebGLNodeRendererAdapter) {
        self.init(value: rendererAdapter.value)
    }

    @objc public var toneMappingKey: String { value.toneMappingKey }
    @objc public var outputColorSpaceKey: String { value.outputColorSpaceKey }
    @objc public var toneMappingExposure: CGFloat { value.toneMappingExposure }
    @objc public var supportsTextureCompare: Bool { value.supportsTextureCompare }
    @objc public var shadowMapEnabled: Bool { value.shadowMapEnabled }
    @objc public var cacheKey: String { value.cacheKey }
    @objc(beginRender:) public func beginRender(_ scene: TSWObject3D?) { value.beginRender(scene?.object) }
    @objc(finishRender:) public func finishRender(_ scene: TSWObject3D?) { value.finishRender(scene?.object) }
    @objc public func advanceRenderFrame() { value.advanceRenderFrame() }
}

@objc(TSWWebGLNodeRendererAdapter)
@MainActor
public final class TSWWebGLNodeRendererAdapter: NSObject {
    let value: WebGLNodeRendererAdapter

    init(value: WebGLNodeRendererAdapter) {
        self.value = value
        super.init()
    }

    @objc public override init() {
        value = WebGLNodeRendererAdapter(rendererObject: nil)
        super.init()
    }

    @objc(initWithRendererObject:)
    public convenience init(rendererObject: AnyObject?) {
        self.init(
            rendererObject: rendererObject,
            toneMappingKey: nil,
            outputColorSpaceKey: nil,
            toneMappingExposure: nil,
            shadowMapEnabled: nil,
        )
    }

    @objc(initWithRendererObject:toneMappingKey:outputColorSpaceKey:toneMappingExposure:shadowMapEnabled:)
    public init(
        rendererObject: AnyObject?,
        toneMappingKey: String?,
        outputColorSpaceKey: String?,
        toneMappingExposure: NSNumber?,
        shadowMapEnabled: NSNumber?,
    ) {
        value = WebGLNodeRendererAdapter(
            rendererObject: rendererObject,
            toneMappingKey: toneMappingKey,
            outputColorSpaceKey: outputColorSpaceKey,
            toneMappingExposure: toneMappingExposure.map { CGFloat($0.doubleValue) },
            shadowMapEnabled: shadowMapEnabled?.boolValue,
        )
        super.init()
    }

    @objc public var rendererObject: AnyObject? { value.rendererObject }
    @objc public var renderFrame: Int { value.renderFrame }
    @objc public var toneMappingKey: String { value.toneMappingKey }
    @objc public var outputColorSpaceKey: String { value.outputColorSpaceKey }
    @objc public var toneMappingExposure: CGFloat { value.toneMappingExposure }
    @objc public var supportsTextureCompare: Bool { value.supportsTextureCompare }
    @objc public var shadowMapEnabled: Bool { value.shadowMapEnabled }
    @objc public var cacheKey: String { value.cacheKey }
    @objc(beginRender:) public func beginRender(_ scene: TSWObject3D?) { value.beginRender(scene?.object) }
    @objc(finishRender:) public func finishRender(_ scene: TSWObject3D?) { value.finishRender(scene?.object) }
    @objc public func advanceRenderFrame() { value.advanceRenderFrame() }
    @objc public var nodesRenderer: TSWWebGLNodesRenderer { TSWWebGLNodesRenderer(value: value) }
}

// MARK: - Builder support types

@objc(TSWWebGLNodeBuilderContext)
@MainActor
public final class TSWWebGLNodeBuilderContext: NSObject {
    let value: WebGLNodeBuilderContext

    init(value: WebGLNodeBuilderContext) {
        self.value = value
        super.init()
    }

    @objc public override init() {
        value = WebGLNodeBuilderContext()
        super.init()
    }

    @objc public var getOutput: ((TSWNode) -> TSWNode)? {
        get {
            guard let callback = value.getOutput else { return nil }
            return { node in TSWNode(node: callback(node.wrappedNode)) }
        }
        set {
            guard let newValue else {
                value.getOutput = nil
                return
            }
            value.getOutput = { node in newValue(TSWNode(node: node)).wrappedNode }
        }
    }

    @objc public var hasOutputCallback: Bool { value.getOutput != nil }

    @objc(setOutputCallback:)
    public func setOutputCallback(_ callback: ((TSWNode) -> TSWNode)?) {
        if let callback {
            value.getOutput = { node in callback(TSWNode(node: node)).wrappedNode }
        } else {
            value.getOutput = nil
        }
    }

    @objc(resolveOutput:) public func resolveOutput(_ node: TSWNode) -> TSWNode {
        TSWNode(node: value.resolveOutput(node.wrappedNode))
    }
}

@objc(TSWWebGLNodeBuilderUniform)
@MainActor
public final class TSWWebGLNodeBuilderUniform: NSObject {
    let value: WebGLNodeBuilderUniform

    init(value: WebGLNodeBuilderUniform) {
        self.value = value
        super.init()
    }

    @objc(initWithName:type:stage:node:uniformNode:)
    public init(
        name: String,
        type: String,
        stage: String,
        node: TSWNodeUniform?,
        uniformNode: TSWUniformNode?,
    ) {
        value = WebGLNodeBuilderUniform(
            name: name,
            type: type,
            stage: NodeShaderStage(rawValue: stage) ?? .vertex,
            node: node?.uniform,
            uniformNode: uniformNode?.uniformNode,
        )
        super.init()
    }

    @objc public var name: String { value.name }
    @objc public var type: String { value.type }
    @objc public var stage: String { value.stage.rawValue }
    @objc public var node: TSWNodeUniform? { value.node.map(TSWNodeUniform.init(value:)) }
    @objc public var uniformNode: TSWUniformNode? {
        value.uniformNode.map(TSWUniformNode.init(uniformNode:))
    }
    @objc public var nodeUniform: TSWNodeUniform? { value.nodeUniform.map(TSWNodeUniform.init(value:)) }
}

@objc(TSWWebGLNodeBuilderUniforms)
@MainActor
public final class TSWWebGLNodeBuilderUniforms: NSObject {
    var value: WebGLNodeBuilderUniforms

    init(value: WebGLNodeBuilderUniforms) {
        self.value = value
        super.init()
    }

    @objc public override init() {
        value = WebGLNodeBuilderUniforms()
        super.init()
    }

    @objc public var vertex: [TSWWebGLNodeBuilderUniform] {
        get { value.vertex.map(TSWWebGLNodeBuilderUniform.init(value:)) }
        set { value.vertex = newValue.map(\.value) }
    }
    @objc public var fragment: [TSWWebGLNodeBuilderUniform] {
        get { value.fragment.map(TSWWebGLNodeBuilderUniform.init(value:)) }
        set { value.fragment = newValue.map(\.value) }
    }
    @objc public var all: [TSWWebGLNodeBuilderUniform] {
        value.all.map(TSWWebGLNodeBuilderUniform.init(value:))
    }
    @objc(uniformsForStage:)
    public func uniformsForStage(_ stage: String) -> [TSWWebGLNodeBuilderUniform] {
        let parsed = NodeShaderStage(rawValue: stage) ?? .vertex
        return value[parsed].map(TSWWebGLNodeBuilderUniform.init(value:))
    }
}

@objc(TSWWebGLNodeBuilderUniformGroup)
@MainActor
public final class TSWWebGLNodeBuilderUniformGroup: NSObject {
    let value: WebGLNodeBuilderUniformGroup

    init(value: WebGLNodeBuilderUniformGroup) {
        self.value = value
        super.init()
    }

    @objc(initWithName:uniforms:)
    public init(name: String, uniforms: [TSWWebGLNodeBuilderUniform]) {
        value = WebGLNodeBuilderUniformGroup(name: name, uniforms: uniforms.map(\.value))
        super.init()
    }

    @objc public var name: String { value.name }
    @objc public var uniforms: [TSWWebGLNodeBuilderUniform] {
        get { value.uniforms.map(TSWWebGLNodeBuilderUniform.init(value:)) }
        set { value.uniforms = newValue.map(\.value) }
    }
}

@objc(TSWWebGLNodeBufferAttribute)
@MainActor
public final class TSWWebGLNodeBufferAttribute: NSObject {
    let value: WebGLNodeBufferAttribute

    init(value: WebGLNodeBufferAttribute) {
        self.value = value
        super.init()
    }

    @objc(initWithName:node:attribute:)
    public init(name: String, node: TSWNode?, attribute: TSWBufferAttribute?) {
        value = WebGLNodeBufferAttribute(name: name, node: node?.wrappedNode, attribute: attribute?.attribute)
        super.init()
    }

    @objc public var name: String { value.name }
    @objc public var node: TSWNode? { value.node.map(TSWNode.init(node:)) }
    @objc public var attribute: TSWBufferAttribute? {
        (value.attribute as? BufferAttribute).map(TSWBufferAttribute.init(attribute:))
    }
}

@objc(TSWNodeUniformsGroup)
@MainActor
public final class TSWNodeUniformsGroup: NSObject {
    let value: UniformsGroup

    init(value: UniformsGroup) {
        self.value = value
        super.init()
    }

    @objc public override init() {
        value = UniformsGroup()
        super.init()
    }

    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var uniformCount: Int { value.uniforms.count }
    @objc public func dispose() { value.dispose() }
}

// MARK: - Native node wrappers

@objc(TSWWebGLNodeShadowNode)
@MainActor
public final class TSWWebGLNodeShadowNode: TSWNode {
    var shadowNode: WebGLNodeShadowNode { wrappedNode as! WebGLNodeShadowNode }

    init(shadowNode: WebGLNodeShadowNode) {
        super.init(node: shadowNode)
    }

    @objc(initWithLight:)
    public init(light: TSWObject3D?) {
        super.init(node: WebGLNodeShadowNode(light: light?.object))
    }

    @objc public override init() {
        super.init(node: WebGLNodeShadowNode())
    }

    @objc public var isShadowNode: Bool { shadowNode.isShadowNode }
    @objc public var shadowMap: TSWRenderTarget? {
        get { shadowNode.shadowMap.map(TSWRenderTarget.init(value:)) }
        set { shadowNode.shadowMap = newValue?.value }
    }
    @objc public var depthTexture: TSWRenderTargetTexture? {
        get { shadowNode.depthTexture.map(TSWRenderTargetTexture.init(value:)) }
        set { shadowNode.depthTexture = newValue?.value }
    }
    @objc public var bias: CGFloat {
        get { shadowNode.bias }
        set { shadowNode.bias = newValue }
    }
    @objc public var normalBias: CGFloat {
        get { shadowNode.normalBias }
        set { shadowNode.normalBias = newValue }
    }
    @objc public var radius: CGFloat {
        get { shadowNode.radius }
        set { shadowNode.radius = newValue }
    }
    @objc public var intensity: CGFloat {
        get { shadowNode.intensity }
        set { shadowNode.intensity = newValue }
    }
    @objc public var isRendererManaged: Bool { shadowNode.isRendererManaged }
    @objc public var light: TSWObject3D? {
        get { shadowNode.light.map(TSWObject3D.init(object:)) }
        set { shadowNode.light = newValue?.object }
    }
    @objc(setupRenderTargetWithShadowMap:depthTexture:)
    public func setupRenderTarget(shadowMap: TSWRenderTarget?, depthTexture: TSWRenderTargetTexture?) {
        _ = shadowNode.setupRenderTarget(shadowMap: shadowMap?.value, depthTexture: depthTexture?.value)
    }
    @objc(setupRenderTargetWithShadow:)
    public func setupRenderTarget(shadow: AnyObject) {
        _ = shadowNode.setupRenderTarget(shadow: shadow)
    }
    @objc public func makeRendererManaged() { shadowNode.makeRendererManaged() }
}

@objc(TSWWebGLNodePMREMNode)
@MainActor
public final class TSWWebGLNodePMREMNode: TSWNode {
    var pmremNode: WebGLNodePMREMNode { wrappedNode as! WebGLNodePMREMNode }

    init(pmremNode: WebGLNodePMREMNode) {
        super.init(node: pmremNode)
    }

    @objc(initWithTexture:environmentTexture:)
    public init(texture: TSWTexture, environmentTexture: TSWTexture?) {
        super.init(node: WebGLNodePMREMNode(texture: texture.texture, environmentTexture: environmentTexture?.texture))
    }

    @objc(initWithTexture:)
    public convenience init(texture: TSWTexture) {
        self.init(texture: texture, environmentTexture: nil)
    }

    @objc public var texture: TSWTexture { TSWTexture(texture: pmremNode.texture) }
    @objc public var environmentTexture: TSWTexture? {
        get { pmremNode.environmentTexture.map(TSWTexture.init(texture:)) }
        set { pmremNode.environmentTexture = newValue?.texture }
    }
    @objc public var usesRendererPMREM: Bool { pmremNode.usesRendererPMREM }
    @discardableResult
    @objc public func connectRendererGeneratorIfNeeded() -> Bool {
        pmremNode.connectRendererGeneratorIfNeeded()
    }
}

@objc(TSWWebGLNodeFogNode)
@MainActor
public final class TSWWebGLNodeFogNode: TSWNode {
    @objc public static let linear = WebGLNodeFogNode.Kind.linear.rawValue
    @objc public static let exp2 = WebGLNodeFogNode.Kind.exp2.rawValue

    var fogNode: WebGLNodeFogNode { wrappedNode as! WebGLNodeFogNode }

    init(fogNode: WebGLNodeFogNode) {
        super.init(node: fogNode)
    }

    @objc(initWithKind:color:near:far:density:)
    public init(kind: String, color: TSWColor, near: CGFloat, far: CGFloat, density: CGFloat) {
        super.init(
            node: WebGLNodeFogNode(
                kind: WebGLNodeFogNode.Kind(rawValue: kind) ?? .linear,
                color: color.value,
                near: near,
                far: far,
                density: density,
            )
        )
    }

    @objc public var kind: String { fogNode.kind.rawValue }
    @objc public var colorUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.colorUniform) }
    @objc public var nearUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.nearUniform) }
    @objc public var farUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.farUniform) }
    @objc public var densityUniform: TSWUniformNode { TSWUniformNode(uniformNode: fogNode.densityUniform) }
    @objc public var color: TSWColor { TSWColor(value: fogNode.color) }
    @objc public var near: CGFloat { fogNode.near }
    @objc public var far: CGFloat { fogNode.far }
    @objc public var density: CGFloat { fogNode.density }
    @objc(setValuesWithColor:near:far:density:)
    public func setValues(color: TSWColor, near: CGFloat, far: CGFloat, density: CGFloat) {
        fogNode.setValues(color: color.value, near: near, far: far, density: density)
    }
    @objc(applyToSnippet:builder:)
    public func apply(to baseSnippet: String, builder: TSWNodeBuilder) -> String {
        fogNode.apply(to: baseSnippet, builder: builder.builder)
    }
}

@objc(TSWWebGLNodeEnvironmentNode)
@MainActor
public final class TSWWebGLNodeEnvironmentNode: TSWNode {
    var environmentNode: WebGLNodeEnvironmentNode { wrappedNode as! WebGLNodeEnvironmentNode }

    init(environmentNode: WebGLNodeEnvironmentNode) {
        super.init(node: environmentNode)
    }

    @objc(initWithTexture:intensity:)
    public init(texture: TSWTexture, intensity: CGFloat) {
        super.init(node: WebGLNodeEnvironmentNode(texture: texture.texture, intensity: intensity))
    }

    @objc(initWithTexture:)
    public convenience init(texture: TSWTexture) {
        self.init(texture: texture, intensity: 1)
    }

    @objc public var texture: TSWTexture { TSWTexture(texture: environmentNode.texture) }
    @objc public var textureNode: TSWTextureNode { TSWTextureNode(textureNode: environmentNode.textureNode) }
    @objc public var isCube: Bool { environmentNode.isCube }
    @objc public var intensityUniform: TSWUniformNode {
        TSWUniformNode(uniformNode: environmentNode.intensityUniform)
    }
    @objc public var intensity: CGFloat { environmentNode.intensity }
    @objc public func setIntensity(_ value: CGFloat) { environmentNode.setIntensity(value) }
}

@objc(TSWWebGLNodeLightInfo)
@MainActor
public final class TSWWebGLNodeLightInfo: NSObject {
    let value: WebGLNodeLightInfo

    init(value: WebGLNodeLightInfo) {
        self.value = value
        super.init()
    }

    @objc(initWithObject:)
    public init?(object: TSWObject3D) {
        guard let value = WebGLNodeLightInfo(object: object.object) else { return nil }
        self.value = value
        super.init()
    }

    @objc public var kind: String { value.kind.rawValue }
    @objc public var object: TSWObject3D { TSWObject3D(object: value.object) }
    @objc public var uuid: String { value.uuid }
    @objc public var color: TSWColor {
        get { TSWColor(value: value.color) }
        set { value.color = newValue.value }
    }
    @objc public var groundColor: TSWColor {
        get { TSWColor(value: value.groundColor) }
        set { value.groundColor = newValue.value }
    }
    @objc public var intensity: CGFloat {
        get { value.intensity }
        set { value.intensity = newValue }
    }
    @objc public var position: TSWVector3 {
        get { TSWVector3(value: value.position) }
        set { value.position = newValue.value }
    }
    @objc public var direction: TSWVector3 {
        get { TSWVector3(value: value.direction) }
        set { value.direction = newValue.value }
    }
    @objc public var distance: CGFloat {
        get { value.distance }
        set { value.distance = newValue }
    }
    @objc public var decay: CGFloat {
        get { value.decay }
        set { value.decay = newValue }
    }
    @objc public var angle: CGFloat {
        get { value.angle }
        set { value.angle = newValue }
    }
    @objc public var penumbra: CGFloat {
        get { value.penumbra }
        set { value.penumbra = newValue }
    }
    @objc public var castShadow: Bool {
        get { value.castShadow }
        set { value.castShadow = newValue }
    }
    @objc public var shadowNode: TSWWebGLNodeShadowNode? {
        get { value.shadowNode.map(TSWWebGLNodeShadowNode.init(shadowNode:)) }
        set { value.shadowNode = newValue?.shadowNode }
    }
    @objc public func refresh() { value.refresh() }
}

@objc(TSWWebGLNodeLightsNode)
@MainActor
public final class TSWWebGLNodeLightsNode: TSWNode {
    var lightsNode: WebGLNodeLightsNode { wrappedNode as! WebGLNodeLightsNode }

    init(lightsNode: WebGLNodeLightsNode) {
        super.init(node: lightsNode)
    }

    @objc public override init() {
        super.init(node: WebGLNodeLightsNode())
    }

    @objc public var lights: [TSWWebGLNodeLightInfo] {
        lightsNode.lights.map(TSWWebGLNodeLightInfo.init(value:))
    }
    @objc public var shadowNodes: [TSWWebGLNodeShadowNode] {
        lightsNode.shadowNodes.map(TSWWebGLNodeShadowNode.init(shadowNode:))
    }
    @objc public var ambientColorUniform: TSWUniformNode {
        TSWUniformNode(uniformNode: lightsNode.ambientColorUniform)
    }
    @objc public var uniformNodes: [TSWUniformNode] {
        lightsNode.uniformNodes.map(TSWUniformNode.init(uniformNode:))
    }
    @objc public var ambientLights: [TSWWebGLNodeLightInfo] {
        lightsNode.ambientLights.map(TSWWebGLNodeLightInfo.init(value:))
    }
    @objc public var directionalLights: [TSWWebGLNodeLightInfo] {
        lightsNode.directionalLights.map(TSWWebGLNodeLightInfo.init(value:))
    }
    @objc public var pointLights: [TSWWebGLNodeLightInfo] {
        lightsNode.pointLights.map(TSWWebGLNodeLightInfo.init(value:))
    }
    @objc public var spotLights: [TSWWebGLNodeLightInfo] {
        lightsNode.spotLights.map(TSWWebGLNodeLightInfo.init(value:))
    }
    @objc public var hemisphereLights: [TSWWebGLNodeLightInfo] {
        lightsNode.hemisphereLights.map(TSWWebGLNodeLightInfo.init(value:))
    }
    @objc(setLights:)
    public func setLights(_ lights: [TSWObject3D]) {
        lightsNode.setLights(lights.map(\.object))
    }
}

@objc(TSWWebGLNodeValueNode)
@MainActor
public final class TSWWebGLNodeValueNode: TSWNode {
    var valueNode: WebGLNodeValueNode { wrappedNode as! WebGLNodeValueNode }

    init(valueNode: WebGLNodeValueNode) {
        super.init(node: valueNode)
    }

    @objc(initWithSnippet:nodeType:)
    public init(snippet: String, nodeType: String) {
        super.init(node: WebGLNodeValueNode(snippet, nodeType: nodeType))
    }

    @objc(initWithSnippet:)
    public convenience init(snippet: String) {
        self.init(snippet: snippet, nodeType: "vec4")
    }

    @objc public var snippet: String { valueNode.snippet }
    @objc public var valueNodeType: String { valueNode.valueNodeType }
}

@objc(TSWWebGLNodeOutputNode)
@MainActor
public final class TSWWebGLNodeOutputNode: TSWNode {
    var outputNode: WebGLNodeOutputNode { wrappedNode as! WebGLNodeOutputNode }

    init(outputNode: WebGLNodeOutputNode) {
        super.init(node: outputNode)
    }

    @objc(initWithNode:toneMapping:outputColorSpace:exposure:)
    public init(node wrapped: TSWNode, toneMapping: String, outputColorSpace: String, exposure: CGFloat) {
        super.init(
            node: WebGLNodeOutputNode(
                node: wrapped.wrappedNode,
                toneMapping: toneMapping,
                outputColorSpace: outputColorSpace,
                exposure: exposure,
            )
        )
    }

    @objc(initWithNode:toneMapping:outputColorSpace:)
    public convenience init(node wrapped: TSWNode, toneMapping: String, outputColorSpace: String) {
        self.init(node: wrapped, toneMapping: toneMapping, outputColorSpace: outputColorSpace, exposure: 1)
    }

    @objc public var node: TSWNode { TSWNode(node: outputNode.node) }
    @objc public var toneMapping: String { outputNode.toneMapping }
    @objc public var outputColorSpace: String { outputNode.outputColorSpace }
    @objc public var exposure: CGFloat { outputNode.exposure }
}

@objc(TSWWebGLNodeMaterialOutputNode)
@MainActor
public final class TSWWebGLNodeMaterialOutputNode: TSWNode {
    var materialOutputNode: WebGLNodeMaterialOutputNode { wrappedNode as! WebGLNodeMaterialOutputNode }

    init(materialOutputNode: WebGLNodeMaterialOutputNode) {
        super.init(node: materialOutputNode)
    }

    @objc(initWithMaterial:originalFragmentNode:fogNode:context:)
    public init(
        material: TSWNodeMaterial,
        originalFragmentNode: TSWNode?,
        fogNode: TSWWebGLNodeFogNode?,
        context: TSWWebGLNodeBuilderContext,
    ) {
        super.init(
            node: WebGLNodeMaterialOutputNode(
                material: material.nodeMaterial,
                originalFragmentNode: originalFragmentNode?.wrappedNode,
                fogNode: fogNode?.fogNode,
                context: context.value,
            )
        )
    }

    @objc public var material: TSWNodeMaterial? {
        get { materialOutputNode.material.map(TSWNodeMaterial.init(nodeMaterial:)) }
        set { materialOutputNode.material = newValue?.nodeMaterial }
    }
    @objc public var originalFragmentNode: TSWNode? {
        materialOutputNode.originalFragmentNode.map(TSWNode.init(node:))
    }
    @objc public var fogNode: TSWWebGLNodeFogNode? {
        materialOutputNode.fogNode.map(TSWWebGLNodeFogNode.init(fogNode:))
    }
    @objc public var context: TSWWebGLNodeBuilderContext {
        TSWWebGLNodeBuilderContext(value: materialOutputNode.context)
    }
}

// MARK: - Program and parameter types

@objc(TSWWebGLNodeProgram)
@MainActor
public final class TSWWebGLNodeProgram: NSObject {
    let value: WebGLNodeProgram

    init(value: WebGLNodeProgram) {
        self.value = value
        super.init()
    }

    @objc(initWithCacheKey:program:)
    public init(cacheKey: String, program: TSWNodeShaderProgram) {
        value = WebGLNodeProgram(cacheKey: cacheKey, program: program.value)
        super.init()
    }

    @objc public var id: Int { value.id }
    @objc public var cacheKey: String { value.cacheKey }
    @objc public var program: TSWNodeShaderProgram { TSWNodeShaderProgram(value: value.program) }
    @objc public var source: String { value.source }
    @objc public var vertexFunction: String { value.vertexFunction }
    @objc public var fragmentFunction: String { value.fragmentFunction }
    @objc public var uniformNames: [String] { value.uniformNames }
    @objc public var uniformBindings: [TSWNodeUniformBinding] {
        value.uniformBindings.map(TSWNodeUniformBinding.init(value:))
    }
    @objc public var textureBindings: [TSWNodeTextureBinding] {
        value.textureBindings.map(TSWNodeTextureBinding.init(value:))
    }
}

@objc(TSWWebGLNodeShaderParameters)
@MainActor
public final class TSWWebGLNodeShaderParameters: NSObject {
    let value: WebGLNodeShaderParameters

    init(value: WebGLNodeShaderParameters) {
        self.value = value
        super.init()
    }

    @objc public override init() {
        value = WebGLNodeShaderParameters()
        super.init()
    }

    @objc public var program: TSWWebGLNodeProgram? {
        get { value.program.map(TSWWebGLNodeProgram.init(value:)) }
        set { value.program = newValue?.value }
    }
    @objc public var shaderProgram: TSWNodeShaderProgram? {
        get { value.shaderProgram.map(TSWNodeShaderProgram.init(value:)) }
        set { value.shaderProgram = newValue?.value }
    }
    @objc public var metalSource: String {
        get { value.metalSource }
        set { value.metalSource = newValue }
    }
    @objc public var vertexFunction: String {
        get { value.vertexFunction }
        set { value.vertexFunction = newValue }
    }
    @objc public var fragmentFunction: String {
        get { value.fragmentFunction }
        set { value.fragmentFunction = newValue }
    }
    @objc public var uniforms: [String: TSWNodeUniform] {
        get { value.uniforms.mapValues(TSWNodeUniform.init(value:)) }
        set { value.uniforms = newValue.mapValues(\.uniform) }
    }
    @objc public var uniformsList: [String] {
        get { value.uniformsList }
        set { value.uniformsList = newValue }
    }
    @objc public var uniformsGroups: [TSWNodeUniformsGroup] {
        get { value.uniformsGroups.map(TSWNodeUniformsGroup.init(value:)) }
        set { value.uniformsGroups = newValue.map(\.value) }
    }
    @objc public var bufferAttributes: [TSWWebGLNodeBufferAttribute] {
        get { value.bufferAttributes.map(TSWWebGLNodeBufferAttribute.init(value:)) }
        set { value.bufferAttributes = newValue.map(\.value) }
    }
    @objc public var outputNode: TSWNode? {
        get { value.outputNode.map(TSWNode.init(node:)) }
        set { value.outputNode = newValue?.wrappedNode }
    }
    @objc public var fogNode: TSWWebGLNodeFogNode? {
        get { value.fogNode.map(TSWWebGLNodeFogNode.init(fogNode:)) }
        set { value.fogNode = newValue?.fogNode }
    }
    @objc public var environmentNode: TSWWebGLNodeEnvironmentNode? {
        get { value.environmentNode.map(TSWWebGLNodeEnvironmentNode.init(environmentNode:)) }
        set { value.environmentNode = newValue?.environmentNode }
    }
    @objc public var lightsNode: TSWWebGLNodeLightsNode? {
        get { value.lightsNode.map(TSWWebGLNodeLightsNode.init(lightsNode:)) }
        set { value.lightsNode = newValue?.lightsNode }
    }
    @objc public var geometry: TSWGeometry? {
        get { value.geometry.map(TSWGeometry.init(geometry:)) }
        set { value.geometry = newValue?.geometry }
    }
}

@objc(TSWWebGLNodeMaterialProperties)
@MainActor
public final class TSWWebGLNodeMaterialProperties: NSObject {
    let value: WebGLNodeMaterialProperties

    init(value: WebGLNodeMaterialProperties) {
        self.value = value
        super.init()
    }

    @objc public override init() {
        value = WebGLNodeMaterialProperties()
        super.init()
    }

    @objc public var uniforms: [String: TSWNodeUniform] {
        get { value.uniforms.mapValues(TSWNodeUniform.init(value:)) }
        set { value.uniforms = newValue.mapValues(\.uniform) }
    }
    @objc public var uniformsList: [String] {
        get { value.uniformsList }
        set { value.uniformsList = newValue }
    }
    @objc public var uniformsGroups: [TSWNodeUniformsGroup] {
        get { value.uniformsGroups.map(TSWNodeUniformsGroup.init(value:)) }
        set { value.uniformsGroups = newValue.map(\.value) }
    }
    @objc public var currentProgram: Any? {
        get { value.currentProgram }
        set { value.currentProgram = newValue as? AnyHashable }
    }
    @objc public var currentProgramKey: String? {
        value.currentProgram.map { String(describing: $0) }
    }
    @objc public var program: TSWWebGLNodeProgram? {
        get { value.program.map(TSWWebGLNodeProgram.init(value:)) }
        set { value.program = newValue?.value }
    }
    @objc public var shaderProgram: TSWNodeShaderProgram? {
        get { value.shaderProgram.map(TSWNodeShaderProgram.init(value:)) }
        set { value.shaderProgram = newValue?.value }
    }
    @objc public var builder: TSWNodeBuilder? {
        get { value.builder.map(TSWNodeBuilder.init(builder:)) }
        set { value.builder = newValue?.builder }
    }
    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }
}

@objc(TSWWebGLNodeCachedProgram)
@MainActor
public final class TSWWebGLNodeCachedProgram: NSObject {
    let value: WebGLNodeCachedProgram

    init(value: WebGLNodeCachedProgram) {
        self.value = value
        super.init()
    }

    @objc(
        initWithProgramKey:
        builder:
        program:
        uniformsGroups:
        uniforms:
        uniformsList:
        updateNodes:
        outputNode:
        fogNode:
        environmentNode:
        lightsNode:
    )
    public init(
        programKey: String,
        builder: TSWNodeBuilder,
        program: TSWWebGLNodeProgram?,
        uniformsGroups: [TSWNodeUniformsGroup],
        uniforms: [String: TSWNodeUniform],
        uniformsList: [String],
        updateNodes: [TSWNode],
        outputNode: TSWNode?,
        fogNode: TSWWebGLNodeFogNode?,
        environmentNode: TSWWebGLNodeEnvironmentNode?,
        lightsNode: TSWWebGLNodeLightsNode?,
    ) {
        value = WebGLNodeCachedProgram(
            programKey: AnyHashable(programKey),
            builder: builder.builder,
            program: program?.value,
            uniformsGroups: uniformsGroups.map(\.value),
            uniforms: uniforms.mapValues(\.uniform),
            uniformsList: uniformsList,
            updateNodes: updateNodes.map(\.wrappedNode),
            outputNode: outputNode?.wrappedNode,
            fogNode: fogNode?.fogNode,
            environmentNode: environmentNode?.environmentNode,
            lightsNode: lightsNode?.lightsNode,
        )
        super.init()
    }

    @objc public var programKey: String { String(describing: value.programKey) }
    @objc public var builder: TSWNodeBuilder { TSWNodeBuilder(builder: value.builder) }
    @objc public var program: TSWWebGLNodeProgram? { value.program.map(TSWWebGLNodeProgram.init(value:)) }
    @objc public var uniformsGroups: [TSWNodeUniformsGroup] {
        value.uniformsGroups.map(TSWNodeUniformsGroup.init(value:))
    }
    @objc public var uniforms: [String: TSWNodeUniform] {
        get { value.uniforms.mapValues(TSWNodeUniform.init(value:)) }
        set { value.uniforms = newValue.mapValues(\.uniform) }
    }
    @objc public var uniformsList: [String] {
        get { value.uniformsList }
        set { value.uniformsList = newValue }
    }
    @objc public var updateNodes: [TSWNode] { value.updateNodes.map(TSWNode.init(node:)) }
    @objc public var outputNode: TSWNode? { value.outputNode.map(TSWNode.init(node:)) }
    @objc public var fogNode: TSWWebGLNodeFogNode? {
        value.fogNode.map(TSWWebGLNodeFogNode.init(fogNode:))
    }
    @objc public var environmentNode: TSWWebGLNodeEnvironmentNode? {
        value.environmentNode.map(TSWWebGLNodeEnvironmentNode.init(environmentNode:))
    }
    @objc public var lightsNode: TSWWebGLNodeLightsNode? {
        value.lightsNode.map(TSWWebGLNodeLightsNode.init(lightsNode:))
    }
}

@objc(TSWWebGLNodeRenderFrame)
@MainActor
public final class TSWWebGLNodeRenderFrame: NSObject {
    let value: WebGLNodeRenderFrame

    init(value: WebGLNodeRenderFrame) {
        self.value = value
        super.init()
    }

    @objc(initWithSceneContext:camera:)
    public init(sceneContext: TSWWebGLNodeSceneContext, camera: TSWObject3D) {
        value = WebGLNodeRenderFrame(sceneContext: sceneContext.value, camera: camera.object)
        super.init()
    }

    @objc public var sceneContext: TSWWebGLNodeSceneContext {
        TSWWebGLNodeSceneContext(value: value.sceneContext)
    }
    @objc public var camera: TSWObject3D { TSWObject3D(object: value.camera) }
}

@objc(TSWWebGLNodeSceneContext)
@MainActor
public final class TSWWebGLNodeSceneContext: NSObject {
    let value: WebGLNodeSceneContext

    init(value: WebGLNodeSceneContext) {
        self.value = value
        super.init()
    }

    @objc(initWithScene:renderer:)
    public init(scene: TSWObject3D, renderer: TSWWebGLNodesRenderer?) {
        value = WebGLNodeSceneContext(scene: scene.object, renderer: renderer?.value)
        super.init()
    }

    @objc(initWithScene:)
    public convenience init(scene: TSWObject3D) {
        self.init(scene: scene, renderer: nil)
    }

    @objc public var scene: TSWObject3D { TSWObject3D(object: value.scene) }
    @objc public var renderer: TSWWebGLNodesRenderer? {
        get { value.renderer.map(TSWWebGLNodesRenderer.init(value:)) }
        set { value.renderer = newValue?.value }
    }
    @objc public var lightsNode: TSWWebGLNodeLightsNode {
        TSWWebGLNodeLightsNode(lightsNode: value.lightsNode)
    }
    @objc public var fogNode: TSWWebGLNodeFogNode? {
        get { value.fogNode.map(TSWWebGLNodeFogNode.init(fogNode:)) }
        set { value.fogNode = newValue?.fogNode }
    }
    @objc public var environmentNode: TSWWebGLNodeEnvironmentNode? {
        get { value.environmentNode.map(TSWWebGLNodeEnvironmentNode.init(environmentNode:)) }
        set { value.environmentNode = newValue?.environmentNode }
    }
    @objc public var prevFog: Any? {
        get { value.prevFog }
        set { value.prevFog = newValue as AnyObject? }
    }
    @objc public var prevEnvironment: TSWTexture? {
        get { value.prevEnvironment.map(TSWTexture.init(texture:)) }
        set { value.prevEnvironment = newValue?.texture }
    }
    @objc public func getCacheKey() -> Int { value.getCacheKey() }
    @objc public func update() { value.update() }
    @objc public func getFogNode() -> TSWWebGLNodeFogNode? {
        value.getFogNode().map(TSWWebGLNodeFogNode.init(fogNode:))
    }
    @objc public func getEnvironmentNode() -> TSWWebGLNodeEnvironmentNode? {
        value.getEnvironmentNode().map(TSWWebGLNodeEnvironmentNode.init(environmentNode:))
    }
    @objc public func refreshLightsFromScene() { value.refreshLightsFromScene() }
}

@objc(TSWWebGLNodesHandler)
@MainActor
public final class TSWWebGLNodesHandler: NSObject {
    let value: WebGLNodesHandler

    @objc public override init() {
        value = WebGLNodesHandler()
        super.init()
    }

    init(value: WebGLNodesHandler) {
        self.value = value
        super.init()
    }

    @objc public var nodeFrame: TSWNodeFrame { TSWNodeFrame(value: value.nodeFrame) }
    @objc public var renderer: TSWWebGLNodesRenderer? {
        value.renderer.map(TSWWebGLNodesRenderer.init(value:))
    }
    @objc public var sceneContextCount: Int { value.sceneContexts.count }
    @objc public var programCacheMaterialCount: Int { value.programCache.count }
    @objc public var renderStack: [TSWWebGLNodeRenderFrame] {
        value.renderStack.map(TSWWebGLNodeRenderFrame.init(value:))
    }

    @objc(setRenderer:) public func setRenderer(_ renderer: TSWWebGLNodesRenderer?) {
        value.setRenderer(renderer?.value)
    }
    @objc(hasCompatibility:) public func hasCompatibility(_ name: String) -> Bool {
        value.hasCompatibility(name)
    }
    @objc public func getCacheKey() -> String { value.getCacheKey() }
    @objc(setCacheKey:) public func setCacheKey(_ cacheKey: String?) { value.setCacheKey(cacheKey) }
    @objc public func customProgramCacheKey() -> String { value.customProgramCacheKey() }
    @objc(customProgramCacheKeyForNodeMaterial:)
    public func customProgramCacheKey(for material: TSWNodeMaterial) -> String {
        value.customProgramCacheKey(for: material.nodeMaterial)
    }
    @objc(customProgramCacheKeyForMaterial:)
    public func customProgramCacheKey(for material: TSWMaterial) -> String {
        value.customProgramCacheKey(for: material.material)
    }
    @objc(getObjectHash:) public func getObjectHash(_ object: TSWObject3D?) -> String {
        value.getObjectHash(object?.object)
    }
    @objc(getOutputCallback:) public func getOutputCallback(_ outputNode: TSWNode) -> TSWNode {
        TSWNode(node: value.getOutputCallback(outputNode.wrappedNode))
    }
    @objc(onDisposeMaterialCallback:) public func onDisposeMaterialCallback(_ material: TSWMaterial) {
        value.onDisposeMaterialCallback(material.material)
    }
    @objc(onBeforeRenderCallbackWithRenderer:scene:camera:geometry:object:)
    public func onBeforeRenderCallback(
        renderer: Any?,
        scene: Any?,
        camera: Any?,
        geometry: Any?,
        object: Any?,
    ) {
        value.onBeforeRenderCallback(
            renderer: renderer,
            scene: scene,
            camera: camera,
            geometry: geometry,
            object: object,
        )
    }
    @objc(renderStartWithScene:camera:targetScene:)
    public func renderStart(scene: TSWObject3D, camera: TSWObject3D, targetScene: TSWObject3D?) {
        value.renderStart(scene: scene.object, camera: camera.object, targetScene: targetScene?.object)
    }
    @objc(renderStartWithScene:camera:)
    public func renderStart(scene: TSWObject3D, camera: TSWObject3D) {
        value.renderStart(scene.object, camera: camera.object)
    }
    @objc(updateLights:) public func updateLights(_ lights: [TSWObject3D]) {
        value.updateLights(lights.map(\.object))
    }
    @objc public func renderEnd() { value.renderEnd() }
    @objc(setObject:nodeMaterial:)
    public func setObject(_ object: TSWObject3D?, nodeMaterial: TSWNodeMaterial) {
        value.setObject(object?.object, material: nodeMaterial.nodeMaterial)
    }
    @objc(setObject:material:)
    public func setObject(_ object: TSWObject3D?, material: TSWMaterial) {
        value.setObject(object?.object, material: material.material)
    }
    @discardableResult
    @objc(buildMaterial:object:parameters:)
    public func build(
        material: TSWNodeMaterial,
        object: TSWObject3D?,
        parameters: TSWWebGLNodeShaderParameters,
    ) -> TSWNodeBuilder {
        TSWNodeBuilder(
            builder: value.build(material: material.nodeMaterial, object: object?.object, parameters: parameters.value)
        )
    }
    @discardableResult
    @objc(buildBaseMaterial:object:parameters:)
    public func build(
        material: TSWMaterial,
        object: TSWObject3D?,
        parameters: TSWWebGLNodeShaderParameters,
    ) -> TSWNodeBuilder? {
        value.build(material: material.material, object: object?.object, parameters: parameters.value)
            .map(TSWNodeBuilder.init(builder:))
    }
    @objc(updateGeometryAttributesWithBuilder:geometry:)
    public func updateGeometryAttributes(builder: TSWNodeBuilder, geometry: TSWGeometry?) {
        value.updateGeometryAttributes(builder: builder.builder, geometry: geometry?.geometry)
    }
    @objc(updateShaderParametersWithBuilder:parameters:)
    public func updateShaderParameters(builder: TSWNodeBuilder, parameters: TSWWebGLNodeShaderParameters) {
        value.updateShaderParameters(builder: builder.builder, parameters: parameters.value)
    }
    @objc(collectUniformsGroupsWithBuilder:)
    public func collectUniformsGroups(builder: TSWNodeBuilder) -> [TSWNodeUniformsGroup] {
        value.collectUniformsGroups(builder: builder.builder).map(TSWNodeUniformsGroup.init(value:))
    }
    @objc(updateNodes:) public func updateNodes(_ updateNodes: [TSWNode]) {
        value.updateNodes(updateNodes.map(\.wrappedNode))
    }
    @objc(onUpdateProgramMaterial:program:materialProperties:)
    public func onUpdateProgram(
        material: TSWNodeMaterial,
        program: TSWWebGLNodeProgram,
        materialProperties: TSWWebGLNodeMaterialProperties,
    ) {
        value.onUpdateProgram(
            material: material.nodeMaterial,
            program: program.value,
            materialProperties: materialProperties.value,
        )
    }
    @objc(onUpdateProgramMaterial:programName:materialProperties:)
    public func onUpdateProgram(
        material: TSWNodeMaterial,
        programName: String,
        materialProperties: TSWWebGLNodeMaterialProperties,
    ) {
        value.onUpdateProgram(
            material: material.nodeMaterial,
            program: AnyHashable(programName),
            materialProperties: materialProperties.value,
        )
    }
    @objc public func updateRenderFrame() { value.updateRenderFrame() }
    @objc public func dispose() { value.dispose() }
    @objc(generateUniformsListWithProgram:uniforms:)
    public func generateUniformsList(
        program: TSWNodeShaderProgram?,
        uniforms: [String: TSWNodeUniform],
    ) -> [String] {
        value.generateUniformsList(
            program: program?.value,
            uniforms: uniforms.mapValues(\.uniform),
        )
    }
}
