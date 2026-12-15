import ThreeCore
import ThreeMath
import ThreeTextures

/// Tints a sampled image with a configurable color.
///
/// ```js
/// const pass = new ShaderPass( ColorifyShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .colorify)
/// ```
@MainActor
public struct ColorifyShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `color`.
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
        uniform vec3 color;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 texel = texture2D(tDiffuse, vUv);
            float v = luminance(texel.xyz);
            gl_FragColor = vec4(v * color, texel.w);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "ColorifyShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = ColorifyShader.defaultVertexShader,
        fragmentShader: String = ColorifyShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "color": Uniform(Color(0xffffff)),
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
    /// The colorify shader definition with fresh uniform values.
    public static var colorify: ShaderPass.Shader {
        ColorifyShader().shader
    }
}
