import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath

/// Shader chunks and material factory for cascaded shadow maps.
///
/// ```js
/// material.defines = CSMShader.shader;
/// ```
///
/// ```swift
/// material.defines = CSMShader.shader
/// ```
@MainActor
public enum CSMShader {
    /// Shader chunk that adds cascade uniforms to the lights parser.
    public static let lightsFragment: String = """
        #if defined( USE_CSM ) && defined( CSM_CASCADES )
        uniform vec2 CSM_cascades[CSM_CASCADES];
        uniform float cameraNear;
        uniform float shadowFar;
        #endif
        """

    /// Shader define names used by CSM materials.
    public static let shader: [String: String] = [
        "USE_CSM": "1",
        "CSM_CASCADES": "3",
    ]

    /// Creates a native shader material configured for cascade shadows.
    public static func lightMaterial(_ defines: [String: String] = [:]) -> ShaderMaterial {
        let material = ShaderMaterial()
        material.name = "CSMShader.lightMaterial"
        var merged = shader
        for (key, value) in defines { merged[key] = value }
        material.defines = merged
        material.vertexShader = """
            void main() {
                gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
            }
            """
        material.fragmentShader = """
            uniform vec3 diffuse;
            void main() {
                gl_FragColor = vec4( diffuse, 1.0 );
            }
            """
        material.uniforms["diffuse"] = Uniform(Color(0xffffff))
        return material
    }
}
