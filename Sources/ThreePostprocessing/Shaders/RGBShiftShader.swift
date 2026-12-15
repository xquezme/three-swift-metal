import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// The RGB shift shader definition for ``ShaderPass``.
///
/// Shifts the red and blue channels in opposite directions by `amount` at `angle`.
///
/// ```js
/// const rgbShiftPass = new ShaderPass( RGBShiftShader );
/// ```
///
/// ```swift
/// let rgbShiftPass = ShaderPass(shader: .rgbShift)
/// ```
@MainActor
public struct RGBShiftShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `amount`, and `angle`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that shifts the red and blue channels.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform float amount;
        uniform float angle;
        varying vec2 vUv;
        void main() {
            vec2 offset = amount * vec2(cos(angle), sin(angle));
            vec4 cr = texture2D(tDiffuse, vUv + offset);
            vec4 cga = texture2D(tDiffuse, vUv);
            vec4 cb = texture2D(tDiffuse, vUv - offset);
            gl_FragColor = vec4(cr.r, cga.g, cb.b, cga.a);
        }
        """

    /// Creates the RGB shift shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"RGBShiftShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "RGBShiftShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = RGBShiftShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "amount": Uniform(CGFloat(0.005)),
                "angle": Uniform(CGFloat(0)),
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

/// A post-processing pass that shifts the red and blue channels.
///
/// ```js
/// composer.addPass( new ShaderPass( RGBShiftShader ) );
/// ```
///
/// ```swift
/// composer.addPass(RGBShiftPass())
/// ```
@MainActor
public final class RGBShiftPass: ShaderPass {
    /// The shift distance as a fraction of the texture width. Defaults to `0.005`.
    public var amount: CGFloat {
        get { (uniforms["amount"]?.value as? CGFloat) ?? 0.005 }
        set { uniforms["amount"]?.value = newValue }
    }

    /// The shift direction in radians. Defaults to `0`.
    public var angle: CGFloat {
        get { (uniforms["angle"]?.value as? CGFloat) ?? 0 }
        set { uniforms["angle"]?.value = newValue }
    }

    /// Creates an RGB shift pass.
    public init() {
        super.init(shader: .rgbShift)
    }
}

extension ShaderPass.Shader {
    /// The RGB shift shader definition with fresh uniform values.
    public static var rgbShift: ShaderPass.Shader {
        RGBShiftShader().shader
    }
}
