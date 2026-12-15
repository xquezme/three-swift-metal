import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeTextures

/// Converts a height map into a tangent-space normal map.
///
/// ```js
/// const pass = new ShaderPass( NormalMapShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: .normalMap)
/// ```
@MainActor
public struct NormalMapShader: Sendable {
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
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        uniform float height;
        uniform vec2 resolution;
        uniform sampler2D heightMap;
        varying vec2 vUv;
        void main() {
            float val = texture2D(heightMap, vUv).x;
            float valU = texture2D(heightMap, vUv + vec2(1.0 / resolution.x, 0.0)).x;
            float valV = texture2D(heightMap, vUv + vec2(0.0, 1.0 / resolution.y)).x;
            gl_FragColor = vec4((0.5 * normalize(vec3(val - valU, val - valV, height)) + 0.5), 1.0);
        }
        """

    /// Creates the shader definition.
    public init(
        name: String = "NormalMapShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = NormalMapShader.defaultVertexShader,
        fragmentShader: String = NormalMapShader.defaultFragmentShader,
        defines: [String: String] = [:],
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "heightMap": Uniform(Texture()),
                "resolution": Uniform(Vector2(512, 512)),
                "scale": Uniform(Vector2(1, 1)),
                "height": Uniform(CGFloat(0.05)),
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
    /// The normalMap shader definition with fresh uniform values.
    public static var normalMap: ShaderPass.Shader {
        NormalMapShader().shader
    }
}
