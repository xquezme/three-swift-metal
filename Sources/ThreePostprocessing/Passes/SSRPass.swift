import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Output modes of ``SSRPass``.
public enum SSRPassOutput: Int, Sendable {
    case `default` = 0
    case ssr = 1
    case beauty = 3
    case depth = 4
    case normal = 5
    case metalness = 7
}

/// A post-processing pass that computes screen-space reflections.
///
/// ```js
/// const ssrPass = new SSRPass( { renderer, scene, camera, width, height } );
/// composer.addPass( ssrPass );
/// ```
///
/// ```swift
/// let ssrPass = SSRPass(renderer: renderer, scene: scene, camera: camera)
/// composer.addPass(ssrPass)
/// ```
@MainActor
public final class SSRPass: Pass {
    /// The pass width in pixels.
    public var width: Int
    /// The pass height in pixels.
    public var height: Int
    /// The renderer used for the reflector pass.
    public let renderer: MetalRenderer
    /// The scene rendered by the pass.
    public let scene: Scene
    /// The camera used by the pass.
    public let camera: Camera
    /// An optional ground reflector.
    public var groundReflector: ReflectorForSSRPass?
    /// Reflection opacity.
    public var opacity: CGFloat
    /// Output mode.
    public var output: SSRPassOutput = .default
    /// Maximum reflection distance.
    public var maxDistance: CGFloat
    /// Reflection thickness cutoff.
    public var thickness: CGFloat
    /// Whether to blur reflections.
    public var blur: Bool = true
    /// Selected objects when selective.
    public var selects: [Object3D]? {
        didSet {
            selective = selects != nil
            ssrMaterial.defines["SELECTIVE"] = selective ? "true" : "false"
            ssrMaterial.needsUpdate = true
        }
    }
    /// Whether selective rendering is enabled.
    public private(set) var selective: Bool
    /// Whether reflections bounce through the previous frame.
    public var bouncing: Bool {
        didSet {
            guard bouncing != oldValue else { return }
            if bouncing {
                ssrMaterial.uniforms["tDiffuse"]?.value = prevRenderTarget.texture
                blurRenderTarget.texture.name = "SSRPass.blur"
            } else {
                ssrMaterial.uniforms["tDiffuse"]?.value = beautyRenderTarget.texture
            }
        }
    }
    /// Whether distance attenuation is enabled.
    public var distanceAttenuation: Bool = true {
        didSet {
            ssrMaterial.defines["DISTANCE_ATTENUATION"] = distanceAttenuation ? "true" : "false"
            ssrMaterial.needsUpdate = true
        }
    }
    /// Whether the Fresnel term is enabled.
    public var fresnel: Bool = true {
        didSet {
            ssrMaterial.defines["FRESNEL"] = fresnel ? "true" : "false"
            ssrMaterial.needsUpdate = true
        }
    }
    /// Whether infinite thickness is enabled.
    public var infiniteThick: Bool = false {
        didSet {
            ssrMaterial.defines["INFINITE_THICK"] = infiniteThick ? "true" : "false"
            ssrMaterial.needsUpdate = true
        }
    }
    /// The resolution scale in the range `0...1`.
    public var resolutionScale: CGFloat = 1 {
        didSet { setSize(width: width, height: height) }
    }

    /// The beauty render target.
    public private(set) var beautyRenderTarget: MetalRenderTarget
    /// The previous-frame target used for bouncing.
    public private(set) var prevRenderTarget: MetalRenderTarget
    /// The normal render target.
    public private(set) var normalRenderTarget: MetalRenderTarget
    /// The metalness render target.
    public private(set) var metalnessRenderTarget: MetalRenderTarget
    /// The screen-space reflection target.
    public private(set) var ssrRenderTarget: MetalRenderTarget
    /// The first blur target.
    public private(set) var blurRenderTarget: MetalRenderTarget
    /// The second blur target.
    public private(set) var blurRenderTarget2: MetalRenderTarget

    /// The SSR material.
    public let ssrMaterial: ShaderMaterial
    /// The normal override material.
    public let normalMaterial: MeshNormalMaterial
    /// The selected-object metalness material.
    public let metalnessOnMaterial: MeshBasicMaterial
    /// The unselected-object metalness material.
    public let metalnessOffMaterial: MeshBasicMaterial
    /// The first blur material.
    public let blurMaterial: ShaderMaterial
    /// The second blur material.
    public let blurMaterial2: ShaderMaterial
    /// The depth output material.
    public let depthRenderMaterial: ShaderMaterial
    /// The copy/compositing material.
    public let copyMaterial: ShaderMaterial
    /// The clear color preserved across internal renders.
    public var originalClearColor = Color()
    /// Temporary color storage.
    public var tempColor = Color()

    private let fsQuad: FullScreenQuad
    private let ssrUniforms: [String: Uniform]
    private let blurUniforms: [String: Uniform]
    private let blurUniforms2: [String: Uniform]
    private let depthUniforms: [String: Uniform]
    private let copyUniforms: [String: Uniform]

    /// Creates an SSR pass.
    ///
    /// - Parameters:
    ///   - renderer: The renderer.
    ///   - scene: The scene to render.
    ///   - camera: The camera.
    ///   - width: The width in pixels. Defaults to `512`.
    ///   - height: The height in pixels. Defaults to `512`.
    ///   - selects: Objects affected by selective SSR.
    ///   - bouncing: Whether to bounce reflections through the previous frame.
    ///   - groundReflector: An optional ground reflector.
    public init(
        renderer: MetalRenderer,
        scene: Scene,
        camera: Camera,
        width: Int = 512,
        height: Int = 512,
        selects: [Object3D]? = nil,
        bouncing: Bool = false,
        groundReflector: ReflectorForSSRPass? = nil,
    ) {
        self.width = max(1, width)
        self.height = max(1, height)
        self.renderer = renderer
        self.scene = scene
        self.camera = camera
        self.groundReflector = groundReflector
        let ssrDefaults = SSRShader()
        self.opacity = ssrDefaults.uniforms["opacity"]?.value as? CGFloat ?? 0.5
        self.maxDistance = ssrDefaults.uniforms["maxDistance"]?.value as? CGFloat ?? 180
        self.thickness = ssrDefaults.uniforms["thickness"]?.value as? CGFloat ?? 0.018
        self.selective = selects != nil
        self.bouncing = bouncing

        let w = max(1, width)
        let h = max(1, height)
        let beauty = Self.makeTarget(width: w, height: h, format: .rgba16Float, depth: .depth32Float)
        beauty.texture.name = "SSRPass.beauty"
        beauty.depthTextureView?.name = "SSRPass.depth"
        beautyRenderTarget = beauty

        let prev = Self.makeTarget(width: w, height: h, format: .rgba8Unorm, depth: .invalid)
        prev.texture.name = "SSRPass.prev"
        prevRenderTarget = prev

        let normal = Self.makeTarget(width: w, height: h, format: .rgba16Float, depth: .depth32Float)
        normal.texture.name = "SSRPass.normal"
        normalRenderTarget = normal

        let metalness = Self.makeTarget(width: w, height: h, format: .rgba16Float, depth: .depth32Float)
        metalness.texture.name = "SSRPass.metalness"
        metalnessRenderTarget = metalness

        let ssr = Self.makeTarget(width: w, height: h, format: .rgba8Unorm, depth: .invalid)
        ssr.texture.name = "SSRPass.ssr"
        ssrRenderTarget = ssr

        let blurTarget = Self.makeTarget(width: w, height: h, format: .rgba8Unorm, depth: .invalid)
        blurTarget.texture.name = "SSRPass.blur"
        blurRenderTarget = blurTarget

        let blurTarget2 = Self.makeTarget(width: w, height: h, format: .rgba8Unorm, depth: .invalid)
        blurTarget2.texture.name = "SSRPass.blur2"
        blurRenderTarget2 = blurTarget2

        let maxStep = CGFloat((CGFloat(w) * CGFloat(w) + CGFloat(h) * CGFloat(h)).squareRoot())
        var ssrDefines = ssrDefaults.defines
        ssrDefines["MAX_STEP"] = "\(maxStep)"
        ssrDefines["SELECTIVE"] = selects != nil ? "true" : "false"
        let ssrUniformValues = ssrDefaults.uniforms.mapValues { $0.clone() }
        ssrUniformValues["tDiffuse"]?.value = beauty.texture
        ssrUniformValues["tNormal"]?.value = normal.texture
        ssrUniformValues["tMetalness"]?.value = metalness.texture
        ssrUniformValues["tDepth"]?.value = beauty.depthTextureView ?? Texture()
        let nearFar = Self.cameraNearFar(camera)
        ssrUniformValues["cameraNear"]?.value = nearFar.0
        ssrUniformValues["cameraFar"]?.value = nearFar.1
        ssrUniformValues["thickness"]?.value = thickness
        ssrUniformValues["resolution"]?.value = Vector2(CGFloat(w), CGFloat(h))
        ssrUniformValues["cameraProjectionMatrix"]?.value = camera.projectionMatrix.clone()
        ssrUniformValues["cameraInverseProjectionMatrix"]?.value = camera.projectionMatrixInverse.clone()
        let ssrMaterial = ShaderMaterial(
            parameters: .init(
                name: "SSRShader",
                defines: ssrDefines,
                uniforms: ssrUniformValues,
                vertexShader: ssrDefaults.vertexShader,
                fragmentShader: ssrDefaults.fragmentShader,
            )
        )
        ssrMaterial.blending = NoBlending
        self.ssrMaterial = ssrMaterial
        self.ssrUniforms = ssrUniformValues

        let normalMaterial = MeshNormalMaterial()
        normalMaterial.blending = NoBlending
        self.normalMaterial = normalMaterial
        let onMaterial = MeshBasicMaterial()
        onMaterial.color = Color(0xffffff)
        self.metalnessOnMaterial = onMaterial
        let offMaterial = MeshBasicMaterial()
        offMaterial.color = Color(0x000000)
        self.metalnessOffMaterial = offMaterial

        let blurDefaults = SSRBlurShader()
        let blurUniformValues = blurDefaults.uniforms.mapValues { $0.clone() }
        blurUniformValues["tDiffuse"]?.value = ssr.texture
        blurUniformValues["resolution"]?.value = Vector2(CGFloat(w), CGFloat(h))
        let blurMaterial = ShaderMaterial(
            parameters: .init(
                name: "SSRBlurShader",
                defines: blurDefaults.defines,
                uniforms: blurUniformValues,
                vertexShader: blurDefaults.vertexShader,
                fragmentShader: blurDefaults.fragmentShader,
            )
        )
        self.blurMaterial = blurMaterial
        self.blurUniforms = blurUniformValues

        let blurUniformValues2 = blurDefaults.uniforms.mapValues { $0.clone() }
        blurUniformValues2["tDiffuse"]?.value = blurTarget.texture
        blurUniformValues2["resolution"]?.value = Vector2(CGFloat(w), CGFloat(h))
        let blurMaterial2 = ShaderMaterial(
            parameters: .init(
                name: "SSRBlurShader2",
                defines: blurDefaults.defines,
                uniforms: blurUniformValues2,
                vertexShader: blurDefaults.vertexShader,
                fragmentShader: blurDefaults.fragmentShader,
            )
        )
        self.blurMaterial2 = blurMaterial2
        self.blurUniforms2 = blurUniformValues2

        let depthDefaults = SSRDepthShader()
        let depthUniformValues = depthDefaults.uniforms.mapValues { $0.clone() }
        depthUniformValues["tDepth"]?.value = beauty.depthTextureView ?? Texture()
        depthUniformValues["cameraNear"]?.value = nearFar.0
        depthUniformValues["cameraFar"]?.value = nearFar.1
        let depthMaterial = ShaderMaterial(
            parameters: .init(
                name: "SSRDepthShader",
                defines: depthDefaults.defines,
                uniforms: depthUniformValues,
                vertexShader: depthDefaults.vertexShader,
                fragmentShader: depthDefaults.fragmentShader,
            )
        )
        depthMaterial.blending = NoBlending
        self.depthRenderMaterial = depthMaterial
        self.depthUniforms = depthUniformValues

        let copyDefaults = CopyShader()
        let copyUniformValues = copyDefaults.uniforms.mapValues { $0.clone() }
        copyUniformValues["tDiffuse"]?.value = beauty.texture
        let copyMaterial = ShaderMaterial(
            parameters: .init(
                name: "SSRCopy",
                uniforms: copyUniformValues,
                vertexShader: copyDefaults.vertexShader,
                fragmentShader: copyDefaults.fragmentShader,
            )
        )
        copyMaterial.transparent = true
        copyMaterial.depthTest = false
        copyMaterial.depthWrite = false
        copyMaterial.blendSrc = SrcAlphaFactor
        copyMaterial.blendDst = OneMinusSrcAlphaFactor
        copyMaterial.blendEquation = AddEquation
        copyMaterial.blendSrcAlpha = SrcAlphaFactor
        copyMaterial.blendDstAlpha = OneMinusSrcAlphaFactor
        copyMaterial.blendEquationAlpha = AddEquation
        self.copyMaterial = copyMaterial
        self.copyUniforms = copyUniformValues
        self.fsQuad = FullScreenQuad(material: copyMaterial)
        super.init()
        clear = true
        ssrMaterial.uniforms["opacity"]?.value = opacity
        ssrMaterial.uniforms["maxDistance"]?.value = maxDistance
        if bouncing {
            ssrMaterial.uniforms["tDiffuse"]?.value = prev.texture
        }
    }

    /// Releases the render targets, materials, and quad geometry.
    public override func dispose() {
        beautyRenderTarget.dispose()
        prevRenderTarget.dispose()
        normalRenderTarget.dispose()
        metalnessRenderTarget.dispose()
        ssrRenderTarget.dispose()
        blurRenderTarget.dispose()
        blurRenderTarget2.dispose()
        normalMaterial.dispose()
        metalnessOnMaterial.dispose()
        metalnessOffMaterial.dispose()
        blurMaterial.dispose()
        blurMaterial2.dispose()
        copyMaterial.dispose()
        depthRenderMaterial.dispose()
        fsQuad.dispose()
    }

    /// Resizes the internal targets and updates shader definitions and uniforms.
    ///
    /// - Parameters:
    ///   - width: The width in pixels.
    ///   - height: The height in pixels.
    public override func setSize(width: Int, height: Int) {
        let w = max(1, width)
        let h = max(1, height)
        self.width = w
        self.height = h
        let scale = max(0.01, min(1, resolutionScale))
        let effectiveWidth = max(1, Int((CGFloat(w) * scale).rounded()))
        let effectiveHeight = max(1, Int((CGFloat(h) * scale).rounded()))
        let maxStep =
            (CGFloat(effectiveWidth) * CGFloat(effectiveWidth) + CGFloat(effectiveHeight) * CGFloat(effectiveHeight))
            .squareRoot()
        ssrMaterial.defines["MAX_STEP"] = "\(maxStep)"
        ssrMaterial.needsUpdate = true

        replaceTarget(
            &beautyRenderTarget,
            width: w,
            height: h,
            format: .rgba16Float,
            depth: .depth32Float,
            name: "SSRPass.beauty",
        )
        beautyRenderTarget.depthTextureView?.name = "SSRPass.depth"
        replaceTarget(
            &normalRenderTarget,
            width: w,
            height: h,
            format: .rgba16Float,
            depth: .depth32Float,
            name: "SSRPass.normal",
        )
        replaceTarget(
            &metalnessRenderTarget,
            width: w,
            height: h,
            format: .rgba16Float,
            depth: .depth32Float,
            name: "SSRPass.metalness",
        )
        replaceTarget(
            &ssrRenderTarget,
            width: effectiveWidth,
            height: effectiveHeight,
            format: .rgba8Unorm,
            depth: .invalid,
            name: "SSRPass.ssr",
        )
        replaceTarget(
            &prevRenderTarget,
            width: effectiveWidth,
            height: effectiveHeight,
            format: .rgba8Unorm,
            depth: .invalid,
            name: "SSRPass.prev",
        )
        replaceTarget(
            &blurRenderTarget,
            width: effectiveWidth,
            height: effectiveHeight,
            format: .rgba8Unorm,
            depth: .invalid,
            name: "SSRPass.blur",
        )
        replaceTarget(
            &blurRenderTarget2,
            width: effectiveWidth,
            height: effectiveHeight,
            format: .rgba8Unorm,
            depth: .invalid,
            name: "SSRPass.blur2",
        )

        ssrUniforms["tDiffuse"]?.value = bouncing ? prevRenderTarget.texture : beautyRenderTarget.texture
        ssrUniforms["tNormal"]?.value = normalRenderTarget.texture
        ssrUniforms["tMetalness"]?.value = metalnessRenderTarget.texture
        ssrUniforms["tDepth"]?.value = beautyRenderTarget.depthTextureView ?? Texture()
        ssrUniforms["resolution"]?.value = Vector2(CGFloat(effectiveWidth), CGFloat(effectiveHeight))
        ssrUniforms["cameraProjectionMatrix"]?.value = camera.projectionMatrix.clone()
        ssrUniforms["cameraInverseProjectionMatrix"]?.value = camera.projectionMatrixInverse.clone()
        blurUniforms["tDiffuse"]?.value = ssrRenderTarget.texture
        blurUniforms["resolution"]?.value = Vector2(CGFloat(effectiveWidth), CGFloat(effectiveHeight))
        blurUniforms2["tDiffuse"]?.value = blurRenderTarget.texture
        blurUniforms2["resolution"]?.value = Vector2(CGFloat(effectiveWidth), CGFloat(effectiveHeight))
        depthUniforms["tDepth"]?.value = beautyRenderTarget.depthTextureView ?? Texture()
    }

    /// Renders beauty, normals, SSR, blur, and the selected output.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        renderer.setRenderTarget(beautyRenderTarget)
        renderer.clear()
        if let groundReflector {
            groundReflector.visible = false
            groundReflector.doRender(renderer: renderer, scene: scene, camera: camera)
            groundReflector.visible = true
        }
        renderer.render(scene, camera)
        if let groundReflector { groundReflector.visible = false }

        renderOverride(renderer, material: normalMaterial, target: normalRenderTarget)

        if selective {
            renderMetalness(renderer, target: metalnessRenderTarget)
        }

        ssrUniforms["opacity"]?.value = opacity
        ssrUniforms["maxDistance"]?.value = maxDistance
        ssrUniforms["thickness"]?.value = thickness
        ssrUniforms["cameraProjectionMatrix"]?.value = camera.projectionMatrix.clone()
        ssrUniforms["cameraInverseProjectionMatrix"]?.value = camera.projectionMatrixInverse.clone()
        let nearFar = Self.cameraNearFar(camera)
        ssrUniforms["cameraNear"]?.value = nearFar.0
        ssrUniforms["cameraFar"]?.value = nearFar.1
        renderPass(renderer, material: ssrMaterial, target: ssrRenderTarget)
        if blur {
            renderPass(renderer, material: blurMaterial, target: blurRenderTarget)
            renderPass(renderer, material: blurMaterial2, target: blurRenderTarget2)
        }

        let outputTarget: MetalRenderTarget? = renderToScreen ? nil : writeBuffer
        switch output {
        case .default:
            if bouncing {
                copyUniforms["tDiffuse"]?.value = beautyRenderTarget.texture
                copyMaterial.blending = NoBlending
                renderPass(renderer, material: copyMaterial, target: prevRenderTarget)
                copyUniforms["tDiffuse"]?.value = (blur ? blurRenderTarget2 : ssrRenderTarget).texture
                copyMaterial.blending = NormalBlending
                renderPass(renderer, material: copyMaterial, target: prevRenderTarget)
                copyUniforms["tDiffuse"]?.value = prevRenderTarget.texture
                copyMaterial.blending = NoBlending
                renderPass(renderer, material: copyMaterial, target: outputTarget)
            } else {
                copyUniforms["tDiffuse"]?.value = beautyRenderTarget.texture
                copyMaterial.blending = NoBlending
                renderPass(renderer, material: copyMaterial, target: outputTarget)
                copyUniforms["tDiffuse"]?.value = (blur ? blurRenderTarget2 : ssrRenderTarget).texture
                copyMaterial.blending = NormalBlending
                renderPass(renderer, material: copyMaterial, target: outputTarget)
            }
        case .ssr:
            copyUniforms["tDiffuse"]?.value = (blur ? blurRenderTarget2 : ssrRenderTarget).texture
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
            if bouncing {
                copyUniforms["tDiffuse"]?.value = (blur ? blurRenderTarget2 : beautyRenderTarget).texture
                copyMaterial.blending = NoBlending
                renderPass(renderer, material: copyMaterial, target: prevRenderTarget)
                copyUniforms["tDiffuse"]?.value = ssrRenderTarget.texture
                copyMaterial.blending = NormalBlending
                renderPass(renderer, material: copyMaterial, target: prevRenderTarget)
            }
        case .beauty:
            copyUniforms["tDiffuse"]?.value = beautyRenderTarget.texture
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
        case .depth:
            depthUniforms["tDepth"]?.value = beautyRenderTarget.depthTextureView ?? Texture()
            depthUniforms["cameraNear"]?.value = nearFar.0
            depthUniforms["cameraFar"]?.value = nearFar.1
            renderPass(renderer, material: depthRenderMaterial, target: outputTarget)
        case .normal:
            copyUniforms["tDiffuse"]?.value = normalRenderTarget.texture
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
        case .metalness:
            copyUniforms["tDiffuse"]?.value = metalnessRenderTarget.texture
            copyMaterial.blending = NoBlending
            renderPass(renderer, material: copyMaterial, target: outputTarget)
        }
    }

    // MARK: - Internal render helpers

    private func renderPass(
        _ renderer: MetalRenderer,
        material: ShaderMaterial,
        target: MetalRenderTarget?,
        clearColor: Color? = nil,
        clearAlpha: CGFloat? = nil,
    ) {
        originalClearColor.copy(renderer.getClearColor())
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
        clearColor: Color? = nil,
        clearAlpha: CGFloat? = nil,
    ) {
        originalClearColor.copy(renderer.getClearColor())
        let originalClearAlpha = renderer.getClearAlpha()
        let originalAutoClear = renderer.autoClear
        let originalOverride = scene.overrideMaterial
        renderer.setRenderTarget(target)
        renderer.autoClear = false
        let color: Color? = (material as? MeshBasicMaterial)?.color ?? clearColor
        let alpha: CGFloat = (material as? MeshBasicMaterial)?.opacity ?? clearAlpha ?? 0
        if let color {
            renderer.setClearColor(color, alpha: alpha)
            renderer.clear()
        }
        var overridden: [(Mesh, Material)] = []
        scene.traverse { object in
            guard let mesh = object as? Mesh, mesh.materialArray == nil else { return }
            overridden.append((mesh, mesh.material))
            mesh.material = material
        }
        scene.overrideMaterial = material
        renderer.render(scene, camera)
        scene.overrideMaterial = originalOverride
        for entry in overridden { entry.0.material = entry.1 }
        renderer.autoClear = originalAutoClear
        renderer.setClearColor(originalClearColor, alpha: originalClearAlpha)
    }

    private func renderMetalness(_ renderer: MetalRenderer, target: MetalRenderTarget) {
        originalClearColor.copy(renderer.getClearColor())
        let originalClearAlpha = renderer.getClearAlpha()
        let originalAutoClear = renderer.autoClear
        let originalBackground = scene.background
        let originalFog = scene.fog
        renderer.setRenderTarget(target)
        renderer.autoClear = false
        scene.background = nil
        scene.fog = nil
        renderer.setClearColor(Color(0x000000), alpha: 0)
        renderer.clear()
        var selectedIds = Set<ObjectIdentifier>()
        for object in selects ?? [] { selectedIds.insert(ObjectIdentifier(object)) }
        var overridden: [(Mesh, Material)] = []
        scene.traverseVisible { object in
            guard let mesh = object as? Mesh, mesh.materialArray == nil else { return }
            overridden.append((mesh, mesh.material))
            mesh.material = selectedIds.contains(ObjectIdentifier(object)) ? metalnessOnMaterial : metalnessOffMaterial
        }
        renderer.render(scene, camera)
        for entry in overridden { entry.0.material = entry.1 }
        renderer.autoClear = originalAutoClear
        renderer.setClearColor(originalClearColor, alpha: originalClearAlpha)
        scene.background = originalBackground
        scene.fog = originalFog
    }

    private static func cameraNearFar(_ camera: Camera) -> (CGFloat, CGFloat) {
        if let perspective = camera as? PerspectiveCamera { return (perspective.near, perspective.far) }
        if let orthographic = camera as? OrthographicCamera { return (orthographic.near, orthographic.far) }
        return (0.1, 2000)
    }

    private static func makeTarget(
        width: Int,
        height: Int,
        format: MTLPixelFormat,
        depth: MTLPixelFormat,
    ) -> MetalRenderTarget {
        try! MetalRenderTarget(width: max(1, width), height: max(1, height), pixelFormat: format, depthFormat: depth)
    }

    private func replaceTarget(
        _ target: inout MetalRenderTarget,
        width: Int,
        height: Int,
        format: MTLPixelFormat,
        depth: MTLPixelFormat,
        name: String,
    ) {
        target.dispose()
        target = Self.makeTarget(width: width, height: height, format: format, depth: depth)
        target.texture.name = name
    }
}
