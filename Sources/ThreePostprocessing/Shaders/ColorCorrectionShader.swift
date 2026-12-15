import ThreeCore
import ThreeMath
import ThreeTextures

/// The color correction shader definition for ``ShaderPass``.
///
/// Applies `mulRGB * pow(rgb + addRGB, powRGB)` to the sampled color.
///
/// ```js
/// const colorCorrectionPass = new ShaderPass( ColorCorrectionShader );
/// ```
///
/// ```swift
/// let colorCorrectionPass = ShaderPass(shader: .colorCorrection)
/// ```
@MainActor
public struct ColorCorrectionShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `powRGB`, `mulRGB`, and `addRGB`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that applies the color correction.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform vec3 powRGB;
        uniform vec3 mulRGB;
        uniform vec3 addRGB;
        varying vec2 vUv;
        void main() {
            vec4 color = texture2D(tDiffuse, vUv);
            vec3 adjusted = mulRGB * pow(color.rgb + addRGB, powRGB);
            gl_FragColor = vec4(adjusted, color.a);
        }
        """

    /// Creates the color correction shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"ColorCorrectionShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "ColorCorrectionShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = ColorCorrectionShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "powRGB": Uniform(Vector3(2, 2, 2)),
                "mulRGB": Uniform(Vector3(1, 1, 1)),
                "addRGB": Uniform(Vector3(0, 0, 0)),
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

/// A post-processing pass that applies color correction.
///
/// ```js
/// composer.addPass( new ShaderPass( ColorCorrectionShader ) );
/// ```
///
/// ```swift
/// composer.addPass(ColorCorrectionPass())
/// ```
@MainActor
public final class ColorCorrectionPass: ShaderPass {
    /// The per-channel exponent applied after adding the offset. Defaults to `(2, 2, 2)`.
    public var powRGB: Vector3 {
        get { (uniforms["powRGB"]?.value as? Vector3) ?? Vector3(2, 2, 2) }
        set { uniforms["powRGB"]?.value = newValue }
    }

    /// The per-channel multiplier. Defaults to `(1, 1, 1)`.
    public var mulRGB: Vector3 {
        get { (uniforms["mulRGB"]?.value as? Vector3) ?? Vector3(1, 1, 1) }
        set { uniforms["mulRGB"]?.value = newValue }
    }

    /// The per-channel offset added before exponentiation. Defaults to `(0, 0, 0)`.
    public var addRGB: Vector3 {
        get { (uniforms["addRGB"]?.value as? Vector3) ?? Vector3(0, 0, 0) }
        set { uniforms["addRGB"]?.value = newValue }
    }

    /// Creates a color correction pass.
    public init() {
        super.init(shader: .colorCorrection)
    }
}

extension ShaderPass.Shader {
    /// The color correction shader definition with fresh uniform values.
    public static var colorCorrection: ShaderPass.Shader {
        ColorCorrectionShader().shader
    }
}
