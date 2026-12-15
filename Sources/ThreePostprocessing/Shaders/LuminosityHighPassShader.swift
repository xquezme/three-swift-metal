import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// The luminosity high pass shader definition for `UnrealBloomPass`.
///
/// Keeps pixels whose luminance passes `luminosityThreshold` within `smoothWidth`, replacing
/// darker pixels with `defaultColor` at `defaultOpacity`.
///
/// ```js
/// const bloomPass = new UnrealBloomPass( resolution, 1.5, 0.4, 0.85 );
/// composer.addPass( bloomPass );
/// ```
///
/// ```swift
/// let bloomPass = UnrealBloomPass(resolution: resolution, strength: 1.5, radius: 0.4, threshold: 0.85)
/// composer.addPass(bloomPass)
/// ```
@MainActor
public struct LuminosityHighPassShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `luminosityThreshold`, `smoothWidth`,
    /// `defaultColor`, and `defaultOpacity`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that performs the luminosity high pass.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform vec3 defaultColor;
        uniform float defaultOpacity;
        uniform float luminosityThreshold;
        uniform float smoothWidth;
        varying vec2 vUv;
        void main() {
            vec4 texel = texture2D(tDiffuse, vUv);
            float v = dot(texel.rgb, vec3(0.2126, 0.7152, 0.0722));
            vec4 outputColor = vec4(defaultColor.rgb, defaultOpacity);
            float alpha = smoothstep(luminosityThreshold, luminosityThreshold + smoothWidth, v);
            gl_FragColor = mix(outputColor, texel, alpha);
        }
        """

    /// Creates the luminosity high pass shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"LuminosityHighPassShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "LuminosityHighPassShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = LuminosityHighPassShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "luminosityThreshold": Uniform(CGFloat(1)),
                "smoothWidth": Uniform(CGFloat(1)),
                "defaultColor": Uniform(Color(0x000000)),
                "defaultOpacity": Uniform(CGFloat(0)),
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
        )
    }
}

extension ShaderPass.Shader {
    /// The luminosity high pass shader definition with fresh uniform values.
    public static var luminosityHighPass: ShaderPass.Shader {
        LuminosityHighPassShader().shader
    }
}
