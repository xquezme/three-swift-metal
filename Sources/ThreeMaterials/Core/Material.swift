import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// Abstract base class for materials.
///
/// Materials define the appearance of renderable 3D objects.
///
/// ```js
/// const material = new THREE.Material();
/// material.opacity = 0.5;
/// ```
///
/// ```swift
/// let material = Material()
/// material.opacity = 0.5
/// ```
@MainActor
@ThreeFlag("isMaterial")
open class Material: EventDispatcher {
    /// The ID of the material.
    public let id: Int

    /// The UUID of the material.
    public var uuid: String

    /// The name of the material.
    public var name: String = ""

    /// The type used for serialization and type detection.
    public var type: String = "Material"

    /// The blending mode of the material.
    public var blending: Blending = NormalBlending

    /// Which side of faces is rendered.
    public var side: Side = FrontSide

    /// Whether vertex colors are used.
    public var vertexColors: Bool = false

    /// The opacity of the material, from `0` (transparent) to `1` (opaque).
    public var opacity: CGFloat = 1

    /// Whether the material is transparent.
    public var transparent: Bool = false

    /// Whether alpha-hashed transparency is enabled.
    public var alphaHash: Bool = false

    /// The source blend factor used for custom blending.
    public var blendSrc: BlendFactor = SrcAlphaFactor

    /// The destination blend factor used for custom blending.
    public var blendDst: BlendFactor = OneMinusSrcAlphaFactor

    /// The blend equation used for custom blending.
    public var blendEquation: BlendEquation = AddEquation

    /// The source alpha blend factor, or `nil` to use `blendSrc`.
    public var blendSrcAlpha: BlendFactor?

    /// The destination alpha blend factor, or `nil` to use `blendDst`.
    public var blendDstAlpha: BlendFactor?

    /// The alpha blend equation, or `nil` to use `blendEquation`.
    public var blendEquationAlpha: BlendEquation?

    /// The RGB value of the constant blend color.
    public var blendColor: Color = Color(0, 0, 0)

    /// The alpha value of the constant blend color.
    public var blendAlpha: CGFloat = 0

    /// The depth comparison function.
    public var depthFunc: DepthFunc = LessEqualDepth

    /// Whether the depth test is enabled.
    public var depthTest: Bool = true

    /// Whether the material writes to the depth buffer.
    public var depthWrite: Bool = true

    /// The bit mask used when writing to the stencil buffer.
    public var stencilWriteMask: Int = 0xff

    /// The stencil comparison function.
    public var stencilFunc: StencilFunc = AlwaysStencilFunc

    /// The value used for stencil comparisons and operations.
    public var stencilRef: Int = 0

    /// The bit mask used when comparing against the stencil buffer.
    public var stencilFuncMask: Int = 0xff

    /// The stencil operation when the comparison fails.
    public var stencilFail: StencilOp = KeepStencilOp

    /// The stencil operation when the comparison passes but the depth test fails.
    public var stencilZFail: StencilOp = KeepStencilOp

    /// The stencil operation when both the comparison and depth test pass.
    public var stencilZPass: StencilOp = KeepStencilOp

    /// Whether stencil operations are enabled.
    public var stencilWrite: Bool = false

    /// User-defined clipping planes in world space.
    public var clippingPlanes: [Plane]?

    /// Whether clipping keeps only the intersection of clipping planes.
    public var clipIntersection: Bool = false

    /// Whether shadows are clipped by the material's clipping planes.
    public var clipShadows: Bool = false

    /// Which side of faces casts shadows, or `nil` to derive it from `side`.
    public var shadowSide: Side?

    /// Whether the material's color is written to the color buffer.
    public var colorWrite: Bool = true

    /// An optional shader precision override.
    public var precision: Precision?

    /// Whether polygon offset is enabled.
    public var polygonOffset: Bool = false

    /// The factor multiplied by an implementation-specific polygon offset value.
    public var polygonOffsetFactor: CGFloat = 0

    /// The constant polygon offset value.
    public var polygonOffsetUnits: CGFloat = 0

    /// Whether dithering is applied to the output color.
    public var dithering: Bool = false

    /// Whether alpha-to-coverage is enabled.
    public var alphaToCoverage: Bool = false

    /// Whether the alpha value is premultiplied.
    public var premultipliedAlpha: Bool = false

    /// Whether double-sided transparent materials render in a single pass.
    public var forceSinglePass: Bool = false

    /// Whether the material may be overridden by a scene override material.
    public var allowOverride: Bool = true

    /// Whether objects using the material are visible.
    public var visible: Bool = true

    /// Whether the material is rendered with the renderer's tone mapping.
    public var toneMapped: Bool = true

    /// Custom data attached to the material.
    public var userData: [String: Any] = [:]

    /// Shader preprocessor definitions keyed by name.
    public var defines: [String: String] = [:]

    /// Incremented whenever `needsUpdate` is set to `true` or shader-affecting state changes.
    open var version: Int = 0

    private var _alphaTest: CGFloat = 0

    /// The alpha threshold below which fragments are discarded.
    public var alphaTest: CGFloat {
        get { _alphaTest }
        set {
            if (_alphaTest > 0) != (newValue > 0) {
                version += 1
            }
            _alphaTest = newValue
        }
    }

    private var onBeforeCompileKey: String?

    /// An optional callback invoked before a shader program is compiled.
    public var onBeforeCompile: (@MainActor (inout ShaderSource) -> Void)? {
        didSet {
            onBeforeCompileKey = onBeforeCompile == nil ? nil : MathUtils.generateUUID()
        }
    }

    /// An optional callback invoked before an object is rendered.
    public var onBeforeRender: (@MainActor (Any?, Any?, Any?, Any?, Any?, Any?) -> Void)?

    /// An optional callback invoked when the renderer builds the material pipeline.
    public var onBuild: (@MainActor () -> Void)?

    public required override init() {
        id = IDCounters.material.next()
        uuid = MathUtils.generateUUID()
        super.init()
    }

    /// Whether the material needs recompilation.
    ///
    /// Setting this to `true` increments `version`.
    public var needsUpdate: Bool {
        get { false }
        set {
            if newValue {
                version += 1
            }
        }
    }

    /// Returns a program cache key for the material's custom shader setup.
    open func customProgramCacheKey() -> String {
        onBeforeCompileKey ?? "Material.onBeforeCompile"
    }

    /// Serializes the material into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        var meta: [String: Any] = [
            "textures": [String: Any](),
            "images": [String: Any](),
        ]
        var data = toJSON(&meta)
        let textures = MaterialSerialization.cachedObjects("textures", meta: &meta)
        let images = MaterialSerialization.cachedObjects("images", meta: &meta)
        if !textures.isEmpty {
            data["textures"] = textures
        }
        if !images.isEmpty {
            data["images"] = images
        }
        return data
    }

    /// Serializes the material into the given metadata context.
    open func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data: [String: Any] = [:]
        data["metadata"] = [
            "version": 4.7,
            "type": "Material",
            "generator": "Material.toJSON",
        ]
        data["uuid"] = uuid
        data["type"] = type
        data["blending"] = blending.rawValue
        data["side"] = side.rawValue
        data["shadowSide"] = shadowSide.map { $0.rawValue as Any } ?? NSNull()
        data["vertexColors"] = vertexColors
        data["opacity"] = opacity
        data["transparent"] = transparent
        data["blendSrc"] = blendSrc.rawValue
        data["blendDst"] = blendDst.rawValue
        data["blendEquation"] = blendEquation.rawValue
        data["blendSrcAlpha"] = blendSrcAlpha.map { $0.rawValue as Any } ?? NSNull()
        data["blendDstAlpha"] = blendDstAlpha.map { $0.rawValue as Any } ?? NSNull()
        data["blendEquationAlpha"] = blendEquationAlpha.map { $0.rawValue as Any } ?? NSNull()
        data["blendColor"] = blendColor.getHex()
        data["blendAlpha"] = blendAlpha
        data["depthFunc"] = depthFunc.rawValue
        data["depthTest"] = depthTest
        data["depthWrite"] = depthWrite
        data["colorWrite"] = colorWrite
        data["clipIntersection"] = clipIntersection
        data["clipShadows"] = clipShadows
        data["stencilWriteMask"] = stencilWriteMask
        data["stencilFunc"] = stencilFunc.rawValue
        data["stencilRef"] = stencilRef
        data["stencilFuncMask"] = stencilFuncMask
        data["stencilFail"] = stencilFail.rawValue
        data["stencilZFail"] = stencilZFail.rawValue
        data["stencilZPass"] = stencilZPass.rawValue
        data["stencilWrite"] = stencilWrite
        data["polygonOffset"] = polygonOffset
        data["polygonOffsetFactor"] = polygonOffsetFactor
        data["polygonOffsetUnits"] = polygonOffsetUnits
        data["dithering"] = dithering
        data["alphaTest"] = alphaTest
        data["alphaHash"] = alphaHash
        data["alphaToCoverage"] = alphaToCoverage
        data["premultipliedAlpha"] = premultipliedAlpha
        data["forceSinglePass"] = forceSinglePass
        data["allowOverride"] = allowOverride
        data["visible"] = visible
        data["toneMapped"] = toneMapped
        data["name"] = name
        if let clippingPlanes, !clippingPlanes.isEmpty {
            data["clippingPlanes"] = clippingPlanes.map { plane -> [String: Any] in
                let json = plane.toJSON()
                return ["normal": json.normal, "constant": json.constant]
            }
        }
        if !userData.isEmpty {
            data["userData"] = userData
        }
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    open func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        if let value = JSONSupport.string(json["uuid"]) { uuid = value }
        if let value = JSONSupport.string(json["name"]) { name = value }
        if let value = JSONSupport.int(json["blending"]), let blending = Blending(rawValue: value) {
            self.blending = blending
        }
        if let value = JSONSupport.int(json["side"]), let side = Side(rawValue: value) { self.side = side }
        if let value = JSONSupport.int(json["shadowSide"]), let side = Side(rawValue: value) { shadowSide = side }
        if let value = JSONSupport.bool(json["vertexColors"]) { vertexColors = value }
        if let value = JSONSupport.float(json["opacity"]) { opacity = value }
        if let value = JSONSupport.bool(json["transparent"]) { transparent = value }
        if let value = JSONSupport.int(json["blendSrc"]), let factor = BlendFactor(rawValue: value) {
            blendSrc = factor
        }
        if let value = JSONSupport.int(json["blendDst"]), let factor = BlendFactor(rawValue: value) {
            blendDst = factor
        }
        if let value = JSONSupport.int(json["blendEquation"]), let equation = BlendEquation(rawValue: value) {
            blendEquation = equation
        }
        if let value = JSONSupport.int(json["blendSrcAlpha"]), let factor = BlendFactor(rawValue: value) {
            blendSrcAlpha = factor
        }
        if let value = JSONSupport.int(json["blendDstAlpha"]), let factor = BlendFactor(rawValue: value) {
            blendDstAlpha = factor
        }
        if let value = JSONSupport.int(json["blendEquationAlpha"]), let equation = BlendEquation(rawValue: value) {
            blendEquationAlpha = equation
        }
        if let value = JSONSupport.int(json["blendColor"]) { blendColor.setHex(value) }
        if let value = JSONSupport.float(json["blendAlpha"]) { blendAlpha = value }
        if let value = JSONSupport.int(json["depthFunc"]), let depthFunc = DepthFunc(rawValue: value) {
            self.depthFunc = depthFunc
        }
        if let value = JSONSupport.bool(json["depthTest"]) { depthTest = value }
        if let value = JSONSupport.bool(json["depthWrite"]) { depthWrite = value }
        if let value = JSONSupport.bool(json["colorWrite"]) { colorWrite = value }
        if let value = JSONSupport.int(json["stencilWriteMask"]) { stencilWriteMask = value }
        if let value = JSONSupport.int(json["stencilFunc"]), let stencilFunc = StencilFunc(rawValue: value) {
            self.stencilFunc = stencilFunc
        }
        if let value = JSONSupport.int(json["stencilRef"]) { stencilRef = value }
        if let value = JSONSupport.int(json["stencilFuncMask"]) { stencilFuncMask = value }
        if let value = JSONSupport.int(json["stencilFail"]), let op = StencilOp(rawValue: value) { stencilFail = op }
        if let value = JSONSupport.int(json["stencilZFail"]), let op = StencilOp(rawValue: value) { stencilZFail = op }
        if let value = JSONSupport.int(json["stencilZPass"]), let op = StencilOp(rawValue: value) { stencilZPass = op }
        if let value = JSONSupport.bool(json["stencilWrite"]) { stencilWrite = value }
        if let planes = json["clippingPlanes"] as? [[String: Any]] {
            clippingPlanes = planes.map { entry in
                let normalValues = JSONSupport.floats(entry["normal"]) ?? []
                let normal =
                    normalValues.count >= 3
                    ? Vector3(normalValues[0], normalValues[1], normalValues[2])
                    : Vector3(1, 0, 0)
                let constant = JSONSupport.float(entry["constant"]) ?? 0
                return Plane(normal, constant)
            }
        }
        if let value = JSONSupport.bool(json["clipIntersection"]) { clipIntersection = value }
        if let value = JSONSupport.bool(json["clipShadows"]) { clipShadows = value }
        if let value = JSONSupport.bool(json["polygonOffset"]) { polygonOffset = value }
        if let value = JSONSupport.float(json["polygonOffsetFactor"]) { polygonOffsetFactor = value }
        if let value = JSONSupport.float(json["polygonOffsetUnits"]) { polygonOffsetUnits = value }
        if let value = JSONSupport.bool(json["dithering"]) { dithering = value }
        if let value = JSONSupport.float(json["alphaTest"]) { alphaTest = value }
        if let value = JSONSupport.bool(json["alphaHash"]) { alphaHash = value }
        if let value = JSONSupport.bool(json["alphaToCoverage"]) { alphaToCoverage = value }
        if let value = JSONSupport.bool(json["premultipliedAlpha"]) { premultipliedAlpha = value }
        if let value = JSONSupport.bool(json["forceSinglePass"]) { forceSinglePass = value }
        if let value = JSONSupport.bool(json["allowOverride"]) { allowOverride = value }
        if let value = JSONSupport.bool(json["visible"]) { visible = value }
        if let value = JSONSupport.bool(json["toneMapped"]) { toneMapped = value }
        if let value = JSONSupport.string(json["precision"]), let precision = Precision(rawValue: value) {
            self.precision = precision
        }
        if let value = json["userData"] as? [String: Any] { userData = value }
        return self
    }

    /// Returns a new material with copied values from this instance.
    open func clone() -> Self {
        let cloned = Self.init()
        return cloned.copy(self)
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    open func copy(_ source: Material) -> Self {
        name = source.name
        blending = source.blending
        side = source.side
        vertexColors = source.vertexColors
        opacity = source.opacity
        transparent = source.transparent
        blendSrc = source.blendSrc
        blendDst = source.blendDst
        blendEquation = source.blendEquation
        blendSrcAlpha = source.blendSrcAlpha
        blendDstAlpha = source.blendDstAlpha
        blendEquationAlpha = source.blendEquationAlpha
        blendColor.copy(source.blendColor)
        blendAlpha = source.blendAlpha
        depthFunc = source.depthFunc
        depthTest = source.depthTest
        depthWrite = source.depthWrite
        stencilWriteMask = source.stencilWriteMask
        stencilFunc = source.stencilFunc
        stencilRef = source.stencilRef
        stencilFuncMask = source.stencilFuncMask
        stencilFail = source.stencilFail
        stencilZFail = source.stencilZFail
        stencilZPass = source.stencilZPass
        stencilWrite = source.stencilWrite
        clippingPlanes = source.clippingPlanes
        clipIntersection = source.clipIntersection
        clipShadows = source.clipShadows
        shadowSide = source.shadowSide
        colorWrite = source.colorWrite
        precision = source.precision
        polygonOffset = source.polygonOffset
        polygonOffsetFactor = source.polygonOffsetFactor
        polygonOffsetUnits = source.polygonOffsetUnits
        dithering = source.dithering
        alphaTest = source.alphaTest
        alphaHash = source.alphaHash
        alphaToCoverage = source.alphaToCoverage
        premultipliedAlpha = source.premultipliedAlpha
        forceSinglePass = source.forceSinglePass
        allowOverride = source.allowOverride
        visible = source.visible
        toneMapped = source.toneMapped
        userData = Material.deepCopyUserData(source.userData)
        return self
    }

    /// Dispatches a `dispose` event for GPU resources associated with this material.
    open func dispose() {
        dispatchEvent("dispose")
    }

    func serializeTexture(
        _ key: String,
        _ texture: Texture?,
        into data: inout [String: Any],
        meta: inout [String: Any],
    ) {
        guard let texture else { return }
        data[key] = MaterialSerialization.textureUUID(texture, meta: &meta)
    }

    private static func deepCopyUserData(_ userData: [String: Any]) -> [String: Any] {
        guard !userData.isEmpty else { return [:] }
        guard JSONSerialization.isValidJSONObject(userData),
            let data = try? JSONSerialization.data(withJSONObject: userData),
            let object = try? JSONSerialization.jsonObject(with: data),
            let dictionary = object as? [String: Any]
        else {
            return userData
        }
        return dictionary
    }
}
