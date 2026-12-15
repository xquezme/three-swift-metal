import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// The film grain shader definition for ``ShaderPass``.
///
/// Adds animated noise to the sampled color with an optional grayscale conversion.
///
/// ```js
/// const filmPass = new ShaderPass( FilmShader );
/// ```
///
/// ```swift
/// let filmPass = ShaderPass(shader: .film)
/// ```
@MainActor
public struct FilmShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `time`, `intensity`, and `grayscale`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that adds film grain.
    public static let defaultFragmentShader = """
        uniform float intensity;
        uniform bool grayscale;
        uniform float time;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 base = texture2D(tDiffuse, vUv);
            vec2 seed = fract(vUv + vec2(time, time));
            float dt = dot(seed, vec2(12.9898, 78.233));
            float noise = fract(sin(mod(dt, 3.141592653589793)) * 43758.5453);
            vec3 color = base.rgb + base.rgb * clamp(0.1 + noise, 0.0, 1.0);
            color = mix(base.rgb, color, intensity);
            if (grayscale) {
                float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
                color = vec3(luma, luma, luma);
            }
            gl_FragColor = vec4(color, base.a);
        }
        """

    /// Creates the film grain shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"FilmShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "FilmShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = FilmShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "time": Uniform(CGFloat(0)),
                "intensity": Uniform(CGFloat(0.5)),
                "grayscale": Uniform(false),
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

/// A post-processing pass that adds animated film grain.
///
/// ```js
/// const filmPass = new FilmPass();
/// composer.addPass( filmPass );
/// ```
///
/// ```swift
/// let filmPass = FilmPass()
/// composer.addPass(filmPass)
/// ```
@MainActor
public final class FilmPass: ShaderPass {
    /// Creates a film grain pass.
    ///
    /// - Parameters:
    ///   - intensity: The grain intensity in `[0, 1]`. Defaults to `0.5`.
    ///   - grayscale: Whether to convert the result to grayscale. Defaults to `false`.
    public init(intensity: CGFloat = 0.5, grayscale: Bool = false) {
        super.init(shader: .film)
        uniforms["intensity"]?.value = intensity
        uniforms["grayscale"]?.value = grayscale
    }

    /// Advances the shader time by the frame delta and renders the pass.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the chain.
    ///   - writeBuffer: The destination buffer when not rendering to the canvas.
    ///   - readBuffer: The buffer holding the previous pass result.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is currently active.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        if let uniform = uniforms["time"], let time = uniform.value as? CGFloat {
            uniform.value = time + deltaTime
        }
        super.render(
            renderer: renderer,
            writeBuffer: writeBuffer,
            readBuffer: readBuffer,
            deltaTime: deltaTime,
            maskActive: maskActive,
        )
    }
}

extension ShaderPass.Shader {
    /// The film grain shader definition with fresh uniform values.
    public static var film: ShaderPass.Shader {
        FilmShader().shader
    }
}
