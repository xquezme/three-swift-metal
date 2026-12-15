import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Applies a kaleidoscope mirror effect around the image center.
///
/// ```js
/// const pass = new ShaderPass( KaleidoShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .kaleido)
/// ```
@MainActor
public struct KaleidoShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `sides`, and `angle`.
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
        uniform float sides;
        uniform float angle;
        varying vec2 vUv;
        void main() {
            vec2 p = vUv - 0.5;
            float r = length(p);
            float a = atan(p.y, p.x) + angle;
            float tau = 2. * 3.1416;
            a = mod(a, tau / sides);
            a = abs(a - tau / sides / 2.);
            p = r * vec2(cos(a), sin(a));
            vec4 color = texture2D(tDiffuse, p + 0.5);
            gl_FragColor = color;
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "KaleidoShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = KaleidoShader.defaultVertexShader,
        fragmentShader: String = KaleidoShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "sides": Uniform(CGFloat(6)),
                "angle": Uniform(CGFloat(0)),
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
    /// The kaleido shader definition with fresh uniform values.
    public static var kaleido: ShaderPass.Shader {
        KaleidoShader().shader
    }
}
