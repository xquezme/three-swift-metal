import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A physically based material using metalness and roughness.
///
/// ```js
/// const material = new THREE.MeshStandardMaterial( { color: 0x00ff00, roughness: 0.5 } );
/// ```
///
/// ```swift
/// let material = MeshStandardMaterial(parameters: .init(color: 0x00ff00, roughness: 0.5))
/// ```
@MainActor
@ThreeFlag("isMeshStandardMaterial")
open class MeshStandardMaterial: Material {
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
        public var defines: [String: String] = ["STANDARD": ""]
        /// The color parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(0xffffff), transform: "materialColor")
        public var color: Color = Color(0xffffff)
        /// The roughness parameter.
        public var roughness: CGFloat = 1
        /// The metalness parameter.
        public var metalness: CGFloat = 0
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
        /// The emissive parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(0x000000), transform: "materialColor")
        public var emissive: Color = Color(0x000000)
        /// The emissiveIntensity parameter.
        public var emissiveIntensity: CGFloat = 1
        /// The emissiveMap parameter.
        public var emissiveMap: Texture? = nil
        /// The bumpMap parameter.
        public var bumpMap: Texture? = nil
        /// The bumpScale parameter.
        public var bumpScale: CGFloat = 1
        /// The normalMap parameter.
        public var normalMap: Texture? = nil
        /// The normalMapType parameter.
        public var normalMapType: NormalMapType = TangentSpaceNormalMap
        /// The normalScale parameter.
        public var normalScale: Vector2 = Vector2(1, 1)
        /// The displacementMap parameter.
        public var displacementMap: Texture? = nil
        /// The displacementScale parameter.
        public var displacementScale: CGFloat = 1
        /// The displacementBias parameter.
        public var displacementBias: CGFloat = 0
        /// The roughnessMap parameter.
        public var roughnessMap: Texture? = nil
        /// The metalnessMap parameter.
        public var metalnessMap: Texture? = nil
        /// The alphaMap parameter.
        public var alphaMap: Texture? = nil
        /// The envMap parameter.
        public var envMap: Texture? = nil
        /// The envMapRotation parameter.
        public var envMapRotation: Euler = Euler()
        /// The envMapIntensity parameter.
        public var envMapIntensity: CGFloat = 1
        /// The wireframe parameter.
        public var wireframe: Bool = false
        /// The wireframeLinewidth parameter.
        public var wireframeLinewidth: CGFloat = 1
        /// The wireframeLinecap parameter.
        public var wireframeLinecap: String = "round"
        /// The wireframeLinejoin parameter.
        public var wireframeLinejoin: String = "round"
        /// The flatShading parameter.
        public var flatShading: Bool = false
        /// The fog parameter.
        public var fog: Bool = true
    }

    /// The base color of the material.
    public var color: Color = Color(0xffffff)

    /// The roughness of the material.
    public var roughness: CGFloat = 1

    /// The metalness of the material.
    public var metalness: CGFloat = 0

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

    /// The emissive color of the material.
    public var emissive: Color = Color(0x000000)

    /// The intensity of the emissive color.
    public var emissiveIntensity: CGFloat = 1

    /// The emissive map texture.
    public var emissiveMap: Texture? = nil

    /// The bump map texture.
    public var bumpMap: Texture? = nil

    /// How much the bump map affects the material.
    public var bumpScale: CGFloat = 1

    /// The normal map texture.
    public var normalMap: Texture? = nil

    /// The coordinate space of the normal map.
    public var normalMapType: NormalMapType = TangentSpaceNormalMap

    /// How much the normal map affects the surface.
    public var normalScale: Vector2 = Vector2(1, 1)

    /// The displacement map texture.
    public var displacementMap: Texture? = nil

    /// How much the displacement map affects the mesh.
    public var displacementScale: CGFloat = 1

    /// The offset of the displacement values.
    public var displacementBias: CGFloat = 0

    /// The roughness map texture.
    public var roughnessMap: Texture? = nil

    /// The metalness map texture.
    public var metalnessMap: Texture? = nil

    /// The alpha map texture.
    public var alphaMap: Texture? = nil

    /// The environment map texture.
    public var envMap: Texture? = nil

    /// The rotation of the environment map.
    public var envMapRotation: Euler = Euler()

    /// The intensity of the environment map.
    public var envMapIntensity: CGFloat = 1

    /// Whether the geometry is rendered as a wireframe.
    public var wireframe: Bool = false

    /// The wireframe line thickness.
    public var wireframeLinewidth: CGFloat = 1

    /// The appearance of wireframe ends.
    public var wireframeLinecap: String = "round"

    /// The appearance of wireframe joints.
    public var wireframeLinejoin: String = "round"

    /// Whether flat shading is used.
    public var flatShading: Bool = false

    /// Whether the material is affected by fog.
    public var fog: Bool = true

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "MeshStandardMaterial"
        defines = ["STANDARD": ""]
        color = Color(0xffffff)
        roughness = 1
        metalness = 0
        map = nil
        lightMap = nil
        lightMapIntensity = 1
        aoMap = nil
        aoMapIntensity = 1
        emissive = Color(0x000000)
        emissiveIntensity = 1
        emissiveMap = nil
        bumpMap = nil
        bumpScale = 1
        normalMap = nil
        normalMapType = TangentSpaceNormalMap
        normalScale = Vector2(1, 1)
        displacementMap = nil
        displacementScale = 1
        displacementBias = 0
        roughnessMap = nil
        metalnessMap = nil
        alphaMap = nil
        envMap = nil
        envMapRotation = Euler()
        envMapIntensity = 1
        wireframe = false
        wireframeLinewidth = 1
        wireframeLinecap = "round"
        wireframeLinejoin = "round"
        flatShading = false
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
        roughness = parameters.roughness
        metalness = parameters.metalness
        map = parameters.map
        lightMap = parameters.lightMap
        lightMapIntensity = parameters.lightMapIntensity
        aoMap = parameters.aoMap
        aoMapIntensity = parameters.aoMapIntensity
        emissive.copy(parameters.emissive)
        emissiveIntensity = parameters.emissiveIntensity
        emissiveMap = parameters.emissiveMap
        bumpMap = parameters.bumpMap
        bumpScale = parameters.bumpScale
        normalMap = parameters.normalMap
        normalMapType = parameters.normalMapType
        normalScale.copy(parameters.normalScale)
        displacementMap = parameters.displacementMap
        displacementScale = parameters.displacementScale
        displacementBias = parameters.displacementBias
        roughnessMap = parameters.roughnessMap
        metalnessMap = parameters.metalnessMap
        alphaMap = parameters.alphaMap
        envMap = parameters.envMap
        envMapRotation.copy(parameters.envMapRotation)
        envMapIntensity = parameters.envMapIntensity
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
        wireframeLinecap = parameters.wireframeLinecap
        wireframeLinejoin = parameters.wireframeLinejoin
        flatShading = parameters.flatShading
        fog = parameters.fog
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? MeshStandardMaterial else { return self }
        color.copy(source.color)
        roughness = source.roughness
        metalness = source.metalness
        map = source.map
        lightMap = source.lightMap
        lightMapIntensity = source.lightMapIntensity
        aoMap = source.aoMap
        aoMapIntensity = source.aoMapIntensity
        emissive.copy(source.emissive)
        emissiveIntensity = source.emissiveIntensity
        emissiveMap = source.emissiveMap
        bumpMap = source.bumpMap
        bumpScale = source.bumpScale
        normalMap = source.normalMap
        normalMapType = source.normalMapType
        normalScale.copy(source.normalScale)
        displacementMap = source.displacementMap
        displacementScale = source.displacementScale
        displacementBias = source.displacementBias
        roughnessMap = source.roughnessMap
        metalnessMap = source.metalnessMap
        alphaMap = source.alphaMap
        envMap = source.envMap
        envMapRotation.copy(source.envMapRotation)
        envMapIntensity = source.envMapIntensity
        wireframe = source.wireframe
        wireframeLinewidth = source.wireframeLinewidth
        wireframeLinecap = source.wireframeLinecap
        wireframeLinejoin = source.wireframeLinejoin
        flatShading = source.flatShading
        fog = source.fog
        defines = ["STANDARD": ""]
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["color"] = color.getHex()
        data["roughness"] = roughness
        data["metalness"] = metalness
        if let map { data["map"] = MaterialSerialization.textureUUID(map, meta: &meta) }
        if let lightMap { data["lightMap"] = MaterialSerialization.textureUUID(lightMap, meta: &meta) }
        if lightMap != nil { data["lightMapIntensity"] = lightMapIntensity }
        if let aoMap { data["aoMap"] = MaterialSerialization.textureUUID(aoMap, meta: &meta) }
        if aoMap != nil { data["aoMapIntensity"] = aoMapIntensity }
        data["emissive"] = emissive.getHex()
        data["emissiveIntensity"] = emissiveIntensity
        if let emissiveMap { data["emissiveMap"] = MaterialSerialization.textureUUID(emissiveMap, meta: &meta) }
        if let bumpMap { data["bumpMap"] = MaterialSerialization.textureUUID(bumpMap, meta: &meta) }
        if bumpMap != nil { data["bumpScale"] = bumpScale }
        if let normalMap { data["normalMap"] = MaterialSerialization.textureUUID(normalMap, meta: &meta) }
        if normalMap != nil { data["normalMapType"] = normalMapType.rawValue }
        if normalMap != nil { data["normalScale"] = normalScale.toArray() }
        if let displacementMap {
            data["displacementMap"] = MaterialSerialization.textureUUID(displacementMap, meta: &meta)
        }
        if displacementMap != nil { data["displacementScale"] = displacementScale }
        if displacementMap != nil { data["displacementBias"] = displacementBias }
        if let roughnessMap { data["roughnessMap"] = MaterialSerialization.textureUUID(roughnessMap, meta: &meta) }
        if let metalnessMap { data["metalnessMap"] = MaterialSerialization.textureUUID(metalnessMap, meta: &meta) }
        if let alphaMap { data["alphaMap"] = MaterialSerialization.textureUUID(alphaMap, meta: &meta) }
        if let envMap { data["envMap"] = MaterialSerialization.textureUUID(envMap, meta: &meta) }
        data["envMapRotation"] = [envMapRotation.x, envMapRotation.y, envMapRotation.z, envMapRotation.order.rawValue]
        data["envMapIntensity"] = envMapIntensity
        data["wireframe"] = wireframe
        data["wireframeLinewidth"] = wireframeLinewidth
        data["wireframeLinecap"] = wireframeLinecap
        data["wireframeLinejoin"] = wireframeLinejoin
        data["flatShading"] = flatShading
        data["fog"] = fog
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = JSONSupport.int(json["color"]) { color.setHex(value) }
        if let value = JSONSupport.float(json["roughness"]) { roughness = value }
        if let value = JSONSupport.float(json["metalness"]) { metalness = value }
        if let uuid = JSONSupport.string(json["map"]) { map = textures[uuid] }
        if let uuid = JSONSupport.string(json["lightMap"]) { lightMap = textures[uuid] }
        if let value = JSONSupport.float(json["lightMapIntensity"]) { lightMapIntensity = value }
        if let uuid = JSONSupport.string(json["aoMap"]) { aoMap = textures[uuid] }
        if let value = JSONSupport.float(json["aoMapIntensity"]) { aoMapIntensity = value }
        if let value = JSONSupport.int(json["emissive"]) { emissive.setHex(value) }
        if let value = JSONSupport.float(json["emissiveIntensity"]) { emissiveIntensity = value }
        if let uuid = JSONSupport.string(json["emissiveMap"]) { emissiveMap = textures[uuid] }
        if let uuid = JSONSupport.string(json["bumpMap"]) { bumpMap = textures[uuid] }
        if let value = JSONSupport.float(json["bumpScale"]) { bumpScale = value }
        if let uuid = JSONSupport.string(json["normalMap"]) { normalMap = textures[uuid] }
        if let value = JSONSupport.int(json["normalMapType"]), let value = NormalMapType(rawValue: value) {
            normalMapType = value
        }
        if let value = JSONSupport.floats(json["normalScale"]) { normalScale.fromArray(value) }
        if let uuid = JSONSupport.string(json["displacementMap"]) { displacementMap = textures[uuid] }
        if let value = JSONSupport.float(json["displacementScale"]) { displacementScale = value }
        if let value = JSONSupport.float(json["displacementBias"]) { displacementBias = value }
        if let uuid = JSONSupport.string(json["roughnessMap"]) { roughnessMap = textures[uuid] }
        if let uuid = JSONSupport.string(json["metalnessMap"]) { metalnessMap = textures[uuid] }
        if let uuid = JSONSupport.string(json["alphaMap"]) { alphaMap = textures[uuid] }
        if let uuid = JSONSupport.string(json["envMap"]) { envMap = textures[uuid] }
        if let value = json["envMapRotation"] as? [Any] { envMapRotation.fromArray(value) }
        if let value = JSONSupport.float(json["envMapIntensity"]) { envMapIntensity = value }
        if let value = JSONSupport.bool(json["wireframe"]) { wireframe = value }
        if let value = JSONSupport.float(json["wireframeLinewidth"]) { wireframeLinewidth = value }
        if let value = JSONSupport.string(json["wireframeLinecap"]) { wireframeLinecap = value }
        if let value = JSONSupport.string(json["wireframeLinejoin"]) { wireframeLinejoin = value }
        if let value = JSONSupport.bool(json["flatShading"]) { flatShading = value }
        if let value = JSONSupport.bool(json["fog"]) { fog = value }
        return self
    }
}
