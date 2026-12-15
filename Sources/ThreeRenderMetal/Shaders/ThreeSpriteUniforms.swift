import CoreGraphics
import simd

/// Swift mirror of the `ThreeSpriteUniforms` MSL struct, ordered to match its buffer layout.
struct ThreeSpriteUniforms: Sendable {
    var modelViewMatrix: simd_double4x4
    var modelMatrix: simd_double4x4
    var projectionMatrix: simd_double4x4
    var mapTransform: simd_double3x3
    var color: SIMD4<Double>
    var fogColor: SIMD3<Double>
    var center: SIMD2<Double>
    var rotation: CGFloat
    var opacity: CGFloat
    var alphaTest: CGFloat
    var fogNear: CGFloat
    var fogFar: CGFloat
    var fogDensity: CGFloat
    var toneMappingExposure: CGFloat
}
