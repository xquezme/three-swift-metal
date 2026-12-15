import CoreGraphics
import ThreeCore
import ThreeTextures

/// Depth-pass shader used by the bokeh depth of field effect.
///
/// ```js
/// const depthMaterial = new ShaderMaterial( BokehDepthShader );
/// ```
///
/// ```swift
/// let depthMaterial = ShaderMaterial(parameters: .init(vertexShader: BokehDepthShader().vertexShader, fragmentShader: BokehDepthShader().fragmentShader, uniforms: BokehDepthShader().uniforms))
/// ```
@MainActor
public struct BokehDepthShader: Sendable {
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
        varying float vViewZDepth;
        void main() {
            #include <begin_vertex>
            #include <project_vertex>
            vViewZDepth = - mvPosition.z;
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = """
        uniform float mNear;
        uniform float mFar;
        varying float vViewZDepth;
        void main() {
            float color = 1.0 - smoothstep( mNear, mFar, vViewZDepth );
            gl_FragColor = vec4( vec3( color ), 1.0 );
        }
        """

    /// Creates the bokeh depth shader definition.
    public init(
        name: String = "BokehDepthShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = BokehDepthShader.defaultVertexShader,
        fragmentShader: String = BokehDepthShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "mNear": Uniform(CGFloat(1)),
                "mFar": Uniform(CGFloat(1000)),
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
    /// The bokeh depth shader definition with fresh uniform values.
    public static var bokehDepth: ShaderPass.Shader {
        BokehDepthShader().shader
    }
}
