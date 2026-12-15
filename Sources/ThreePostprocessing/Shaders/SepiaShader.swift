import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Applies a sepia color grade with a configurable amount.
///
/// ```js
/// const pass = new ShaderPass( SepiaShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .sepia)
/// ```
@MainActor
public struct SepiaShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `amount`.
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
        uniform float amount;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 color = texture2D(tDiffuse, vUv);
            vec3 c = color.rgb;
            color.r = dot(c, vec3(1.0 - 0.607 * amount, 0.769 * amount, 0.189 * amount));
            color.g = dot(c, vec3(0.349 * amount, 1.0 - 0.314 * amount, 0.168 * amount));
            color.b = dot(c, vec3(0.272 * amount, 0.534 * amount, 1.0 - 0.869 * amount));
            gl_FragColor = vec4(min(vec3(1.0), color.rgb), color.a);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "SepiaShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = SepiaShader.defaultVertexShader,
        fragmentShader: String = SepiaShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "amount": Uniform(CGFloat(1)),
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
    /// The sepia shader definition with fresh uniform values.
    public static var sepia: ShaderPass.Shader {
        SepiaShader().shader
    }
}
