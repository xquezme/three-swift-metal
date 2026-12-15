import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

enum UnrealBloomShaderSource {
    static func blurParameters(kernelRadius: Int) -> (offsets: [CGFloat], weights: [CGFloat], centerWeight: CGFloat) {
        let radius = max(kernelRadius, 1)
        let sigma = CGFloat(radius) / 3
        var coefficients: [CGFloat] = []
        coefficients.reserveCapacity(radius)
        for index in 0..<radius {
            let x = Double(index)
            let value = 0.39894 * exp(-0.5 * x * x / (Double(sigma) * Double(sigma))) / Double(sigma)
            coefficients.append(CGFloat(value))
        }
        var offsets: [CGFloat] = []
        var weights: [CGFloat] = []
        var index = 1
        while index < radius {
            let wa = coefficients[index]
            let wb = index + 1 < radius ? coefficients[index + 1] : 0
            let total = wa + wb
            if total > 0 {
                offsets.append((CGFloat(index) * wa + CGFloat(index + 1) * wb) / total)
                weights.append(total)
            }
            index += 2
        }
        return (offsets, weights, coefficients[0])
    }

    static func blurFragment(offsets: [CGFloat], weights: [CGFloat]) -> String {
        var lines: [String] = [
            "uniform sampler2D colorTexture;",
            "uniform vec2 invSize;",
            "uniform vec2 direction;",
            "uniform float centerWeight;",
            "varying vec2 vUv;",
            "void main() {",
            "    vec3 diffuseSum = texture2D(colorTexture, vUv).rgb * centerWeight;",
        ]
        for index in 0..<offsets.count {
            let offsetText = String(format: "%.8f", offsets[index])
            let weightText = String(format: "%.10f", weights[index])
            lines.append("    vec2 uvOffset\(index) = direction * invSize * \(offsetText);")
            lines.append("    vec3 sampleA\(index) = texture2D(colorTexture, vUv + uvOffset\(index)).rgb;")
            lines.append("    vec3 sampleB\(index) = texture2D(colorTexture, vUv - uvOffset\(index)).rgb;")
            lines.append("    diffuseSum = diffuseSum + (sampleA\(index) + sampleB\(index)) * \(weightText);")
        }
        lines.append("    gl_FragColor = vec4(diffuseSum, 1.0);")
        lines.append("}")
        return lines.joined(separator: "\n")
    }

    static let compositeFragment = """
        uniform sampler2D blurTexture1;
        uniform sampler2D blurTexture2;
        uniform sampler2D blurTexture3;
        uniform sampler2D blurTexture4;
        uniform sampler2D blurTexture5;
        uniform float bloomStrength;
        uniform float bloomRadius;
        uniform float bloomFactor1;
        uniform float bloomFactor2;
        uniform float bloomFactor3;
        uniform float bloomFactor4;
        uniform float bloomFactor5;
        uniform vec3 bloomTint1;
        uniform vec3 bloomTint2;
        uniform vec3 bloomTint3;
        uniform vec3 bloomTint4;
        uniform vec3 bloomTint5;
        varying vec2 vUv;
        void main() {
            float bf1 = mix(bloomFactor1, 1.2 - bloomFactor1, bloomRadius);
            float bf2 = mix(bloomFactor2, 1.2 - bloomFactor2, bloomRadius);
            float bf3 = mix(bloomFactor3, 1.2 - bloomFactor3, bloomRadius);
            float bf4 = mix(bloomFactor4, 1.2 - bloomFactor4, bloomRadius);
            float bf5 = mix(bloomFactor5, 1.2 - bloomFactor5, bloomRadius);
            vec3 bloom = 3.0 * bloomStrength * (
                bf1 * bloomTint1 * texture2D(blurTexture1, vUv).rgb
                + bf2 * bloomTint2 * texture2D(blurTexture2, vUv).rgb
                + bf3 * bloomTint3 * texture2D(blurTexture3, vUv).rgb
                + bf4 * bloomTint4 * texture2D(blurTexture4, vUv).rgb
                + bf5 * bloomTint5 * texture2D(blurTexture5, vUv).rgb
            );
            float bloomAlpha = max(bloom.r, max(bloom.g, bloom.b));
            gl_FragColor = vec4(bloom, bloomAlpha);
        }
        """

    static let finalCompositeFragment = """
        uniform sampler2D tScene;
        uniform sampler2D tBloom;
        varying vec2 vUv;
        void main() {
            vec4 scene = texture2D(tScene, vUv);
            vec4 bloom = texture2D(tBloom, vUv);
            gl_FragColor = vec4(scene.rgb + bloom.rgb, scene.a);
        }
        """

    static let copyFragment = """
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            gl_FragColor = texture2D(tDiffuse, vUv);
        }
        """
}

/// A post-processing pass that creates a mip-based bloom effect.
///
/// The pass extracts bright pixels with a luminosity high pass, blurs five progressively
/// smaller mip targets with separable Gaussian kernels, composites the mips, and adds the
/// result to the scene.
///
/// ```js
/// const resolution = new THREE.Vector2( window.innerWidth, window.innerHeight );
/// const bloomPass = new UnrealBloomPass( resolution, 1.5, 0.4, 0.85 );
/// composer.addPass( bloomPass );
/// ```
///
/// ```swift
/// let resolution = Vector2(CGFloat(width), CGFloat(height))
/// let bloomPass = UnrealBloomPass(resolution: resolution, strength: 1.5, radius: 0.4, threshold: 0.85)
/// composer.addPass(bloomPass)
/// ```
@MainActor
public final class UnrealBloomPass: Pass {
    /// The horizontal blur direction.
    public static let BlurDirectionX = Vector2(1, 0)

    /// The vertical blur direction.
    public static let BlurDirectionY = Vector2(0, 1)

    /// The bloom strength.
    public var strength: CGFloat

    /// The bloom radius in `[0, 1]`.
    public var radius: CGFloat

    /// The luminance threshold above which pixels contribute to the bloom.
    public var threshold: CGFloat

    /// The effect resolution.
    public var resolution: Vector2

    /// The clear color used for internal passes. Defaults to black.
    public var clearColor: Color

    /// The number of blur mips.
    public let nMips = 5

    /// The horizontal blur render targets, one per mip.
    public private(set) var renderTargetsHorizontal: [MetalRenderTarget] = []

    /// The vertical blur render targets, one per mip.
    public private(set) var renderTargetsVertical: [MetalRenderTarget] = []

    /// The bright pass render target.
    public private(set) var renderTargetBright: MetalRenderTarget

    /// The luminosity high pass uniforms.
    public let highPassUniforms: [String: Uniform]

    /// The luminosity high pass material.
    public let materialHighPassFilter: ShaderMaterial

    /// The separable blur materials, one per mip.
    public let separableBlurMaterials: [ShaderMaterial]

    /// The mip composite material.
    public let compositeMaterial: ShaderMaterial

    /// The mip composite uniform values.
    public var bloomFactors: [CGFloat]

    /// The per-mip bloom tint colors.
    public var bloomTintColors: [Vector3]

    /// The final blend uniforms: `tDiffuse` and `opacity`.
    public let copyUniforms: [String: Uniform]

    /// The additive blend material.
    public let blendMaterial: ShaderMaterial

    private let finalCompositeMaterial: ShaderMaterial
    private let copyMaterial: ShaderMaterial
    private let fsQuad: FullScreenQuad

    /// Creates an unreal bloom pass.
    ///
    /// - Parameters:
    ///   - resolution: The effect resolution. Defaults to `(256, 256)`.
    ///   - strength: The bloom strength. Defaults to `1`.
    ///   - radius: The bloom radius in `[0, 1]`. Defaults to `0`.
    ///   - threshold: The luminance threshold. Defaults to `0`.
    public init(
        resolution: Vector2 = Vector2(256, 256),
        strength: CGFloat = 1,
        radius: CGFloat = 0,
        threshold: CGFloat = 0,
    ) {
        self.strength = strength
        self.radius = radius
        self.threshold = threshold
        self.resolution = resolution.clone()
        self.clearColor = Color(0, 0, 0)
        self.bloomFactors = [1.0, 0.8, 0.6, 0.4, 0.2]
        self.bloomTintColors = [
            Vector3(1, 1, 1),
            Vector3(1, 1, 1),
            Vector3(1, 1, 1),
            Vector3(1, 1, 1),
            Vector3(1, 1, 1),
        ]

        let highPassUniforms = LuminosityHighPassShader().uniforms
        highPassUniforms["luminosityThreshold"]?.value = threshold
        highPassUniforms["smoothWidth"]?.value = CGFloat(0.01)
        let highPassMaterial = ShaderMaterial(
            parameters: .init(
                name: "LuminosityHighPassShader",
                uniforms: highPassUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: LuminosityHighPassShader.defaultFragmentShader,
            )
        )

        let kernelSizes = [6, 10, 14, 18, 22]
        var blurMaterials: [ShaderMaterial] = []
        var mipWidth = max(1, Int((resolution.x / 2).rounded()))
        var mipHeight = max(1, Int((resolution.y / 2).rounded()))
        for index in 0..<5 {
            let parameters = UnrealBloomShaderSource.blurParameters(kernelRadius: kernelSizes[index])
            let uniforms: [String: Uniform] = [
                "colorTexture": Uniform(Texture()),
                "invSize": Uniform(Vector2(1.0 / CGFloat(mipWidth), 1.0 / CGFloat(mipHeight))),
                "direction": Uniform(Vector2(0.5, 0.5)),
                "centerWeight": Uniform(parameters.centerWeight),
                "gaussianOffsets": Uniform(parameters.offsets),
                "gaussianWeights": Uniform(parameters.weights),
            ]
            let material = ShaderMaterial(
                parameters: .init(
                    name: "UnrealBloomBlur\(index)",
                    defines: ["KERNEL_PAIRS": "\(parameters.offsets.count)"],
                    uniforms: uniforms,
                    vertexShader: CopyShader.defaultVertexShader,
                    fragmentShader: UnrealBloomShaderSource.blurFragment(
                        offsets: parameters.offsets,
                        weights: parameters.weights,
                    ),
                )
            )
            blurMaterials.append(material)
            mipWidth = max(1, Int((CGFloat(mipWidth) / 2).rounded()))
            mipHeight = max(1, Int((CGFloat(mipHeight) / 2).rounded()))
        }

        let compositeUniforms: [String: Uniform] = [
            "blurTexture1": Uniform(Texture()),
            "blurTexture2": Uniform(Texture()),
            "blurTexture3": Uniform(Texture()),
            "blurTexture4": Uniform(Texture()),
            "blurTexture5": Uniform(Texture()),
            "bloomStrength": Uniform(CGFloat(strength)),
            "bloomFactors": Uniform([1.0, 0.8, 0.6, 0.4, 0.2] as [CGFloat]),
            "bloomTintColors": Uniform([Vector3](repeating: Vector3(1, 1, 1), count: 5)),
            "bloomRadius": Uniform(CGFloat(0.1)),
            "bloomFactor1": Uniform(CGFloat(1)),
            "bloomFactor2": Uniform(CGFloat(0.8)),
            "bloomFactor3": Uniform(CGFloat(0.6)),
            "bloomFactor4": Uniform(CGFloat(0.4)),
            "bloomFactor5": Uniform(CGFloat(0.2)),
            "bloomTint1": Uniform(Vector3(1, 1, 1)),
            "bloomTint2": Uniform(Vector3(1, 1, 1)),
            "bloomTint3": Uniform(Vector3(1, 1, 1)),
            "bloomTint4": Uniform(Vector3(1, 1, 1)),
            "bloomTint5": Uniform(Vector3(1, 1, 1)),
        ]
        let compositeMaterial = ShaderMaterial(
            parameters: .init(
                name: "UnrealBloomComposite",
                uniforms: compositeUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: UnrealBloomShaderSource.compositeFragment,
            )
        )

        let copyUniforms = CopyShader().uniforms
        let blendMaterial = ShaderMaterial(
            parameters: .init(
                name: "CopyShader",
                blending: AdditiveBlending,
                transparent: true,
                depthTest: false,
                depthWrite: false,
                premultipliedAlpha: true,
                uniforms: copyUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: CopyShader.defaultFragmentShader,
            )
        )

        let finalCompositeMaterial = ShaderMaterial(
            parameters: .init(
                name: "UnrealBloomFinalComposite",
                uniforms: ["tScene": Uniform(Texture()), "tBloom": Uniform(Texture())],
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: UnrealBloomShaderSource.finalCompositeFragment,
            )
        )
        let copyMaterial = ShaderMaterial(
            parameters: .init(
                name: "UnrealBloomCopy",
                blending: NoBlending,
                depthTest: false,
                depthWrite: false,
                uniforms: ["tDiffuse": Uniform(Texture())],
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: UnrealBloomShaderSource.copyFragment,
            )
        )

        self.highPassUniforms = highPassUniforms
        self.materialHighPassFilter = highPassMaterial
        self.separableBlurMaterials = blurMaterials
        self.compositeMaterial = compositeMaterial
        self.copyUniforms = copyUniforms
        self.blendMaterial = blendMaterial
        self.finalCompositeMaterial = finalCompositeMaterial
        self.copyMaterial = copyMaterial
        let initialWidth = max(1, Int((resolution.x / 2).rounded()))
        let initialHeight = max(1, Int((resolution.y / 2).rounded()))
        self.renderTargetBright = Self.makeTarget(
            width: initialWidth,
            height: initialHeight,
            name: "UnrealBloomPass.bright",
        )
        self.fsQuad = FullScreenQuad(material: highPassMaterial)
        super.init()
        needsSwap = false
        rebuildTargets(width: resolution.x, height: resolution.y)
    }

    /// Runs the bright pass, separable blurs, mip composite, and final scene composite.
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
        let oldClearColor = renderer.getClearColor()
        let oldClearAlpha = renderer.getClearAlpha()
        renderer.setClearColor(clearColor, alpha: 0)
        defer {
            renderer.setClearColor(oldClearColor, alpha: oldClearAlpha)
        }

        highPassUniforms["tDiffuse"]?.value = readBuffer.texture
        highPassUniforms["luminosityThreshold"]?.value = threshold
        fsQuad.material = materialHighPassFilter
        renderer.setRenderTarget(renderTargetBright)
        renderer.clear()
        fsQuad.render(renderer)

        var input = renderTargetBright
        for index in 0..<nMips {
            let material = separableBlurMaterials[index]
            let uniforms = material.uniforms
            uniforms["colorTexture"]?.value = input.texture
            uniforms["direction"]?.value = UnrealBloomPass.BlurDirectionX.clone()
            fsQuad.material = material
            renderer.setRenderTarget(renderTargetsHorizontal[index])
            renderer.clear()
            fsQuad.render(renderer)

            uniforms["colorTexture"]?.value = renderTargetsHorizontal[index].texture
            uniforms["direction"]?.value = UnrealBloomPass.BlurDirectionY.clone()
            renderer.setRenderTarget(renderTargetsVertical[index])
            renderer.clear()
            fsQuad.render(renderer)
            input = renderTargetsVertical[index]
        }

        let compositeUniforms = compositeMaterial.uniforms
        for index in 0..<nMips {
            compositeUniforms["blurTexture\(index + 1)"]?.value = renderTargetsVertical[index].texture
        }
        compositeUniforms["bloomStrength"]?.value = strength
        compositeUniforms["bloomRadius"]?.value = radius
        for index in 0..<min(nMips, bloomFactors.count) {
            compositeUniforms["bloomFactor\(index + 1)"]?.value = bloomFactors[index]
        }
        for index in 0..<min(nMips, bloomTintColors.count) {
            compositeUniforms["bloomTint\(index + 1)"]?.value = bloomTintColors[index]
        }
        compositeUniforms["bloomFactors"]?.value = bloomFactors
        compositeUniforms["bloomTintColors"]?.value = bloomTintColors
        fsQuad.material = compositeMaterial
        renderer.setRenderTarget(renderTargetsHorizontal[0])
        renderer.clear()
        fsQuad.render(renderer)

        finalCompositeMaterial.uniforms["tScene"]?.value = readBuffer.texture
        finalCompositeMaterial.uniforms["tBloom"]?.value = renderTargetsHorizontal[0].texture
        fsQuad.material = finalCompositeMaterial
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

    /// Resizes the bright target and all mip targets.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    public override func setSize(width: Int, height: Int) {
        rebuildTargets(width: CGFloat(width), height: CGFloat(height))
    }

    /// Disposes all render targets, materials, and quad geometry.
    public override func dispose() {
        renderTargetBright.dispose()
        for target in renderTargetsHorizontal {
            target.dispose()
        }
        for target in renderTargetsVertical {
            target.dispose()
        }
        materialHighPassFilter.dispose()
        for material in separableBlurMaterials {
            material.dispose()
        }
        compositeMaterial.dispose()
        blendMaterial.dispose()
        finalCompositeMaterial.dispose()
        copyMaterial.dispose()
        fsQuad.dispose()
    }

    private func rebuildTargets(width: CGFloat, height: CGFloat) {
        var resx = max(1, Int((width / 2).rounded()))
        var resy = max(1, Int((height / 2).rounded()))
        let bright = Self.makeTarget(width: resx, height: resy, name: "UnrealBloomPass.bright")
        renderTargetBright.dispose()
        renderTargetBright = bright

        var horizontal: [MetalRenderTarget] = []
        var vertical: [MetalRenderTarget] = []
        horizontal.reserveCapacity(nMips)
        vertical.reserveCapacity(nMips)
        for index in 0..<nMips {
            let h = Self.makeTarget(width: resx, height: resy, name: "UnrealBloomPass.h\(index)")
            let v = Self.makeTarget(width: resx, height: resy, name: "UnrealBloomPass.v\(index)")
            horizontal.append(h)
            vertical.append(v)
            separableBlurMaterials[index].uniforms["invSize"]?.value = Vector2(
                1.0 / CGFloat(resx),
                1.0 / CGFloat(resy),
            )
            resx = max(1, Int((CGFloat(resx) / 2).rounded()))
            resy = max(1, Int((CGFloat(resy) / 2).rounded()))
        }
        for target in renderTargetsHorizontal {
            target.dispose()
        }
        for target in renderTargetsVertical {
            target.dispose()
        }
        renderTargetsHorizontal = horizontal
        renderTargetsVertical = vertical
    }

    private static func makeTarget(width: Int, height: Int, name: String) -> MetalRenderTarget {
        do {
            let target = try MetalRenderTarget(
                width: max(1, width),
                height: max(1, height),
                pixelFormat: .rgba16Float,
                depthFormat: .invalid,
            )
            target.texture.name = name
            return target
        } catch {
            preconditionFailure("Unable to create UnrealBloomPass render target: \(error)")
        }
    }
}
