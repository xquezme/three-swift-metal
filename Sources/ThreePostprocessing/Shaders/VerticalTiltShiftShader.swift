import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// The vertical tilt-shift blur shader definition for ``ShaderPass``.
///
/// Modulates a 9-tap vertical Gaussian blur by the vertical distance from `r`.
///
/// ```js
/// const tiltShiftPass = new ShaderPass( VerticalTiltShiftShader );
/// ```
///
/// ```swift
/// let tiltShiftPass = ShaderPass(shader: .verticalTiltShift)
/// ```
@MainActor
public struct VerticalTiltShiftShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `v`, and `r`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that applies the vertical blur.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform float v;
        uniform float r;
        varying vec2 vUv;
        void main() {
            vec4 sum = vec4(0.0, 0.0, 0.0, 0.0);
            float vv = v * abs(r - vUv.y);
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y - 4.0 * vv)) * 0.051;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y - 3.0 * vv)) * 0.0918;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y - 2.0 * vv)) * 0.12245;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y - 1.0 * vv)) * 0.1531;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y)) * 0.1633;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y + 1.0 * vv)) * 0.1531;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y + 2.0 * vv)) * 0.12245;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y + 3.0 * vv)) * 0.0918;
            sum = sum + texture2D(tDiffuse, vec2(vUv.x, vUv.y + 4.0 * vv)) * 0.051;
            gl_FragColor = sum;
        }
        """

    /// Creates the vertical tilt-shift shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"VerticalTiltShiftShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "VerticalTiltShiftShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = VerticalTiltShiftShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "v": Uniform(CGFloat(1.0 / 512.0)),
                "r": Uniform(CGFloat(0.35)),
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
