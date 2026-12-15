import CoreGraphics
import Foundation

/// A basic linear interpolant.
///
/// ```js
/// const interpolant = new THREE.LinearInterpolant( [ 0, 1 ], [ 0, 0, 1, 1 ], 2 );
/// const result = interpolant.evaluate( 0.5 );
/// ```
///
/// ```swift
/// var interpolant = LinearInterpolant([0, 1], [0, 0, 1, 1], 2)
/// let result = interpolant.evaluate(0.5)
/// ```
public struct LinearInterpolant: Interpolant, Sendable {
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
        let offset1 = i1 * stride
        let offset0 = offset1 - stride

        let weight1 = (t - t0) / (t1 - t0)
        let weight0 = 1 - weight1

        resultBuffer.ensureSize(stride)
        let values = sampleValues
        for i in 0..<stride {
            resultBuffer[i] = values[offset0 + i] * weight0 + values[offset1 + i] * weight1
        }
        return resultBuffer
    }
}
