import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Shader material that discards LDraw conditional line segments whose
/// control points lie on opposite sides of the segment.
///
/// ```js
/// const material = new LDrawConditionalLineMaterial();
/// ```
///
/// ```swift
/// let material = LDrawConditionalLineMaterial()
/// ```
@MainActor
open class LDrawConditionalLineMaterial: ShaderMaterial {
    /// Whether this object is an LDraw conditional line material.
    public let isLDrawConditionalLineMaterial: Bool = true

    /// The line color.
    public var color: Color {
        get { uniforms["diffuse"]?.value as? Color ?? Color() }
        set { uniforms["diffuse"] = Uniform(newValue) }
    }

    public required init() {
        super.init()
        type = "LDrawConditionalLineMaterial"
        uniforms["diffuse"] = Uniform(Color())
        uniforms["opacity"] = Uniform(CGFloat(1))
        vertexShader = LDrawConditionalLineMaterial.vertexShaderSource
        fragmentShader = LDrawConditionalLineMaterial.fragmentShaderSource
    }

    /// Creates a material with optional color and opacity values.
    public convenience init(color: Color, opacity: CGFloat = 1) {
        self.init()
        self.color = color
        self.opacity = opacity
    }

    public override var opacity: CGFloat {
        get { uniforms["opacity"]?.value as? CGFloat ?? 1 }
        set {
            uniforms["opacity"] = Uniform(newValue)
            super.opacity = newValue
        }
    }

    private static let vertexShaderSource = """
        attribute vec3 control0;
        attribute vec3 control1;
        attribute vec3 direction;
        varying float discardFlag;
        void main() {
            vec4 mvPosition = modelViewMatrix * vec4( position, 1.0 );
            gl_Position = projectionMatrix * mvPosition;
            vec4 c0 = projectionMatrix * modelViewMatrix * vec4( control0, 1.0 );
            vec4 c1 = projectionMatrix * modelViewMatrix * vec4( control1, 1.0 );
            vec4 p0 = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
            vec4 p1 = projectionMatrix * modelViewMatrix * vec4( position + direction, 1.0 );
            c0.xy /= c0.w;
            c1.xy /= c1.w;
            p0.xy /= p0.w;
            p1.xy /= p1.w;
            vec2 dir = p1.xy - p0.xy;
            vec2 norm = vec2( - dir.y, dir.x );
            vec2 c0dir = c0.xy - p1.xy;
            vec2 c1dir = c1.xy - p1.xy;
            float d0 = dot( normalize( norm ), normalize( c0dir ) );
            float d1 = dot( normalize( norm ), normalize( c1dir ) );
            discardFlag = float( sign( d0 ) != sign( d1 ) );
        }
        """

    private static let fragmentShaderSource = """
        uniform vec3 diffuse;
        uniform float opacity;
        varying float discardFlag;
        void main() {
            if ( discardFlag > 0.5 ) discard;
            gl_FragColor = vec4( diffuse, opacity );
        }
        """
}
