import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Visualizes packed depth from an RGBA depth texture.
///
/// ```js
/// const pass = new ShaderPass( UnpackDepthRGBAShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .unpackDepthRGBA)
/// ```
@MainActor
public struct UnpackDepthRGBAShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `opacity`.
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
        uniform float opacity;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            float depth = texture2D(tDiffuse, vUv).r;
        #ifdef USE_REVERSED_DEPTH_BUFFER
            gl_FragColor = vec4(vec3(depth), opacity);
        #else
            gl_FragColor = vec4(vec3(1.0 - depth), opacity);
        #endif
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "UnpackDepthRGBAShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = UnpackDepthRGBAShader.defaultVertexShader,
        fragmentShader: String = UnpackDepthRGBAShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "opacity": Uniform(CGFloat(1)),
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
    /// The unpackDepthRGBA shader definition with fresh uniform values.
    public static var unpackDepthRGBA: ShaderPass.Shader {
        UnpackDepthRGBAShader().shader
    }
}
