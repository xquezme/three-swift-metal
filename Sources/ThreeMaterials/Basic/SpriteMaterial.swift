import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material for rendering sprites.
///
/// ```js
/// const material = new THREE.SpriteMaterial( { map: texture } );
/// ```
///
/// ```swift
/// let material = SpriteMaterial(parameters: .init(map: texture))
/// ```
@MainActor
@ThreeFlag("isSpriteMaterial")
open class SpriteMaterial: Material {
    /// Constructor parameters for the material.
    @ThreeMemberwiseInit
    public struct Parameters {
        /// The name parameter.
        public var name: String = ""
        /// The blending parameter.
        public var blending: Blending = NormalBlending
        /// The side parameter.
        public var side: Side = FrontSide
        /// The vertexColors parameter.
        public var vertexColors: Bool = false
        /// The opacity parameter.
        public var opacity: CGFloat = 1
        /// The transparent parameter.
        public var transparent: Bool = true
        /// The alphaHash parameter.
        public var alphaHash: Bool = false
        /// The alphaTest parameter.
        public var alphaTest: CGFloat = 0
        /// The blendSrc parameter.
        public var blendSrc: BlendFactor = SrcAlphaFactor
        /// The blendDst parameter.
        public var blendDst: BlendFactor = OneMinusSrcAlphaFactor
        /// The blendEquation parameter.
        public var blendEquation: BlendEquation = AddEquation
        /// The blendSrcAlpha parameter.
        public var blendSrcAlpha: BlendFactor? = nil
        /// The blendDstAlpha parameter.
        public var blendDstAlpha: BlendFactor? = nil
        /// The blendEquationAlpha parameter.
        public var blendEquationAlpha: BlendEquation? = nil
        /// The blendColor parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(0, 0, 0), transform: "materialColor")
        public var blendColor: Color = Color(0, 0, 0)
        /// The blendAlpha parameter.
        public var blendAlpha: CGFloat = 0
        /// The depthFunc parameter.
        public var depthFunc: DepthFunc = LessEqualDepth
        /// The depthTest parameter.
        public var depthTest: Bool = true
        /// The depthWrite parameter.
        public var depthWrite: Bool = true
        /// The stencilWriteMask parameter.
        public var stencilWriteMask: Int = 0xff
        /// The stencilFunc parameter.
        public var stencilFunc: StencilFunc = AlwaysStencilFunc
        /// The stencilRef parameter.
        public var stencilRef: Int = 0
        /// The stencilFuncMask parameter.
        public var stencilFuncMask: Int = 0xff
        /// The stencilFail parameter.
        public var stencilFail: StencilOp = KeepStencilOp
        /// The stencilZFail parameter.
        public var stencilZFail: StencilOp = KeepStencilOp
        /// The stencilZPass parameter.
        public var stencilZPass: StencilOp = KeepStencilOp
        /// The stencilWrite parameter.
        public var stencilWrite: Bool = false
        /// The clippingPlanes parameter.
        public var clippingPlanes: [Plane]? = nil
        /// The clipIntersection parameter.
        public var clipIntersection: Bool = false
        /// The clipShadows parameter.
        public var clipShadows: Bool = false
        /// The shadowSide parameter.
        public var shadowSide: Side? = nil
        /// The colorWrite parameter.
        public var colorWrite: Bool = true
        /// The precision parameter.
        public var precision: Precision? = nil
        /// The polygonOffset parameter.
        public var polygonOffset: Bool = false
        /// The polygonOffsetFactor parameter.
        public var polygonOffsetFactor: CGFloat = 0
        /// The polygonOffsetUnits parameter.
        public var polygonOffsetUnits: CGFloat = 0
        /// The dithering parameter.
        public var dithering: Bool = false
        /// The alphaToCoverage parameter.
        public var alphaToCoverage: Bool = false
        /// The premultipliedAlpha parameter.
        public var premultipliedAlpha: Bool = false
        /// The forceSinglePass parameter.
        public var forceSinglePass: Bool = false
        /// The allowOverride parameter.
        public var allowOverride: Bool = true
        /// The visible parameter.
        public var visible: Bool = true
        /// The toneMapped parameter.
        public var toneMapped: Bool = true
        /// The userData parameter.
        public var userData: [String: Any] = [:]
        /// The defines parameter.
        public var defines: [String: String] = [:]
        /// The color parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(0xffffff), transform: "materialColor")
        public var color: Color = Color(0xffffff)
        /// The map parameter.
        public var map: Texture? = nil
        /// The alphaMap parameter.
        public var alphaMap: Texture? = nil
        /// The rotation parameter.
        public var rotation: CGFloat = 0
        /// The sizeAttenuation parameter.
        public var sizeAttenuation: Bool = true
        /// The fog parameter.
        public var fog: Bool = true
    }

    /// The base color of the material.
    public var color: Color = Color(0xffffff)

    /// The color map texture.
    public var map: Texture? = nil

    /// The alpha map texture.
    public var alphaMap: Texture? = nil

    /// The rotation of the sprite in radians.
    public var rotation: CGFloat = 0

    /// Whether point and sprite size attenuates with distance.
    public var sizeAttenuation: Bool = true

    /// Whether the material is affected by fog.
    public var fog: Bool = true

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "SpriteMaterial"
        transparent = true
        color = Color(0xffffff)
        map = nil
        alphaMap = nil
        rotation = 0
        sizeAttenuation = true
        fog = true
    }

    /// Creates a material with the given parameters.
    public convenience init(parameters: Parameters) {
        self.init()
        setValues(parameters)
    }

    /// Applies the given parameter values to this material.
    public func setValues(_ parameters: Parameters) {
        apply(parameters)
    }

    private func apply(_ parameters: Parameters) {
        name = parameters.name
        blending = parameters.blending
        side = parameters.side
        vertexColors = parameters.vertexColors
        opacity = parameters.opacity
        transparent = parameters.transparent
        alphaHash = parameters.alphaHash
        alphaTest = parameters.alphaTest
        blendSrc = parameters.blendSrc
        blendDst = parameters.blendDst
        blendEquation = parameters.blendEquation
        blendSrcAlpha = parameters.blendSrcAlpha
        blendDstAlpha = parameters.blendDstAlpha
        blendEquationAlpha = parameters.blendEquationAlpha
        blendColor.copy(parameters.blendColor)
        blendAlpha = parameters.blendAlpha
        depthFunc = parameters.depthFunc
        depthTest = parameters.depthTest
        depthWrite = parameters.depthWrite
        stencilWriteMask = parameters.stencilWriteMask
        stencilFunc = parameters.stencilFunc
        stencilRef = parameters.stencilRef
        stencilFuncMask = parameters.stencilFuncMask
        stencilFail = parameters.stencilFail
        stencilZFail = parameters.stencilZFail
        stencilZPass = parameters.stencilZPass
        stencilWrite = parameters.stencilWrite
        clippingPlanes = parameters.clippingPlanes
        clipIntersection = parameters.clipIntersection
        clipShadows = parameters.clipShadows
        shadowSide = parameters.shadowSide
        colorWrite = parameters.colorWrite
        precision = parameters.precision
        polygonOffset = parameters.polygonOffset
        polygonOffsetFactor = parameters.polygonOffsetFactor
        polygonOffsetUnits = parameters.polygonOffsetUnits
        dithering = parameters.dithering
        alphaToCoverage = parameters.alphaToCoverage
        premultipliedAlpha = parameters.premultipliedAlpha
        forceSinglePass = parameters.forceSinglePass
        allowOverride = parameters.allowOverride
        visible = parameters.visible
        toneMapped = parameters.toneMapped
        userData = parameters.userData
        defines = parameters.defines
        color.copy(parameters.color)
        map = parameters.map
        alphaMap = parameters.alphaMap
        rotation = parameters.rotation
        sizeAttenuation = parameters.sizeAttenuation
        fog = parameters.fog
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? SpriteMaterial else { return self }
        color.copy(source.color)
        map = source.map
        alphaMap = source.alphaMap
        rotation = source.rotation
        sizeAttenuation = source.sizeAttenuation
        fog = source.fog
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["color"] = color.getHex()
        if let map { data["map"] = MaterialSerialization.textureUUID(map, meta: &meta) }
        if let alphaMap { data["alphaMap"] = MaterialSerialization.textureUUID(alphaMap, meta: &meta) }
        data["rotation"] = rotation
        data["sizeAttenuation"] = sizeAttenuation
        data["fog"] = fog
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = JSONSupport.int(json["color"]) { color.setHex(value) }
        if let uuid = JSONSupport.string(json["map"]) { map = textures[uuid] }
        if let uuid = JSONSupport.string(json["alphaMap"]) { alphaMap = textures[uuid] }
        if let value = JSONSupport.float(json["rotation"]) { rotation = value }
        if let value = JSONSupport.bool(json["sizeAttenuation"]) { sizeAttenuation = value }
        if let value = JSONSupport.bool(json["fog"]) { fog = value }
        return self
    }
}
