import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Screen-space ambient occlusion pass.
///
/// ```js
/// const pass = new SSAOPass( scene, camera, 512, 512 );
/// ```
///
/// ```swift
/// let pass = SSAOPass(scene: scene, camera: camera, width: 512, height: 512)
/// ```
@MainActor
public final class SSAOPass: Pass {
    public let scene: Scene
    public let camera: Camera
    public var width: Int
    public var height: Int
    public var kernelSize: Int
    public var kernelRadius: CGFloat = 8
    public var kernel: [Vector3] = []
    public var minDistance: CGFloat = 0.005
    public var maxDistance: CGFloat = 0.1
    public var output: Int = 0
    public var ssaoMaterial: ShaderMaterial
    public var normalMaterial = MeshNormalMaterial()
    public var blurMaterial: ShaderMaterial
    public var depthRenderMaterial: ShaderMaterial
    public var copyMaterial: ShaderMaterial
    public var normalRenderTarget: MetalRenderTarget?
    public var ssaoRenderTarget: MetalRenderTarget?
    public var blurRenderTarget: MetalRenderTarget?

    public init(scene: Scene, camera: Camera, width: Int = 512, height: Int = 512, kernelSize: Int = 32) {
        self.scene = scene
        self.camera = camera
        self.width = width
        self.height = height
        self.kernelSize = kernelSize
        ssaoMaterial = ShaderMaterial()
        ssaoMaterial.name = "SSAOPass.material"
        let ssaoShader = SSAOShader()
        ssaoMaterial.uniforms = ssaoShader.uniforms
        ssaoMaterial.vertexShader = ssaoShader.vertexShader
        ssaoMaterial.fragmentShader = ssaoShader.fragmentShader
        blurMaterial = ShaderMaterial()
        blurMaterial.name = "SSAOPass.blur"
        depthRenderMaterial = ShaderMaterial()
        depthRenderMaterial.name = "SSAOPass.depth"
        copyMaterial = ShaderMaterial()
        copyMaterial.name = "SSAOPass.copy"
        super.init()
        clear = true
        needsSwap = false
        kernel = (0..<max(1, kernelSize)).map { _ in Vector3() }
        normalRenderTarget = try? MetalRenderTarget(width: max(1, width), height: max(1, height))
        ssaoRenderTarget = try? MetalRenderTarget(
            width: max(1, width),
            height: max(1, height),
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        blurRenderTarget = try? MetalRenderTarget(
            width: max(1, width),
            height: max(1, height),
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
    }

    public override func setSize(width: Int, height: Int) {
        self.width = max(1, width)
        self.height = max(1, height)
        normalRenderTarget = try? MetalRenderTarget(width: self.width, height: self.height)
        ssaoRenderTarget = try? MetalRenderTarget(
            width: self.width,
            height: self.height,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        blurRenderTarget = try? MetalRenderTarget(
            width: self.width,
            height: self.height,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        renderer.setRenderTarget(writeBuffer)
        renderer.render(scene, camera)
        renderer.setRenderTarget(nil)
    }

    public override func dispose() {
        ssaoMaterial.dispose()
        normalMaterial.dispose()
        blurMaterial.dispose()
        depthRenderMaterial.dispose()
        copyMaterial.dispose()
        normalRenderTarget?.texture.dispose()
        ssaoRenderTarget?.texture.dispose()
        blurRenderTarget?.texture.dispose()
        normalRenderTarget = nil
        ssaoRenderTarget = nil
        blurRenderTarget = nil
    }
}

/// Scalable ambient obscurance pass.
///
/// ```js
/// const pass = new SAOPass( scene, camera );
/// ```
///
/// ```swift
/// let pass = SAOPass(scene: scene, camera: camera)
/// ```
@MainActor
public final class SAOPass: Pass {
    public enum Output: Int {
        case beauty = 0
        case depth = 1
        case normal = 2
        case ao = 3
        case blurredAO = 4
        case aoOnly = 5
    }

    public let scene: Scene
    public let camera: Camera
    public var resolution: Vector2
    public var output: Output = .beauty
    public var params: Parameters
    public var saoMaterial: ShaderMaterial
    public var vBlurMaterial: ShaderMaterial
    public var hBlurMaterial: ShaderMaterial
    public var materialCopy: ShaderMaterial
    public var normalMaterial = MeshNormalMaterial()
    public var saoRenderTarget: MetalRenderTarget?
    public var blurIntermediateRenderTarget: MetalRenderTarget?
    public var normalRenderTarget: MetalRenderTarget?

    public struct Parameters: Sendable {
        public var output: Int = 0
        public var saoBias: CGFloat = 0.01
        public var saoIntensity: CGFloat = 0.18
        public var saoScale: CGFloat = 1
        public var saoSamples: Int = 2
        public var saoKernelRadius: CGFloat = 100
        public var saoMinResolution: CGFloat = 0
        public var saoBlur: Bool = true
        public var saoBlurRadius: CGFloat = 8
        public var saoBlurStdDev: CGFloat = 4
        public var saoBlurDepthCutoff: CGFloat = 0.01
        public init() {}
    }

    public init(scene: Scene, camera: Camera, resolution: Vector2 = Vector2(256, 256)) {
        self.scene = scene
        self.camera = camera
        self.resolution = resolution
        params = Parameters()
        saoMaterial = ShaderMaterial()
        saoMaterial.name = "SAOPass.sao"
        vBlurMaterial = ShaderMaterial()
        vBlurMaterial.name = "SAOPass.vBlur"
        hBlurMaterial = ShaderMaterial()
        hBlurMaterial.name = "SAOPass.hBlur"
        materialCopy = ShaderMaterial()
        materialCopy.name = "SAOPass.copy"
        super.init()
        clear = true
        needsSwap = false
        let w = max(1, Int(resolution.x))
        let h = max(1, Int(resolution.y))
        saoRenderTarget = try? MetalRenderTarget(width: w, height: h, pixelFormat: .rgba16Float, depthFormat: .invalid)
        blurIntermediateRenderTarget = try? MetalRenderTarget(
            width: w,
            height: h,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        normalRenderTarget = try? MetalRenderTarget(width: w, height: h)
    }

    public override func setSize(width: Int, height: Int) {
        resolution.set(CGFloat(max(1, width)), CGFloat(max(1, height)))
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        renderer.setRenderTarget(writeBuffer)
        renderer.render(scene, camera)
        renderer.setRenderTarget(nil)
    }

    public override func dispose() {
        saoMaterial.dispose()
        vBlurMaterial.dispose()
        hBlurMaterial.dispose()
        materialCopy.dispose()
        normalMaterial.dispose()
        saoRenderTarget?.texture.dispose()
        blurIntermediateRenderTarget?.texture.dispose()
        normalRenderTarget?.texture.dispose()
        saoRenderTarget = nil
        blurIntermediateRenderTarget = nil
        normalRenderTarget = nil
    }
}

/// Ground-truth ambient occlusion pass.
///
/// ```js
/// const pass = new GTAOPass( scene, camera );
/// ```
///
/// ```swift
/// let pass = GTAOPass(scene: scene, camera: camera)
/// ```
@MainActor
public final class GTAOPass: Pass {
    /// Construction parameters for external depth and normal inputs.
    @ThreeMemberwiseInit
    public struct Parameters {
        /// An optional external depth texture. Supplying it disables the internal GBuffer prepass.
        @ThreeInit(default: nil)
        public var depthTexture: Texture?
        /// An optional external normal texture.
        @ThreeInit(default: nil)
        public var normalTexture: Texture?
    }

    /// The scene the pass renders.
    public let scene: Scene
    /// The camera used by the pass.
    public let camera: Camera
    /// The width of the effect in pixels.
    public var width: Int
    /// The height of the effect in pixels.
    public var height: Int
    /// The output mode.
    public var output: Int = 0
    /// The AO blend intensity.
    public var blendIntensity: CGFloat = 1
    /// The number of Poisson denoise rings.
    public var pdRings: CGFloat = 2
    /// The Poisson denoise radius exponent.
    public var pdRadiusExponent: CGFloat = 2
    /// The Poisson denoise sample count.
    public var pdSamples: Int = 16
    /// The GTAO magic square noise texture.
    public var gtaoNoiseTexture: DataTexture
    /// The Poisson denoise noise texture.
    public var pdNoiseTexture: DataTexture
    /// The GTAO shader material.
    public var gtaoMaterial: ShaderMaterial
    /// The Poisson denoise material.
    public var pdMaterial: ShaderMaterial
    /// The copy material.
    public var copyMaterial: ShaderMaterial
    /// The blend material.
    public var blendMaterial: ShaderMaterial
    /// The normal prepass material.
    public var normalMaterial = MeshNormalMaterial()
    /// The depth preview material.
    public var depthRenderMaterial: ShaderMaterial
    /// The GTAO render target.
    public var gtaoRenderTarget: MetalRenderTarget?
    /// The Poisson denoise render target.
    public var pdRenderTarget: MetalRenderTarget?
    /// The internal GBuffer target, or `nil` when external inputs are active.
    public var normalRenderTarget: MetalRenderTarget?
    /// Whether the pass renders the internal GBuffer prepass.
    public var _renderGBuffer: Bool = true
    /// The depth texture used by the pass.
    public var depthTexture: Texture?
    /// The normal texture used by the pass.
    public var normalTexture: Texture?
    /// The computed AO texture.
    public var gtaoMap: Texture? { pdRenderTarget?.texture }

    private let fsQuad: FullScreenQuad
    private let backgroundMaterial: ShaderMaterial
    private let nullNormalTexture: DataTexture
    private var visibilityCache: [Object3D] = []

    /// Creates a GTAO pass.
    public init(
        scene: Scene,
        camera: Camera,
        width: Int = 512,
        height: Int = 512,
        parameters: Parameters? = nil,
    ) {
        self.scene = scene
        self.camera = camera
        self.width = max(1, width)
        self.height = max(1, height)

        let gtaoNoise = generateMagicSquareNoise()
        let pdNoise = Self.makePdNoiseTexture()

        let gtaoShader = GTAOShader()
        gtaoMaterial = ShaderMaterial()
        gtaoMaterial.name = "GTAOPass.gtao"
        gtaoMaterial.defines = gtaoShader.defines
        gtaoMaterial.defines["PERSPECTIVE_CAMERA"] = camera is PerspectiveCamera ? "1" : "0"
        gtaoMaterial.defines["SAMPLES"] = gtaoShader.defines["SAMPLES"] ?? "16"
        gtaoMaterial.uniforms = gtaoShader.uniforms
        gtaoMaterial.vertexShader = gtaoShader.vertexShader
        gtaoMaterial.fragmentShader = gtaoShader.fragmentShader
        gtaoMaterial.blending = NoBlending
        gtaoMaterial.depthTest = false
        gtaoMaterial.depthWrite = false

        let pdShader = PoissonDenoiseShader()
        pdMaterial = ShaderMaterial()
        pdMaterial.name = "GTAOPass.pd"
        pdMaterial.defines = pdShader.defines
        pdMaterial.uniforms = pdShader.uniforms
        pdMaterial.vertexShader = pdShader.vertexShader
        pdMaterial.fragmentShader = pdShader.fragmentShader
        pdMaterial.depthTest = false
        pdMaterial.depthWrite = false

        let copyShader = CopyShader()
        copyMaterial = ShaderMaterial()
        copyMaterial.name = "GTAOPass.copy"
        copyMaterial.uniforms = copyShader.uniforms
        copyMaterial.vertexShader = copyShader.vertexShader
        copyMaterial.fragmentShader = copyShader.fragmentShader
        copyMaterial.transparent = true
        copyMaterial.depthTest = false
        copyMaterial.depthWrite = false
        copyMaterial.blendSrc = DstColorFactor
        copyMaterial.blendDst = ZeroFactor
        copyMaterial.blendEquation = AddEquation
        copyMaterial.blendSrcAlpha = DstAlphaFactor
        copyMaterial.blendDstAlpha = ZeroFactor
        copyMaterial.blendEquationAlpha = AddEquation

        let blendShader = GTAOBlendShader()
        blendMaterial = ShaderMaterial()
        blendMaterial.name = "GTAOPass.blend"
        blendMaterial.defines = blendShader.defines
        blendMaterial.uniforms = blendShader.uniforms
        blendMaterial.vertexShader = blendShader.vertexShader
        blendMaterial.fragmentShader = blendShader.fragmentShader
        blendMaterial.transparent = true
        blendMaterial.depthTest = false
        blendMaterial.depthWrite = false
        blendMaterial.blending = CustomBlending
        blendMaterial.blendSrc = DstColorFactor
        blendMaterial.blendDst = ZeroFactor
        blendMaterial.blendEquation = AddEquation
        blendMaterial.blendSrcAlpha = DstAlphaFactor
        blendMaterial.blendDstAlpha = ZeroFactor
        blendMaterial.blendEquationAlpha = AddEquation

        let depthShader = GTAODepthShader()
        depthRenderMaterial = ShaderMaterial()
        depthRenderMaterial.name = "GTAOPass.depth"
        depthRenderMaterial.defines = depthShader.defines
        depthRenderMaterial.uniforms = depthShader.uniforms
        depthRenderMaterial.vertexShader = depthShader.vertexShader
        depthRenderMaterial.fragmentShader = depthShader.fragmentShader
        depthRenderMaterial.blending = NoBlending

        normalMaterial.blending = NoBlending

        let backgroundMaterial = ShaderMaterial()
        backgroundMaterial.name = "GTAOPass.background"
        backgroundMaterial.uniforms = ["clearColor": Uniform(Color(0x7777ff))]
        backgroundMaterial.vertexShader = """
            varying vec2 vUv;
            void main() {
                vUv = uv;
                gl_Position = vec4(position.xy, 1.0, 1.0);
            }
            """
        backgroundMaterial.fragmentShader = """
            uniform vec3 clearColor;
            varying vec2 vUv;
            void main() {
                gl_FragColor = vec4(clearColor, 1.0);
            }
            """
        backgroundMaterial.blending = NoBlending
        backgroundMaterial.depthTest = true
        backgroundMaterial.depthWrite = true
        backgroundMaterial.depthFunc = AlwaysDepth
        self.backgroundMaterial = backgroundMaterial

        let nullTexture = DataTexture(
            data: Data([0, 0, 0, 0]),
            width: 1,
            height: 1,
            format: RGBAFormat,
            type: UnsignedByteType,
        )
        nullTexture.magFilter = .nearest
        nullTexture.minFilter = .nearest
        nullTexture.needsUpdate = true

        self.gtaoNoiseTexture = gtaoNoise
        self.pdNoiseTexture = pdNoise
        self.nullNormalTexture = nullTexture
        self.fsQuad = FullScreenQuad(material: copyMaterial)
        super.init()
        clear = true

        gtaoRenderTarget = Self.makeTarget(width: self.width, height: self.height, name: "GTAOPass.gtao")
        pdRenderTarget = Self.makeTarget(width: self.width, height: self.height, name: "GTAOPass.pd")

        let nearFar = Self.cameraNearFar(camera)
        gtaoMaterial.uniforms["tNoise"]?.value = gtaoNoise
        gtaoMaterial.uniforms["resolution"]?.value = Vector2(CGFloat(self.width), CGFloat(self.height))
        gtaoMaterial.uniforms["cameraNear"]?.value = nearFar.near
        gtaoMaterial.uniforms["cameraFar"]?.value = nearFar.far
        gtaoMaterial.uniforms["cameraProjectionMatrix"]?.value = camera.projectionMatrix.clone()
        gtaoMaterial.uniforms["cameraProjectionMatrixInverse"]?.value = camera.projectionMatrixInverse.clone()
        gtaoMaterial.uniforms["cameraWorldMatrix"]?.value = camera.matrixWorld.clone()

        pdMaterial.uniforms["tDiffuse"]?.value = gtaoRenderTarget?.texture ?? Texture()
        pdMaterial.uniforms["tNoise"]?.value = pdNoise
        pdMaterial.uniforms["resolution"]?.value = Vector2(CGFloat(self.width), CGFloat(self.height))
        pdMaterial.uniforms["cameraProjectionMatrixInverse"]?.value = camera.projectionMatrixInverse.clone()
        pdMaterial.uniforms["lumaPhi"]?.value = CGFloat(10)
        pdMaterial.uniforms["depthPhi"]?.value = CGFloat(2)
        pdMaterial.uniforms["normalPhi"]?.value = CGFloat(3)
        pdMaterial.uniforms["radius"]?.value = CGFloat(8)

        depthRenderMaterial.uniforms["cameraNear"]?.value = nearFar.near
        depthRenderMaterial.uniforms["cameraFar"]?.value = nearFar.far

        setGBuffer(parameters?.depthTexture, normalTexture: parameters?.normalTexture)
    }

    /// Configures the GBuffer inputs.
    ///
    /// Passing a depth texture selects external inputs and disables the internal prepass.
    /// Passing no depth texture selects internal inputs and reuses or lazily allocates the
    /// internal GBuffer target. External textures remain owned by the caller.
    public func setGBuffer(_ depthTexture: Texture? = nil, normalTexture: Texture? = nil) {
        if let depthTexture {
            self.depthTexture = depthTexture
            self.normalTexture = normalTexture
            _renderGBuffer = false
        } else {
            if normalRenderTarget == nil {
                normalRenderTarget = Self.makeNormalTarget(width: width, height: height)
            }
            self.depthTexture = normalRenderTarget?.depthTextureView
            self.normalTexture = normalRenderTarget?.texture
            _renderGBuffer = true
        }

        let normalVectorType = self.normalTexture != nil ? "1" : "0"
        gtaoMaterial.defines["NORMAL_VECTOR_TYPE"] = normalVectorType
        gtaoMaterial.needsUpdate = true
        gtaoMaterial.uniforms["tNormal"]?.value = self.normalTexture as Any
        gtaoMaterial.uniforms["tDepth"]?.value = self.depthTexture as Any

        pdMaterial.defines["NORMAL_VECTOR_TYPE"] = normalVectorType
        pdMaterial.needsUpdate = true
        pdMaterial.uniforms["tNormal"]?.value = self.normalTexture as Any
        pdMaterial.uniforms["tDepth"]?.value = self.depthTexture as Any

        depthRenderMaterial.uniforms["tDepth"]?.value = self.depthTexture as Any
    }

    /// Configures the clip box of the GTAO shader.
    ///
    /// Passing a box limits ambient occlusion to the scene bounds. Passing `nil` disables
    /// clip box clipping.
    public func setSceneClipBox(_ box: Box3?) {
        if let box {
            if gtaoMaterial.defines["SCENE_CLIP_BOX"] != "1" {
                gtaoMaterial.needsUpdate = true
            }
            gtaoMaterial.defines["SCENE_CLIP_BOX"] = "1"
            gtaoMaterial.uniforms["sceneBoxMin"]?.value = box.min.clone()
            gtaoMaterial.uniforms["sceneBoxMax"]?.value = box.max.clone()
        } else {
            if gtaoMaterial.defines["SCENE_CLIP_BOX"] != "0" {
                gtaoMaterial.needsUpdate = true
            }
            gtaoMaterial.defines["SCENE_CLIP_BOX"] = "0"
        }
    }

    /// Updates the GTAO material from the given parameters.
    public func updateGtaoMaterial(
        radius: CGFloat? = nil,
        distanceExponent: CGFloat? = nil,
        thickness: CGFloat? = nil,
        distanceFallOff: CGFloat? = nil,
        scale: CGFloat? = nil,
        samples: Int? = nil,
        screenSpaceRadius: Bool? = nil,
    ) {
        if let radius {
            gtaoMaterial.uniforms["radius"]?.value = radius
        }
        if let distanceExponent {
            gtaoMaterial.uniforms["distanceExponent"]?.value = distanceExponent
        }
        if let thickness {
            gtaoMaterial.uniforms["thickness"]?.value = thickness
        }
        if let distanceFallOff {
            gtaoMaterial.uniforms["distanceFallOff"]?.value = distanceFallOff
            gtaoMaterial.needsUpdate = true
        }
        if let scale {
            gtaoMaterial.uniforms["scale"]?.value = scale
        }
        if let samples {
            let value = String(samples)
            if gtaoMaterial.defines["SAMPLES"] != value {
                gtaoMaterial.defines["SAMPLES"] = value
                gtaoMaterial.needsUpdate = true
            }
        }
        if let screenSpaceRadius {
            let value = screenSpaceRadius ? "1" : "0"
            if gtaoMaterial.defines["SCREEN_SPACE_RADIUS"] != value {
                gtaoMaterial.defines["SCREEN_SPACE_RADIUS"] = value
                gtaoMaterial.needsUpdate = true
            }
        }
    }

    /// Updates the Poisson denoise material from the given parameters.
    public func updatePdMaterial(
        lumaPhi: CGFloat? = nil,
        depthPhi: CGFloat? = nil,
        normalPhi: CGFloat? = nil,
        radius: CGFloat? = nil,
        radiusExponent: CGFloat? = nil,
        rings: CGFloat? = nil,
        samples: Int? = nil,
    ) {
        if let lumaPhi {
            pdMaterial.uniforms["lumaPhi"]?.value = lumaPhi
        }
        if let depthPhi {
            pdMaterial.uniforms["depthPhi"]?.value = depthPhi
        }
        if let normalPhi {
            pdMaterial.uniforms["normalPhi"]?.value = normalPhi
        }
        if let radius {
            pdMaterial.uniforms["radius"]?.value = radius
        }
        var updateShader = false
        if let radiusExponent, radiusExponent != pdRadiusExponent {
            pdRadiusExponent = radiusExponent
            updateShader = true
        }
        if let rings, rings != pdRings {
            pdRings = rings
            updateShader = true
        }
        if let samples, samples != pdSamples {
            pdSamples = samples
            updateShader = true
        }
        if updateShader {
            pdMaterial.defines["SAMPLES"] = String(pdSamples)
            pdMaterial.defines["SAMPLE_VECTORS"] = generatePdSamplePointInitializer(
                samples: pdSamples,
                rings: Int(pdRings),
                radiusExponent: pdRadiusExponent,
            )
            pdMaterial.needsUpdate = true
        }
    }

    public override func setSize(width: Int, height: Int) {
        self.width = max(1, width)
        self.height = max(1, height)
        gtaoRenderTarget?.dispose()
        gtaoRenderTarget?.texture.dispose()
        pdRenderTarget?.dispose()
        pdRenderTarget?.texture.dispose()
        gtaoRenderTarget = Self.makeTarget(width: self.width, height: self.height, name: "GTAOPass.gtao")
        pdRenderTarget = Self.makeTarget(width: self.width, height: self.height, name: "GTAOPass.pd")
        if normalRenderTarget != nil {
            normalRenderTarget?.dispose()
            normalRenderTarget?.texture.dispose()
            normalRenderTarget = Self.makeNormalTarget(width: self.width, height: self.height)
            if _renderGBuffer {
                self.depthTexture = normalRenderTarget?.depthTextureView
                self.normalTexture = normalRenderTarget?.texture
                gtaoMaterial.uniforms["tNormal"]?.value = self.normalTexture as Any
                gtaoMaterial.uniforms["tDepth"]?.value = self.depthTexture as Any
                pdMaterial.uniforms["tNormal"]?.value = self.normalTexture as Any
                pdMaterial.uniforms["tDepth"]?.value = self.depthTexture as Any
                depthRenderMaterial.uniforms["tDepth"]?.value = self.depthTexture as Any
            }
        }
        gtaoMaterial.uniforms["resolution"]?.value = Vector2(CGFloat(self.width), CGFloat(self.height))
        gtaoMaterial.uniforms["cameraProjectionMatrix"]?.value = camera.projectionMatrix.clone()
        gtaoMaterial.uniforms["cameraProjectionMatrixInverse"]?.value = camera.projectionMatrixInverse.clone()
        pdMaterial.uniforms["resolution"]?.value = Vector2(CGFloat(self.width), CGFloat(self.height))
        pdMaterial.uniforms["cameraProjectionMatrixInverse"]?.value = camera.projectionMatrixInverse.clone()
        pdMaterial.uniforms["tDiffuse"]?.value = gtaoRenderTarget?.texture ?? Texture()
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        if _renderGBuffer {
            hideNonMeshObjects()
            if let normalRenderTarget {
                renderOverride(renderer, material: normalMaterial, target: normalRenderTarget)
            }
            restoreVisibility()
        }

        camera.updateMatrixWorld()
        if let perspective = camera as? PerspectiveCamera {
            perspective.updateProjectionMatrix()
        } else if let orthographic = camera as? OrthographicCamera {
            orthographic.updateProjectionMatrix()
        }
        let nearFar = Self.cameraNearFar(camera)
        gtaoMaterial.uniforms["cameraNear"]?.value = nearFar.near
        gtaoMaterial.uniforms["cameraFar"]?.value = nearFar.far
        gtaoMaterial.uniforms["cameraProjectionMatrix"]?.value = camera.projectionMatrix.clone()
        gtaoMaterial.uniforms["cameraProjectionMatrixInverse"]?.value = camera.projectionMatrixInverse.clone()
        gtaoMaterial.uniforms["cameraWorldMatrix"]?.value = camera.matrixWorld.clone()
        renderPass(
            renderer,
            material: gtaoMaterial,
            target: gtaoRenderTarget,
            clearColor: Color(0xffffff),
            clearAlpha: 1,
        )

        pdMaterial.uniforms["cameraProjectionMatrixInverse"]?.value = camera.projectionMatrixInverse.clone()
        renderPass(
            renderer,
            material: pdMaterial,
            target: pdRenderTarget,
            clearColor: Color(0xffffff),
            clearAlpha: 1,
        )

        let outputTarget: MetalRenderTarget? = renderToScreen ? nil : writeBuffer
        switch output {
        case -1:
            break
        case 1:
            copyMaterial.uniforms["tDiffuse"]?.value = readBuffer.texture
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
        case 4:
            copyMaterial.uniforms["tDiffuse"]?.value = gtaoRenderTarget?.texture ?? Texture()
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
        case 5:
            copyMaterial.uniforms["tDiffuse"]?.value = pdRenderTarget?.texture ?? Texture()
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
        case 2:
            depthRenderMaterial.uniforms["cameraNear"]?.value = nearFar.near
            depthRenderMaterial.uniforms["cameraFar"]?.value = nearFar.far
            renderPass(renderer, material: depthRenderMaterial, target: outputTarget)
        case 3:
            copyMaterial.uniforms["tDiffuse"]?.value = normalTexture ?? nullNormalTexture
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
        case 0:
            copyMaterial.uniforms["tDiffuse"]?.value = readBuffer.texture
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
            blendMaterial.uniforms["intensity"]?.value = blendIntensity
            blendMaterial.uniforms["tDiffuse"]?.value = pdRenderTarget?.texture ?? Texture()
            let originalBlending = blendMaterial.blending
            blendMaterial.blending = MultiplyBlending
            renderPass(renderer, material: blendMaterial, target: outputTarget)
            blendMaterial.blending = originalBlending
        default:
            break
        }
    }

    public override func dispose() {
        gtaoNoiseTexture.dispose()
        pdNoiseTexture.dispose()
        nullNormalTexture.dispose()
        gtaoMaterial.dispose()
        pdMaterial.dispose()
        copyMaterial.dispose()
        blendMaterial.dispose()
        normalMaterial.dispose()
        backgroundMaterial.dispose()
        depthRenderMaterial.dispose()
        fsQuad.dispose()
        normalRenderTarget?.dispose()
        normalRenderTarget?.texture.dispose()
        gtaoRenderTarget?.dispose()
        gtaoRenderTarget?.texture.dispose()
        pdRenderTarget?.dispose()
        pdRenderTarget?.texture.dispose()
        normalRenderTarget = nil
        gtaoRenderTarget = nil
        pdRenderTarget = nil
        depthTexture = nil
        normalTexture = nil
    }

    // MARK: - Internal render helpers

    private func renderPass(
        _ renderer: MetalRenderer,
        material: ShaderMaterial,
        target: MetalRenderTarget?,
        clearColor: Color? = nil,
        clearAlpha: CGFloat? = nil,
    ) {
        let originalClearColor = renderer.getClearColor()
        let originalClearAlpha = renderer.getClearAlpha()
        let originalAutoClear = renderer.autoClear
        renderer.setRenderTarget(target)
        renderer.autoClear = false
        if let clearColor {
            renderer.setClearColor(clearColor, alpha: clearAlpha ?? 0)
            renderer.clear()
        }
        fsQuad.material = material
        fsQuad.render(renderer)
        renderer.autoClear = originalAutoClear
        renderer.setClearColor(originalClearColor, alpha: originalClearAlpha)
    }

    private func renderOverride(
        _ renderer: MetalRenderer,
        material: Material,
        target: MetalRenderTarget,
    ) {
        let originalAutoClear = renderer.autoClear
        let originalOverride = scene.overrideMaterial
        renderer.setRenderTarget(target)
        renderer.autoClear = false
        fsQuad.material = backgroundMaterial
        fsQuad.render(renderer)

        var overridden: [(mesh: Mesh, material: Material)] = []
        scene.traverse { object in
            guard let mesh = object as? Mesh, mesh.materialArray == nil else { return }
            overridden.append((mesh, mesh.material))
            mesh.material = material
        }
        scene.overrideMaterial = material
        renderer.render(scene, camera)
        scene.overrideMaterial = originalOverride
        for entry in overridden {
            entry.mesh.material = entry.material
        }

        renderer.autoClear = originalAutoClear
    }

    private func hideNonMeshObjects() {
        visibilityCache.removeAll()
        scene.traverse { object in
            if (object is Points || object is Line) && object.visible {
                object.visible = false
                visibilityCache.append(object)
            }
        }
    }

    private func restoreVisibility() {
        for object in visibilityCache {
            object.visible = true
        }
        visibilityCache.removeAll()
    }

    private static func makeTarget(width: Int, height: Int, name: String) -> MetalRenderTarget {
        let target = try! MetalRenderTarget(
            width: max(1, width),
            height: max(1, height),
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        target.texture.name = name
        return target
    }

    private static func makeNormalTarget(width: Int, height: Int) -> MetalRenderTarget {
        let target = try! MetalRenderTarget(
            width: max(1, width),
            height: max(1, height),
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )
        target.texture.name = "GTAOPass.normal"
        target.texture.magFilter = .nearest
        target.texture.minFilter = .nearest
        return target
    }

    private static func cameraNearFar(_ camera: Camera) -> (near: CGFloat, far: CGFloat) {
        if let perspective = camera as? PerspectiveCamera {
            return (perspective.near, perspective.far)
        }
        if let orthographic = camera as? OrthographicCamera {
            return (orthographic.near, orthographic.far)
        }
        return (0.1, 2000)
    }

    private static func makePdNoiseTexture(size: Int = 64) -> DataTexture {
        let simplex = SimplexNoise()
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        func toByte(_ value: CGFloat) -> UInt8 {
            let scaled = (value * 0.5 + 0.5) * 255
            return UInt8(clamping: Int(scaled))
        }
        for i in 0..<size {
            for j in 0..<size {
                let index = (i * size + j) * 4
                let x = CGFloat(i)
                let y = CGFloat(j)
                let s = CGFloat(size)
                bytes[index] = toByte(simplex.noise(x, y))
                bytes[index + 1] = toByte(simplex.noise(x + s, y))
                bytes[index + 2] = toByte(simplex.noise(x, y + s))
                bytes[index + 3] = toByte(simplex.noise(x + s, y + s))
            }
        }
        let texture = DataTexture(
            data: Data(bytes),
            width: size,
            height: size,
            format: RGBAFormat,
            type: UnsignedByteType,
        )
        texture.name = "GTAOPass.pdNoise"
        texture.wrapS = RepeatWrapping
        texture.wrapT = RepeatWrapping
        texture.magFilter = .nearest
        texture.minFilter = .nearest
        texture.needsUpdate = true
        return texture
    }
}
