import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Renders a transition between two scenes with an optional mask texture.
///
/// ```js
/// const pass = new RenderTransitionPass( sceneA, cameraA, sceneB, cameraB );
/// ```
///
/// ```swift
/// let pass = RenderTransitionPass(sceneA: sceneA, cameraA: cameraA, sceneB: sceneB, cameraB: cameraB)
/// ```
@MainActor
public final class RenderTransitionPass: Pass {
    public let sceneA: Scene
    public let cameraA: Camera
    public let sceneB: Scene
    public let cameraB: Camera
    public let material: ShaderMaterial
    private let fsQuad: FullScreenQuad
    private var targetA: MetalRenderTarget?
    private var targetB: MetalRenderTarget?
    private var width = 1
    private var height = 1

    public var mixRatio: CGFloat {
        get { (material.uniforms["mixRatio"]?.value as? CGFloat) ?? 0 }
        set { material.uniforms["mixRatio"]?.value = max(0, min(1, newValue)) }
    }

    public var useTexture: Bool {
        get { ((material.uniforms["useTexture"]?.value as? Int) ?? 1) == 1 }
        set { material.uniforms["useTexture"]?.value = newValue ? 1 : 0 }
    }

    public var textureThreshold: CGFloat {
        get { (material.uniforms["threshold"]?.value as? CGFloat) ?? 0.1 }
        set { material.uniforms["threshold"]?.value = max(0, min(1, newValue)) }
    }

    public init(sceneA: Scene, cameraA: Camera, sceneB: Scene, cameraB: Camera) {
        self.sceneA = sceneA
        self.cameraA = cameraA
        self.sceneB = sceneB
        self.cameraB = cameraB
        material = ShaderMaterial(
            parameters: .init(
                name: "RenderTransitionPass",
                uniforms: [
                    "tDiffuse1": Uniform(Texture()),
                    "tDiffuse2": Uniform(Texture()),
                    "mixRatio": Uniform(CGFloat(0)),
                    "threshold": Uniform(CGFloat(0.1)),
                    "useTexture": Uniform(Int(1)),
                    "tMixTexture": Uniform(Texture()),
                ],
                vertexShader: Self.vertexShader,
                fragmentShader: Self.fragmentShader,
            )
        )
        fsQuad = FullScreenQuad(material: material)
        super.init()
        setSize(width: 1, height: 1)
    }

    public func setTexture(_ texture: Texture?) {
        material.uniforms["tMixTexture"]?.value = texture ?? Texture()
    }

    public func setTextureThreshold(_ value: CGFloat) {
        textureThreshold = value
    }

    public override func setSize(width: Int, height: Int) {
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        self.width = newWidth
        self.height = newHeight
        targetA?.dispose()
        targetB?.dispose()
        targetA = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        targetB = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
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
        guard let targetA, let targetB else { return }
        renderer.setRenderTarget(targetA)
        renderer.render(sceneA, cameraA)
        renderer.setRenderTarget(targetB)
        renderer.render(sceneB, cameraB)
        material.uniforms["tDiffuse1"]?.value = targetA.texture
        material.uniforms["tDiffuse2"]?.value = targetB.texture
        if renderToScreen {
            renderer.setRenderTarget(nil)
            fsQuad.render(renderer)
        } else {
            renderer.setRenderTarget(writeBuffer)
            if clear { renderer.clear() }
            fsQuad.render(renderer)
        }
    }

    public override func dispose() {
        targetA?.dispose()
        targetB?.dispose()
        material.dispose()
        fsQuad.dispose()
    }

    private static let vertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    private static let fragmentShader = """
        uniform float mixRatio;
        uniform sampler2D tDiffuse1;
        uniform sampler2D tDiffuse2;
        uniform sampler2D tMixTexture;
        uniform int useTexture;
        uniform float threshold;
        varying vec2 vUv;
        void main() {
            vec4 texel1 = texture2D(tDiffuse1, vUv);
            vec4 texel2 = texture2D(tDiffuse2, vUv);
            if (useTexture == 1) {
                vec4 transitionTexel = texture2D(tMixTexture, vUv);
                float r = mixRatio * (1.0 + threshold * 2.0) - threshold;
                float mixf = clamp((transitionTexel.r - r) * (1.0 / max(threshold, 0.0001)), 0.0, 1.0);
                gl_FragColor = mix(texel1, texel2, mixf);
            } else {
                gl_FragColor = mix(texel2, texel1, mixRatio);
            }
        }
        """
}
