import CoreGraphics
import Foundation

/// A spherical linear quaternion interpolant.
///
/// ```js
/// const interpolant = new THREE.QuaternionLinearInterpolant(
///   [ 0, 1 ],
///   [ 0, 0, 0, 1, 0, 0, 1, 0 ],
///   4
/// );
/// const result = interpolant.evaluate( 0.5 );
/// ```
///
/// ```swift
/// var interpolant = QuaternionLinearInterpolant([0, 1], [0, 0, 0, 1, 0, 0, 1, 0], 4)
/// let result = interpolant.evaluate(0.5)
/// ```
public struct QuaternionLinearInterpolant: Interpolant, Sendable {
    public var parameterPositions: [CGFloat]
    public var _cachedIndex: Int
    public var resultBuffer: [CGFloat]
    public var sampleValues: [CGFloat]
    public var valueSize: Int
    public var settings: InterpolantSettings?

    public init(
        _ parameterPositions: [CGFloat],
        _ sampleValues: [CGFloat],
        _ sampleSize: Int,
        _ resultBuffer: [CGFloat]? = nil,
    ) {
        self.parameterPositions = parameterPositions
        self._cachedIndex = 0
        self.resultBuffer = resultBuffer ?? Array(repeating: 0, count: sampleSize)
        self.sampleValues = sampleValues
        self.valueSize = sampleSize
        self.settings = nil
    }

    public mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat] {
        let stride = valueSize
        let values = sampleValues
        let alpha = (t - t0) / (t1 - t0)

        resultBuffer.ensureSize(stride)
        var offset = i1 * stride
        let end = offset + stride
        while offset != end {
            Quaternion.slerpFlat(&resultBuffer, 0, values, offset - stride, values, offset, alpha)
            offset += 4
        }
        return resultBuffer
    }
}
