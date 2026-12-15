import ThreeCore
import ThreeMath
import ThreeTextures

/// Converts the sampled color to luminance.
///
/// ```js
/// const pass = new ShaderPass( LuminosityShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .luminosity)
/// ```
@MainActor
public struct LuminosityShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default vertex shader source.
    public static let defaultVertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        #include <common>
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 texel = texture2D(tDiffuse, vUv);
            float l = luminance(texel.rgb);
            gl_FragColor = vec4(l, l, l, texel.w);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "LuminosityShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = LuminosityShader.defaultVertexShader,
        fragmentShader: String = LuminosityShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture())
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
            defines: [:],
        )
    }
}

extension ShaderPass.Shader {
    /// The luminosity shader definition with fresh uniform values.
    public static var luminosity: ShaderPass.Shader {
        LuminosityShader().shader
    }
}
