import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// A material for custom GLSL shaders with built-in engine integration.
///
/// ```js
/// const material = new THREE.ShaderMaterial();
/// ```
///
/// ```swift
/// let material = ShaderMaterial()
/// ```
@MainActor
@ThreeFlag("isShaderMaterial")
open class ShaderMaterial: Material {
    /// Optional WebGL 2 extensions enabled for the material.
    ///
    /// ```js
    /// material.extensions.clipCullDistance = true;
    /// ```
    ///
    /// ```swift
    /// material.extensions.clipCullDistance = true
    /// ```
    @ThreeMemberwiseInit
    public struct Extensions: Sendable, Equatable {
        /// Enables vertex shader clipping.
        @ThreeInit(default: false)
        public var clipCullDistance: Bool

        /// Enables vertex shader multi-draw.
        @ThreeInit(default: false)
        public var multiDraw: Bool
    }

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
        public var forceSinglePass: Bool = true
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
        /// The uniforms parameter.
        public var uniforms: [String: Uniform] = [:]
        /// The uniformsGroups parameter.
        public var uniformsGroups: [UniformsGroup] = []
        /// The vertexShader parameter.
        public var vertexShader: String =
            "\nvoid main() {\n\tgl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );\n}\n"
        /// The fragmentShader parameter.
        public var fragmentShader: String = "\nvoid main() {\n\tgl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );\n}\n"
        /// The linewidth parameter.
        public var linewidth: CGFloat = 1
        /// The wireframe parameter.
        public var wireframe: Bool = false
        /// The wireframeLinewidth parameter.
        public var wireframeLinewidth: CGFloat = 1
        /// The fog parameter.
        public var fog: Bool = false
        /// The lights parameter.
        public var lights: Bool = false
        /// The clipping parameter.
        public var clipping: Bool = false
        /// The extensions parameter.
        public var extensions: Extensions = Extensions()
        /// The defaultAttributeValues parameter.
        public var defaultAttributeValues: [String: [CGFloat]] = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]
        /// The index0AttributeName parameter.
        public var index0AttributeName: String? = nil
        /// The uniformsNeedUpdate parameter.
        public var uniformsNeedUpdate: Bool = false
        /// The glslVersion parameter.
        public var glslVersion: GLSLVersion? = nil
    }

    /// The shader uniforms.
    public var uniforms: [String: Uniform] = [:]

    /// The uniform groups processed by the shader.
    public var uniformsGroups: [UniformsGroup] = []

    /// The vertex shader source.
    public var vertexShader: String = DefaultShaderSources.vertex

    /// The fragment shader source.
    public var fragmentShader: String = DefaultShaderSources.fragment

    /// The line thickness.
    public var linewidth: CGFloat = 1

    /// Whether the geometry is rendered as a wireframe.
    public var wireframe: Bool = false

    /// The wireframe line thickness.
    public var wireframeLinewidth: CGFloat = 1

    /// Whether the material is affected by fog.
    public var fog: Bool = false

    /// Whether the shader uses built-in lighting uniforms.
    public var lights: Bool = false

    /// Whether the shader uses clipping planes.
    public var clipping: Bool = false

    /// The shader extensions enabled for the material.
    public var extensions: Extensions = Extensions()

    /// Default attribute values used when a geometry lacks an attribute.
    public var defaultAttributeValues: [String: [CGFloat]] = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]

    /// The generic attribute location bound to index zero.
    public var index0AttributeName: String? = nil

    /// Whether uniforms are updated before the next render.
    public var uniformsNeedUpdate: Bool = false

    /// The GLSL version of the shader source.
    public var glslVersion: GLSLVersion? = nil

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "ShaderMaterial"
        forceSinglePass = true
        uniforms = [:]
        uniformsGroups = []
        vertexShader = DefaultShaderSources.vertex
        fragmentShader = DefaultShaderSources.fragment
        linewidth = 1
        wireframe = false
        wireframeLinewidth = 1
        fog = false
        lights = false
        clipping = false
        extensions = Extensions()
        defaultAttributeValues = ["color": [1, 1, 1], "uv": [0, 0], "uv1": [0, 0]]
        index0AttributeName = nil
        uniformsNeedUpdate = false
        glslVersion = nil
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
        uniforms = parameters.uniforms
        uniformsGroups = parameters.uniformsGroups
        vertexShader = parameters.vertexShader
        fragmentShader = parameters.fragmentShader
        linewidth = parameters.linewidth
        wireframe = parameters.wireframe
        wireframeLinewidth = parameters.wireframeLinewidth
        fog = parameters.fog
        lights = parameters.lights
        clipping = parameters.clipping
        extensions = parameters.extensions
        defaultAttributeValues = parameters.defaultAttributeValues
        index0AttributeName = parameters.index0AttributeName
        uniformsNeedUpdate = parameters.uniformsNeedUpdate
        glslVersion = parameters.glslVersion
    }

    /// Copies values from the given material to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        guard let source = source as? ShaderMaterial else { return self }
        fragmentShader = source.fragmentShader
        vertexShader = source.vertexShader
        uniforms = Self.cloneUniforms(source.uniforms)
        uniformsGroups = source.uniformsGroups.map { $0.clone() }
        defines = source.defines
        wireframe = source.wireframe
        wireframeLinewidth = source.wireframeLinewidth
        linewidth = source.linewidth
        fog = source.fog
        lights = source.lights
        clipping = source.clipping
        extensions = source.extensions
        glslVersion = source.glslVersion
        defaultAttributeValues = source.defaultAttributeValues
        index0AttributeName = source.index0AttributeName
        uniformsNeedUpdate = source.uniformsNeedUpdate
        return self
    }

    /// Serializes the material into the given metadata context.
    public override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        data["glslVersion"] = glslVersion?.rawValue ?? NSNull()
        var serializedUniforms: [String: Any] = [:]
        for (name, uniform) in uniforms {
            let value = uniform.value
            if let texture = value as? Texture {
                serializedUniforms[name] = [
                    "type": "t",
                    "value": MaterialSerialization.textureUUID(texture, meta: &meta),
                ]
            } else if let color = value as? Color {
                serializedUniforms[name] = ["type": "c", "value": color.getHex()]
            } else if let vector = value as? Vector2 {
                serializedUniforms[name] = ["type": "v2", "value": vector.toArray()]
            } else if let vector = value as? Vector3 {
                serializedUniforms[name] = ["type": "v3", "value": vector.toArray()]
            } else if let vector = value as? Vector4 {
                serializedUniforms[name] = ["type": "v4", "value": vector.toArray()]
            } else if let matrix = value as? Matrix3 {
                serializedUniforms[name] = ["type": "m3", "value": matrix.toArray()]
            } else if let matrix = value as? Matrix4 {
                serializedUniforms[name] = ["type": "m4", "value": matrix.toArray()]
            } else {
                serializedUniforms[name] = ["value": value]
            }
        }
        data["uniforms"] = serializedUniforms
        if !defines.isEmpty {
            data["defines"] = defines
        }
        data["vertexShader"] = vertexShader
        data["fragmentShader"] = fragmentShader
        data["lights"] = lights
        data["clipping"] = clipping
        data["wireframe"] = wireframe
        data["wireframeLinewidth"] = wireframeLinewidth
        data["linewidth"] = linewidth
        data["fog"] = fog
        var enabledExtensions: [String: Bool] = [:]
        if extensions.clipCullDistance {
            enabledExtensions["clipCullDistance"] = true
        }
        if extensions.multiDraw {
            enabledExtensions["multiDraw"] = true
        }
        if !enabledExtensions.isEmpty {
            data["extensions"] = enabledExtensions
        }
        return data
    }

    /// Deserializes material values from the given JSON dictionary.
    @discardableResult
    public override func fromJSON(_ json: [String: Any], textures: [String: Texture] = [:]) -> Self {
        super.fromJSON(json, textures: textures)
        if let serializedUniforms = json["uniforms"] as? [String: Any] {
            var restored: [String: Uniform] = [:]
            for (name, rawUniform) in serializedUniforms {
                guard let uniform = rawUniform as? [String: Any] else { continue }
                let type = JSONSupport.string(uniform["type"]) ?? ""
                let rawValue = uniform["value"]
                switch type {
                case "t":
                    if let uuid = JSONSupport.string(rawValue), let texture = textures[uuid] {
                        restored[name] = Uniform(texture)
                    } else {
                        restored[name] = Uniform(NSNull())
                    }
                case "c":
                    restored[name] = Uniform(Color(JSONSupport.int(rawValue) ?? 0))
                case "v2":
                    var vector = Vector2()
                    if let values = JSONSupport.floats(rawValue) { vector.fromArray(values) }
                    restored[name] = Uniform(vector)
                case "v3":
                    var vector = Vector3()
                    if let values = JSONSupport.floats(rawValue) { vector.fromArray(values) }
                    restored[name] = Uniform(vector)
                case "v4":
                    var vector = Vector4()
                    if let values = JSONSupport.floats(rawValue) { vector.fromArray(values) }
                    restored[name] = Uniform(vector)
                case "m3":
                    var matrix = Matrix3()
                    if let values = JSONSupport.floats(rawValue) { matrix.fromArray(values) }
                    restored[name] = Uniform(matrix)
                case "m4":
                    var matrix = Matrix4()
                    if let values = JSONSupport.floats(rawValue) { matrix.fromArray(values) }
                    restored[name] = Uniform(matrix)
                default:
                    restored[name] = Uniform(rawValue ?? NSNull())
                }
            }
            uniforms = restored
        }
        if let value = json["defines"] as? [String: String] { defines = value }
        if let value = JSONSupport.string(json["vertexShader"]) { vertexShader = value }
        if let value = JSONSupport.string(json["fragmentShader"]) { fragmentShader = value }
        if let value = JSONSupport.string(json["glslVersion"]), let value = GLSLVersion(rawValue: value) {
            glslVersion = value
        }
        if let extensions = json["extensions"] as? [String: Any] {
            if let value = JSONSupport.bool(extensions["clipCullDistance"]) { self.extensions.clipCullDistance = value }
            if let value = JSONSupport.bool(extensions["multiDraw"]) { self.extensions.multiDraw = value }
        }
        if let value = JSONSupport.bool(json["lights"]) { lights = value }
        if let value = JSONSupport.bool(json["clipping"]) { clipping = value }
        if let value = JSONSupport.bool(json["wireframe"]) { wireframe = value }
        if let value = JSONSupport.float(json["wireframeLinewidth"]) { wireframeLinewidth = value }
        if let value = JSONSupport.float(json["linewidth"]) { linewidth = value }
        if let value = JSONSupport.bool(json["fog"]) { fog = value }
        return self
    }

    private static func cloneUniforms(_ source: [String: Uniform]) -> [String: Uniform] {
        var cloned: [String: Uniform] = [:]
        for (name, uniform) in source {
            if let texture = uniform.value as? Texture {
                if texture.isRenderTargetTexture {
                    cloned[name] = Uniform(NSNull())
                } else {
                    cloned[name] = Uniform(texture.clone())
                }
            } else {
                cloned[name] = uniform.clone()
            }
        }
        return cloned
    }
}
