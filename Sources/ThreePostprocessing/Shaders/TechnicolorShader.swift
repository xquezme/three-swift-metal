import ThreeCore
import ThreeMath
import ThreeTextures

/// The two-strip technicolor shader definition for ``ShaderPass``.
///
/// Collapses the green and blue channels into a shared cyan-like value.
///
/// ```js
/// const technicolorPass = new ShaderPass( TechnicolorShader );
/// ```
///
/// ```swift
/// let technicolorPass = ShaderPass(shader: .technicolor)
/// ```
@MainActor
public struct TechnicolorShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that mixes the green and blue channels.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 tex = texture2D(tDiffuse, vUv);
            float mixed = (tex.g + tex.b) * 0.5;
            gl_FragColor = vec4(tex.r, mixed, mixed, 1.0);
        }
        """

    /// Creates the technicolor shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"TechnicolorShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "TechnicolorShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = TechnicolorShader.defaultFragmentShader,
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

/// A post-processing pass that applies the two-strip technicolor look.
///
/// ```js
/// composer.addPass( new ShaderPass( TechnicolorShader ) );
/// ```
///
/// ```swift
/// composer.addPass(TechnicolorPass())
/// ```
@MainActor
public final class TechnicolorPass: ShaderPass {
    /// Creates a technicolor pass.
    public init() {
        super.init(shader: .technicolor)
    }
}

extension ShaderPass.Shader {
    /// The technicolor shader definition with fresh uniform values.
    public static var technicolor: ShaderPass.Shader {
        TechnicolorShader().shader
    }
}
