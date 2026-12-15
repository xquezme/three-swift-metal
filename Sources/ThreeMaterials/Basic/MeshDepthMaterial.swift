import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material for drawing geometry by depth.
///
/// ```js
/// const material = new THREE.MeshDepthMaterial();
/// ```
///
/// ```swift
/// let material = MeshDepthMaterial()
/// ```
@MainActor
@ThreeFlag("isMeshDepthMaterial")
@ThreeDefaultInit("MeshDepthMaterial")
open class MeshDepthMaterial: Material {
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
        public var transparent: Bool = false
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
        /// The depthPacking parameter.
        public var depthPacking: DepthPacking = BasicDepthPacking
        /// The map parameter.
        public var map: Texture? = nil
        /// The alphaMap parameter.
        public var alphaMap: Texture? = nil
        /// The displacementMap parameter.
        public var displacementMap: Texture? = nil
        /// The displacementScale parameter.
        public var displacementScale: CGFloat = 1
        /// The displacementBias parameter.
        public var displacementBias: CGFloat = 0
        /// The wireframe parameter.
        public var wireframe: Bool = false
        /// The wireframeLinewidth parameter.
        public var wireframeLinewidth: CGFloat = 1
    }

    /// The depth packing format.
    public var depthPacking: DepthPacking = BasicDepthPacking

    /// The color map texture.
    public var map: Texture? = nil

    /// The alpha map texture.
    public var alphaMap: Texture? = nil

    /// The displacement map texture.
    public var displacementMap: Texture? = nil

    /// How much the displacement map affects the mesh.
    public var displacementScale: CGFloat = 1

    /// The offset of the displacement values.
    public var displacementBias: CGFloat = 0

    /// Whether the geometry is rendered as a wireframe.
    public var wireframe: Bool = false

    /// The wireframe line thickness.
    public var wireframeLinewidth: CGFloat = 1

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
        depthPacking = parameters.depthPacking
        map = parameters.map
        alphaMap = parameters.alphaMap
        displacementMap = parameters.displacementMap
        displacementScale = parameters.displacementScale
        displacementBias = parameters.displacementBias
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? MeshDepthMaterial else { return self }
        depthPacking = source.depthPacking
        map = source.map
        alphaMap = source.alphaMap
        displacementMap = source.displacementMap
        displacementScale = source.displacementScale
        displacementBias = source.displacementBias
        wireframe = source.wireframe
        wireframeLinewidth = source.wireframeLinewidth
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["depthPacking"] = depthPacking.rawValue
        if let map { data["map"] = MaterialSerialization.textureUUID(map, meta: &meta) }
        if let alphaMap { data["alphaMap"] = MaterialSerialization.textureUUID(alphaMap, meta: &meta) }
        if let displacementMap {
            data["displacementMap"] = MaterialSerialization.textureUUID(displacementMap, meta: &meta)
        }
        if displacementMap != nil { data["displacementScale"] = displacementScale }
        if displacementMap != nil { data["displacementBias"] = displacementBias }
        data["wireframe"] = wireframe
        data["wireframeLinewidth"] = wireframeLinewidth
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = JSONSupport.int(json["depthPacking"]), let value = DepthPacking(rawValue: value) {
            depthPacking = value
        }
        if let uuid = JSONSupport.string(json["map"]) { map = textures[uuid] }
        if let uuid = JSONSupport.string(json["alphaMap"]) { alphaMap = textures[uuid] }
        if let uuid = JSONSupport.string(json["displacementMap"]) { displacementMap = textures[uuid] }
        if let value = JSONSupport.float(json["displacementScale"]) { displacementScale = value }
        if let value = JSONSupport.float(json["displacementBias"]) { displacementBias = value }
        if let value = JSONSupport.bool(json["wireframe"]) { wireframe = value }
        if let value = JSONSupport.float(json["wireframeLinewidth"]) { wireframeLinewidth = value }
        return self
    }
}
