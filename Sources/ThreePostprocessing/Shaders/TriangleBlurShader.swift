import ThreeCore
import ThreeMath
import ThreeTextures

/// Applies a triangular blur kernel.
///
/// ```js
/// const pass = new ShaderPass( TriangleBlurShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .triangleBlur)
/// ```
@MainActor
public struct TriangleBlurShader: Sendable {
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
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        #include <common>
        #define ITERATIONS 10.0
        uniform sampler2D texture;
        uniform vec2 delta;
        varying vec2 vUv;
        void main() {
            vec4 color = vec4(0.0);
            float total = 0.0;
            float offset = rand(vUv);
            for (float t = -ITERATIONS; t <= ITERATIONS; t++) {
                float percent = (t + offset - 0.5) / ITERATIONS;
                float weight = 1.0 - abs(percent);
                color += texture2D(texture, vUv + delta * percent) * weight;
                total += weight;
            }
            gl_FragColor = color / total;
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "TriangleBlurShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = TriangleBlurShader.defaultVertexShader,
        fragmentShader: String = TriangleBlurShader.defaultFragmentShader,
        defines: [String: String] = [:],
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "texture": Uniform(Texture()),
                "delta": Uniform(Vector2(1, 1)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
        self.defines = defines
    }

    /// Preprocessor definitions passed to the shader material.
    public var defines: [String: String]

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            defines: defines,
        )
    }
}

extension ShaderPass.Shader {
    /// The triangleBlur shader definition with fresh uniform values.
    public static var triangleBlur: ShaderPass.Shader {
        TriangleBlurShader().shader
    }
}
