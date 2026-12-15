import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Applies the ACES filmic tone mapping curve with exposure control.
///
/// ```js
/// const pass = new ShaderPass( ACESFilmicToneMappingShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .acesFilmicToneMapping)
/// ```
@MainActor
public struct ACESFilmicToneMappingShader: Sendable {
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
        #define saturate(a) clamp(a, 0.0, 1.0)
        uniform sampler2D tDiffuse;
        uniform float exposure;
        varying vec2 vUv;
        vec3 RRTAndODTFit(vec3 v) {
            vec3 a = v * (v + 0.0245786) - 0.000090537;
            vec3 b = v * (0.983729 * v + 0.4329510) + 0.238081;
            return a / b;
        }
        vec3 ACESFilmicToneMapping(vec3 color) {
            const mat3 ACESInputMat = mat3(
                vec3(0.59719, 0.07600, 0.02840),
                vec3(0.35458, 0.90834, 0.13383),
                vec3(0.04823, 0.01566, 0.83777)
            );
            const mat3 ACESOutputMat = mat3(
                vec3(1.60475, -0.10208, -0.00327),
                vec3(-0.53108, 1.10813, -0.07276),
                vec3(-0.07367, -0.00605, 1.07602)
            );
            color = ACESInputMat * color;
            color = RRTAndODTFit(color);
            color = ACESOutputMat * color;
            return saturate(color);
        }
        void main() {
            vec4 tex = texture2D(tDiffuse, vUv);
            tex.rgb *= exposure / 0.6;
            gl_FragColor = vec4(ACESFilmicToneMapping(tex.rgb), tex.a);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "ACESFilmicToneMappingShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = ACESFilmicToneMappingShader.defaultVertexShader,
        fragmentShader: String = ACESFilmicToneMappingShader.defaultFragmentShader,
        defines: [String: String] = [:],
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "exposure": Uniform(CGFloat(1)),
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
    /// The acesFilmicToneMapping shader definition with fresh uniform values.
    public static var acesFilmicToneMapping: ShaderPass.Shader {
        ACESFilmicToneMappingShader().shader
    }
}
