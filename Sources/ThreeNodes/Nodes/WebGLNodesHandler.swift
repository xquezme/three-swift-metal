import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// Compatibility capabilities queried through `WebGLNodesHandler.hasCompatibility(_:)`.
///
/// ```js
/// const supported = renderer.hasCompatibility( THREE.Compatibility.TEXTURE_COMPARE );
/// ```
///
/// ```swift
/// let supported = handler.hasCompatibility(Compatibility.TEXTURE_COMPARE)
/// ```
public enum Compatibility: Sendable {
    /// Depth texture comparison sampling.
    public static let TEXTURE_COMPARE = "depthTextureCompare"
    /// Swift-style alias for `TEXTURE_COMPARE`.
    public static let textureCompare = "depthTextureCompare"
}

/// The viewport framebuffer surface used by viewport texture nodes.
///
/// `MetalRenderer` conforms to this protocol in `ThreeRenderMetal`. The protocol lives in
/// `ThreeNodes` so lower modules can request the active target, size, and framebuffer copy
/// without importing the renderer module.
@MainActor
public protocol NodeViewportFramebufferProvider: AnyObject {
    /// Returns the active offscreen render target, or `nil` when drawing into the canvas.
    func getRenderTarget() -> AnyObject?
    /// Returns the canvas target for the active drawing surface.
    func getCanvasTarget() -> AnyObject?
    /// Returns the active drawing buffer size in pixels.
    func getDrawingBufferSize() -> (width: Int, height: Int)
    /// Copies the active framebuffer into the given texture.
    func copyFramebufferToTexture(_ texture: Texture)
}

extension NodeViewportFramebufferProvider {
    public func getRenderTarget() -> AnyObject? { nil }
    public func getCanvasTarget() -> AnyObject? { nil }
    public func getDrawingBufferSize() -> (width: Int, height: Int) { (0, 0) }
    public func copyFramebufferToTexture(_ texture: Texture) {}
}

/// The renderer surface used by `WebGLNodesHandler`.
///
/// `MetalRenderer` does not conform to this protocol directly because ThreeNodes is a lower
/// module in the package graph. `setRenderer(_:)` adapts any renderer object through this
/// protocol or through reflected renderer state.
///
/// ```js
/// const key = renderer.toneMapping + renderer.outputColorSpace;
/// ```
///
/// ```swift
/// let key = renderer.toneMappingKey + renderer.outputColorSpaceKey
/// ```
@MainActor
public protocol WebGLNodesRenderer: NodeViewportFramebufferProvider {
    /// The active tone mapping operator name.
    var toneMappingKey: String { get }
    /// The active output color space name.
    var outputColorSpaceKey: String { get }
    /// The exposure multiplier applied before tone mapping.
    var toneMappingExposure: CGFloat { get }
    /// Whether depth texture comparison is available.
    var supportsTextureCompare: Bool { get }
    /// Whether the renderer runs a shadow map pass.
    var shadowMapEnabled: Bool { get }
    /// A stable renderer program cache key.
    var cacheKey: String { get }
    /// Starts a render pass for a scene.
    func beginRender(_ scene: Object3D?)
    /// Ends a render pass for a scene.
    func finishRender(_ scene: Object3D?)
    /// Advances the renderer render frame counter.
    func advanceRenderFrame()
}

extension WebGLNodesRenderer {
    public var toneMappingKey: String { "noToneMapping" }
    public var outputColorSpaceKey: String { "srgb" }
    public var toneMappingExposure: CGFloat { 1 }
    public var supportsTextureCompare: Bool { true }
    public var shadowMapEnabled: Bool { false }
    public var cacheKey: String { toneMappingKey + outputColorSpaceKey }
    public func beginRender(_ scene: Object3D?) {}
    public func finishRender(_ scene: Object3D?) {}
    public func advanceRenderFrame() {}
}

/// A native renderer adapter used by `WebGLNodesHandler`.
///
/// The adapter accepts a conforming renderer or extracts `toneMapping`, `toneMappingExposure`,
/// and `shadowMap.enabled` from a renderer object such as `MetalRenderer`.
///
/// ```js
/// const handler = new WebGLNodesHandler();
/// handler.setRenderer( renderer );
/// ```
///
/// ```swift
/// let handler = WebGLNodesHandler()
/// handler.setRenderer(renderer)
/// ```
@MainActor
public final class WebGLNodeRendererAdapter: WebGLNodesRenderer {
    /// The adapted renderer object.
    public let rendererObject: AnyObject?
    /// The number of frame increments requested by node materials.
    public private(set) var renderFrame = 0
    private let fallbackToneMappingKey: String?
    private let fallbackOutputColorSpaceKey: String?
    private let fallbackExposure: CGFloat?
    private let fallbackShadowMapEnabled: Bool?

    /// Creates an adapter around a renderer object.
    public init(
        rendererObject: AnyObject?,
        toneMappingKey: String? = nil,
        outputColorSpaceKey: String? = nil,
        toneMappingExposure: CGFloat? = nil,
        shadowMapEnabled: Bool? = nil,
    ) {
        self.rendererObject = rendererObject
        fallbackToneMappingKey = toneMappingKey
        fallbackOutputColorSpaceKey = outputColorSpaceKey
        fallbackExposure = toneMappingExposure
        fallbackShadowMapEnabled = shadowMapEnabled
    }

    public var toneMappingKey: String {
        if let fallbackToneMappingKey { return fallbackToneMappingKey }
        guard let rendererObject,
            let value = webglNodeReflectedChild("toneMapping", in: rendererObject)
        else {
            return "noToneMapping"
        }
        return webglNodeNormalizedEnumName(value)
    }

    public var outputColorSpaceKey: String {
        if let fallbackOutputColorSpaceKey { return fallbackOutputColorSpaceKey }
        guard let rendererObject,
            let value = webglNodeReflectedChild("outputColorSpace", in: rendererObject)
        else {
            return "srgb"
        }
        if let colorSpace = value as? ColorSpace {
            return colorSpace.rawValue
        }
        return webglNodeNormalizedEnumName(value)
    }

    public var toneMappingExposure: CGFloat {
        if let fallbackExposure { return fallbackExposure }
        guard let rendererObject,
            let value = webglNodeReflectedChild("toneMappingExposure", in: rendererObject)
        else {
            return 1
        }
        return webglNodeFloat(value) ?? 1
    }

    public var supportsTextureCompare: Bool { true }

    public var shadowMapEnabled: Bool {
        if let fallbackShadowMapEnabled { return fallbackShadowMapEnabled }
        guard let rendererObject,
            let shadowMap = webglNodeReflectedChild("shadowMap", in: rendererObject),
            let enabled = webglNodeReflectedChild("enabled", in: shadowMap)
        else {
            return false
        }
        return (enabled as? Bool) ?? false
    }

    public var cacheKey: String { toneMappingKey + outputColorSpaceKey }

    public func beginRender(_ scene: Object3D?) {}

    public func finishRender(_ scene: Object3D?) {}

    public func advanceRenderFrame() {
        renderFrame += 1
    }

    public func getRenderTarget() -> AnyObject? {
        if let provider = rendererObject as? NodeViewportFramebufferProvider {
            return provider.getRenderTarget()
        }
        return webglNodeReflectedChild("renderTarget", in: rendererObject) as AnyObject?
    }

    public func getCanvasTarget() -> AnyObject? {
        if let provider = rendererObject as? NodeViewportFramebufferProvider {
            return provider.getCanvasTarget()
        }
        return webglNodeReflectedChild("canvas", in: rendererObject) as AnyObject? ?? rendererObject
    }

    public func getDrawingBufferSize() -> (width: Int, height: Int) {
        if let provider = rendererObject as? NodeViewportFramebufferProvider {
            return provider.getDrawingBufferSize()
        }
        return (0, 0)
    }

    public func copyFramebufferToTexture(_ texture: Texture) {
        (rendererObject as? NodeViewportFramebufferProvider)?.copyFramebufferToTexture(texture)
    }
}

// MARK: - Reflected property helpers

@MainActor
private func webglNodeUnwrapOptional(_ value: Any?) -> Any? {
    guard let value else { return nil }
    let mirror = Mirror(reflecting: value)
    if mirror.displayStyle == .optional {
        guard let child = mirror.children.first else { return nil }
        return webglNodeUnwrapOptional(child.value)
    }
    return value
}

@MainActor
private func webglNodeReflectedChild(_ label: String, in value: Any?) -> Any? {
    guard let value = webglNodeUnwrapOptional(value) else { return nil }
    var mirror: Mirror? = Mirror(reflecting: value)
    while let current = mirror {
        for child in current.children where child.label == label {
            return webglNodeUnwrapOptional(child.value)
        }
        mirror = current.superclassMirror
    }
    return nil
}

@MainActor
private func webglNodeFloat(_ value: Any?) -> CGFloat? {
    guard let value = webglNodeUnwrapOptional(value) else { return nil }
    if let value = value as? CGFloat { return value }
    if let value = value as? Double { return CGFloat(value) }
    if let value = value as? Int { return CGFloat(value) }
    if let value = value as? NSNumber { return value.doubleValue }
    return nil
}

@MainActor
private func webglNodeBool(_ value: Any?) -> Bool? {
    guard let value = webglNodeUnwrapOptional(value) else { return nil }
    if let value = value as? Bool { return value }
    if let value = value as? Int { return value != 0 }
    return nil
}

private func webglNodeNormalizedEnumName(_ value: Any) -> String {
    let text = String(describing: value)
    if let dot = text.lastIndex(of: ".") {
        return String(text[text.index(after: dot)...])
    }
    return text
}

// MARK: - NodeBridge state

@MainActor
private final class WebGLNodeMaterialBridgeState {
    var latestBuilder: NodeBuilder?
    var uniformsGroups: [UniformsGroup] = []
    var disposeListener: EventListener?
    var currentProgramKey: AnyHashable?
    var prevObjectHash = ""
    var callbacksInstalled = false
}

@MainActor
private enum WebGLNodeBridgeRegistry {
    static var materials: [ObjectIdentifier: WebGLNodeMaterialBridgeState] = [:]
    static var builders: [ObjectIdentifier: WebGLNodeBuilderState] = [:]
}

extension NodeMaterial {
    /// The most recent node builder created for this material.
    public var latestBuilder: NodeBuilder? {
        get { WebGLNodeBridgeRegistry.materials[ObjectIdentifier(self)]?.latestBuilder }
        set {
            let state =
                WebGLNodeBridgeRegistry.materials[ObjectIdentifier(self)]
                ?? WebGLNodeMaterialBridgeState()
            state.latestBuilder = newValue
            WebGLNodeBridgeRegistry.materials[ObjectIdentifier(self)] = state
        }
    }

    /// Three.js-compatible alias for `latestBuilder`.
    public var _latestBuilder: NodeBuilder? {
        get { latestBuilder }
        set { latestBuilder = newValue }
    }

    /// Uniforms groups created for the active node program.
    public var uniformsGroups: [UniformsGroup] {
        get { WebGLNodeBridgeRegistry.materials[ObjectIdentifier(self)]?.uniformsGroups ?? [] }
        set {
            let state =
                WebGLNodeBridgeRegistry.materials[ObjectIdentifier(self)]
                ?? WebGLNodeMaterialBridgeState()
            state.uniformsGroups = newValue
            WebGLNodeBridgeRegistry.materials[ObjectIdentifier(self)] = state
        }
    }
}

/// Builder context callbacks used by node materials.
///
/// ```js
/// builder.context.getOutput = getOutputCallback;
/// ```
///
/// ```swift
/// builder.context.getOutput = { node in outputNode }
/// ```
@MainActor
public final class WebGLNodeBuilderContext {
    /// Converts a material output node into a renderer output node.
    public var getOutput: ((Node) -> Node)?
    /// An optional model-view matrix override used for observer detection.
    public var modelViewMatrix: Any?
    /// An optional model-normal-view matrix override used for observer detection.
    public var modelNormalViewMatrix: Any?
    /// An optional ambient occlusion callback used for observer detection.
    public var getAO: Any?
    /// An optional shadow callback used for observer detection.
    public var getShadow: Any?
    /// An optional global illumination callback used for observer detection.
    public var getGI: Any?
    /// Returns the output node or the input node when no callback is installed.
    public func resolveOutput(_ node: Node) -> Node {
        getOutput?(node) ?? node
    }
    /// Creates a context.
    public init() {}
}
@ThreeMemberwiseInit

/// A uniform entry produced by a native node build.
@MainActor
public struct WebGLNodeBuilderUniform {
    /// The uniform field name.
    public let name: String
    /// The node type.
    public let type: String
    /// The shader stage.
    public let stage: NodeShaderStage
    /// The backing node uniform, or `nil` for a built-in field.
    public let node: NodeUniform?
    /// The backing uniform node, or `nil` for a built-in field.
    public let uniformNode: UniformNode?

    /// Three.js-compatible alias for `node`.
    public var nodeUniform: NodeUniform? { node }
}

/// Stage-separated uniforms collected by a node builder.
@MainActor
public struct WebGLNodeBuilderUniforms {
    /// Vertex-stage uniforms.
    public var vertex: [WebGLNodeBuilderUniform] = []
    /// Fragment-stage uniforms.
    public var fragment: [WebGLNodeBuilderUniform] = []

    /// Creates an empty uniform collection.
    public init() {}

    /// Returns the uniforms for the given stage.
    public subscript(stage: NodeShaderStage) -> [WebGLNodeBuilderUniform] {
        switch stage {
        case .vertex: return vertex
        case .fragment: return fragment
        case .compute: return []
        }
    }

    /// Returns all entries in vertex then fragment order.
    public var all: [WebGLNodeBuilderUniform] {
        vertex + fragment
    }
}

/// A grouped uniform block produced by a node build.
@MainActor
public final class WebGLNodeBuilderUniformGroup {
    /// The group name.
    public let name: String
    /// The entry list.
    public var uniforms: [WebGLNodeBuilderUniform]

    /// Creates a grouped uniform block.
    public init(name: String, uniforms: [WebGLNodeBuilderUniform]) {
        self.name = name
        self.uniforms = uniforms
    }
}
@ThreeMemberwiseInit

/// An attribute added to a geometry by a node build.
@MainActor
public struct WebGLNodeBufferAttribute {
    /// The geometry attribute name.
    public let name: String
    /// The node that owns the attribute.
    public let node: Node?
    /// The attribute data.
    public let attribute: (any GeometryAttribute)?
}

/// A vertex attribute node that supplies geometry attribute data during a node build.
///
/// ```js
/// const node = bufferAttribute( new THREE.Float32BufferAttribute( colors, 4 ) );
/// ```
///
/// ```swift
/// let node = BufferAttributeNode("color", attribute: Float32BufferAttribute([1, 1, 1, 1], 4))
/// ```
@MainActor
public final class BufferAttributeNode: Node {
    /// The geometry attribute name.
    public let attributeName: String
    /// The attribute data.
    public let attribute: any GeometryAttribute
    /// The optional explicit node type.
    public let attributeNodeType: String?

    /// Creates a buffer attribute node.
    public init(_ attributeName: String, attribute: any GeometryAttribute, nodeType: String? = nil) {
        self.attributeName = attributeName
        self.attribute = attribute
        attributeNodeType = nodeType
        super.init(nodeType)
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let attributeNodeType { return attributeNodeType }
        switch attribute.itemSize {
        case 4: return "vec4"
        case 3: return "vec3"
        case 2: return "vec2"
        default: return "float"
        }
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.registerBufferAttribute(self)
        let type = getNodeType(builder)
        return builder.attributeSnippet(attributeName, type: type)
    }
}

/// A native shadow node state managed by the renderer shadow pass.
///
/// The renderer renders shadow maps. The node keeps the shadow map and depth texture
/// references and does not trigger another shadow pass.
@MainActor
public final class WebGLNodeShadowNode: Node {
    /// Whether this node is a shadow node.
    public var isShadowNode: Bool { true }
    /// The renderer shadow map target.
    public var shadowMap: RenderTarget?
    /// The shadow map depth texture.
    public var depthTexture: RenderTargetTexture?
    /// The shadow bias.
    public var bias: CGFloat = 0
    /// The shadow normal bias.
    public var normalBias: CGFloat = 0
    /// The shadow filter radius.
    public var radius: CGFloat = 1
    /// The shadow intensity.
    public var intensity: CGFloat = 1
    /// Whether the renderer shadow pass owns this node.
    public private(set) var isRendererManaged = false
    /// The light object associated with this node, when available.
    public weak var light: Object3D?

    /// Creates a shadow node.
    public init(light: Object3D? = nil) {
        self.light = light
        super.init("float")
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "float" }

    /// Stores the renderer shadow resources and returns them.
    public func setupRenderTarget(
        shadowMap: RenderTarget?,
        depthTexture: RenderTargetTexture?,
    ) -> (shadowMap: RenderTarget?, depthTexture: RenderTargetTexture?) {
        self.shadowMap = shadowMap
        self.depthTexture = depthTexture ?? shadowMap?.depthTexture
        return (self.shadowMap, self.depthTexture)
    }

    /// Collects the renderer shadow resources from a shadow object.
    public func setupRenderTarget(shadow: AnyObject) -> (shadowMap: RenderTarget?, depthTexture: RenderTargetTexture?) {
        let map = webglNodeReflectedChild("map", in: shadow) as? RenderTarget
        let depth = webglNodeReflectedChild("depthTexture", in: map) as? RenderTargetTexture
        return setupRenderTarget(shadowMap: map, depthTexture: depth)
    }

    /// Marks this node as managed by the renderer shadow pass.
    public func makeRendererManaged() {
        isRendererManaged = true
    }

    override public func updateBefore(_ frame: NodeFrame) {
        // The Metal renderer renders shadow maps before scene draws.
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        "1.0f"
    }
}

/// A native PMREM environment node state managed by the renderer.
@MainActor
public final class WebGLNodePMREMNode: Node {
    /// The source environment texture.
    public let texture: Texture
    /// The optional prefiltered texture produced by the renderer.
    public var environmentTexture: Texture?
    /// Whether the renderer PMREM generator owns the prefiltered texture.
    public private(set) var usesRendererPMREM = false
    private let sampleNode: TextureNode

    /// Creates a PMREM node from an environment texture.
    public init(texture: Texture, environmentTexture: Texture? = nil) {
        self.texture = texture
        self.environmentTexture = environmentTexture
        sampleNode = TextureNode(environmentTexture ?? texture)
        super.init("vec4")
    }

    override public func childNodes() -> [Node] { [sampleNode] }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    /// Connects the node to the renderer PMREM generator when needed.
    @discardableResult
    public func connectRendererGeneratorIfNeeded() -> Bool {
        guard !usesRendererPMREM else { return false }
        usesRendererPMREM = true
        return true
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.build(sampleNode, outputType ?? "vec4")
    }
}

/// Fog metadata extracted from a scene fog object.
@MainActor
public final class WebGLNodeFogNode: Node {
    /// The fog model.
    public enum Kind: String, Sendable, CaseIterable {
        /// Linear near/far fog.
        case linear
        /// Exponential squared density fog.
        case exp2
    }

    /// The fog model.
    public let kind: Kind
    /// The fog color uniform.
    public let colorUniform: UniformNode
    /// The near distance uniform.
    public let nearUniform: UniformNode
    /// The far distance uniform.
    public let farUniform: UniformNode
    /// The density uniform.
    public let densityUniform: UniformNode
    /// The current fog color.
    public private(set) var color: Color
    /// The current near distance.
    public private(set) var near: CGFloat
    /// The current far distance.
    public private(set) var far: CGFloat
    /// The current density.
    public private(set) var density: CGFloat

    /// Creates a fog node.
    public init(kind: Kind, color: Color, near: CGFloat, far: CGFloat, density: CGFloat) {
        self.kind = kind
        self.color = color
        self.near = near
        self.far = far
        self.density = density
        colorUniform = UniformNode(color, nodeType: "color").setName("fogColor")
        nearUniform = UniformNode(near, nodeType: "float").setName("fogNear")
        farUniform = UniformNode(far, nodeType: "float").setName("fogFar")
        densityUniform = UniformNode(density, nodeType: "float").setName("fogDensity")
        super.init("float")
    }

    override public func childNodes() -> [Node] {
        [colorUniform, nearUniform, farUniform, densityUniform]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "float" }

    override public func customCacheKey() -> Int {
        hashArray([
            kind == .exp2 ? 1 : 0,
            Int(color.r.floatBitPattern),
            Int(color.g.floatBitPattern),
            Int(color.b.floatBitPattern),
            Int(near.floatBitPattern),
            Int(far.floatBitPattern),
            Int(density.floatBitPattern),
        ])
    }

    /// Updates the fog values and invalidates the cache key when a value changes.
    public func setValues(color: Color, near: CGFloat, far: CGFloat, density: CGFloat) {
        let changed =
            color.r != self.color.r || color.g != self.color.g || color.b != self.color.b
            || near != self.near || far != self.far || density != self.density
        self.color = color
        self.near = near
        self.far = far
        self.density = density
        colorUniform.setValue(color)
        nearUniform.setValue(near)
        farUniform.setValue(far)
        densityUniform.setValue(density)
        if changed {
            needsUpdate = true
        }
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        switch kind {
        case .linear:
            let nearSnippet = builder.build(nearUniform, "float")
            let farSnippet = builder.build(farUniform, "float")
            return
                "clamp((length(nViewPosition) - (\(nearSnippet))) / max((\(farSnippet)) - (\(nearSnippet)), 0.000001f), 0.0f, 1.0f)"
        case .exp2:
            let densitySnippet = builder.build(densityUniform, "float")
            return
                "clamp(1.0f - exp(-((\(densitySnippet)) * (\(densitySnippet))) * dot(nViewPosition, nViewPosition)), 0.0f, 1.0f)"
        }
    }

    /// Applies this fog node to a fragment color snippet.
    public func apply(to baseSnippet: String, builder: NodeBuilder) -> String {
        let factor = builder.build(self, "float")
        let fogColor = builder.build(colorUniform, "vec3")
        builder.addLine("float4 nodeFogBase = \(baseSnippet);")
        builder.addLine("float nodeFogFactor = \(factor);")
        builder.addLine("float3 nodeFoggedColor = mix(nodeFogBase.rgb, \(fogColor), nodeFogFactor);")
        return "float4(nodeFoggedColor, nodeFogBase.a)"
    }
}

/// An environment texture node selected from the scene environment.
@MainActor
public final class WebGLNodeEnvironmentNode: Node {
    /// The environment texture.
    public let texture: Texture
    /// The texture sampling node.
    public let textureNode: TextureNode
    /// Whether the texture is a cube texture.
    public let isCube: Bool
    /// The environment intensity uniform.
    public let intensityUniform: UniformNode
    /// The current intensity.
    public private(set) var intensity: CGFloat

    /// Creates an environment node.
    public init(texture: Texture, intensity: CGFloat = 1) {
        self.texture = texture
        self.intensity = intensity
        isCube = texture is CubeTexture || String(describing: Swift.type(of: texture)).contains("Cube")
        textureNode = TextureNode(texture)
        intensityUniform = UniformNode(intensity, nodeType: "float").setName("envMapIntensity")
        super.init("vec4")
    }

    override public func childNodes() -> [Node] {
        [textureNode, intensityUniform]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    override public func customCacheKey() -> Int {
        hashArray([texture.id, isCube ? 1 : 0])
    }

    /// Updates the environment intensity.
    public func setIntensity(_ value: CGFloat) {
        guard value != intensity else { return }
        intensity = value
        intensityUniform.setValue(value)
        needsUpdate = true
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.build(textureNode, outputType ?? "vec4")
    }
}

/// A light description extracted from an `Object3D` light.
@MainActor
public final class WebGLNodeLightInfo {
    /// The supported light kinds.
    public enum Kind: String, Sendable, CaseIterable {
        case ambient
        case directional
        case point
        case spot
        case hemisphere
        case lightProbe
        case rectArea
        case unknown
    }

    /// The light kind.
    public let kind: Kind
    /// The source light object.
    public let object: Object3D
    /// The light UUID.
    public let uuid: String
    /// The light color.
    public var color: Color
    /// The hemisphere ground color.
    public var groundColor: Color
    /// The light intensity.
    public var intensity: CGFloat
    /// The light world position.
    public var position: Vector3
    /// The light direction in world space.
    public var direction: Vector3
    /// The point or spot range.
    public var distance: CGFloat
    /// The point or spot decay.
    public var decay: CGFloat
    /// The spot cone angle.
    public var angle: CGFloat
    /// The spot penumbra.
    public var penumbra: CGFloat
    /// Whether the light casts shadows.
    public var castShadow: Bool
    /// The shadow node for this light, when present.
    public var shadowNode: WebGLNodeShadowNode?

    /// Creates a light description from a scene light object.
    public init?(object: Object3D) {
        guard let kind = Self.kind(for: object) else { return nil }
        self.kind = kind
        self.object = object
        uuid = object.uuid
        color = (webglNodeReflectedChild("color", in: object) as? Color) ?? Color(0xffffff)
        groundColor = (webglNodeReflectedChild("groundColor", in: object) as? Color) ?? Color(0xffffff)
        intensity = webglNodeFloat(webglNodeReflectedChild("intensity", in: object)) ?? 1
        position = object.position
        direction = Self.direction(for: object)
        distance = webglNodeFloat(webglNodeReflectedChild("distance", in: object)) ?? 0
        decay = webglNodeFloat(webglNodeReflectedChild("decay", in: object)) ?? 2
        angle = webglNodeFloat(webglNodeReflectedChild("angle", in: object)) ?? (.pi / 3)
        penumbra = webglNodeFloat(webglNodeReflectedChild("penumbra", in: object)) ?? 0
        castShadow = object.castShadow
        if castShadow, let shadow = webglNodeReflectedChild("shadow", in: object) as AnyObject? {
            let node = WebGLNodeShadowNode(light: object)
            _ = node.setupRenderTarget(shadow: shadow)
            node.bias = webglNodeFloat(webglNodeReflectedChild("bias", in: shadow)) ?? 0
            node.normalBias = webglNodeFloat(webglNodeReflectedChild("normalBias", in: shadow)) ?? 0
            node.radius = webglNodeFloat(webglNodeReflectedChild("radius", in: shadow)) ?? 1
            node.intensity = webglNodeFloat(webglNodeReflectedChild("intensity", in: shadow)) ?? 1
            node.shadowMap = webglNodeReflectedChild("map", in: shadow) as? RenderTarget
            node.depthTexture = node.shadowMap?.depthTexture
            shadowNode = node
        } else {
            shadowNode = nil
        }
    }

    /// Refreshes values from the light object.
    public func refresh() {
        color = (webglNodeReflectedChild("color", in: object) as? Color) ?? color
        groundColor = (webglNodeReflectedChild("groundColor", in: object) as? Color) ?? groundColor
        intensity = webglNodeFloat(webglNodeReflectedChild("intensity", in: object)) ?? intensity
        position = object.position
        direction = Self.direction(for: object)
        distance = webglNodeFloat(webglNodeReflectedChild("distance", in: object)) ?? distance
        decay = webglNodeFloat(webglNodeReflectedChild("decay", in: object)) ?? decay
        angle = webglNodeFloat(webglNodeReflectedChild("angle", in: object)) ?? angle
        penumbra = webglNodeFloat(webglNodeReflectedChild("penumbra", in: object)) ?? penumbra
        castShadow = object.castShadow
        if castShadow, let shadow = webglNodeReflectedChild("shadow", in: object) as AnyObject? {
            if let node = shadowNode {
                node.shadowMap = webglNodeReflectedChild("map", in: shadow) as? RenderTarget
                node.depthTexture = node.shadowMap?.depthTexture
                node.bias = webglNodeFloat(webglNodeReflectedChild("bias", in: shadow)) ?? node.bias
                node.normalBias = webglNodeFloat(webglNodeReflectedChild("normalBias", in: shadow)) ?? node.normalBias
                node.radius = webglNodeFloat(webglNodeReflectedChild("radius", in: shadow)) ?? node.radius
                node.intensity = webglNodeFloat(webglNodeReflectedChild("intensity", in: shadow)) ?? node.intensity
            }
        }
    }

    static func kind(for object: Object3D) -> Kind? {
        let type = object.type
        switch type {
        case "AmbientLight": return .ambient
        case "DirectionalLight": return .directional
        case "PointLight": return .point
        case "SpotLight": return .spot
        case "HemisphereLight": return .hemisphere
        case "LightProbe": return .lightProbe
        case "RectAreaLight": return .rectArea
        default:
            if type.contains("Directional") || type.contains("Sun") { return .directional }
            if type.contains("Point") { return .point }
            if type.contains("Spot") { return .spot }
            if type.contains("Hemisphere") { return .hemisphere }
            if type.contains("Ambient") { return .ambient }
            if type.contains("Probe") { return .lightProbe }
            if type.contains("Light") { return .unknown }
            return nil
        }
    }

    private static func direction(for object: Object3D) -> Vector3 {
        if let target = webglNodeReflectedChild("target", in: object) as? Object3D {
            var direction = target.position.clone()
            direction.sub(object.position)
            if direction.lengthSq() > 0 {
                return direction.normalize()
            }
        }
        return Vector3(0, -1, 0)
    }
}

/// A native lights node that packs visible lights into uniform nodes and shading expressions.
@MainActor
public final class WebGLNodeLightsNode: Node {
    /// The current lights.
    public private(set) var lights: [WebGLNodeLightInfo] = []
    /// The shadow nodes for shadow-casting lights.
    public private(set) var shadowNodes: [WebGLNodeShadowNode] = []
    /// The ambient light color uniform.
    public let ambientColorUniform: UniformNode
    /// All per-light uniform nodes.
    public private(set) var uniformNodes: [UniformNode] = []

    private struct LightUniformBinding {
        let kind: WebGLNodeLightInfo.Kind
        var color: UniformNode
        var position: UniformNode?
        var direction: UniformNode?
        var distance: UniformNode?
        var decay: UniformNode?
        var groundColor: UniformNode?
        var angle: UniformNode?
        var penumbra: UniformNode?
    }

    private var bindings: [LightUniformBinding] = []
    private var lastSignature = ""
    private var shadowsByLightUUID: [String: WebGLNodeShadowNode] = [:]

    /// Creates an empty lights node.
    public init() {
        ambientColorUniform = UniformNode(Color(0, 0, 0), nodeType: "color").setName("ambientLightColor")
        super.init("vec3")
    }

    /// Ambient lights in the current list.
    public var ambientLights: [WebGLNodeLightInfo] { lights.filter { $0.kind == .ambient } }
    /// Directional lights in the current list.
    public var directionalLights: [WebGLNodeLightInfo] { lights.filter { $0.kind == .directional } }
    /// Point lights in the current list.
    public var pointLights: [WebGLNodeLightInfo] { lights.filter { $0.kind == .point } }
    /// Spot lights in the current list.
    public var spotLights: [WebGLNodeLightInfo] { lights.filter { $0.kind == .spot } }
    /// Hemisphere lights in the current list.
    public var hemisphereLights: [WebGLNodeLightInfo] { lights.filter { $0.kind == .hemisphere } }

    /// Replaces the light list and updates uniform values and cache key state.
    public func setLights(_ lights: [Object3D]) {
        let infos = lights.compactMap { WebGLNodeLightInfo(object: $0) }
        let signature = infos.map { info -> String in
            let shadow = info.shadowNode?.shadowMap.map { String($0.width) + "x" + String($0.height) } ?? "none"
            return "\(info.uuid):\(info.kind.rawValue):\(info.castShadow):\(shadow)"
        }.joined(separator: ",")
        if signature == lastSignature {
            for index in lights.indices {
                if index < self.lights.count, lights[index] === self.lights[index].object {
                    self.lights[index].refresh()
                }
            }
            updateUniformValues()
            return
        }
        self.lights = infos
        lastSignature = signature
        rebuildShadowNodes()
        rebuildUniformNodes()
        updateUniformValues()
        needsUpdate = true
    }

    override public func childNodes() -> [Node] {
        [ambientColorUniform] + uniformNodes + shadowNodes
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override public func customCacheKey() -> Int {
        var values: [Int] = []
        for info in lights {
            values.append(hashString(info.uuid))
            values.append(hashString(info.kind.rawValue))
            values.append(info.castShadow ? 1 : 0)
            values.append(info.shadowNode?.shadowMap?.width ?? 0)
            values.append(info.shadowNode?.shadowMap?.height ?? 0)
        }
        return hashArray(values)
    }

    private func rebuildShadowNodes() {
        var nodes: [WebGLNodeShadowNode] = []
        for info in lights {
            if let existing = shadowsByLightUUID[info.uuid] {
                info.shadowNode = existing
            }
            if let shadowNode = info.shadowNode {
                shadowsByLightUUID[info.uuid] = shadowNode
                nodes.append(shadowNode)
            }
        }
        for uuid in shadowsByLightUUID.keys where !lights.contains(where: { $0.uuid == uuid }) {
            shadowsByLightUUID.removeValue(forKey: uuid)
        }
        shadowNodes = nodes
    }

    private func rebuildUniformNodes() {
        var result: [UniformNode] = []
        bindings = []
        var index = 0
        for info in lights {
            switch info.kind {
            case .ambient:
                continue
            case .directional:
                let color = UniformNode(info.color, nodeType: "color").setName("directionalLightColor\(index)")
                let direction = UniformNode(info.direction, nodeType: "vec3").setName(
                    "directionalLightDirection\(index)"
                )
                bindings.append(LightUniformBinding(kind: .directional, color: color, direction: direction))
                result.append(contentsOf: [color, direction])
            case .point:
                let color = UniformNode(info.color, nodeType: "color").setName("pointLightColor\(index)")
                let position = UniformNode(info.position, nodeType: "vec3").setName("pointLightPosition\(index)")
                let distance = UniformNode(info.distance, nodeType: "float").setName("pointLightDistance\(index)")
                let decay = UniformNode(info.decay, nodeType: "float").setName("pointLightDecay\(index)")
                bindings.append(
                    LightUniformBinding(
                        kind: .point,
                        color: color,
                        position: position,
                        distance: distance,
                        decay: decay,
                    )
                )
                result.append(contentsOf: [color, position, distance, decay])
            case .spot:
                let color = UniformNode(info.color, nodeType: "color").setName("spotLightColor\(index)")
                let position = UniformNode(info.position, nodeType: "vec3").setName("spotLightPosition\(index)")
                let direction = UniformNode(info.direction, nodeType: "vec3").setName("spotLightDirection\(index)")
                let distance = UniformNode(info.distance, nodeType: "float").setName("spotLightDistance\(index)")
                let decay = UniformNode(info.decay, nodeType: "float").setName("spotLightDecay\(index)")
                let angle = UniformNode(info.angle, nodeType: "float").setName("spotLightAngle\(index)")
                let penumbra = UniformNode(info.penumbra, nodeType: "float").setName("spotLightPenumbra\(index)")
                bindings.append(
                    LightUniformBinding(
                        kind: .spot,
                        color: color,
                        position: position,
                        direction: direction,
                        distance: distance,
                        decay: decay,
                        angle: angle,
                        penumbra: penumbra,
                    )
                )
                result.append(contentsOf: [color, position, direction, distance, decay, angle, penumbra])
            case .hemisphere:
                let sky = UniformNode(info.color, nodeType: "color").setName("hemisphereLightSkyColor\(index)")
                let ground = UniformNode(info.groundColor, nodeType: "color").setName(
                    "hemisphereLightGroundColor\(index)"
                )
                let direction = UniformNode(info.direction, nodeType: "vec3").setName(
                    "hemisphereLightDirection\(index)"
                )
                bindings.append(
                    LightUniformBinding(
                        kind: .hemisphere,
                        color: sky,
                        direction: direction,
                        groundColor: ground,
                    )
                )
                result.append(contentsOf: [sky, ground, direction])
            case .lightProbe, .rectArea, .unknown:
                let color = UniformNode(info.color, nodeType: "color").setName(
                    "\(info.kind.rawValue)LightColor\(index)"
                )
                bindings.append(LightUniformBinding(kind: info.kind, color: color))
                result.append(color)
            }
            index += 1
        }
        uniformNodes = result
    }

    private func updateUniformValues() {
        var ambient = Color(0, 0, 0)
        for info in lights where info.kind == .ambient {
            let scale = Swift.max(0, info.intensity)
            ambient.r += info.color.r * scale
            ambient.g += info.color.g * scale
            ambient.b += info.color.b * scale
        }
        ambientColorUniform.setValue(ambient)
        var bindingIndex = 0
        for info in lights {
            if info.kind == .ambient { continue }
            guard bindingIndex < bindings.count else { break }
            let binding = bindings[bindingIndex]
            bindingIndex += 1
            let scale = Swift.max(0, info.intensity)
            var scaled = Color(
                info.color.r * scale,
                info.color.g * scale,
                info.color.b * scale,
            )
            binding.color.setValue(scaled)
            binding.position?.setValue(info.position)
            binding.direction?.setValue(info.direction)
            binding.distance?.setValue(info.distance)
            binding.decay?.setValue(info.decay)
            binding.angle?.setValue(info.angle)
            binding.penumbra?.setValue(info.penumbra)
            if let groundColor = binding.groundColor {
                scaled = Color(
                    info.groundColor.r * scale,
                    info.groundColor.g * scale,
                    info.groundColor.b * scale,
                )
                groundColor.setValue(scaled)
            }
        }
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        var expression = builder.build(ambientColorUniform, "vec3")
        var bindingIndex = 0
        for info in lights {
            if info.kind == .ambient { continue }
            guard bindingIndex < bindings.count else { break }
            let binding = bindings[bindingIndex]
            bindingIndex += 1
            let color = builder.build(binding.color, "vec3")
            switch binding.kind {
            case .directional:
                if let direction = binding.direction {
                    let directionSnippet = builder.build(direction, "vec3")
                    let ndl = "clamp(dot(nNormalWorld, -(\(directionSnippet))), 0.0f, 1.0f)"
                    expression = "(\(expression) + (\(color)) * \(ndl))"
                }
            case .point:
                if let position = binding.position {
                    let positionSnippet = builder.build(position, "vec3")
                    let delta = "((\(positionSnippet)) - nWorldPosition)"
                    let attenuation = "1.0f / max(dot(\(delta), \(delta)), 0.0001f)"
                    let ndl = "clamp(dot(nNormalWorld, normalize(\(delta))), 0.0f, 1.0f)"
                    expression = "(\(expression) + (\(color)) * \(attenuation) * \(ndl))"
                }
            case .spot:
                if let position = binding.position, let direction = binding.direction {
                    let positionSnippet = builder.build(position, "vec3")
                    let directionSnippet = builder.build(direction, "vec3")
                    let delta = "((\(positionSnippet)) - nWorldPosition)"
                    let attenuation = "1.0f / max(dot(\(delta), \(delta)), 0.0001f)"
                    let ndl = "clamp(dot(nNormalWorld, normalize(\(delta))), 0.0f, 1.0f)"
                    let cone = "clamp(dot(normalize(\(delta)), -(\(directionSnippet))), 0.0f, 1.0f)"
                    expression = "(\(expression) + (\(color)) * \(attenuation) * \(ndl) * \(cone))"
                }
            case .hemisphere:
                if let direction = binding.direction, let ground = binding.groundColor {
                    let directionSnippet = builder.build(direction, "vec3")
                    let groundSnippet = builder.build(ground, "vec3")
                    let blend = "clamp(dot(nNormalWorld, (\(directionSnippet))) * 0.5f + 0.5f, 0.0f, 1.0f)"
                    expression = "(\(expression) + mix(\(groundSnippet), \(color), \(blend)))"
                }
            default:
                expression = "(\(expression) + (\(color)))"
            }
        }
        return expression
    }
}

// MARK: - Output nodes

/// A node value backed by an already-generated MSL snippet.
@MainActor
public final class WebGLNodeValueNode: Node {
    /// The MSL expression.
    public let snippet: String
    /// The node type.
    public let valueNodeType: String

    /// Creates a value node.
    public init(_ snippet: String, nodeType: String = "vec4") {
        self.snippet = snippet
        valueNodeType = nodeType
        super.init(nodeType)
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String { valueNodeType }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        builder.format(snippet, from: valueNodeType, to: outputType)
    }
}

/// A node that applies tone mapping and output color-space conversion in native MSL.
///
/// ```js
/// outputNode = outputNode.toneMapping( toneMapping );
/// outputNode = workingToColorSpace( outputNode, outputColorSpace );
/// ```
///
/// ```swift
/// let output = WebGLNodeOutputNode(node: node, toneMapping: "acesFilmic", outputColorSpace: "srgb")
/// ```
@MainActor
public final class WebGLNodeOutputNode: Node {
    /// The wrapped color node.
    public let node: Node
    /// The tone mapping operator name.
    public let toneMapping: String
    /// The output color space name.
    public let outputColorSpace: String
    /// The exposure multiplier.
    public let exposure: CGFloat

    /// Creates an output node.
    public init(node: Node, toneMapping: String, outputColorSpace: String, exposure: CGFloat = 1) {
        self.node = node
        self.toneMapping = toneMapping
        self.outputColorSpace = outputColorSpace
        self.exposure = exposure
        super.init("vec4")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [node] }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    override public func customCacheKey() -> Int {
        hashArray([
            hashString(toneMapping.lowercased()),
            hashString(outputColorSpace.lowercased()),
            Int(exposure.floatBitPattern),
        ])
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let base = builder.build(node, "vec4")
        builder.addLine("float4 nodeOutputBase = \(base);")
        let tone = toneMapping.lowercased()
        let exposureSnippet = builder.floatLiteral(exposure)
        switch tone {
        case "linear":
            builder.addLine(
                "float3 nodeOutputColor = clamp(nodeOutputBase.rgb * \(exposureSnippet), float3(0.0f), float3(1.0f));"
            )
        case "reinhard":
            builder.addLine("float3 nodeToneExposed = nodeOutputBase.rgb * \(exposureSnippet);")
            builder.addLine(
                "float3 nodeOutputColor = clamp(nodeToneExposed / (float3(1.0f) + nodeToneExposed), float3(0.0f), float3(1.0f));"
            )
        case "cineon":
            builder.addLine(
                "float3 nodeToneExposed = max(float3(0.0f), nodeOutputBase.rgb * \(exposureSnippet) - 0.004f);"
            )
            builder.addLine("float3 nodeToneR = nodeToneExposed * (float3(6.2f) * nodeToneExposed + float3(0.5f));")
            builder.addLine(
                "float3 nodeToneB = nodeToneExposed * (float3(6.2f) * nodeToneExposed + float3(1.7f)) + float3(0.06f);"
            )
            builder.addLine("float3 nodeOutputColor = pow(nodeToneR / nodeToneB, float3(2.2f));")
        case "acesfilmic", "aces":
            builder.addLine(
                "const float3x3 nodeTMAcesIn = float3x3(float3(0.59719f, 0.07600f, 0.02840f), float3(0.35458f, 0.90834f, 0.13383f), float3(0.04823f, 0.01566f, 0.83777f));"
            )
            builder.addLine(
                "const float3x3 nodeTMAcesOut = float3x3(float3(1.60475f, -0.10208f, -0.00327f), float3(-0.53108f, 1.10813f, -0.07276f), float3(-0.07367f, -0.00605f, 1.07602f));"
            )
            builder.addLine("float3 nodeTMAcesColor = nodeOutputBase.rgb * (\(exposureSnippet) / 0.6f);")
            builder.addLine("nodeTMAcesColor = nodeTMAcesIn * nodeTMAcesColor;")
            builder.addLine(
                "float3 nodeTMAcesA = nodeTMAcesColor * (nodeTMAcesColor + float3(0.0245786f)) - float3(0.000090537f);"
            )
            builder.addLine(
                "float3 nodeTMAcesB = nodeTMAcesColor * (float3(0.983729f) * nodeTMAcesColor + float3(0.4329510f)) + float3(0.238081f);"
            )
            builder.addLine("nodeTMAcesColor = nodeTMAcesOut * (nodeTMAcesA / nodeTMAcesB);")
            builder.addLine("float3 nodeOutputColor = clamp(nodeTMAcesColor, float3(0.0f), float3(1.0f));")
        case "neutral":
            builder.addLine("float3 nodeTMNeutral = nodeOutputBase.rgb * \(exposureSnippet);")
            builder.addLine("float nodeTMNeutralMin = min(nodeTMNeutral.r, min(nodeTMNeutral.g, nodeTMNeutral.b));")
            builder.addLine(
                "float nodeTMNeutralOffset = nodeTMNeutralMin < 0.08f ? nodeTMNeutralMin - 6.25f * nodeTMNeutralMin * nodeTMNeutralMin : 0.04f;"
            )
            builder.addLine("nodeTMNeutral -= float3(nodeTMNeutralOffset);")
            builder.addLine("float nodeTMNeutralPeak = max(nodeTMNeutral.r, max(nodeTMNeutral.g, nodeTMNeutral.b));")
            builder.addLine("if (nodeTMNeutralPeak >= 0.76f) {")
            builder.addLine("    float nodeTMNeutralD = 0.24f;")
            builder.addLine(
                "    float nodeTMNeutralNewPeak = 1.0f - (nodeTMNeutralD * nodeTMNeutralD) / (nodeTMNeutralPeak + nodeTMNeutralD - 0.76f);"
            )
            builder.addLine("    nodeTMNeutral *= nodeTMNeutralNewPeak / nodeTMNeutralPeak;")
            builder.addLine(
                "    float nodeTMNeutralG = 1.0f - 1.0f / (0.15f * (nodeTMNeutralPeak - nodeTMNeutralNewPeak) + 1.0f);"
            )
            builder.addLine("    nodeTMNeutral = mix(nodeTMNeutral, float3(nodeTMNeutralNewPeak), nodeTMNeutralG);")
            builder.addLine("}")
            builder.addLine("float3 nodeOutputColor = clamp(nodeTMNeutral, float3(0.0f), float3(1.0f));")
        case "agx":
            builder.addLine(
                "const float3x3 nodeTMRec2020 = float3x3(float3(0.6274f, 0.0691f, 0.0164f), float3(0.3293f, 0.9195f, 0.0880f), float3(0.0433f, 0.0113f, 0.8956f));"
            )
            builder.addLine(
                "const float3x3 nodeTMAgxIn = float3x3(float3(0.856627153315983f, 0.137318972929847f, 0.11189821299995f), float3(0.0951212405381588f, 0.761241990602591f, 0.0767994186031903f), float3(0.0482516061458583f, 0.101439036467562f, 0.811302368396859f));"
            )
            builder.addLine(
                "const float3x3 nodeTMAgxOut = float3x3(float3(1.1271005818144368f, -0.1413297634984383f, -0.14132976349843826f), float3(-0.11060664309660323f, 1.157823702216272f, -0.11060664309660294f), float3(-0.016493938717834573f, -0.016493938717834257f, 1.2519364065950405f));"
            )
            builder.addLine(
                "const float3x3 nodeTMRec2020ToSRGB = float3x3(float3(1.6605f, -0.1246f, -0.0182f), float3(-0.5876f, 1.1329f, -0.1006f), float3(-0.0728f, -0.0083f, 1.1187f));"
            )
            builder.addLine("float3 nodeTMAgx = nodeTMRec2020 * (nodeOutputBase.rgb * \(exposureSnippet));")
            builder.addLine("nodeTMAgx = nodeTMAgxIn * nodeTMAgx;")
            builder.addLine("nodeTMAgx = max(nodeTMAgx, float3(1e-10f));")
            builder.addLine("nodeTMAgx = log2(nodeTMAgx);")
            builder.addLine(
                "nodeTMAgx = clamp((nodeTMAgx - (-12.47393f)) / (4.026069f - (-12.47393f)), float3(0.0f), float3(1.0f));"
            )
            builder.addLine("float3 nodeTMAgx2 = nodeTMAgx * nodeTMAgx;")
            builder.addLine("float3 nodeTMAgx4 = nodeTMAgx2 * nodeTMAgx2;")
            builder.addLine(
                "nodeTMAgx = float3(15.5f) * nodeTMAgx4 * nodeTMAgx2 - float3(40.14f) * nodeTMAgx4 * nodeTMAgx + float3(31.96f) * nodeTMAgx4 - float3(6.868f) * nodeTMAgx2 * nodeTMAgx + float3(0.4298f) * nodeTMAgx2 + float3(0.1191f) * nodeTMAgx - float3(0.00232f);"
            )
            builder.addLine("nodeTMAgx = nodeTMAgxOut * nodeTMAgx;")
            builder.addLine("nodeTMAgx = pow(max(nodeTMAgx, float3(0.0f)), float3(2.2f));")
            builder.addLine("nodeTMAgx = nodeTMRec2020ToSRGB * nodeTMAgx;")
            builder.addLine("float3 nodeOutputColor = clamp(nodeTMAgx, float3(0.0f), float3(1.0f));")
        default:
            builder.addLine("float3 nodeOutputColor = nodeOutputBase.rgb;")
        }
        var finalColor = "nodeOutputColor"
        let space = outputColorSpace.lowercased()
        if space == "srgb" || space == "srgb-transfer" {
            builder.addLine("float3 nodeOutputClamped = clamp(nodeOutputColor, float3(0.0f), float3(1.0f));")
            builder.addLine(
                "float3 nodeOutputSRGB = float3(nodeOutputClamped.x <= 0.0031308f ? 12.92f * nodeOutputClamped.x : 1.055f * pow(nodeOutputClamped.x, 1.0f / 2.4f) - 0.055f, nodeOutputClamped.y <= 0.0031308f ? 12.92f * nodeOutputClamped.y : 1.055f * pow(nodeOutputClamped.y, 1.0f / 2.4f) - 0.055f, nodeOutputClamped.z <= 0.0031308f ? 12.92f * nodeOutputClamped.z : 1.055f * pow(nodeOutputClamped.z, 1.0f / 2.4f) - 0.055f);"
            )
            finalColor = "nodeOutputSRGB"
        }
        return "float4(\(finalColor), nodeOutputBase.a)"
    }
}

/// The material output node that composes fog, output callback, tone mapping, and color space.
@MainActor
public final class WebGLNodeMaterialOutputNode: Node {
    /// The material being built.
    public weak var material: NodeMaterial?
    /// The fragment node replaced during the build.
    public let originalFragmentNode: Node?
    /// The scene fog node, when fog is active.
    public let fogNode: WebGLNodeFogNode?
    /// The builder context.
    public let context: WebGLNodeBuilderContext

    /// Creates a material output node.
    public init(
        material: NodeMaterial,
        originalFragmentNode: Node?,
        fogNode: WebGLNodeFogNode?,
        context: WebGLNodeBuilderContext,
    ) {
        self.material = material
        self.originalFragmentNode = originalFragmentNode
        self.fogNode = fogNode
        self.context = context
        super.init("vec4")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        guard let material else { return "float4(0.0f)" }
        let base: String
        if let originalFragmentNode {
            base = builder.build(originalFragmentNode, "vec4")
        } else {
            let active = material.fragmentNode
            material.fragmentNode = nil
            base = material.generateFragment(builder: builder)
            material.fragmentNode = active
        }
        var outputSnippet = base
        if let fogNode, material.fog {
            outputSnippet = fogNode.apply(to: outputSnippet, builder: builder)
        }
        if context.getOutput != nil {
            let valueNode = WebGLNodeValueNode(outputSnippet, nodeType: "vec4")
            let transformed = context.resolveOutput(valueNode)
            if transformed !== valueNode {
                outputSnippet = builder.build(transformed, "vec4")
            }
        }
        return outputSnippet
    }
}

// MARK: - Program and parameter types

/// A native node program wrapper identified by a unique ID and cache key.
@MainActor
public final class WebGLNodeProgram: Hashable {
    /// The program identifier.
    nonisolated public let id: Int
    /// The program cache key.
    public let cacheKey: String
    /// The generated Metal program.
    public let program: NodeShaderProgram

    private static var nextID = 0

    /// Creates a native node program wrapper.
    public init(cacheKey: String, program: NodeShaderProgram) {
        id = WebGLNodeProgram.nextID
        WebGLNodeProgram.nextID += 1
        self.cacheKey = cacheKey
        self.program = program
    }

    /// The generated Metal source.
    public var source: String { program.source }
    /// The vertex function name.
    public var vertexFunction: String { program.vertexFunction }
    /// The fragment function name.
    public var fragmentFunction: String { program.fragmentFunction }
    /// The uniform field names in declaration order.
    public var uniformNames: [String] { program.uniforms.map(\.name) }
    /// The uniform bindings.
    public var uniformBindings: [NodeUniformBinding] { program.uniforms }
    /// The texture bindings.
    public var textureBindings: [NodeTextureBinding] { program.textures }

    nonisolated public static func == (lhs: WebGLNodeProgram, rhs: WebGLNodeProgram) -> Bool {
        lhs.id == rhs.id
    }

    nonisolated public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

/// Native shader parameters populated by `WebGLNodesHandler.updateShaderParameters(builder:parameters:)`.
///
/// ```js
/// const parameters = {};
/// handler.updateShaderParameters( builder, parameters );
/// ```
///
/// ```swift
/// let parameters = WebGLNodeShaderParameters()
/// handler.updateShaderParameters(builder: builder, parameters: parameters)
/// ```
@MainActor
public final class WebGLNodeShaderParameters {
    /// The native node program.
    public var program: WebGLNodeProgram?
    /// The generated Metal program.
    public var shaderProgram: NodeShaderProgram?
    /// The generated Metal source.
    public var metalSource: String = ""
    /// The vertex function name.
    public var vertexFunction: String = ""
    /// The fragment function name.
    public var fragmentFunction: String = ""
    /// Node uniforms referenced by the program.
    public var uniforms: [String: NodeUniform] = [:]
    /// Uniform names in program order.
    public var uniformsList: [String] = []
    /// Uniform groups for the program.
    public var uniformsGroups: [UniformsGroup] = []
    /// Geometry attributes applied from builder state.
    public var bufferAttributes: [WebGLNodeBufferAttribute] = []
    /// The material output node.
    public var outputNode: Node?
    /// The scene fog node.
    public var fogNode: WebGLNodeFogNode?
    /// The scene environment node.
    public var environmentNode: WebGLNodeEnvironmentNode?
    /// The scene lights node.
    public var lightsNode: WebGLNodeLightsNode?
    /// The geometry used for the build.
    public var geometry: BufferGeometry?

    /// Creates empty shader parameters.
    public init() {}
}

/// Native material properties populated by `WebGLNodesHandler.onUpdateProgram(material:program:materialProperties:)`.
///
/// ```js
/// handler.onUpdateProgram( material, program, properties );
/// ```
///
/// ```swift
/// let properties = WebGLNodeMaterialProperties()
/// handler.onUpdateProgram(material: material, program: "program", materialProperties: properties)
/// ```
@MainActor
public final class WebGLNodeMaterialProperties {
    /// Node uniforms referenced by the active program.
    public var uniforms: [String: NodeUniform] = [:]
    /// Uniform names in program order.
    public var uniformsList: [String] = []
    /// Uniform groups for the active program.
    public var uniformsGroups: [UniformsGroup] = []
    /// The active program key.
    public var currentProgram: AnyHashable?
    /// The active native node program.
    public var program: WebGLNodeProgram?
    /// The active generated Metal program.
    public var shaderProgram: NodeShaderProgram?
    /// The active node builder.
    public var builder: NodeBuilder?
    /// Whether the material requires a program update.
    public var needsUpdate = false

    /// Creates empty material properties.
    public init() {}
}

/// A cached native node program entry.
@MainActor
public final class WebGLNodeCachedProgram {
    /// The program cache key.
    public let programKey: AnyHashable
    /// The builder that created the program.
    public let builder: NodeBuilder
    /// The native node program wrapper.
    public let program: WebGLNodeProgram?
    /// The uniform groups created for the program.
    public let uniformsGroups: [UniformsGroup]
    /// The node uniforms used by the program.
    public var uniforms: [String: NodeUniform]
    /// The uniform order list.
    public var uniformsList: [String]
    /// The nodes updated when the program renders.
    public let updateNodes: [Node]
    /// The material output node.
    public let outputNode: Node?
    /// The scene fog node.
    public let fogNode: WebGLNodeFogNode?
    /// The scene environment node.
    public let environmentNode: WebGLNodeEnvironmentNode?
    /// The scene lights node.
    public let lightsNode: WebGLNodeLightsNode?
    /// The uniform group value bindings.
    var groupBindings: [(uniform: Uniform, node: UniformNode)] = []

    /// Creates a cached program entry.
    public init(
        programKey: AnyHashable,
        builder: NodeBuilder,
        program: WebGLNodeProgram?,
        uniformsGroups: [UniformsGroup],
        uniforms: [String: NodeUniform],
        uniformsList: [String],
        updateNodes: [Node],
        outputNode: Node?,
        fogNode: WebGLNodeFogNode?,
        environmentNode: WebGLNodeEnvironmentNode?,
        lightsNode: WebGLNodeLightsNode?,
    ) {
        self.programKey = programKey
        self.builder = builder
        self.program = program
        self.uniformsGroups = uniformsGroups
        self.uniforms = uniforms
        self.uniformsList = uniformsList
        self.updateNodes = updateNodes
        self.outputNode = outputNode
        self.fogNode = fogNode
        self.environmentNode = environmentNode
        self.lightsNode = lightsNode
    }
}

// MARK: - NodeBuilder support

@MainActor
private final class WebGLNodeBuilderState {
    var scene: Object3D?
    var camera: Object3D?
    var fogNode: Node?
    var environmentNode: Node?
    var lightsNode: Node?
    var uniforms = WebGLNodeBuilderUniforms()
    var uniformGroups: [String: WebGLNodeBuilderUniformGroup] = [:]
    var updateNodes: [Node] = []
    var updateBeforeNodes: [Node] = []
    var bufferAttributes: [WebGLNodeBufferAttribute] = []
    var program: NodeShaderProgram?
    var programWrapper: WebGLNodeProgram?
    var outputNode: Node?
    var metalSource = ""
    var vertexShader = ""
    var fragmentShader = ""
}

extension NodeBuilder {
    private var bridgeState: WebGLNodeBuilderState {
        let key = ObjectIdentifier(self)
        if let state = WebGLNodeBridgeRegistry.builders[key] {
            return state
        }
        let state = WebGLNodeBuilderState()
        WebGLNodeBridgeRegistry.builders[key] = state
        return state
    }

    /// The scene used by this build.
    public var scene: Object3D? {
        get { bridgeState.scene }
        set { bridgeState.scene = newValue }
    }

    /// The camera used by this build.
    public var camera: Object3D? {
        get { bridgeState.camera }
        set { bridgeState.camera = newValue }
    }

    /// The scene fog node used by this build.
    public var fogNode: Node? {
        get { bridgeState.fogNode }
        set { bridgeState.fogNode = newValue }
    }

    /// The scene environment node used by this build.
    public var environmentNode: Node? {
        get { bridgeState.environmentNode }
        set { bridgeState.environmentNode = newValue }
    }

    /// The scene lights node used by this build.
    public var lightsNode: Node? {
        get { bridgeState.lightsNode }
        set { bridgeState.lightsNode = newValue }
    }

    /// Stage-separated uniform entries.
    public var uniforms: WebGLNodeBuilderUniforms {
        get { bridgeState.uniforms }
        set { bridgeState.uniforms = newValue }
    }

    /// Uniform groups collected by key.
    public var uniformGroups: [String: WebGLNodeBuilderUniformGroup] {
        get { bridgeState.uniformGroups }
        set { bridgeState.uniformGroups = newValue }
    }

    /// Nodes updated when the material renders.
    public var updateNodes: [Node] {
        get { bridgeState.updateNodes }
        set { bridgeState.updateNodes = newValue }
    }

    /// Nodes updated before the material renders.
    public var updateBeforeNodes: [Node] {
        get { bridgeState.updateBeforeNodes }
        set { bridgeState.updateBeforeNodes = newValue }
    }

    /// Geometry attributes applied by the build.
    public var bufferAttributes: [WebGLNodeBufferAttribute] {
        get { bridgeState.bufferAttributes }
        set { bridgeState.bufferAttributes = newValue }
    }

    /// The generated Metal program.
    public internal(set) var program: NodeShaderProgram? {
        get { bridgeState.program }
        set {
            bridgeState.program = newValue
            if let newValue {
                bridgeState.programWrapper = WebGLNodeProgram(
                    cacheKey: "\(newValue.vertexFunction):\(newValue.fragmentFunction)",
                    program: newValue,
                )
            }
        }
    }

    /// The native program wrapper for the generated program.
    public var programWrapper: WebGLNodeProgram? {
        bridgeState.programWrapper
    }

    /// The generated material output node.
    public var outputNode: Node? {
        get { bridgeState.outputNode }
        set { bridgeState.outputNode = newValue }
    }

    /// The complete Metal source. This alias keeps the Three.js builder property name.
    public var metalSource: String {
        get { bridgeState.metalSource }
        set { bridgeState.metalSource = newValue }
    }

    /// The vertex-stage Metal source.
    public var vertexShader: String {
        get { bridgeState.vertexShader }
        set { bridgeState.vertexShader = newValue }
    }

    /// The fragment-stage Metal source.
    public var fragmentShader: String {
        get { bridgeState.fragmentShader }
        set { bridgeState.fragmentShader = newValue }
    }

    /// Builds the current material into a Metal program.
    @discardableResult
    public func build() -> NodeShaderProgram? {
        guard let nodeMaterial = material as? NodeMaterial else { return nil }
        let generated = buildProgram(for: nodeMaterial)
        program = generated
        metalSource = generated.source
        let split = webglNodeSplitMetalSource(generated.source)
        vertexShader = split.vertex
        fragmentShader = split.fragment
        return generated
    }

    /// Registers a node handled specially by the native builder.
    public func addNode(_ node: Node) {
        if let shadow = node as? WebGLNodeShadowNode {
            shadow.makeRendererManaged()
        } else if let pmrem = node as? WebGLNodePMREMNode {
            pmrem.connectRendererGeneratorIfNeeded()
        }
    }

    /// Registers a buffer attribute node for geometry updates.
    public func registerBufferAttribute(_ node: BufferAttributeNode) {
        let entries = bridgeState.bufferAttributes
        if let index = entries.firstIndex(where: { $0.name == node.attributeName }) {
            var updated = entries
            updated[index] = WebGLNodeBufferAttribute(
                name: node.attributeName,
                node: node,
                attribute: node.attribute,
            )
            bridgeState.bufferAttributes = updated
        } else {
            bridgeState.bufferAttributes =
                entries + [
                    WebGLNodeBufferAttribute(
                        name: node.attributeName,
                        node: node,
                        attribute: node.attribute,
                    )
                ]
        }
    }

    /// Returns the generated uniform block name for a uniform entry.
    public func getUniformBufferName(_ uniform: WebGLNodeBuilderUniform, _ shaderStage: NodeShaderStage) -> String {
        "\(sanitizeIdentifier(uniform.name))_\(shaderStage.rawValue)Buffer"
    }
}

private func webglNodeSplitMetalSource(_ source: String) -> (vertex: String, fragment: String) {
    if let range = source.range(of: "\nfragment ") ?? source.range(of: "fragment float4 ") {
        let prefix = String(source[..<range.lowerBound])
        let suffix = String(source[range.lowerBound...])
        return (prefix.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? source : prefix, suffix)
    }
    return (source, source)
}
@ThreeMemberwiseInit

// MARK: - Scene context

/// A render frame recorded by `WebGLNodesHandler.renderStart(scene:camera:targetScene:)`.
@MainActor
public struct WebGLNodeRenderFrame {
    /// The scene context.
    public let sceneContext: WebGLNodeSceneContext
    /// The camera used by the frame.
    public let camera: Object3D
}

/// Reusable scene nodes for fog, environment, and lights.
@MainActor
public final class WebGLNodeSceneContext {
    /// The target scene.
    public let scene: Object3D
    /// The renderer adapter.
    public weak var renderer: (any WebGLNodesRenderer)?
    /// The lights node for the scene.
    public let lightsNode: WebGLNodeLightsNode
    /// The fog node for the scene.
    public var fogNode: WebGLNodeFogNode?
    /// The environment node for the scene.
    public var environmentNode: WebGLNodeEnvironmentNode?
    /// The previous scene fog object.
    public var prevFog: AnyObject?
    /// The previous scene environment texture.
    public var prevEnvironment: Texture?

    /// Creates a scene context.
    public init(scene: Object3D, renderer: (any WebGLNodesRenderer)? = nil) {
        self.scene = scene
        self.renderer = renderer
        lightsNode = WebGLNodeLightsNode()
        refreshLightsFromScene()
    }

    /// Returns the combined cache key for lights, environment, and fog.
    public func getCacheKey() -> Int {
        let lightsHash = lightsNode.getCacheKey()
        let envHash = environmentNode?.getCacheKey() ?? 0
        let fogHash = fogNode?.getCacheKey() ?? 0
        return hashArray([lightsHash, envHash, fogHash])
    }

    /// Updates the fog and environment nodes from the scene.
    public func update() {
        let fogObject = webglNodeReflectedChild("fog", in: scene) as AnyObject?
        let previousFog = prevFog
        let fogChanged = previousFog.map(ObjectIdentifier.init) != fogObject.map(ObjectIdentifier.init)
        if fogChanged {
            fogNode = getFogNode()
            prevFog = fogObject
        } else if let fogNode, let descriptor = fogDescriptor() {
            fogNode.setValues(
                color: descriptor.color,
                near: descriptor.near,
                far: descriptor.far,
                density: descriptor.density,
            )
        }

        let environment = webglNodeReflectedChild("environment", in: scene) as? Texture
        let environmentChanged = prevEnvironment !== environment
        if environmentChanged {
            environmentNode = getEnvironmentNode()
            prevEnvironment = environment
        } else if let environmentNode {
            let intensity = webglNodeFloat(webglNodeReflectedChild("environmentIntensity", in: scene)) ?? 1
            environmentNode.setIntensity(intensity)
        }
    }

    /// Creates a fog node from the current scene fog.
    public func getFogNode() -> WebGLNodeFogNode? {
        guard let descriptor = fogDescriptor() else { return nil }
        return WebGLNodeFogNode(
            kind: descriptor.kind,
            color: descriptor.color,
            near: descriptor.near,
            far: descriptor.far,
            density: descriptor.density,
        )
    }

    /// Creates an environment node from the current scene environment.
    public func getEnvironmentNode() -> WebGLNodeEnvironmentNode? {
        guard let texture = webglNodeReflectedChild("environment", in: scene) as? Texture else {
            return nil
        }
        let intensity = webglNodeFloat(webglNodeReflectedChild("environmentIntensity", in: scene)) ?? 1
        return WebGLNodeEnvironmentNode(texture: texture, intensity: intensity)
    }

    /// Collects visible lights from the scene and assigns them to the lights node.
    public func refreshLightsFromScene() {
        var lights: [Object3D] = []
        scene.traverseVisible { object in
            guard object !== scene, WebGLNodeLightInfo.kind(for: object) != nil else { return }
            lights.append(object)
        }
        lightsNode.setLights(lights)
    }

    private func fogDescriptor() -> (
        kind: WebGLNodeFogNode.Kind, color: Color, near: CGFloat, far: CGFloat, density: CGFloat
    )? {
        guard let fog = webglNodeReflectedChild("fog", in: scene) else { return nil }
        let typeName = String(describing: Swift.type(of: fog))
        let color = (webglNodeReflectedChild("color", in: fog) as? Color) ?? Color(0xffffff)
        let near = webglNodeFloat(webglNodeReflectedChild("near", in: fog)) ?? 1
        let far = webglNodeFloat(webglNodeReflectedChild("far", in: fog)) ?? 1000
        let density = webglNodeFloat(webglNodeReflectedChild("density", in: fog)) ?? 0.00025
        if typeName.contains("FogExp2") || webglNodeReflectedChild("density", in: fog) != nil {
            return (.exp2, color, near, far, density)
        }
        return (.linear, color, near, far, density)
    }
}

// MARK: - Handler

/// A compatibility adapter that builds and updates native node materials for the Metal renderer.
///
/// `WebGLNodesHandler` keeps the Three.js method surface and builds native `NodeShaderProgram`
/// values. It does not generate WebGL shader source.
///
/// ```js
/// const handler = new WebGLNodesHandler();
/// handler.setRenderer( renderer );
/// handler.renderStart( scene, camera );
/// ```
///
/// ```swift
/// let handler = WebGLNodesHandler()
/// handler.setRenderer(renderer)
/// handler.renderStart(scene, camera: camera)
/// ```
@MainActor
public final class WebGLNodesHandler {
    /// The node frame shared by all node updates.
    public let nodeFrame: NodeFrame
    /// The renderer adapter, when a renderer is set.
    public private(set) var renderer: (any WebGLNodesRenderer)?
    /// Scene contexts keyed by scene object identity.
    public private(set) var sceneContexts: [ObjectIdentifier: WebGLNodeSceneContext] = [:]
    /// Cached programs keyed by material identity and program key.
    public private(set) var programCache: [ObjectIdentifier: [AnyHashable: WebGLNodeCachedProgram]] = [:]
    /// The active render stack.
    public private(set) var renderStack: [WebGLNodeRenderFrame] = []

    private var cacheKeyOverride: String?
    private var lastMaterial: NodeMaterial?
    private var lastObjectHashValue = ""

    /// Creates a handler.
    public init() {
        nodeFrame = NodeFrame()
    }

    /// Sets the renderer used by the handler.
    ///
    /// The method accepts `MetalRenderer` or any object with renderer state.
    public func setRenderer(_ renderer: AnyObject?) {
        guard let renderer else {
            self.renderer = nil
            nodeFrame.renderer = nil
            return
        }
        let adapter: any WebGLNodesRenderer
        if let conforming = renderer as? any WebGLNodesRenderer {
            adapter = conforming
        } else {
            adapter = WebGLNodeRendererAdapter(rendererObject: renderer)
        }
        self.renderer = adapter
        nodeFrame.renderer = adapter
    }

    /// Returns whether the renderer supports a compatibility feature.
    public func hasCompatibility(_ name: String) -> Bool {
        if name == Compatibility.TEXTURE_COMPARE || name == Compatibility.textureCompare || name == "textureCompare" {
            return renderer?.supportsTextureCompare ?? true
        }
        return false
    }

    /// Returns the renderer cache key or the value set by `setCacheKey(_:)`.
    public func getCacheKey() -> String {
        if let cacheKeyOverride { return cacheKeyOverride }
        return renderer?.cacheKey ?? ""
    }

    /// Sets a cache key override used by this handler.
    public func setCacheKey(_ cacheKey: String?) {
        cacheKeyOverride = cacheKey
    }

    /// Returns the combined material, scene, renderer, and object cache key.
    public func customProgramCacheKey() -> String {
        if let material = nodeFrame.material as? NodeMaterial ?? lastMaterial {
            return customProgramCacheKey(for: material)
        }
        return "WebGLNodesHandler\(getCacheKey())"
    }

    /// Returns the combined cache key for a material.
    public func customProgramCacheKey(for material: NodeMaterial) -> String {
        let materialHash = material.customProgramCacheKey()
        let sceneContext =
            renderStack.last?.sceneContext
            ?? sceneContexts.values.first(where: { $0.scene === nodeFrame.scene })
        let sceneHash = sceneContext?.getCacheKey() ?? 0
        let rendererHash = getCacheKey()
        let objectHash = getObjectHash(nodeFrame.object)
        return "\(materialHash)\(sceneHash)\(rendererHash)\(objectHash)"
    }

    /// Returns the combined cache key for any material.
    public func customProgramCacheKey(for material: Material) -> String {
        if let nodeMaterial = material as? NodeMaterial {
            return customProgramCacheKey(for: nodeMaterial)
        }
        return "\(material.customProgramCacheKey())\(getCacheKey())\(getObjectHash(nodeFrame.object))"
    }

    /// Returns the object parameter hash used by the program cache key.
    public func getObjectHash(_ object: Object3D?) -> String {
        String(describing: object?.receiveShadow ?? false)
    }

    /// Returns the output node transform applied to material outputs.
    public func getOutputCallback(_ outputNode: Node) -> Node {
        WebGLNodeOutputNode(
            node: outputNode,
            toneMapping: renderer?.toneMappingKey ?? "noToneMapping",
            outputColorSpace: renderer?.outputColorSpaceKey ?? "srgb",
            exposure: renderer?.toneMappingExposure ?? 1,
        )
    }

    /// Processes a material disposal by disposing its uniform groups and programs.
    public func onDisposeMaterialCallback(_ material: Material) {
        let key = ObjectIdentifier(material)
        if let programs = programCache.removeValue(forKey: key) {
            for entry in programs.values {
                for group in entry.uniformsGroups {
                    group.dispose()
                }
            }
        }
        if let state = WebGLNodeBridgeRegistry.materials[key] {
            if let listener = state.disposeListener {
                material.removeEventListener("dispose", listener)
            }
            state.disposeListener = nil
            state.latestBuilder = nil
            state.currentProgramKey = nil
            state.uniformsGroups = []
        }
    }

    /// Runs the before-render callback for a material.
    public func onBeforeRenderCallback(
        renderer: Any?,
        scene: Any?,
        camera: Any?,
        geometry: Any?,
        object: Any?,
    ) {
        guard let material = nodeFrame.material else { return }
        nodeFrame.material = material
        nodeFrame.object = object as? Object3D
        self.renderer?.advanceRenderFrame()
        if let nodeMaterial = material as? NodeMaterial,
            let state = WebGLNodeBridgeRegistry.materials[ObjectIdentifier(nodeMaterial)],
            let programKey = state.currentProgramKey,
            let cached = programCache[ObjectIdentifier(nodeMaterial)]?[programKey]
        {
            refreshCachedProgram(cached)
            updateNodes(cached.updateNodes)
        }
        let objectHash = getObjectHash(object as? Object3D)
        if lastObjectHashValue != objectHash {
            lastObjectHashValue = objectHash
            material.needsUpdate = true
        }
    }

    /// Starts a render pass for a scene and camera.
    public func renderStart(scene: Object3D, camera: Object3D, targetScene: Object3D? = nil) {
        nodeFrame.update()
        nodeFrame.camera = camera
        let resolvedTarget = targetScene ?? scene
        nodeFrame.scene = resolvedTarget
        nodeFrame.frameId += 1

        let key = ObjectIdentifier(resolvedTarget)
        let context: WebGLNodeSceneContext
        if let existing = sceneContexts[key] {
            context = existing
            context.renderer = renderer
        } else {
            context = WebGLNodeSceneContext(scene: resolvedTarget, renderer: renderer)
            sceneContexts[key] = context
        }
        renderer?.beginRender(resolvedTarget)
        context.update()
        context.refreshLightsFromScene()
        renderStack.append(WebGLNodeRenderFrame(sceneContext: context, camera: camera))
    }

    /// Starts a render pass with the Three.js argument order.
    public func renderStart(_ scene: Object3D, camera: Object3D, targetScene: Object3D? = nil) {
        renderStart(scene: scene, camera: camera, targetScene: targetScene)
    }

    /// Sets the lights for the current render frame.
    public func updateLights(_ lights: [Object3D]) {
        guard let frame = renderStack.last else { return }
        frame.sceneContext.lightsNode.setLights(lights)
    }

    /// Ends the current render pass.
    public func renderEnd() {
        guard let frame = renderStack.popLast() else { return }
        renderer?.finishRender(frame.sceneContext.scene)
        if let previous = renderStack.last {
            nodeFrame.camera = previous.camera
            nodeFrame.scene = previous.sceneContext.scene
        }
    }

    /// Associates an object and material with the node frame.
    public func setObject(_ object: Object3D?, material: NodeMaterial) {
        nodeFrame.object = object
        lastMaterial = material
        installMaterialCallbacks(material)
    }

    /// Associates an object and material with the node frame.
    public func setObject(_ object: Object3D?, material: Material) {
        if let nodeMaterial = material as? NodeMaterial {
            setObject(object, material: nodeMaterial)
            return
        }
        nodeFrame.object = object
        lastMaterial = nil
        material.onBeforeRender = { [weak self] _, _, _, _, objectValue, _ in
            self?.nodeFrame.object = objectValue as? Object3D
            self?.nodeFrame.material = material
        }
    }

    /// Builds a native node material program and updates shader parameters and geometry attributes.
    @discardableResult
    public func build(
        material: NodeMaterial,
        object: Object3D?,
        parameters: WebGLNodeShaderParameters,
    ) -> NodeBuilder {
        let geometry = parameters.geometry ?? webglNodeGeometry(from: object)
        parameters.geometry = geometry
        let frame = frameForBuild(object: object)
        let sceneContext = frame.sceneContext
        let camera = frame.camera

        nodeFrame.material = material
        nodeFrame.object = object

        let builder = NodeBuilder(material: material, geometry: geometry)
        builder.scene = sceneContext.scene
        builder.camera = camera
        builder.fogNode = sceneContext.fogNode
        builder.environmentNode = sceneContext.environmentNode
        builder.lightsNode = sceneContext.lightsNode
        builder.context = WebGLNodeBuilderContext()
        builder.context.getOutput = { [weak self] outputNode in
            guard let self else { return outputNode }
            return self.getOutputCallback(outputNode)
        }

        let originalFragmentNode = material.fragmentNode
        let fogNode = material.fog ? sceneContext.fogNode : nil
        let outputNode = WebGLNodeMaterialOutputNode(
            material: material,
            originalFragmentNode: originalFragmentNode,
            fogNode: fogNode,
            context: builder.context,
        )
        material.fragmentNode = outputNode
        defer { material.fragmentNode = originalFragmentNode }

        let program = builder.buildProgram(for: material)
        builder.program = program
        builder.outputNode = outputNode
        builder.metalSource = program.source
        let split = webglNodeSplitMetalSource(program.source)
        builder.vertexShader = split.vertex
        builder.fragmentShader = split.fragment

        let roots = materialRoots(material, originalFragmentNode: originalFragmentNode)
        let allNodes = collectNodes(roots: roots, builder: builder, sceneContext: sceneContext)
        populateBuilderState(
            builder: builder,
            material: material,
            program: program,
            roots: roots,
            allNodes: allNodes,
        )
        for node in allNodes {
            builder.addNode(node)
        }
        for node in builder.updateBeforeNodes {
            nodeFrame.updateBeforeNode(node)
        }
        updateShaderParameters(builder: builder, parameters: parameters)
        updateGeometryAttributes(builder: builder, geometry: geometry)

        nodeFrame.material = material
        nodeFrame.object = object
        material.latestBuilder = builder
        installMaterialCallbacks(material)
        installDisposeListener(material)
        lastMaterial = material
        refreshCachedProgramsIfNeeded(for: material, builder: builder)
        updateNodes(builder.updateNodes)
        return builder
    }

    /// Builds a material through a base material reference.
    @discardableResult
    public func build(
        material: Material,
        object: Object3D?,
        parameters: WebGLNodeShaderParameters,
    ) -> NodeBuilder? {
        guard let nodeMaterial = material as? NodeMaterial else { return nil }
        return build(material: nodeMaterial, object: object, parameters: parameters)
    }

    /// Builds a native node material program using an inout parameter reference.
    @discardableResult
    public func build(
        material: NodeMaterial,
        object: Object3D?,
        parameters: inout WebGLNodeShaderParameters,
    ) -> NodeBuilder {
        build(material: material, object: object, parameters: parameters)
    }

    /// Adds builder buffer attributes to a geometry and disposes the geometry for re-upload.
    public func updateGeometryAttributes(builder: NodeBuilder, geometry: BufferGeometry?) {
        guard let geometry else { return }
        var changed = false
        for entry in builder.bufferAttributes {
            guard let attribute = entry.attribute else { continue }
            let existing = geometry.attributes[entry.name]
            if existing !== attribute {
                geometry.setAttribute(entry.name, attribute)
                attribute.needsUpdate = true
                changed = true
            }
        }
        if changed {
            geometry.dispose()
        }
    }

    /// Populates native shader parameters from a builder.
    public func updateShaderParameters(builder: NodeBuilder, parameters: WebGLNodeShaderParameters) {
        let program = builder.program
        parameters.shaderProgram = program
        if let program {
            if let wrapper = builder.programWrapper {
                parameters.program = wrapper
            } else {
                let wrapper = WebGLNodeProgram(
                    cacheKey: "\(program.vertexFunction):\(program.fragmentFunction)",
                    program: program,
                )
                parameters.program = wrapper
            }
            parameters.metalSource = program.source
            parameters.vertexFunction = program.vertexFunction
            parameters.fragmentFunction = program.fragmentFunction
        } else {
            parameters.metalSource = builder.metalSource
            parameters.vertexFunction =
                builder.vertexShader.isEmpty ? "nodeMaterialVertex" : program?.vertexFunction ?? "nodeMaterialVertex"
            parameters.fragmentFunction =
                builder.fragmentShader.isEmpty
                ? "nodeMaterialFragment" : program?.fragmentFunction ?? "nodeMaterialFragment"
        }
        parameters.outputNode = builder.outputNode
        parameters.fogNode = builder.fogNode as? WebGLNodeFogNode
        parameters.environmentNode = builder.environmentNode as? WebGLNodeEnvironmentNode
        parameters.lightsNode = builder.lightsNode as? WebGLNodeLightsNode
        parameters.bufferAttributes = builder.bufferAttributes
        parameters.uniforms = makeDefaultNodeUniforms(for: builder, parameters: parameters)
        parameters.uniformsList = generateUniformsList(
            program: program ?? builder.program,
            uniforms: parameters.uniforms,
        )
        parameters.uniformsGroups = collectUniformsGroups(builder: builder)
    }

    /// Populates native shader parameters using an inout parameter reference.
    public func updateShaderParameters(builder: NodeBuilder, parameters: inout WebGLNodeShaderParameters) {
        updateShaderParameters(builder: builder, parameters: parameters)
    }

    /// Collects uniform groups for a builder.
    public func collectUniformsGroups(builder: NodeBuilder) -> [UniformsGroup] {
        var result: [UniformsGroup] = []
        for key in builder.uniformGroups.keys.sorted() {
            guard let group = builder.uniformGroups[key] else { continue }
            let uniformsGroup = UniformsGroup()
            uniformsGroup.name = key
            for entry in group.uniforms {
                guard let node = entry.uniformNode else { continue }
                let uniform = Uniform(node.value)
                uniformsGroup.add(uniform)
            }
            result.append(uniformsGroup)
        }
        for stage in [NodeShaderStage.vertex, NodeShaderStage.fragment] {
            for entry in builder.uniforms[stage] where entry.type == "buffer" {
                let group = UniformsGroup()
                group.name = builder.getUniformBufferName(entry, stage)
                group.add(Uniform(entry.uniformNode?.value ?? 0))
                result.append(group)
            }
        }
        return result
    }

    /// Updates nodes for a render pass.
    public func updateNodes(_ updateNodes: [Node]) {
        nodeFrame.renderId += 1
        for node in updateNodes {
            nodeFrame.updateNode(node)
        }
    }

    /// Processes program update state and caches the program for the material.
    public func onUpdateProgram(
        material: NodeMaterial,
        program: AnyHashable,
        materialProperties: WebGLNodeMaterialProperties,
    ) {
        let materialKey = ObjectIdentifier(material)
        var programs = programCache[materialKey] ?? [:]
        let cached: WebGLNodeCachedProgram
        if let existing = programs[program] {
            cached = existing
        } else {
            if material.latestBuilder == nil {
                let parameters = WebGLNodeShaderParameters()
                build(material: material, object: nodeFrame.object, parameters: parameters)
            }
            guard let builder = material.latestBuilder else { return }
            let groups = collectUniformsGroups(builder: builder)
            let uniforms =
                materialProperties.uniforms.isEmpty
                ? makeDefaultNodeUniforms(for: builder, parameters: nil)
                : materialProperties.uniforms
            let list = generateUniformsList(program: builder.program, uniforms: uniforms)
            cached = WebGLNodeCachedProgram(
                programKey: program,
                builder: builder,
                program: builder.programWrapper,
                uniformsGroups: groups,
                uniforms: uniforms,
                uniformsList: list,
                updateNodes: builder.updateNodes,
                outputNode: builder.outputNode,
                fogNode: builder.fogNode as? WebGLNodeFogNode,
                environmentNode: builder.environmentNode as? WebGLNodeEnvironmentNode,
                lightsNode: builder.lightsNode as? WebGLNodeLightsNode,
            )
            cached.groupBindings = makeGroupBindings(groups: groups, builder: builder)
            programs[program] = cached
            programCache[materialKey] = programs
        }
        refreshCachedProgram(cached)
        materialProperties.uniformsGroups = cached.uniformsGroups
        materialProperties.uniforms = cached.uniforms
        materialProperties.uniformsList = cached.uniformsList
        materialProperties.currentProgram = program
        materialProperties.program = cached.program
        materialProperties.shaderProgram = cached.builder.program
        materialProperties.builder = cached.builder
        materialProperties.needsUpdate = false
        material.uniformsGroups = cached.uniformsGroups
        let state = materialState(for: material)
        state.currentProgramKey = program
        updateNodes(cached.updateNodes)
    }

    /// Processes a program update using a native program wrapper.
    public func onUpdateProgram(
        material: NodeMaterial,
        program: WebGLNodeProgram,
        materialProperties: WebGLNodeMaterialProperties,
    ) {
        onUpdateProgram(material: material, program: AnyHashable(program), materialProperties: materialProperties)
    }

    /// Advances the render frame counter by one.
    public func updateRenderFrame() {
        renderer?.advanceRenderFrame()
    }

    /// Removes all cached programs and disposes their uniform groups.
    public func dispose() {
        for (materialKey, programs) in programCache {
            for entry in programs.values {
                for group in entry.uniformsGroups {
                    group.dispose()
                }
            }
            if let state = WebGLNodeBridgeRegistry.materials[materialKey],
                let listener = state.disposeListener,
                let builder = state.latestBuilder,
                let material = builder.material
            {
                material.removeEventListener("dispose", listener)
                state.disposeListener = nil
            }
        }
        programCache.removeAll()
        renderStack.removeAll()
    }

    // MARK: - Internal helpers

    private func materialRoots(_ material: NodeMaterial, originalFragmentNode: Node?) -> [Node] {
        var roots: [Node] = []
        if let originalFragmentNode { roots.append(originalFragmentNode) }
        let optionalNodes: [Node?] = [
            material.vertexNode,
            material.positionNode,
            material.colorNode,
            material.opacityNode,
            material.normalNode,
            material.alphaTestNode,
            material.maskNode,
            material.aoNode,
            material.contextNode,
        ]
        for node in optionalNodes {
            if let node { roots.append(node) }
        }
        return roots
    }

    private func collectNodes(
        roots: [Node],
        builder: NodeBuilder,
        sceneContext: WebGLNodeSceneContext,
    ) -> [Node] {
        var result: [Node] = []
        var seen: Set<ObjectIdentifier> = []
        func visit(_ node: Node) {
            node.traverse { current in
                let key = ObjectIdentifier(current)
                if seen.insert(key).inserted {
                    result.append(current)
                }
            }
        }
        for root in roots { visit(root) }
        if let fogNode = sceneContext.fogNode { visit(fogNode) }
        if let environmentNode = sceneContext.environmentNode { visit(environmentNode) }
        visit(sceneContext.lightsNode)
        for shadow in sceneContext.lightsNode.shadowNodes { visit(shadow) }
        return result
    }

    private func populateBuilderState(
        builder: NodeBuilder,
        material: NodeMaterial,
        program: NodeShaderProgram,
        roots: [Node],
        allNodes: [Node],
    ) {
        var vertexRoots: [Node] = []
        if let vertexNode = material.vertexNode { vertexRoots.append(vertexNode) }
        if let positionNode = material.positionNode { vertexRoots.append(positionNode) }
        if let contextNode = material.contextNode { vertexRoots.append(contextNode) }

        var fragmentRoots: [Node] = []
        let fragmentOptional: [Node?] = [
            material.colorNode,
            material.opacityNode,
            material.normalNode,
            material.fragmentNode,
            material.alphaTestNode,
            material.maskNode,
            material.aoNode,
        ]
        for node in fragmentOptional {
            if let node { fragmentRoots.append(node) }
        }

        var vertexNodes: Set<ObjectIdentifier> = []
        for root in vertexRoots {
            root.traverse { vertexNodes.insert(ObjectIdentifier($0)) }
        }
        var fragmentNodes: Set<ObjectIdentifier> = []
        for root in fragmentRoots {
            root.traverse { fragmentNodes.insert(ObjectIdentifier($0)) }
        }

        var uniforms = WebGLNodeBuilderUniforms()
        var nodeUniformByNode: [ObjectIdentifier: NodeUniform] = [:]
        var uniformNodeByField: [String: UniformNode] = [:]
        var entryNames: Set<String> = []

        func nodeUniform(for uniformNode: UniformNode, name: String, type: String) -> NodeUniform {
            let key = ObjectIdentifier(uniformNode)
            if let existing = nodeUniformByNode[key] {
                existing.name = name
                existing.type = type
                existing.value = uniformNode.value
                return existing
            }
            let created = NodeUniform(name: name, type: type, node: uniformNode, value: uniformNode.value)
            nodeUniformByNode[key] = created
            return created
        }

        func appendEntry(
            name: String,
            type: String,
            stage: NodeShaderStage,
            uniformNode: UniformNode?,
            builtin: String?,
        ) {
            if uniformNode != nil, uniformNodeByField[name] != nil {
                return
            }
            let nodeUniform = uniformNode.map { nodeUniform(for: $0, name: name, type: type) }
            let entry = WebGLNodeBuilderUniform(
                name: name,
                type: type,
                stage: stage,
                node: nodeUniform,
                uniformNode: uniformNode,
            )
            if uniformNode != nil || builtin == nil {
                entryNames.insert(name)
            }
            if stage == .vertex {
                uniforms.vertex.append(entry)
            } else if stage == .fragment {
                uniforms.fragment.append(entry)
            }
            if let uniformNode {
                uniformNodeByField[name] = uniformNode
            }
        }

        for binding in program.uniforms {
            let stage: NodeShaderStage
            if let uniformNode = binding.node {
                let key = ObjectIdentifier(uniformNode)
                let inVertex = vertexNodes.contains(key)
                let inFragment = fragmentNodes.contains(key)
                if inVertex && inFragment {
                    let uniform = nodeUniform(for: uniformNode, name: binding.name, type: binding.type)
                    let entryVertex = WebGLNodeBuilderUniform(
                        name: binding.name,
                        type: binding.type,
                        stage: .vertex,
                        node: uniform,
                        uniformNode: uniformNode,
                    )
                    let entryFragment = WebGLNodeBuilderUniform(
                        name: binding.name,
                        type: binding.type,
                        stage: .fragment,
                        node: uniform,
                        uniformNode: uniformNode,
                    )
                    uniforms.vertex.append(entryVertex)
                    uniforms.fragment.append(entryFragment)
                    uniformNodeByField[binding.name] = uniformNode
                    entryNames.insert(binding.name)
                    continue
                }
                stage = inVertex ? .vertex : (inFragment ? .fragment : .fragment)
                appendEntry(
                    name: binding.name,
                    type: binding.type,
                    stage: stage,
                    uniformNode: uniformNode,
                    builtin: binding.builtinName,
                )
            } else {
                stage = binding.builtinName == "cameraPosition" ? .fragment : .vertex
                appendEntry(
                    name: binding.name,
                    type: binding.type,
                    stage: stage,
                    uniformNode: nil,
                    builtin: binding.builtinName,
                )
            }
        }

        let extraUniformNodes = extraUniformNodes(builder: builder)
        for uniformNode in extraUniformNodes {
            let key = ObjectIdentifier(uniformNode)
            if nodeUniformByNode[key] != nil { continue }
            let name =
                uniformNode.uniformName.isEmpty
                ? (uniformNode.name.isEmpty ? "nodeUniform\(uniforms.fragment.count)" : uniformNode.name)
                : uniformNode.uniformName
            if entryNames.contains(name) { continue }
            let type = uniformNode.getNodeType(builder)
            appendEntry(
                name: name,
                type: type,
                stage: .fragment,
                uniformNode: uniformNode,
                builtin: nil,
            )
        }

        builder.uniforms = uniforms
        builder.uniformGroups = makeUniformGroups(
            builder: builder,
            allNodes: allNodes,
            uniformNodeByField: uniformNodeByField,
        )

        var bufferAttributes: [WebGLNodeBufferAttribute] = builder.bufferAttributes
        var seenAttributeNames = Set(bufferAttributes.map(\.name))
        for node in allNodes {
            if let bufferNode = node as? BufferAttributeNode, !seenAttributeNames.contains(bufferNode.attributeName) {
                bufferAttributes.append(
                    WebGLNodeBufferAttribute(
                        name: bufferNode.attributeName,
                        node: bufferNode,
                        attribute: bufferNode.attribute,
                    )
                )
                seenAttributeNames.insert(bufferNode.attributeName)
            }
        }
        builder.bufferAttributes = bufferAttributes

        var updates: [Node] = []
        var updatesBefore: [Node] = []
        var seenUpdates: Set<ObjectIdentifier> = []
        for node in allNodes {
            let key = ObjectIdentifier(node)
            if node.getUpdateType(nodeFrame) != .none, seenUpdates.insert(key).inserted {
                updates.append(node)
            }
            if node.getUpdateBeforeType(nodeFrame) != .none {
                updatesBefore.append(node)
            }
        }
        builder.updateNodes = updates
        builder.updateBeforeNodes = updatesBefore
    }

    private func extraUniformNodes(builder: NodeBuilder) -> [UniformNode] {
        var result: [UniformNode] = []
        var seen: Set<ObjectIdentifier> = []
        func add(_ node: UniformNode) {
            if seen.insert(ObjectIdentifier(node)).inserted {
                result.append(node)
            }
        }
        if let fogNode = builder.fogNode as? WebGLNodeFogNode {
            add(fogNode.colorUniform)
            add(fogNode.nearUniform)
            add(fogNode.farUniform)
            add(fogNode.densityUniform)
        }
        if let environmentNode = builder.environmentNode as? WebGLNodeEnvironmentNode {
            add(environmentNode.intensityUniform)
        }
        if let lightsNode = builder.lightsNode as? WebGLNodeLightsNode {
            add(lightsNode.ambientColorUniform)
            for node in lightsNode.uniformNodes {
                add(node)
            }
        }
        return result
    }

    private func makeUniformGroups(
        builder: NodeBuilder,
        allNodes: [Node],
        uniformNodeByField: [String: UniformNode],
    ) -> [String: WebGLNodeBuilderUniformGroup] {
        var groups: [String: WebGLNodeBuilderUniformGroup] = [:]
        for entry in builder.uniforms.all {
            guard let uniformNode = entry.uniformNode else { continue }
            let name = uniformNode.groupNode.groupName
            if let group = groups[name] {
                if !group.uniforms.contains(where: { $0.name == entry.name }) {
                    group.uniforms.append(entry)
                }
            } else {
                groups[name] = WebGLNodeBuilderUniformGroup(name: name, uniforms: [entry])
            }
        }
        return groups
    }

    private func makeDefaultNodeUniforms(
        for builder: NodeBuilder,
        parameters: WebGLNodeShaderParameters?,
    ) -> [String: NodeUniform] {
        var uniforms: [String: NodeUniform] = [:]
        uniforms["fogColor"] = NodeUniform(
            name: "fogColor",
            type: "color",
            value: parameters?.fogNode?.color ?? Color(0xffffff),
        )
        uniforms["fogNear"] = NodeUniform(
            name: "fogNear",
            type: "float",
            value: parameters?.fogNode?.near ?? CGFloat(0),
        )
        uniforms["fogFar"] = NodeUniform(
            name: "fogFar",
            type: "float",
            value: parameters?.fogNode?.far ?? CGFloat(0),
        )
        uniforms["fogDensity"] = NodeUniform(
            name: "fogDensity",
            type: "float",
            value: parameters?.fogNode?.density ?? CGFloat(0),
        )
        uniforms["envMapIntensity"] = NodeUniform(
            name: "envMapIntensity",
            type: "float",
            value: parameters?.environmentNode?.intensity ?? CGFloat(0),
        )
        for (name, uniform) in UniformsLib.lights {
            let type = webglNodeType(of: uniform.value)
            uniforms[name] = NodeUniform(name: name, type: type, value: uniform.value)
        }
        for entry in builder.uniforms.all {
            if let nodeUniform = entry.node {
                nodeUniform.value = entry.uniformNode?.value ?? nodeUniform.value
                uniforms[entry.name] = nodeUniform
            }
        }
        return uniforms
    }

    private func webglNodeType(of value: Any) -> String {
        if value is Color { return "color" }
        if value is CGFloat { return "float" }
        if value is Int { return "int" }
        if value is Vector2 { return "vec2" }
        if value is Vector3 { return "vec3" }
        if value is Vector4 { return "vec4" }
        if value is Matrix3 { return "mat3" }
        if value is Matrix4 { return "mat4" }
        if value is [Any] || value is [Color] || value is [CGFloat] { return "array" }
        return "float"
    }

    /// Generates the ordered list of uniform names referenced by a program.
    public func generateUniformsList(program: NodeShaderProgram?, uniforms: [String: NodeUniform]) -> [String] {
        guard let program else {
            return uniforms.keys.sorted()
        }
        return program.uniforms.map(\.name).filter { uniforms[$0] != nil }
    }

    private func frameForBuild(object: Object3D?) -> (sceneContext: WebGLNodeSceneContext, camera: Object3D) {
        if let frame = renderStack.last {
            return (frame.sceneContext, frame.camera)
        }
        var root: Object3D? = object
        while let parent = root?.parent {
            root = parent
        }
        let scene = root ?? Object3D()
        let key = ObjectIdentifier(scene)
        let context: WebGLNodeSceneContext
        if let existing = sceneContexts[key] {
            context = existing
            context.renderer = renderer
        } else {
            context = WebGLNodeSceneContext(scene: scene, renderer: renderer)
            sceneContexts[key] = context
        }
        context.update()
        context.refreshLightsFromScene()
        return (context, nodeFrame.camera ?? scene)
    }

    private func webglNodeGeometry(from object: Object3D?) -> BufferGeometry? {
        guard let object else { return nil }
        return webglNodeReflectedChild("geometry", in: object) as? BufferGeometry
    }

    private func installMaterialCallbacks(_ material: NodeMaterial) {
        let state = materialState(for: material)
        material.onBeforeRender = { [weak self, weak material] _, _, _, _, objectValue, _ in
            guard let self, let material else { return }
            self.nodeFrame.material = material
            self.nodeFrame.object = objectValue as? Object3D
            self.renderer?.advanceRenderFrame()
            if let cached = self.currentCachedProgram(for: material) {
                self.refreshCachedProgram(cached)
                self.updateNodes(cached.updateNodes)
            }
            let hash = self.getObjectHash(objectValue as? Object3D)
            if state.prevObjectHash != hash {
                state.prevObjectHash = hash
                material.needsUpdate = true
            }
            self.lastObjectHashValue = hash
        }
        state.callbacksInstalled = true
    }

    private func installDisposeListener(_ material: NodeMaterial) {
        let state = materialState(for: material)
        guard state.disposeListener == nil else { return }
        var listener: EventListener?
        let eventListener = EventListener { [weak self, weak material] _ in
            guard let self, let material else { return }
            if let listener {
                self.onDisposeMaterialCallback(material)
                _ = listener
            }
        }
        listener = material.addEventListener("dispose", eventListener)
        state.disposeListener = listener
    }

    private func materialState(for material: NodeMaterial) -> WebGLNodeMaterialBridgeState {
        let key = ObjectIdentifier(material)
        if let state = WebGLNodeBridgeRegistry.materials[key] {
            return state
        }
        let state = WebGLNodeMaterialBridgeState()
        WebGLNodeBridgeRegistry.materials[key] = state
        return state
    }

    private func currentCachedProgram(for material: NodeMaterial) -> WebGLNodeCachedProgram? {
        let key = ObjectIdentifier(material)
        guard let state = WebGLNodeBridgeRegistry.materials[key],
            let programKey = state.currentProgramKey
        else {
            return nil
        }
        return programCache[key]?[programKey]
    }

    private func refreshCachedProgram(_ cached: WebGLNodeCachedProgram) {
        for entry in cached.builder.uniforms.all {
            guard let nodeUniform = entry.node, let uniformNode = entry.uniformNode else { continue }
            nodeUniform.value = uniformNode.value
            cached.uniforms[entry.name] = nodeUniform
        }
        for binding in cached.groupBindings {
            binding.uniform.value = binding.node.value
        }
    }

    private func refreshCachedProgramsIfNeeded(for material: NodeMaterial, builder: NodeBuilder) {
        guard let programs = programCache[ObjectIdentifier(material)] else { return }
        for cached in programs.values where cached.builder === builder {
            refreshCachedProgram(cached)
        }
    }

    private func makeGroupBindings(
        groups: [UniformsGroup],
        builder: NodeBuilder,
    ) -> [(uniform: Uniform, node: UniformNode)] {
        var bindings: [(uniform: Uniform, node: UniformNode)] = []
        var groupIndex = 0
        for key in builder.uniformGroups.keys.sorted() {
            guard let group = builder.uniformGroups[key],
                groupIndex < groups.count
            else {
                groupIndex += 1
                continue
            }
            let uniformsGroup = groups[groupIndex]
            let nodes = group.uniforms.compactMap(\.uniformNode)
            for (index, uniform) in uniformsGroup.uniforms.enumerated() where index < nodes.count {
                bindings.append((uniform: uniform, node: nodes[index]))
            }
            groupIndex += 1
        }
        return bindings
    }
}
