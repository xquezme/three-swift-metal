import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Applies a separable vertical blur kernel.
///
/// ```js
/// const pass = new ShaderPass( VerticalBlurShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .verticalBlur)
/// ```
@MainActor
public struct VerticalBlurShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `v`.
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
        uniform sampler2D tDiffuse;
        uniform float v;
        varying vec2 vUv;
        void main() {
            vec4 sum = vec4(0.0);
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y - 4.0 * v)) * 0.051;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y - 3.0 * v)) * 0.0918;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y - 2.0 * v)) * 0.12245;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y - 1.0 * v)) * 0.1531;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y)) * 0.1633;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y + 1.0 * v)) * 0.1531;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y + 2.0 * v)) * 0.12245;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y + 3.0 * v)) * 0.0918;
            sum += texture2D(tDiffuse, vec2(vUv.x, vUv.y + 4.0 * v)) * 0.051;
            gl_FragColor = sum;
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "VerticalBlurShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = VerticalBlurShader.defaultVertexShader,
        fragmentShader: String = VerticalBlurShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "v": Uniform(CGFloat(1.0 / 512.0)),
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
    /// The verticalBlur shader definition with fresh uniform values.
    public static var verticalBlur: ShaderPass.Shader {
        VerticalBlurShader().shader
    }
}
