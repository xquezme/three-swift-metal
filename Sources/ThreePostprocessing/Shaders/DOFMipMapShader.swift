import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Blends depth layers using mipmap-based depth of field.
///
/// ```js
/// const pass = new ShaderPass( DOFMipMapShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .dofMipMap)
/// ```
@MainActor
public struct DOFMipMapShader: Sendable {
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
        uniform float focus;
        uniform float maxblur;
        uniform sampler2D tColor;
        uniform sampler2D tDepth;
        varying vec2 vUv;
        void main() {
            vec4 depth = texture2D(tDepth, vUv);
            float factor = depth.x - focus;
            vec4 col = texture2D(tColor, vUv, 2.0 * maxblur * abs(focus - depth.x));
            gl_FragColor = col;
            gl_FragColor.a = 1.0;
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "DOFMipMapShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = DOFMipMapShader.defaultVertexShader,
        fragmentShader: String = DOFMipMapShader.defaultFragmentShader,
        defines: [String: String] = [:],
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tColor": Uniform(Texture()),
                "tDepth": Uniform(Texture()),
                "focus": Uniform(CGFloat(1)),
                "maxblur": Uniform(CGFloat(1)),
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
    /// The dofMipMap shader definition with fresh uniform values.
    public static var dofMipMap: ShaderPass.Shader {
        DOFMipMapShader().shader
    }
}
