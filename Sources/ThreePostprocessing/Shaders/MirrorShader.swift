import ThreeCore
import ThreeMath
import ThreeTextures

/// Mirrors a sampled image across one of four sides.
///
/// ```js
/// const pass = new ShaderPass( MirrorShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .mirror)
/// ```
@MainActor
public struct MirrorShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `side`.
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
        uniform int side;
        varying vec2 vUv;
        void main() {
            vec2 p = vUv;
            if (side == 0) {
                if (p.x > 0.5) p.x = 1.0 - p.x;
            } else if (side == 1) {
                if (p.x < 0.5) p.x = 1.0 - p.x;
            } else if (side == 2) {
                if (p.y < 0.5) p.y = 1.0 - p.y;
            } else if (side == 3) {
                if (p.y > 0.5) p.y = 1.0 - p.y;
            }
            vec4 color = texture2D(tDiffuse, p);
            gl_FragColor = color;
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "MirrorShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = MirrorShader.defaultVertexShader,
        fragmentShader: String = MirrorShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "side": Uniform(Int(1)),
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
    /// The mirror shader definition with fresh uniform values.
    public static var mirror: ShaderPass.Shader {
        MirrorShader().shader
    }
}
