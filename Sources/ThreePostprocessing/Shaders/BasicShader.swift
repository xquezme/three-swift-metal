import ThreeCore
import ThreeMath
import ThreeTextures

/// Displays a solid red half-transparent color.
///
/// ```js
/// const pass = new ShaderPass( BasicShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .basic)
/// ```
@MainActor
public struct BasicShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default vertex shader source.
    public static let defaultVertexShader = """
        void main() {
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        void main() {
            gl_FragColor = vec4(1.0, 0.0, 0.0, 0.5);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "BasicShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = BasicShader.defaultVertexShader,
        fragmentShader: String = BasicShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms = uniforms ?? [:]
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
    /// The basic shader definition with fresh uniform values.
    public static var basic: ShaderPass.Shader {
        BasicShader().shader
    }
}
