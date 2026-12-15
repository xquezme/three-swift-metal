import CoreGraphics
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// The horizontal tilt-shift blur shader definition for ``ShaderPass``.
///
/// Modulates a 9-tap horizontal Gaussian blur by the vertical distance from `r`.
///
/// ```js
/// const tiltShiftPass = new ShaderPass( HorizontalTiltShiftShader );
/// ```
///
/// ```swift
/// let tiltShiftPass = ShaderPass(shader: .horizontalTiltShift)
/// ```
@MainActor
public struct HorizontalTiltShiftShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `h`, and `r`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that applies the horizontal blur.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform float h;
        uniform float r;
        varying vec2 vUv;
        void main() {
            vec4 sum = vec4(0.0, 0.0, 0.0, 0.0);
            float hh = h * abs(r - vUv.y);
            sum = sum + texture2D(tDiffuse, vec2(vUv.x - 4.0 * hh, vUv.y)) * 0.051;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x - 3.0 * hh, vUv.y)) * 0.0918;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x - 2.0 * hh, vUv.y)) * 0.12245;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x - 1.0 * hh, vUv.y)) * 0.1531;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y)) * 0.1633;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x + 1.0 * hh, vUv.y)) * 0.1531;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x + 2.0 * hh, vUv.y)) * 0.12245;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x + 3.0 * hh, vUv.y)) * 0.0918;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x + 4.0 * hh, vUv.y)) * 0.051;
            gl_FragColor = sum;
        }
        """

    /// Creates the horizontal tilt-shift shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"HorizontalTiltShiftShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "HorizontalTiltShiftShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = HorizontalTiltShiftShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "h": Uniform(CGFloat(1.0 / 512.0)),
                "r": Uniform(CGFloat(0.35)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
        )
    }
}

/// A post-processing pass that fakes a tilt-shift depth of field with horizontal and vertical
/// blur passes.
///
/// ```js
/// composer.addPass( new ShaderPass( HorizontalTiltShiftShader ) );
/// composer.addPass( new ShaderPass( VerticalTiltShiftShader ) );
/// ```
///
/// ```swift
/// composer.addPass(TiltShiftPass(focus: 0.35))
/// ```
@MainActor
public final class TiltShiftPass: Pass {
    /// The horizontal pass uniforms: `tDiffuse`, `h`, and `r`.
    public let horizontalUniforms: [String: Uniform]

    /// The vertical pass uniforms: `tDiffuse`, `v`, and `r`.
    public let verticalUniforms: [String: Uniform]

    /// The horizontal blur material.
    public let horizontalMaterial: ShaderMaterial

    /// The vertical blur material.
    public let verticalMaterial: ShaderMaterial

    /// The vertical position of the focused horizontal line in `[0, 1]`. Defaults to `0.35`.
    public var focus: CGFloat {
        get { (horizontalUniforms["r"]?.value as? CGFloat) ?? 0.35 }
        set {
            horizontalUniforms["r"]?.value = newValue
            verticalUniforms["r"]?.value = newValue
        }
    }

    private let fsQuad: FullScreenQuad
    private var intermediate: MetalRenderTarget?
    private var logicalWidth = 1
    private var logicalHeight = 1

    /// Creates a tilt-shift pass.
    ///
    /// - Parameter focus: The focused horizontal line position in `[0, 1]`. Defaults to `0.35`.
    public init(focus: CGFloat = 0.35) {
        let horizontalUniforms = HorizontalTiltShiftShader().uniforms
        let horizontalMaterial = ShaderMaterial(
            parameters: .init(
                name: HorizontalTiltShiftShader().name,
                uniforms: horizontalUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: HorizontalTiltShiftShader.defaultFragmentShader,
            )
        )
        let verticalUniforms = VerticalTiltShiftShader().uniforms
        let verticalMaterial = ShaderMaterial(
            parameters: .init(
                name: VerticalTiltShiftShader().name,
                uniforms: verticalUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: VerticalTiltShiftShader.defaultFragmentShader,
            )
        )
        self.horizontalUniforms = horizontalUniforms
        self.verticalUniforms = verticalUniforms
        self.horizontalMaterial = horizontalMaterial
        self.verticalMaterial = verticalMaterial
        self.fsQuad = FullScreenQuad(material: horizontalMaterial)
        super.init()
        self.focus = focus
    }

    /// Runs the horizontal blur into an internal target and the vertical blur into the output.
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
        guard let intermediate else { return }
        horizontalUniforms["tDiffuse"]?.value = readBuffer.texture
        fsQuad.material = horizontalMaterial
        renderer.setRenderTarget(intermediate)
        renderer.clear()
        fsQuad.render(renderer)

        verticalUniforms["tDiffuse"]?.value = intermediate.texture
        fsQuad.material = verticalMaterial
        if renderToScreen {
            renderer.setRenderTarget(nil)
            fsQuad.render(renderer)
        } else {
            renderer.setRenderTarget(writeBuffer)
            fsQuad.render(renderer)
        }
    }

    /// Resizes the intermediate target and updates the blur step uniforms.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    public override func setSize(width: Int, height: Int) {
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        horizontalUniforms["h"]?.value = 1.0 / CGFloat(newWidth)
        verticalUniforms["v"]?.value = 1.0 / CGFloat(newHeight)
        guard newWidth != logicalWidth || newHeight != logicalHeight || intermediate == nil else { return }
        logicalWidth = newWidth
        logicalHeight = newHeight
        intermediate?.dispose()
        if let target = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        ) {
            target.texture.name = "TiltShiftPass.intermediate"
            intermediate = target
        } else {
            intermediate = nil
        }
    }

    /// Disposes the intermediate target, materials, and quad geometry.
    public override func dispose() {
        intermediate?.dispose()
        horizontalMaterial.dispose()
        verticalMaterial.dispose()
        fsQuad.dispose()
    }
}

extension ShaderPass.Shader {
    /// The horizontal tilt-shift shader definition with fresh uniform values.
    public static var horizontalTiltShift: ShaderPass.Shader {
        HorizontalTiltShiftShader().shader
    }

    /// The vertical tilt-shift shader definition with fresh uniform values.
    public static var verticalTiltShift: ShaderPass.Shader {
        VerticalTiltShiftShader().shader
    }
}
