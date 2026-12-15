import ThreeCore
import ThreeMath
import ThreeTextures

/// The gamma correction shader definition for ``ShaderPass``.
///
/// Applies the sRGB output transfer function to the sampled color.
///
/// ```js
/// const gammaPass = new ShaderPass( GammaCorrectionShader );
/// ```
///
/// ```swift
/// let gammaPass = ShaderPass(shader: .gammaCorrection)
/// ```
@MainActor
public struct GammaCorrectionShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that applies the sRGB transfer function.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 tex = texture2D(tDiffuse, vUv);
            float r = tex.r;
            float g = tex.g;
            float b = tex.b;
            if (r <= 0.0031308) {
                r = r * 12.92;
            } else {
                r = pow(r, 0.41666) * 1.055 - 0.055;
            }
            if (g <= 0.0031308) {
                g = g * 12.92;
            } else {
                g = pow(g, 0.41666) * 1.055 - 0.055;
            }
            if (b <= 0.0031308) {
                b = b * 12.92;
            } else {
                b = pow(b, 0.41666) * 1.055 - 0.055;
            }
            gl_FragColor = vec4(r, g, b, tex.a);
        }
        """

    /// Creates the gamma correction shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"GammaCorrectionShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "GammaCorrectionShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = GammaCorrectionShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms = uniforms ?? ["tDiffuse": Uniform(Texture())]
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

/// A post-processing pass that applies gamma correction.
///
/// ```js
/// composer.addPass( new ShaderPass( GammaCorrectionShader ) );
/// ```
///
/// ```swift
/// composer.addPass(GammaCorrectionPass())
/// ```
@MainActor
public final class GammaCorrectionPass: ShaderPass {
    /// Creates a gamma correction pass.
    public init() {
        super.init(shader: .gammaCorrection)
    }
}

extension ShaderPass.Shader {
    /// The gamma correction shader definition with fresh uniform values.
    public static var gammaCorrection: ShaderPass.Shader {
        GammaCorrectionShader().shader
    }
}
