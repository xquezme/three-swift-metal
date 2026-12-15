import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// A post-processing pass that adds a Gaussian blur of the scene to itself.
///
/// The pass filters the read buffer with a separable convolution kernel in two internal render
/// targets, then adds the blurred result to the scene. ``UnrealBloomPass`` provides a higher
/// quality mip-based alternative.
///
/// ```js
/// const effectBloom = new BloomPass( 0.75 );
/// composer.addPass( effectBloom );
/// ```
///
/// ```swift
/// let effectBloom = BloomPass(strength: 0.75)
/// composer.addPass(effectBloom)
/// ```
@MainActor
public final class BloomPass: Pass {
    /// The horizontal blur increment.
    public static let blurX = Vector2(0.001953125, 0)

    /// The vertical blur increment.
    public static let blurY = Vector2(0, 0.001953125)

    /// The combine pass uniforms: `tDiffuse` and `strength`.
    public let combineUniforms: [String: Uniform]

    /// The additive combine material.
    public let materialCombine: ShaderMaterial

    /// The convolution pass uniforms: `tDiffuse`, `uImageIncrement`, and `cKernel`.
    public let convolutionUniforms: [String: Uniform]

    /// The convolution material.
    public let materialConvolution: ShaderMaterial

    private let compositeMaterial: ShaderMaterial
    private let copyMaterial: ShaderMaterial
    private let fsQuad: FullScreenQuad
    private var renderTargetX: MetalRenderTarget?
    private var renderTargetY: MetalRenderTarget?
    private var targetWidth = 1
    private var targetHeight = 1

    /// Creates a bloom pass.
    ///
    /// - Parameters:
    ///   - strength: The bloom strength. Defaults to `1`.
    ///   - kernelSize: The number of convolution taps. Defaults to `25`.
    ///   - sigma: The Gaussian sigma. Defaults to `4`.
    public init(strength: CGFloat = 1, kernelSize: Int = 25, sigma: CGFloat = 4) {
        let weights = ConvolutionShaderSource.gaussianKernel(sigma: sigma)
        let count = max(1, kernelSize)
        let convolutionUniforms: [String: Uniform] = [
            "tDiffuse": Uniform(Texture()),
            "uImageIncrement": Uniform(BloomPass.blurX.clone()),
            "cKernel": Uniform(weights),
        ]
        let convolutionMaterial = ShaderMaterial(
            parameters: .init(
                name: "ConvolutionShader",
                defines: [
                    "KERNEL_SIZE_FLOAT": String(format: "%.1f", CGFloat(count)),
                    "KERNEL_SIZE_INT": "\(count)",
                ],
                uniforms: convolutionUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: ConvolutionShaderSource.fragmentShader(weights: weights, kernelSize: count),
            )
        )
        let combineUniforms: [String: Uniform] = [
            "tDiffuse": Uniform(Texture()),
            "strength": Uniform(CGFloat(strength)),
        ]
        let combineMaterial = ShaderMaterial(
            parameters: .init(
                name: "CombineShader",
                blending: AdditiveBlending,
                transparent: true,
                depthTest: false,
                depthWrite: false,
                uniforms: combineUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: """
                    uniform float strength;
                    uniform sampler2D tDiffuse;
                    varying vec2 vUv;
                    void main() {
                        vec4 texel = texture2D(tDiffuse, vUv);
                        gl_FragColor = strength * texel;
                    }
                    """,
            )
        )
        let compositeUniforms: [String: Uniform] = [
            "tScene": Uniform(Texture()),
            "tBlur": Uniform(Texture()),
            "strength": Uniform(CGFloat(strength)),
        ]
        let compositeMaterial = ShaderMaterial(
            parameters: .init(
                name: "BloomComposite",
                uniforms: compositeUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: """
                    uniform sampler2D tScene;
                    uniform sampler2D tBlur;
                    uniform float strength;
                    varying vec2 vUv;
                    void main() {
                        vec4 scene = texture2D(tScene, vUv);
                        vec4 blur = texture2D(tBlur, vUv);
                        gl_FragColor = vec4(scene.rgb + blur.rgb * strength, scene.a);
                    }
                    """,
            )
        )
        let copyMaterial = ShaderMaterial(
            parameters: .init(
                name: "BloomCopy",
                blending: NoBlending,
                depthTest: false,
                depthWrite: false,
                uniforms: ["tDiffuse": Uniform(Texture())],
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: """
                    uniform sampler2D tDiffuse;
                    varying vec2 vUv;
                    void main() {
                        gl_FragColor = texture2D(tDiffuse, vUv);
                    }
                    """,
            )
        )
        self.combineUniforms = combineUniforms
        self.materialCombine = combineMaterial
        self.convolutionUniforms = convolutionUniforms
        self.materialConvolution = convolutionMaterial
        self.compositeMaterial = compositeMaterial
        self.copyMaterial = copyMaterial
        self.fsQuad = FullScreenQuad(material: convolutionMaterial)
        super.init()
        needsSwap = false
    }

    /// Runs the horizontal and vertical convolution and composites the blur over the scene.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the chain.
    ///   - writeBuffer: The destination buffer when not rendering to the canvas.
    ///   - readBuffer: The buffer holding the previous pass result.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is currently active.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        guard let renderTargetX, let renderTargetY else { return }

        convolutionUniforms["tDiffuse"]?.value = readBuffer.texture
        convolutionUniforms["uImageIncrement"]?.value = BloomPass.blurX.clone()
        fsQuad.material = materialConvolution
        renderer.setRenderTarget(renderTargetX)
        renderer.clear()
        fsQuad.render(renderer)

        convolutionUniforms["tDiffuse"]?.value = renderTargetX.texture
        convolutionUniforms["uImageIncrement"]?.value = BloomPass.blurY.clone()
        renderer.setRenderTarget(renderTargetY)
        renderer.clear()
        fsQuad.render(renderer)

        compositeMaterial.uniforms["tScene"]?.value = readBuffer.texture
        compositeMaterial.uniforms["tBlur"]?.value = renderTargetY.texture
        compositeMaterial.uniforms["strength"]?.value = (combineUniforms["strength"]?.value as? CGFloat) ?? 1
        fsQuad.material = compositeMaterial

        if renderToScreen {
            renderer.setRenderTarget(nil)
            fsQuad.render(renderer)
        } else {
            renderer.setRenderTarget(writeBuffer)
            fsQuad.render(renderer)
            copyMaterial.uniforms["tDiffuse"]?.value = writeBuffer.texture
            fsQuad.material = copyMaterial
            renderer.setRenderTarget(readBuffer)
            fsQuad.render(renderer)
        }
    }

    /// Resizes the internal convolution buffers.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    public override func setSize(width: Int, height: Int) {
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        guard newWidth != targetWidth || newHeight != targetHeight || renderTargetX == nil else { return }
        targetWidth = newWidth
        targetHeight = newHeight
        renderTargetX?.dispose()
        renderTargetY?.dispose()
        if let x = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        ),
            let y = try? MetalRenderTarget(
                width: newWidth,
                height: newHeight,
                pixelFormat: .rgba16Float,
                depthFormat: .invalid,
            )
        {
            x.texture.name = "BloomPass.x"
            y.texture.name = "BloomPass.y"
            renderTargetX = x
            renderTargetY = y
        } else {
            renderTargetX = nil
            renderTargetY = nil
        }
    }

    /// Disposes the internal buffers, materials, and quad geometry.
    public override func dispose() {
        renderTargetX?.dispose()
        renderTargetY?.dispose()
        materialCombine.dispose()
        materialConvolution.dispose()
        compositeMaterial.dispose()
        copyMaterial.dispose()
        fsQuad.dispose()
    }
}
