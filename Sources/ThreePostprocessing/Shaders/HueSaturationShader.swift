import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Adjusts hue and saturation in YIQ color space.
///
/// ```js
/// const pass = new ShaderPass( HueSaturationShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .hueSaturation)
/// ```
@MainActor
public struct HueSaturationShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `hue`, and `saturation`.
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
        uniform float hue;
        uniform float saturation;
        varying vec2 vUv;
        void main() {
            gl_FragColor = texture2D(tDiffuse, vUv);
            float angle = hue * 3.14159265;
            float s = sin(angle), c = cos(angle);
            vec3 weights = (vec3(2.0 * c, -sqrt(3.0) * s - c, sqrt(3.0) * s - c) + 1.0) / 3.0;
            float len = length(gl_FragColor.rgb);
            gl_FragColor.rgb = vec3(
                dot(gl_FragColor.rgb, weights.xyz),
                dot(gl_FragColor.rgb, weights.zxy),
                dot(gl_FragColor.rgb, weights.yzx)
            );
            float average = (gl_FragColor.r + gl_FragColor.g + gl_FragColor.b) / 3.0;
            if (saturation > 0.0) {
                gl_FragColor.rgb += (average - gl_FragColor.rgb) * (1.0 - 1.0 / (1.001 - saturation));
            } else {
                gl_FragColor.rgb += (average - gl_FragColor.rgb) * (-saturation);
            }
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "HueSaturationShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = HueSaturationShader.defaultVertexShader,
        fragmentShader: String = HueSaturationShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "hue": Uniform(CGFloat(0)),
                "saturation": Uniform(CGFloat(0)),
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
    /// The hueSaturation shader definition with fresh uniform values.
    public static var hueSaturation: ShaderPass.Shader {
        HueSaturationShader().shader
    }
}
