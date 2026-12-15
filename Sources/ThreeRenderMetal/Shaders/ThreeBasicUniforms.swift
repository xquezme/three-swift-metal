import CoreGraphics
import simd

/// Swift mirror of the `ThreeBasicUniforms` MSL struct, ordered to match its buffer layout.
struct ThreeBasicUniforms: Sendable {
    var modelMatrix: simd_double4x4
    var modelViewMatrix: simd_double4x4
    var projectionMatrix: simd_double4x4
    var normalMatrix: simd_double3x3
    var mapTransform: simd_double3x3
    var color: SIMD4<Double>
    var fogColor: SIMD3<Double>
    var cameraPosition: SIMD3<Double>
    var opacity: CGFloat
    var alphaTest: CGFloat
    var fogNear: CGFloat
    var fogFar: CGFloat
    var fogDensity: CGFloat
    var toneMappingExposure: CGFloat
}
