import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

/// Re-renders a scene with jittered camera offsets and accumulates the samples.
///
/// ```js
/// const ssaaRenderPass = new SSAARenderPass( scene, camera );
/// ssaaRenderPass.sampleLevel = 3;
/// composer.addPass( ssaaRenderPass );
/// ```
///
/// ```swift
/// let ssaaRenderPass = SSAARenderPass(scene: scene, camera: camera)
/// ssaaRenderPass.sampleLevel = 3
/// composer.addPass(ssaaRenderPass)
/// ```
@MainActor
open class SSAARenderPass: Pass {
    /// The scene to render.
    public let scene: Scene

    /// The camera used to render the scene.
    public let camera: Camera

    /// The sample level. The number of samples is `2^sampleLevel`.
    public var sampleLevel: Int = 4

    /// Whether sample weights are varied to cancel accumulation rounding.
    public var unbiased: Bool = true

    /// Whether a stencil buffer is requested. The Metal render target has no stencil attachment.
    public var stencilBuffer: Bool = false

    /// The clear color used for each jittered scene render.
    public var clearColor: Color

    /// The clear alpha used for each jittered scene render.
    public var clearAlpha: CGFloat

    let copyMaterial: ShaderMaterial
    let fsQuad: FullScreenQuad
    var sampleRenderTarget: MetalRenderTarget?

    /// Creates an SSAA render pass.
    public init(
        scene: Scene,
        camera: Camera,
        clearColor: Color = Color(0, 0, 0),
        clearAlpha: CGFloat = 0,
    ) {
        self.scene = scene
        self.camera = camera
        self.clearColor = clearColor
        self.clearAlpha = clearAlpha
        let shader = CopyShader()
        let material = ShaderMaterial(
            parameters: .init(
                name: "SSAARenderPass",
                uniforms: shader.uniforms,
                vertexShader: shader.vertexShader,
                fragmentShader: shader.fragmentShader,
            )
        )
        copyMaterial = material
        fsQuad = FullScreenQuad(material: material)
        super.init()
        material.transparent = true
        material.depthTest = false
        material.depthWrite = false
        material.premultipliedAlpha = true
        material.blending = AdditiveBlending
        needsSwap = true
    }

    open override func setSize(width: Int, height: Int) {
        guard sampleRenderTarget != nil else { return }
        sampleRenderTarget?.dispose()
        let target = try? MetalRenderTarget(
            width: max(1, width),
            height: max(1, height),
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        target?.texture.name = "SSAARenderPass.sample"
        sampleRenderTarget = target
    }

    open override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        if sampleRenderTarget == nil {
            let target = try? MetalRenderTarget(
                width: readBuffer.width,
                height: readBuffer.height,
                pixelFormat: .rgba16Float,
                depthFormat: .invalid,
            )
            target?.texture.name = "SSAARenderPass.sample"
            sampleRenderTarget = target
        }
        guard let sampleTarget = sampleRenderTarget else { return }

        let level = max(0, min(sampleLevel, 5))
        let jitterOffsets = Self.jitterVectors[level]
        let autoClear = renderer.autoClear
        renderer.autoClear = false
        let oldClearColor = renderer.getClearColor()
        let oldClearAlpha = renderer.getClearAlpha()

        let baseSampleWeight = 1.0 / CGFloat(jitterOffsets.count)
        let roundingRange: CGFloat = 1.0 / 32.0
        copyMaterial.uniforms["tDiffuse"]?.value = sampleTarget.texture

        let originalView = viewOffset(of: camera)
        var view = CameraView(
            enabled: true,
            fullWidth: CGFloat(readBuffer.width),
            fullHeight: CGFloat(readBuffer.height),
            offsetX: 0,
            offsetY: 0,
            width: CGFloat(readBuffer.width),
            height: CGFloat(readBuffer.height),
        )
        if let originalView, originalView.enabled {
            view = originalView
        }

        for (index, jitterOffset) in jitterOffsets.enumerated() {
            _ = setViewOffset(
                on: camera,
                fullWidth: view.fullWidth,
                fullHeight: view.fullHeight,
                x: view.offsetX + jitterOffset.x * 0.0625,
                y: view.offsetY + jitterOffset.y * 0.0625,
                width: view.width,
                height: view.height,
            )
            var sampleWeight = baseSampleWeight
            if unbiased {
                let uniformCenteredDistribution = -0.5 + (CGFloat(index) + 0.5) / CGFloat(jitterOffsets.count)
                sampleWeight += roundingRange * uniformCenteredDistribution
            }
            copyMaterial.uniforms["opacity"]?.value = sampleWeight
            renderer.setClearColor(clearColor, alpha: clearAlpha)
            renderer.setRenderTarget(sampleTarget)
            renderer.clear()
            renderer.render(scene, camera)
            renderer.setRenderTarget(renderToScreen ? nil : writeBuffer)
            if index == 0 {
                renderer.setClearColor(Color(0, 0, 0), alpha: 0)
                renderer.clear()
            }
            fsQuad.render(renderer)
        }

        if let originalView, originalView.enabled {
            _ = setViewOffset(
                on: camera,
                fullWidth: originalView.fullWidth,
                fullHeight: originalView.fullHeight,
                x: originalView.offsetX,
                y: originalView.offsetY,
                width: originalView.width,
                height: originalView.height,
            )
        } else {
            clearViewOffset(on: camera)
        }
        renderer.autoClear = autoClear
        renderer.setClearColor(oldClearColor, alpha: oldClearAlpha)
    }

    open override func dispose() {
        sampleRenderTarget?.dispose()
        sampleRenderTarget = nil
        copyMaterial.dispose()
        fsQuad.dispose()
    }

    func viewOffset(of camera: Camera) -> CameraView? {
        if let perspective = camera as? PerspectiveCamera { return perspective.view }
        if let orthographic = camera as? OrthographicCamera { return orthographic.view }
        return nil
    }

    @discardableResult
    func setViewOffset(
        on camera: Camera,
        fullWidth: CGFloat,
        fullHeight: CGFloat,
        x: CGFloat,
        y: CGFloat,
        width: CGFloat,
        height: CGFloat,
    ) -> Bool {
        if let perspective = camera as? PerspectiveCamera {
            perspective.setViewOffset(fullWidth, fullHeight, x, y, width, height)
            return true
        }
        if let orthographic = camera as? OrthographicCamera {
            orthographic.setViewOffset(fullWidth, fullHeight, x, y, width, height)
            return true
        }
        return false
    }

    func clearViewOffset(on camera: Camera) {
        if let perspective = camera as? PerspectiveCamera {
            perspective.clearViewOffset()
        } else if let orthographic = camera as? OrthographicCamera {
            orthographic.clearViewOffset()
        }
    }

    static let jitterVectors: [[SIMD2<Double>]] = [
        [SIMD2(0, 0)],
        [SIMD2(4, 4), SIMD2(-4, -4)],
        [SIMD2(-2, -6), SIMD2(6, -2), SIMD2(-6, 2), SIMD2(2, 6)],
        [
            SIMD2(1, -3), SIMD2(-1, 3), SIMD2(5, 1), SIMD2(-3, -5), SIMD2(-5, 5), SIMD2(-7, -1), SIMD2(3, 7),
            SIMD2(7, -7),
        ],
        [
            SIMD2(1, 1), SIMD2(-1, -3), SIMD2(-3, 2), SIMD2(4, -1),
            SIMD2(-5, -2), SIMD2(2, 5), SIMD2(5, 3), SIMD2(3, -5),
            SIMD2(-2, 6), SIMD2(0, -7), SIMD2(-4, -6), SIMD2(-6, 4),
            SIMD2(-8, 0), SIMD2(7, -4), SIMD2(6, 7), SIMD2(-7, -8),
        ],
        [
            SIMD2(-4, -7), SIMD2(-7, -5), SIMD2(-3, -5), SIMD2(-5, -4),
            SIMD2(-1, -4), SIMD2(-2, -2), SIMD2(-6, -1), SIMD2(-4, 0),
            SIMD2(-7, 1), SIMD2(-1, 2), SIMD2(-6, 3), SIMD2(-3, 3),
            SIMD2(-7, 6), SIMD2(-3, 6), SIMD2(-5, 7), SIMD2(-1, 7),
            SIMD2(5, -7), SIMD2(1, -6), SIMD2(6, -5), SIMD2(4, -4),
            SIMD2(2, -3), SIMD2(7, -2), SIMD2(1, -1), SIMD2(4, -1),
            SIMD2(2, 1), SIMD2(6, 2), SIMD2(0, 4), SIMD2(4, 4),
            SIMD2(2, 5), SIMD2(7, 5), SIMD2(5, 6), SIMD2(3, 7),
        ],
    ]
}
