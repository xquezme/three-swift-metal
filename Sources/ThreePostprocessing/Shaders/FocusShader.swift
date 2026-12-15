import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// A focus/DOF blur shader that samples a hexagonal neighborhood around each pixel.
///
/// ```js
/// const pass = new ShaderPass( FocusShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .focus)
/// ```
@MainActor
public struct FocusShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `screenWidth`, `screenHeight`, `sampleDistance`, and `waveFactor`.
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
        uniform float screenWidth;
        uniform float screenHeight;
        uniform float sampleDistance;
        uniform float waveFactor;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 color, org, tmp, add;
            float sample_dist, f;
            vec2 vin;
            vec2 uv = vUv;
            add = color = org = texture2D(tDiffuse, uv);
            vin = (uv - vec2(0.5)) * vec2(1.4);
            sample_dist = dot(vin, vin) * 2.0;
            f = (waveFactor * 100.0 + sample_dist) * sampleDistance * 4.0;
            vec2 sampleSize = vec2(1.0 / screenWidth, 1.0 / screenHeight) * vec2(f);
            add += tmp = texture2D(tDiffuse, uv + vec2(0.111964, 0.993712) * sampleSize);
            if (tmp.b < color.b) color = tmp;
            add += tmp = texture2D(tDiffuse, uv + vec2(0.846724, 0.532032) * sampleSize);
            if (tmp.b < color.b) color = tmp;
            add += tmp = texture2D(tDiffuse, uv + vec2(0.943883, -0.330279) * sampleSize);
            if (tmp.b < color.b) color = tmp;
            add += tmp = texture2D(tDiffuse, uv + vec2(0.330279, -0.943883) * sampleSize);
            if (tmp.b < color.b) color = tmp;
            add += tmp = texture2D(tDiffuse, uv + vec2(-0.532032, -0.846724) * sampleSize);
            if (tmp.b < color.b) color = tmp;
            add += tmp = texture2D(tDiffuse, uv + vec2(-0.993712, -0.111964) * sampleSize);
            if (tmp.b < color.b) color = tmp;
            add += tmp = texture2D(tDiffuse, uv + vec2(-0.707107, 0.707107) * sampleSize);
            if (tmp.b < color.b) color = tmp;
            color = color * vec4(2.0) - (add / vec4(8.0));
            color = color + (add / vec4(8.0) - color) * (vec4(1.0) - vec4(sample_dist * 0.5));
            gl_FragColor = vec4(color.rgb * color.rgb * vec3(0.95) + color.rgb, 1.0);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "FocusShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = FocusShader.defaultVertexShader,
        fragmentShader: String = FocusShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "screenWidth": Uniform(CGFloat(1024)),
                "screenHeight": Uniform(CGFloat(1024)),
                "sampleDistance": Uniform(CGFloat(0.94)),
                "waveFactor": Uniform(CGFloat(0.00125)),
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
    /// The focus shader definition with fresh uniform values.
    public static var focus: ShaderPass.Shader {
        FocusShader().shader
    }
}
