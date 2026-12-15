import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material for drawing geometries in a simple shaded way.
///
/// ```js
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// ```
///
/// ```swift
/// let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
/// ```
@MainActor
@ThreeFlag("isMeshBasicMaterial")
@ThreeDefaultInit("MeshBasicMaterial")
open class MeshBasicMaterial: Material {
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
        /// The color parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(0xffffff), transform: "materialColor")
        public var color: Color = Color(0xffffff)
        /// The map parameter.
        public var map: Texture? = nil
        /// The lightMap parameter.
        public var lightMap: Texture? = nil
        /// The lightMapIntensity parameter.
        public var lightMapIntensity: CGFloat = 1
        /// The aoMap parameter.
        public var aoMap: Texture? = nil
        /// The aoMapIntensity parameter.
        public var aoMapIntensity: CGFloat = 1
        /// The specularMap parameter.
        public var specularMap: Texture? = nil
        /// The alphaMap parameter.
        public var alphaMap: Texture? = nil
        /// The envMap parameter.
        public var envMap: Texture? = nil
        /// The envMapRotation parameter.
        public var envMapRotation: Euler = Euler()
        /// The combine parameter.
        public var combine: CombineOperation = MultiplyOperation
        /// The reflectivity parameter.
        public var reflectivity: CGFloat = 1
        /// The refractionRatio parameter.
        public var refractionRatio: CGFloat = 0.98
        /// The wireframe parameter.
        public var wireframe: Bool = false
        /// The wireframeLinewidth parameter.
        public var wireframeLinewidth: CGFloat = 1
        /// The wireframeLinecap parameter.
        public var wireframeLinecap: String = "round"
        /// The wireframeLinejoin parameter.
        public var wireframeLinejoin: String = "round"
        /// The fog parameter.
        public var fog: Bool = true
    }

    /// The base color of the material.
    public var color: Color = Color(0xffffff)

    /// The color map texture.
    public var map: Texture? = nil

    /// The baked light map texture.
    public var lightMap: Texture? = nil

    /// The intensity of the baked light.
    public var lightMapIntensity: CGFloat = 1

    /// The ambient occlusion map texture.
    public var aoMap: Texture? = nil

    /// The intensity of the ambient occlusion effect.
    public var aoMapIntensity: CGFloat = 1

    /// The specular map texture.
    public var specularMap: Texture? = nil

    /// The alpha map texture.
    public var alphaMap: Texture? = nil

    /// The environment map texture.
    public var envMap: Texture? = nil

    /// The rotation of the environment map.
    public var envMapRotation: Euler = Euler()

    /// How the environment map is combined with the surface color.
    public var combine: CombineOperation = MultiplyOperation

    /// How strongly the environment map affects the surface.
    public var reflectivity: CGFloat = 1

    /// The refraction ratio used for refraction mappings.
    public var refractionRatio: CGFloat = 0.98

    /// Whether the geometry is rendered as a wireframe.
    public var wireframe: Bool = false

    /// The wireframe line thickness.
    public var wireframeLinewidth: CGFloat = 1

    /// The appearance of wireframe ends.
    public var wireframeLinecap: String = "round"

    /// The appearance of wireframe joints.
    public var wireframeLinejoin: String = "round"

    /// Whether the material is affected by fog.
    public var fog: Bool = true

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
        lightMap = parameters.lightMap
        lightMapIntensity = parameters.lightMapIntensity
        aoMap = parameters.aoMap
        aoMapIntensity = parameters.aoMapIntensity
        specularMap = parameters.specularMap
        alphaMap = parameters.alphaMap
        envMap = parameters.envMap
        envMapRotation.copy(parameters.envMapRotation)
        combine = parameters.combine
        reflectivity = parameters.reflectivity
        refractionRatio = parameters.refractionRatio
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
        wireframeLinecap = parameters.wireframeLinecap
        wireframeLinejoin = parameters.wireframeLinejoin
        fog = parameters.fog
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? MeshBasicMaterial else { return self }
        color.copy(source.color)
        map = source.map
        lightMap = source.lightMap
        lightMapIntensity = source.lightMapIntensity
        aoMap = source.aoMap
        aoMapIntensity = source.aoMapIntensity
        specularMap = source.specularMap
        alphaMap = source.alphaMap
        envMap = source.envMap
        envMapRotation.copy(source.envMapRotation)
        combine = source.combine
        reflectivity = source.reflectivity
        refractionRatio = source.refractionRatio
        wireframe = source.wireframe
        wireframeLinewidth = source.wireframeLinewidth
        wireframeLinecap = source.wireframeLinecap
        wireframeLinejoin = source.wireframeLinejoin
        fog = source.fog
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["color"] = color.getHex()
        if let map { data["map"] = MaterialSerialization.textureUUID(map, meta: &meta) }
        if let lightMap { data["lightMap"] = MaterialSerialization.textureUUID(lightMap, meta: &meta) }
        if lightMap != nil { data["lightMapIntensity"] = lightMapIntensity }
        if let aoMap { data["aoMap"] = MaterialSerialization.textureUUID(aoMap, meta: &meta) }
        if aoMap != nil { data["aoMapIntensity"] = aoMapIntensity }
        if let specularMap { data["specularMap"] = MaterialSerialization.textureUUID(specularMap, meta: &meta) }
        if let alphaMap { data["alphaMap"] = MaterialSerialization.textureUUID(alphaMap, meta: &meta) }
        if let envMap { data["envMap"] = MaterialSerialization.textureUUID(envMap, meta: &meta) }
        data["envMapRotation"] = [envMapRotation.x, envMapRotation.y, envMapRotation.z, envMapRotation.order.rawValue]
        if envMap != nil { data["combine"] = combine.rawValue }
        data["reflectivity"] = reflectivity
        data["refractionRatio"] = refractionRatio
        data["wireframe"] = wireframe
        data["wireframeLinewidth"] = wireframeLinewidth
        data["wireframeLinecap"] = wireframeLinecap
        data["wireframeLinejoin"] = wireframeLinejoin
        data["fog"] = fog
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = JSONSupport.int(json["color"]) { color.setHex(value) }
        if let uuid = JSONSupport.string(json["map"]) { map = textures[uuid] }
        if let uuid = JSONSupport.string(json["lightMap"]) { lightMap = textures[uuid] }
        if let value = JSONSupport.float(json["lightMapIntensity"]) { lightMapIntensity = value }
        if let uuid = JSONSupport.string(json["aoMap"]) { aoMap = textures[uuid] }
        if let value = JSONSupport.float(json["aoMapIntensity"]) { aoMapIntensity = value }
        if let uuid = JSONSupport.string(json["specularMap"]) { specularMap = textures[uuid] }
        if let uuid = JSONSupport.string(json["alphaMap"]) { alphaMap = textures[uuid] }
        if let uuid = JSONSupport.string(json["envMap"]) { envMap = textures[uuid] }
        if let value = json["envMapRotation"] as? [Any] { envMapRotation.fromArray(value) }
        if let value = JSONSupport.int(json["combine"]), let value = CombineOperation(rawValue: value) {
            combine = value
        }
        if let value = JSONSupport.float(json["reflectivity"]) { reflectivity = value }
        if let value = JSONSupport.float(json["refractionRatio"]) { refractionRatio = value }
        if let value = JSONSupport.bool(json["wireframe"]) { wireframe = value }
        if let value = JSONSupport.float(json["wireframeLinewidth"]) { wireframeLinewidth = value }
        if let value = JSONSupport.string(json["wireframeLinecap"]) { wireframeLinecap = value }
        if let value = JSONSupport.string(json["wireframeLinejoin"]) { wireframeLinejoin = value }
        if let value = JSONSupport.bool(json["fog"]) { fog = value }
        return self
    }
}
