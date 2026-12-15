import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Scales the sampled color by an exposure factor.
///
/// ```js
/// const pass = new ShaderPass( ExposureShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .exposure)
/// ```
@MainActor
public struct ExposureShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `exposure`.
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
        uniform float exposure;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            gl_FragColor = texture2D(tDiffuse, vUv);
            gl_FragColor.rgb *= exposure;
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "ExposureShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = ExposureShader.defaultVertexShader,
        fragmentShader: String = ExposureShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "exposure": Uniform(CGFloat(1)),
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
    /// The exposure shader definition with fresh uniform values.
    public static var exposure: ShaderPass.Shader {
        ExposureShader().shader
    }
}
