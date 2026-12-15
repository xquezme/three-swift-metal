import CoreGraphics
import simd

/// Swift mirror of the `ThreePointsUniforms` MSL struct, ordered to match its buffer layout.
struct ThreePointsUniforms: Sendable {
    var modelViewMatrix: simd_double4x4
    var projectionMatrix: simd_double4x4
    var mapTransform: simd_double3x3
    var color: SIMD4<Double>
    var fogColor: SIMD3<Double>
    var opacity: CGFloat
    var alphaTest: CGFloat
    var size: CGFloat
    var scale: CGFloat
    var fogNear: CGFloat
    var fogFar: CGFloat
    var fogDensity: CGFloat
    var toneMappingExposure: CGFloat
}
