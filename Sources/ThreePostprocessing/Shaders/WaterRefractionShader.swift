import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Simulates water refraction with animated distortion and overlay blending.
///
/// ```js
/// const pass = new ShaderPass( WaterRefractionShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .waterRefraction)
/// ```
@MainActor
public struct WaterRefractionShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default vertex shader source.
    public static let defaultVertexShader = """
        uniform mat4 textureMatrix;
        varying vec2 vUv;
        varying vec4 vUvRefraction;
        void main() {
            vUv = uv;
            vUvRefraction = textureMatrix * vec4(position, 1.0);
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        uniform vec3 color;
        uniform float time;
        uniform sampler2D tDiffuse;
        uniform sampler2D tDudv;
        varying vec2 vUv;
        varying vec4 vUvRefraction;
        float blendOverlay(float base, float blend) {
            return(base < 0.5 ? (2.0 * base * blend) : (1.0 - 2.0 * (1.0 - base) * (1.0 - blend)));
        }
        vec3 blendOverlay(vec3 base, vec3 blend) {
            return vec3(blendOverlay(base.r, blend.r), blendOverlay(base.g, blend.g), blendOverlay(base.b, blend.b));
        }
        void main() {
            float waveStrength = 0.5;
            float waveSpeed = 0.03;
            vec2 distortedUv = texture2D(tDudv, vec2(vUv.x + time * waveSpeed, vUv.y)).rg * waveStrength;
            distortedUv = vUv.xy + vec2(distortedUv.x, distortedUv.y + time * waveSpeed);
            vec2 distortion = (texture2D(tDudv, distortedUv).rg * 2.0 - 1.0) * waveStrength;
            vec4 uv = vec4(vUvRefraction);
            uv.xy += distortion;
            vec4 base = texture2DProj(tDiffuse, uv);
            gl_FragColor = vec4(blendOverlay(base.rgb, color), 1.0);
            #include <tonemapping_fragment>
            #include <colorspace_fragment>
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "WaterRefractionShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = WaterRefractionShader.defaultVertexShader,
        fragmentShader: String = WaterRefractionShader.defaultFragmentShader,
        defines: [String: String] = [:],
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "color": Uniform(Color(0x000000)),
                "time": Uniform(CGFloat(0)),
                "tDiffuse": Uniform(Texture()),
                "tDudv": Uniform(Texture()),
                "textureMatrix": Uniform(Matrix4()),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
        self.defines = defines
    }

    /// Preprocessor definitions passed to the shader material.
    public var defines: [String: String]

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            defines: defines,
        )
    }
}

extension ShaderPass.Shader {
    /// The waterRefraction shader definition with fresh uniform values.
    public static var waterRefraction: ShaderPass.Shader {
        WaterRefractionShader().shader
    }
}
