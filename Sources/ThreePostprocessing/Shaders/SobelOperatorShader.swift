import ThreeCore
import ThreeMath
import ThreeTextures

/// The Sobel edge detection shader definition for ``ShaderPass``.
///
/// Samples the red channel of a 3x3 neighborhood and outputs the gradient magnitude.
///
/// ```js
/// const sobelPass = new ShaderPass( SobelOperatorShader );
/// ```
///
/// ```swift
/// let sobelPass = ShaderPass(shader: .sobelOperator)
/// ```
@MainActor
public struct SobelOperatorShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `resolution`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that detects edges.
    public static let defaultFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform vec2 resolution;
        varying vec2 vUv;
        void main() {
            vec2 texel = vec2(1.0 / resolution.x, 1.0 / resolution.y);
            float tx0y0 = texture2D(tDiffuse, vUv + texel * vec2(-1.0, -1.0)).r;
            float tx0y1 = texture2D(tDiffuse, vUv + texel * vec2(-1.0, 0.0)).r;
            float tx0y2 = texture2D(tDiffuse, vUv + texel * vec2(-1.0, 1.0)).r;
            float tx1y0 = texture2D(tDiffuse, vUv + texel * vec2(0.0, -1.0)).r;
            float tx1y1 = texture2D(tDiffuse, vUv + texel * vec2(0.0, 0.0)).r;
            float tx1y2 = texture2D(tDiffuse, vUv + texel * vec2(0.0, 1.0)).r;
            float tx2y0 = texture2D(tDiffuse, vUv + texel * vec2(1.0, -1.0)).r;
            float tx2y1 = texture2D(tDiffuse, vUv + texel * vec2(1.0, 0.0)).r;
            float tx2y2 = texture2D(tDiffuse, vUv + texel * vec2(1.0, 1.0)).r;
            float valueGx = -tx0y0 - 2.0 * tx1y0 - tx2y0 + tx0y2 + 2.0 * tx1y2 + tx2y2;
            float valueGy = -tx0y0 - 2.0 * tx0y1 - tx0y2 + tx2y0 + 2.0 * tx2y1 + tx2y2;
            float G = sqrt(valueGx * valueGx + valueGy * valueGy);
            gl_FragColor = vec4(G, G, G, 1.0);
        }
        """

    /// Creates the Sobel operator shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"SobelOperatorShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "SobelOperatorShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = SobelOperatorShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "resolution": Uniform(Vector2()),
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

/// A post-processing pass that applies Sobel edge detection.
///
/// ```js
/// composer.addPass( new ShaderPass( SobelOperatorShader ) );
/// ```
///
/// ```swift
/// composer.addPass(SobelPass())
/// ```
@MainActor
public final class SobelPass: ShaderPass {
    /// Creates a Sobel edge detection pass.
    public init() {
        super.init(shader: .sobelOperator)
    }
}

extension ShaderPass.Shader {
    /// The Sobel operator shader definition with fresh uniform values.
    public static var sobelOperator: ShaderPass.Shader {
        SobelOperatorShader().shader
    }
}
