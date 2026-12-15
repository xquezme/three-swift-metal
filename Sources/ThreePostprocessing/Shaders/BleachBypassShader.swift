import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Applies a bleach bypass film look using luminance blending.
///
/// ```js
/// const pass = new ShaderPass( BleachBypassShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .bleachBypass)
/// ```
@MainActor
public struct BleachBypassShader: Sendable {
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
            vec4 base = texture2D(tDiffuse, vUv);
            float lum = luminance(base.rgb);
            vec3 blend = vec3(lum);
            float L = min(1.0, max(0.0, 10.0 * (lum - 0.45)));
            vec3 result1 = 2.0 * base.rgb * blend;
            vec3 result2 = 1.0 - 2.0 * (1.0 - blend) * (1.0 - base.rgb);
            vec3 newColor = mix(result1, result2, L);
            float A2 = opacity * base.a;
            vec3 mixRGB = A2 * newColor.rgb;
            mixRGB += ((1.0 - A2) * base.rgb);
            gl_FragColor = vec4(mixRGB, base.a);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "BleachBypassShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = BleachBypassShader.defaultVertexShader,
        fragmentShader: String = BleachBypassShader.defaultFragmentShader,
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
    /// The bleachBypass shader definition with fresh uniform values.
    public static var bleachBypass: ShaderPass.Shader {
        BleachBypassShader().shader
    }
}
