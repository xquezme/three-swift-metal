import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// The dot screen shader definition for ``ShaderPass``.
///
/// Produces a rotated halftone-like dot pattern modulated by the source luminance.
///
/// ```js
/// const dotScreenPass = new ShaderPass( DotScreenShader );
/// ```
///
/// ```swift
/// let dotScreenPass = ShaderPass(shader: .dotScreen)
/// ```
@MainActor
public struct DotScreenShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse`, `tSize`, `center`, `angle`, and `scale`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that draws the dot pattern.
    public static let defaultFragmentShader = """
        uniform vec2 center;
        uniform float angle;
        uniform float scale;
        uniform vec2 tSize;
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            float s = sin(angle);
            float c = cos(angle);
            vec2 tex = vUv * tSize - center;
            vec2 point = vec2(c * tex.x - s * tex.y, s * tex.x + c * tex.y) * scale;
            float pattern = (sin(point.x) * sin(point.y)) * 4.0;
            vec4 color = texture2D(tDiffuse, vUv);
            float average = (color.r + color.g + color.b) / 3.0;
            float value = average * 10.0 - 5.0 + pattern;
            gl_FragColor = vec4(value, value, value, color.a);
        }
        """

    /// Creates the dot screen shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"DotScreenShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "DotScreenShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = CopyShader.defaultVertexShader,
        fragmentShader: String = DotScreenShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "tSize": Uniform(Vector2(256, 256)),
                "center": Uniform(Vector2(0.5, 0.5)),
                "angle": Uniform(CGFloat(1.57)),
                "scale": Uniform(CGFloat(1)),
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

/// A post-processing pass that applies a dot screen effect.
///
/// ```js
/// composer.addPass( new DotScreenPass( new THREE.Vector2( 0, 0 ), 0.5, 0.8 ) );
/// ```
///
/// ```swift
/// composer.addPass(DotScreenPass(center: Vector2(0, 0), angle: 0.5, scale: 0.8))
/// ```
@MainActor
public final class DotScreenPass: ShaderPass {
    /// Creates a dot screen pass.
    ///
    /// - Parameters:
    ///   - center: The pattern center. Defaults to `(0.5, 0.5)`.
    ///   - angle: The rotation in radians. Defaults to `1.57`.
    ///   - scale: The pattern scale. Defaults to `1`.
    public init(
        center: Vector2 = Vector2(0.5, 0.5),
        angle: CGFloat = 1.57,
        scale: CGFloat = 1,
    ) {
        super.init(shader: .dotScreen)
        if let uniform = uniforms["center"] {
            uniform.value = center.clone()
        }
        uniforms["angle"]?.value = angle
        uniforms["scale"]?.value = scale
    }

    /// Updates `tSize` from the read buffer and renders the pass.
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
        if let uniform = uniforms["tSize"], var size = uniform.value as? Vector2 {
            size.set(CGFloat(readBuffer.width), CGFloat(readBuffer.height))
            uniform.value = size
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
    /// The dot screen shader definition with fresh uniform values.
    public static var dotScreen: ShaderPass.Shader {
        DotScreenShader().shader
    }
}
