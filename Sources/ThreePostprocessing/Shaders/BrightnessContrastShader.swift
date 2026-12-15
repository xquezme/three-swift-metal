import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Adjusts the brightness and contrast of a sampled image.
///
/// ```js
/// const pass = new ShaderPass( BrightnessContrastShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .brightnessContrast)
/// ```
@MainActor
public struct BrightnessContrastShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `brightness`, and `contrast`.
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
        uniform float brightness;
        uniform float contrast;
        varying vec2 vUv;
        void main() {
            gl_FragColor = texture2D(tDiffuse, vUv);
            gl_FragColor.rgb += brightness;
            if (contrast > 0.0) {
                gl_FragColor.rgb = (gl_FragColor.rgb - 0.5) / (1.0 - contrast) + 0.5;
            } else {
                gl_FragColor.rgb = (gl_FragColor.rgb - 0.5) * (1.0 + contrast) + 0.5;
            }
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "BrightnessContrastShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = BrightnessContrastShader.defaultVertexShader,
        fragmentShader: String = BrightnessContrastShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "brightness": Uniform(CGFloat(0)),
                "contrast": Uniform(CGFloat(0)),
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
    /// The brightnessContrast shader definition with fresh uniform values.
    public static var brightnessContrast: ShaderPass.Shader {
        BrightnessContrastShader().shader
    }
}
