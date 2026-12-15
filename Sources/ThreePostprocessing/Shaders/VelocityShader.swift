import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// Mesh velocity shader for motion vectors.
///
/// ```js
/// const material = new THREE.ShaderMaterial( VelocityShader );
/// ```
///
/// ```swift
/// let material = ShaderMaterial(shader: .velocityShader)
/// ```
@MainActor
public struct VelocityShader: Sendable {
    public var name: String
    public var uniforms: [String: Uniform]
    public var vertexShader: String
    public var fragmentShader: String
    public var defines: [String: String]

    public init(
        name: String = "VelocityShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = VelocityShader.defaultVertexShader,
        fragmentShader: String = VelocityShader.defaultFragmentShader,
        defines: [String: String] = [:],
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "modelMatrixPrev": Uniform(Matrix4()),
                "currentProjectionViewMatrix": Uniform(Matrix4()),
                "previousProjectionViewMatrix": Uniform(Matrix4()),
                "opacity": Uniform(CGFloat(1)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
        self.defines = defines
    }

    public static let defaultVertexShader = """
        uniform mat4 previousProjectionViewMatrix;
        uniform mat4 currentProjectionViewMatrix;
        uniform mat4 modelMatrixPrev;
        varying vec4 clipPositionCurrent;
        varying vec4 clipPositionPrevious;
        void main() {
            vec4 mvPosition = modelViewMatrix * vec4(position, 1.0);
            clipPositionCurrent = currentProjectionViewMatrix * modelMatrix * vec4(position, 1.0);
            clipPositionPrevious = previousProjectionViewMatrix * modelMatrixPrev * vec4(position, 1.0);
            gl_Position = projectionMatrix * mvPosition;
        }
        """

    public static let defaultFragmentShader = """
        uniform float opacity;
        varying vec4 clipPositionCurrent;
        varying vec4 clipPositionPrevious;
        vec2 packVelocity(float value) {
            float scaled = clamp(value, 0.0, 1.0) * 255.0;
            return vec2(floor(scaled) / 255.0, fract(scaled));
        }
        void main() {
            vec2 currentNdc = clipPositionCurrent.xy / clipPositionCurrent.w;
            vec2 previousNdc = clipPositionPrevious.xy / clipPositionPrevious.w;
            vec2 velocity = (currentNdc - previousNdc) * 0.5;
            velocity = velocity * 0.5 + 0.5;
            vec2 x = packVelocity(velocity.x);
            vec2 y = packVelocity(velocity.y);
            gl_FragColor = vec4(x.x, x.y, y.x, y.y) * opacity;
        }
        """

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
    /// The mesh velocity shader definition with fresh uniform values.
    @MainActor
    public static var velocityShader: ShaderPass.Shader {
        VelocityShader().shader
    }
}
