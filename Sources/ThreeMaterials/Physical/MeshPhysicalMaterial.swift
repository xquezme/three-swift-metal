import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A physically based material that extends the standard material with clearcoat, transmission, sheen, and other effects.
///
/// ```js
/// const material = new THREE.MeshPhysicalMaterial( { clearcoat: 1.0, ior: 1.4 } );
/// ```
///
/// ```swift
/// let material = MeshPhysicalMaterial(parameters: .init(clearcoat: 1.0, ior: 1.4))
/// ```
@MainActor
@ThreeFlag("isMeshPhysicalMaterial")
open class MeshPhysicalMaterial: MeshStandardMaterial {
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
        public var defines: [String: String] = ["STANDARD": "", "PHYSICAL": ""]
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
        /// The anisotropy parameter.
        public var anisotropy: CGFloat = 0
        /// The anisotropyRotation parameter.
        public var anisotropyRotation: CGFloat = 0
        /// The anisotropyMap parameter.
        public var anisotropyMap: Texture? = nil
        /// The clearcoat parameter.
        public var clearcoat: CGFloat = 0
        /// The clearcoatMap parameter.
        public var clearcoatMap: Texture? = nil
        /// The clearcoatRoughness parameter.
        public var clearcoatRoughness: CGFloat = 0
        /// The clearcoatRoughnessMap parameter.
        public var clearcoatRoughnessMap: Texture? = nil
        /// The clearcoatNormalScale parameter.
        public var clearcoatNormalScale: Vector2 = Vector2(1, 1)
        /// The clearcoatNormalMap parameter.
        public var clearcoatNormalMap: Texture? = nil
        /// The diffuseRoughness parameter.
        public var diffuseRoughness: CGFloat = 0
        /// The diffuseRoughnessMap parameter.
        public var diffuseRoughnessMap: Texture? = nil
        /// The dispersion parameter.
        public var dispersion: CGFloat = 0
        /// The ior parameter.
        public var ior: CGFloat = 1.5
        /// The reflectivity parameter.
        public var reflectivity: CGFloat? = nil
        /// The iridescence parameter.
        public var iridescence: CGFloat = 0
        /// The iridescenceMap parameter.
        public var iridescenceMap: Texture? = nil
        /// The iridescenceIOR parameter.
        public var iridescenceIOR: CGFloat = 1.3
        /// The iridescenceThicknessMinimum parameter.
        public var iridescenceThicknessMinimum: CGFloat = 100
        /// The iridescenceThicknessMaximum parameter.
        public var iridescenceThicknessMaximum: CGFloat = 400
        /// The iridescenceThicknessMap parameter.
        public var iridescenceThicknessMap: Texture? = nil
        /// The iridescenceThicknessRange parameter.
        public var iridescenceThicknessRange: [CGFloat]? = nil
        /// The retroreflectivity parameter.
        public var retroreflectivity: CGFloat = 0
        /// The sheen parameter.
        public var sheen: CGFloat = 0
        /// The sheenColor parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(0x000000), transform: "materialColor")
        public var sheenColor: Color = Color(0x000000)
        /// The sheenColorMap parameter.
        public var sheenColorMap: Texture? = nil
        /// The sheenRoughness parameter.
        public var sheenRoughness: CGFloat = 1
        /// The sheenRoughnessMap parameter.
        public var sheenRoughnessMap: Texture? = nil
        /// The transmission parameter.
        public var transmission: CGFloat = 0
        /// The transmissionMap parameter.
        public var transmissionMap: Texture? = nil
        /// The thickness parameter.
        public var thickness: CGFloat = 0
        /// The thicknessMap parameter.
        public var thicknessMap: Texture? = nil
        /// The attenuationDistance parameter.
        public var attenuationDistance: CGFloat = .infinity
        /// The attenuationColor parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(1, 1, 1), transform: "materialColor")
        public var attenuationColor: Color = Color(1, 1, 1)
        /// The specularIntensity parameter.
        public var specularIntensity: CGFloat = 1
        /// The specularIntensityMap parameter.
        public var specularIntensityMap: Texture? = nil
        /// The specularColor parameter.
        @ThreeInit(type: "any MaterialColorConvertible", default: Color(1, 1, 1), transform: "materialColor")
        public var specularColor: Color = Color(1, 1, 1)
        /// The specularColorMap parameter.
        public var specularColorMap: Texture? = nil
    }

    private var _anisotropy: CGFloat = 0

    /// The anisotropy strength.
    public var anisotropy: CGFloat {
        get { _anisotropy }
        set {
            if (_anisotropy > 0) != (newValue > 0) {
                version += 1
            }
            _anisotropy = newValue
        }
    }

    /// The anisotropy rotation in radians.
    public var anisotropyRotation: CGFloat = 0

    /// The anisotropy map texture.
    public var anisotropyMap: Texture? = nil

    private var _clearcoat: CGFloat = 0

    /// The clearcoat layer strength.
    public var clearcoat: CGFloat {
        get { _clearcoat }
        set {
            if (_clearcoat > 0) != (newValue > 0) {
                version += 1
            }
            _clearcoat = newValue
        }
    }

    /// The clearcoat map texture.
    public var clearcoatMap: Texture? = nil

    /// The roughness of the clearcoat layer.
    public var clearcoatRoughness: CGFloat = 0

    /// The clearcoat roughness map texture.
    public var clearcoatRoughnessMap: Texture? = nil

    /// How much the clearcoat normal map affects the surface.
    public var clearcoatNormalScale: Vector2 = Vector2(1, 1)

    /// The clearcoat normal map texture.
    public var clearcoatNormalMap: Texture? = nil

    private var _diffuseRoughness: CGFloat = 0

    /// The diffuse roughness of the material.
    public var diffuseRoughness: CGFloat {
        get { _diffuseRoughness }
        set {
            if (_diffuseRoughness > 0) != (newValue > 0) {
                version += 1
            }
            _diffuseRoughness = newValue
        }
    }

    /// The diffuse roughness map texture.
    public var diffuseRoughnessMap: Texture? = nil

    private var _dispersion: CGFloat = 0

    /// The dispersion strength.
    public var dispersion: CGFloat {
        get { _dispersion }
        set {
            if (_dispersion > 0) != (newValue > 0) {
                version += 1
            }
            _dispersion = newValue
        }
    }

    /// The index of refraction.
    public var ior: CGFloat = 1.5

    /// How strongly the environment map affects the surface.
    public var reflectivity: CGFloat {
        get {
            MathUtils.clamp(2.5 * (ior - 1) / (ior + 1), 0, 1)
        }
        set {
            ior = (1 + 0.4 * newValue) / (1 - 0.4 * newValue)
        }
    }

    private var _iridescence: CGFloat = 0

    /// The iridescence strength.
    public var iridescence: CGFloat {
        get { _iridescence }
        set {
            if (_iridescence > 0) != (newValue > 0) {
                version += 1
            }
            _iridescence = newValue
        }
    }

    /// The iridescence map texture.
    public var iridescenceMap: Texture? = nil

    /// The index of refraction of the iridescent layer.
    public var iridescenceIOR: CGFloat = 1.3

    /// The minimum thickness of the iridescent layer.
    public var iridescenceThicknessMinimum: CGFloat = 100

    /// The maximum thickness of the iridescent layer.
    public var iridescenceThicknessMaximum: CGFloat = 400

    /// The iridescence thickness map texture.
    public var iridescenceThicknessMap: Texture? = nil

    /// The deprecated iridescence thickness range.
    public var iridescenceThicknessRange: [CGFloat] {
        get { [iridescenceThicknessMinimum, iridescenceThicknessMaximum] }
        set {
            iridescenceThicknessMinimum = newValue[0]
            iridescenceThicknessMaximum = newValue[1]
        }
    }

    private var _retroreflectivity: CGFloat = 0

    /// The retroreflectivity strength.
    public var retroreflectivity: CGFloat {
        get { _retroreflectivity }
        set {
            if (_retroreflectivity > 0) != (newValue > 0) {
                version += 1
            }
            _retroreflectivity = newValue
        }
    }

    private var _sheen: CGFloat = 0

    /// The sheen strength.
    public var sheen: CGFloat {
        get { _sheen }
        set {
            if (_sheen > 0) != (newValue > 0) {
                version += 1
            }
            _sheen = newValue
        }
    }

    /// The sheen color.
    public var sheenColor: Color = Color(0x000000)

    /// The sheen color map texture.
    public var sheenColorMap: Texture? = nil

    /// The roughness of the sheen layer.
    public var sheenRoughness: CGFloat = 1

    /// The sheen roughness map texture.
    public var sheenRoughnessMap: Texture? = nil

    private var _transmission: CGFloat = 0

    /// The transmission strength.
    public var transmission: CGFloat {
        get { _transmission }
        set {
            if (_transmission > 0) != (newValue > 0) {
                version += 1
            }
            _transmission = newValue
        }
    }

    /// The transmission map texture.
    public var transmissionMap: Texture? = nil

    /// The thickness of transmissive surfaces.
    public var thickness: CGFloat = 0

    /// The thickness map texture.
    public var thicknessMap: Texture? = nil

    /// The distance over which transmitted light attenuates.
    public var attenuationDistance: CGFloat = .infinity

    /// The color of transmitted light at maximum attenuation.
    public var attenuationColor: Color = Color(1, 1, 1)

    /// The intensity of the specular reflection.
    public var specularIntensity: CGFloat = 1

    /// The specular intensity map texture.
    public var specularIntensityMap: Texture? = nil

    /// The color of the specular reflection.
    public var specularColor: Color = Color(1, 1, 1)

    /// The specular color map texture.
    public var specularColorMap: Texture? = nil

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "MeshPhysicalMaterial"
        defines = ["STANDARD": "", "PHYSICAL": ""]
        anisotropyRotation = 0
        anisotropyMap = nil
        clearcoatMap = nil
        clearcoatRoughness = 0
        clearcoatRoughnessMap = nil
        clearcoatNormalScale = Vector2(1, 1)
        clearcoatNormalMap = nil
        diffuseRoughnessMap = nil
        ior = 1.5
        iridescenceMap = nil
        iridescenceIOR = 1.3
        iridescenceThicknessMinimum = 100
        iridescenceThicknessMaximum = 400
        iridescenceThicknessMap = nil
        sheenColor = Color(0x000000)
        sheenColorMap = nil
        sheenRoughness = 1
        sheenRoughnessMap = nil
        transmissionMap = nil
        thickness = 0
        thicknessMap = nil
        attenuationDistance = .infinity
        attenuationColor = Color(1, 1, 1)
        specularIntensity = 1
        specularIntensityMap = nil
        specularColor = Color(1, 1, 1)
        specularColorMap = nil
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
        anisotropy = parameters.anisotropy
        anisotropyRotation = parameters.anisotropyRotation
        anisotropyMap = parameters.anisotropyMap
        clearcoat = parameters.clearcoat
        clearcoatMap = parameters.clearcoatMap
        clearcoatRoughness = parameters.clearcoatRoughness
        clearcoatRoughnessMap = parameters.clearcoatRoughnessMap
        clearcoatNormalScale.copy(parameters.clearcoatNormalScale)
        clearcoatNormalMap = parameters.clearcoatNormalMap
        diffuseRoughness = parameters.diffuseRoughness
        diffuseRoughnessMap = parameters.diffuseRoughnessMap
        dispersion = parameters.dispersion
        ior = parameters.ior
        if let value = parameters.reflectivity { reflectivity = value }
        iridescence = parameters.iridescence
        iridescenceMap = parameters.iridescenceMap
        iridescenceIOR = parameters.iridescenceIOR
        iridescenceThicknessMinimum = parameters.iridescenceThicknessMinimum
        iridescenceThicknessMaximum = parameters.iridescenceThicknessMaximum
        iridescenceThicknessMap = parameters.iridescenceThicknessMap
        if let value = parameters.iridescenceThicknessRange { iridescenceThicknessRange = value }
        retroreflectivity = parameters.retroreflectivity
        sheen = parameters.sheen
        sheenColor.copy(parameters.sheenColor)
        sheenColorMap = parameters.sheenColorMap
        sheenRoughness = parameters.sheenRoughness
        sheenRoughnessMap = parameters.sheenRoughnessMap
        transmission = parameters.transmission
        transmissionMap = parameters.transmissionMap
        thickness = parameters.thickness
        thicknessMap = parameters.thicknessMap
        attenuationDistance = parameters.attenuationDistance
        attenuationColor.copy(parameters.attenuationColor)
        specularIntensity = parameters.specularIntensity
        specularIntensityMap = parameters.specularIntensityMap
        specularColor.copy(parameters.specularColor)
        specularColorMap = parameters.specularColorMap
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? MeshPhysicalMaterial else { return self }
        anisotropy = source.anisotropy
        anisotropyRotation = source.anisotropyRotation
        anisotropyMap = source.anisotropyMap
        clearcoat = source.clearcoat
        clearcoatMap = source.clearcoatMap
        clearcoatRoughness = source.clearcoatRoughness
        clearcoatRoughnessMap = source.clearcoatRoughnessMap
        clearcoatNormalScale.copy(source.clearcoatNormalScale)
        clearcoatNormalMap = source.clearcoatNormalMap
        diffuseRoughness = source.diffuseRoughness
        diffuseRoughnessMap = source.diffuseRoughnessMap
        dispersion = source.dispersion
        ior = source.ior
        iridescence = source.iridescence
        iridescenceMap = source.iridescenceMap
        iridescenceIOR = source.iridescenceIOR
        iridescenceThicknessMinimum = source.iridescenceThicknessMinimum
        iridescenceThicknessMaximum = source.iridescenceThicknessMaximum
        iridescenceThicknessMap = source.iridescenceThicknessMap
        retroreflectivity = source.retroreflectivity
        sheen = source.sheen
        sheenColor.copy(source.sheenColor)
        sheenColorMap = source.sheenColorMap
        sheenRoughness = source.sheenRoughness
        sheenRoughnessMap = source.sheenRoughnessMap
        transmission = source.transmission
        transmissionMap = source.transmissionMap
        thickness = source.thickness
        thicknessMap = source.thicknessMap
        attenuationDistance = source.attenuationDistance
        attenuationColor.copy(source.attenuationColor)
        specularIntensity = source.specularIntensity
        specularIntensityMap = source.specularIntensityMap
        specularColor.copy(source.specularColor)
        specularColorMap = source.specularColorMap
        defines = ["STANDARD": "", "PHYSICAL": ""]
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["anisotropy"] = anisotropy
        data["anisotropyRotation"] = anisotropyRotation
        if let anisotropyMap { data["anisotropyMap"] = MaterialSerialization.textureUUID(anisotropyMap, meta: &meta) }
        data["clearcoat"] = clearcoat
        if let clearcoatMap { data["clearcoatMap"] = MaterialSerialization.textureUUID(clearcoatMap, meta: &meta) }
        data["clearcoatRoughness"] = clearcoatRoughness
        if let clearcoatRoughnessMap {
            data["clearcoatRoughnessMap"] = MaterialSerialization.textureUUID(clearcoatRoughnessMap, meta: &meta)
        }
        if clearcoatNormalMap != nil { data["clearcoatNormalScale"] = clearcoatNormalScale.toArray() }
        if let clearcoatNormalMap {
            data["clearcoatNormalMap"] = MaterialSerialization.textureUUID(clearcoatNormalMap, meta: &meta)
        }
        data["diffuseRoughness"] = diffuseRoughness
        if let diffuseRoughnessMap {
            data["diffuseRoughnessMap"] = MaterialSerialization.textureUUID(diffuseRoughnessMap, meta: &meta)
        }
        data["dispersion"] = dispersion
        data["reflectivity"] = reflectivity
        data["iridescence"] = iridescence
        if let iridescenceMap {
            data["iridescenceMap"] = MaterialSerialization.textureUUID(iridescenceMap, meta: &meta)
        }
        data["iridescenceIOR"] = iridescenceIOR
        data["iridescenceThicknessMinimum"] = iridescenceThicknessMinimum
        data["iridescenceThicknessMaximum"] = iridescenceThicknessMaximum
        if let iridescenceThicknessMap {
            data["iridescenceThicknessMap"] = MaterialSerialization.textureUUID(iridescenceThicknessMap, meta: &meta)
        }
        data["retroreflectivity"] = retroreflectivity
        data["sheen"] = sheen
        data["sheenColor"] = sheenColor.getHex()
        if let sheenColorMap { data["sheenColorMap"] = MaterialSerialization.textureUUID(sheenColorMap, meta: &meta) }
        data["sheenRoughness"] = sheenRoughness
        if let sheenRoughnessMap {
            data["sheenRoughnessMap"] = MaterialSerialization.textureUUID(sheenRoughnessMap, meta: &meta)
        }
        data["transmission"] = transmission
        if let transmissionMap {
            data["transmissionMap"] = MaterialSerialization.textureUUID(transmissionMap, meta: &meta)
        }
        data["thickness"] = thickness
        if let thicknessMap { data["thicknessMap"] = MaterialSerialization.textureUUID(thicknessMap, meta: &meta) }
        data["attenuationDistance"] = attenuationDistance
        data["attenuationColor"] = attenuationColor.getHex()
        data["specularIntensity"] = specularIntensity
        if let specularIntensityMap {
            data["specularIntensityMap"] = MaterialSerialization.textureUUID(specularIntensityMap, meta: &meta)
        }
        data["specularColor"] = specularColor.getHex()
        if let specularColorMap {
            data["specularColorMap"] = MaterialSerialization.textureUUID(specularColorMap, meta: &meta)
        }
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let value = JSONSupport.float(json["anisotropy"]) { anisotropy = value }
        if let value = JSONSupport.float(json["anisotropyRotation"]) { anisotropyRotation = value }
        if let uuid = JSONSupport.string(json["anisotropyMap"]) { anisotropyMap = textures[uuid] }
        if let value = JSONSupport.float(json["clearcoat"]) { clearcoat = value }
        if let uuid = JSONSupport.string(json["clearcoatMap"]) { clearcoatMap = textures[uuid] }
        if let value = JSONSupport.float(json["clearcoatRoughness"]) { clearcoatRoughness = value }
        if let uuid = JSONSupport.string(json["clearcoatRoughnessMap"]) { clearcoatRoughnessMap = textures[uuid] }
        if let value = JSONSupport.floats(json["clearcoatNormalScale"]) { clearcoatNormalScale.fromArray(value) }
        if let uuid = JSONSupport.string(json["clearcoatNormalMap"]) { clearcoatNormalMap = textures[uuid] }
        if let value = JSONSupport.float(json["diffuseRoughness"]) { diffuseRoughness = value }
        if let uuid = JSONSupport.string(json["diffuseRoughnessMap"]) { diffuseRoughnessMap = textures[uuid] }
        if let value = JSONSupport.float(json["dispersion"]) { dispersion = value }
        if let value = JSONSupport.float(json["ior"]) { ior = value }
        if let value = JSONSupport.float(json["reflectivity"]) { reflectivity = value }
        if let value = JSONSupport.float(json["iridescence"]) { iridescence = value }
        if let uuid = JSONSupport.string(json["iridescenceMap"]) { iridescenceMap = textures[uuid] }
        if let value = JSONSupport.float(json["iridescenceIOR"]) { iridescenceIOR = value }
        if let value = JSONSupport.float(json["iridescenceThicknessMinimum"]) { iridescenceThicknessMinimum = value }
        if let value = JSONSupport.float(json["iridescenceThicknessMaximum"]) { iridescenceThicknessMaximum = value }
        if let uuid = JSONSupport.string(json["iridescenceThicknessMap"]) { iridescenceThicknessMap = textures[uuid] }
        if let value = JSONSupport.floats(json["iridescenceThicknessRange"]) { iridescenceThicknessRange = value }
        if let value = JSONSupport.float(json["retroreflectivity"]) { retroreflectivity = value }
        if let value = JSONSupport.float(json["sheen"]) { sheen = value }
        if let value = JSONSupport.int(json["sheenColor"]) { sheenColor.setHex(value) }
        if let uuid = JSONSupport.string(json["sheenColorMap"]) { sheenColorMap = textures[uuid] }
        if let value = JSONSupport.float(json["sheenRoughness"]) { sheenRoughness = value }
        if let uuid = JSONSupport.string(json["sheenRoughnessMap"]) { sheenRoughnessMap = textures[uuid] }
        if let value = JSONSupport.float(json["transmission"]) { transmission = value }
        if let uuid = JSONSupport.string(json["transmissionMap"]) { transmissionMap = textures[uuid] }
        if let value = JSONSupport.float(json["thickness"]) { thickness = value }
        if let uuid = JSONSupport.string(json["thicknessMap"]) { thicknessMap = textures[uuid] }
        if let value = JSONSupport.float(json["attenuationDistance"]) { attenuationDistance = value }
        if let value = JSONSupport.int(json["attenuationColor"]) { attenuationColor.setHex(value) }
        if let value = JSONSupport.float(json["specularIntensity"]) { specularIntensity = value }
        if let uuid = JSONSupport.string(json["specularIntensityMap"]) { specularIntensityMap = textures[uuid] }
        if let value = JSONSupport.int(json["specularColor"]) { specularColor.setHex(value) }
        if let uuid = JSONSupport.string(json["specularColorMap"]) { specularColorMap = textures[uuid] }
        return self
    }
}
