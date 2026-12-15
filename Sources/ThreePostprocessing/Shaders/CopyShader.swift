import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// The full-screen copy shader definition for ``ShaderPass``.
///
/// The shader samples `tDiffuse` with `vUv` and multiplies the result by `opacity`. Both the
/// vertex and fragment stages fit the GLSL subset supported by `ThreeShaderTranspiler`.
///
/// ```js
/// const copyPass = new ShaderPass( CopyShader );
/// ```
///
/// ```swift
/// let copyPass = ShaderPass(shader: .copy)
/// ```
@MainActor
public struct CopyShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `opacity`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default vertex shader that forwards `uv` to `vUv` and projects the quad.
    public static let defaultVertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader that samples `tDiffuse` and scales it by `opacity`.
    public static let defaultFragmentShader = """
        uniform float opacity;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 texel = texture2D(tDiffuse, vUv);
            gl_FragColor = opacity * texel;
        }
        """

    /// Creates the copy shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"CopyShader"`.
    ///   - uniforms: Uniform values for the shader. Defaults to a placeholder `tDiffuse` texture
    ///     and an `opacity` of `1`.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "CopyShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = CopyShader.defaultFragmentShader,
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
        )
    }
}

extension ShaderPass.Shader {
    /// The copy shader definition with fresh uniform values.
    public static var copy: ShaderPass.Shader {
        CopyShader().shader
    }
}
