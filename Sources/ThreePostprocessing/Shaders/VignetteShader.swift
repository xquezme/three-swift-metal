import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// The Eskil vignette shader definition for ``ShaderPass``.
///
/// Darkens the image toward the corners using `offset` and `darkness`.
///
/// ```js
/// const vignettePass = new ShaderPass( VignetteShader );
/// ```
///
/// ```swift
/// let vignettePass = ShaderPass(shader: .vignette)
/// ```
@MainActor
public struct VignetteShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `offset`, and `darkness`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that applies the vignette.
    public static let defaultFragmentShader = """
        uniform float offset;
        uniform float darkness;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 texel = texture2D(tDiffuse, vUv);
            vec2 uv = (vUv - vec2(0.5)) * vec2(offset);
            gl_FragColor = vec4(
                mix(texel.rgb, vec3(1.0 - darkness), dot(uv, uv)),
                texel.a
            );
        }
        """

    /// Creates the vignette shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"VignetteShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "VignetteShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = VignetteShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "offset": Uniform(CGFloat(1)),
                "darkness": Uniform(CGFloat(1)),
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

/// A post-processing pass that applies the vignette shader.
///
/// ```js
/// composer.addPass( new ShaderPass( VignetteShader ) );
/// ```
///
/// ```swift
/// composer.addPass(ShaderPass(shader: .vignette))
/// ```
@MainActor
public final class VignettePass: ShaderPass {
    /// The vignette offset. Defaults to `1`.
    public var offset: CGFloat {
        get { (uniforms["offset"]?.value as? CGFloat) ?? 1 }
        set { uniforms["offset"]?.value = newValue }
    }

    /// The vignette darkness. Defaults to `1`.
    public var darkness: CGFloat {
        get { (uniforms["darkness"]?.value as? CGFloat) ?? 1 }
        set { uniforms["darkness"]?.value = newValue }
    }

    /// Creates a vignette pass.
    public init() {
        super.init(shader: .vignette)
    }
}

extension ShaderPass.Shader {
    /// The vignette shader definition with fresh uniform values.
    public static var vignette: ShaderPass.Shader {
        VignetteShader().shader
    }
}
