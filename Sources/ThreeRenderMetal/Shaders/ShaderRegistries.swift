import Foundation
import ThreeMacros

/// Registry of shader chunks matching the Three.js `ShaderChunk` namespace.
///
/// ThreeSwift stores Metal Shading Language chunks rather than GLSL source. Chunk names
/// mirror the Three.js keys used by built-in shader templates.
///
/// ```js
/// const chunk = THREE.ShaderChunk.common;
/// ```
///
/// ```swift
/// let chunk = ShaderChunk["common"]
/// ```
public enum ShaderChunk: Sendable {
    /// All registered MSL chunks.
    public static let chunks: [String: String] = ShaderChunks.chunks

    /// Reads a named shader chunk.
    public static subscript(name: String) -> String? {
        chunks[name]
    }
}

/// Built-in shader definitions matching the Three.js `ShaderLib` namespace.
///
/// Each entry stores Metal Shading Language vertex and fragment templates instead of GLSL.
///
/// ```js
/// const shader = THREE.ShaderLib.basic;
/// ```
///
/// ```swift
/// let shader = ShaderLib.basic
/// ```
public enum ShaderLib: Sendable {
    /// A built-in vertex and fragment shader pair.
    @ThreeMemberwiseInit
    public struct Entry: Sendable, Equatable {
        /// The vertex shader source template.
        public let vertexShader: String
        /// The fragment shader source template.
        public let fragmentShader: String
        /// The vertex function name emitted by the template.
        public let vertexFunction: String
        /// The fragment function name emitted by the template.
        public let fragmentFunction: String
    }

    private static func entry(_ shader: BuiltinShader) -> Entry {
        Entry(
            vertexShader: shader.vertex,
            fragmentShader: shader.fragment,
            vertexFunction: shader.vertexFunction,
            fragmentFunction: shader.fragmentFunction,
        )
    }

    public static let basic = entry(MeshBasicShader.shader)
    public static let lambert = entry(MeshLambertShader.shader)
    public static let phong = entry(MeshPhongShader.shader)
    public static let standard = entry(MeshStandardShader.shader)
    public static let physical = entry(MeshStandardShader.shader)
    public static let toon = entry(MeshToonShader.shader)
    public static let matcap = entry(MeshMatcapShader.shader)
    public static let depth = entry(MeshDepthShader.shader)
    public static let distance = entry(MeshDistanceShader.shader)
    public static let normal = entry(MeshNormalShader.shader)
    public static let shadow = entry(ShadowShader.shader)
    public static let linedashed = entry(LineDashedShader.shader)
    public static let points = entry(PointsShader.shader)
    public static let sprite = entry(SpriteShader.shader)

    /// All built-in shader definitions keyed by Three.js name.
    public static let entries: [String: Entry] = [
        "basic": basic,
        "lambert": lambert,
        "phong": phong,
        "standard": standard,
        "physical": physical,
        "toon": toon,
        "matcap": matcap,
        "depth": depth,
        "distance": distance,
        "normal": normal,
        "shadow": shadow,
        "linedashed": linedashed,
        "points": points,
        "sprite": sprite,
    ]
}
