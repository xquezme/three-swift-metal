import CoreGraphics
import Foundation

/// An interpolant that evaluates to the sample value preceding the parameter.
///
/// ```js
/// const interpolant = new THREE.DiscreteInterpolant( [ 0, 1, 2 ], [ 1, 11, 2, 22, 3, 33 ], 2 );
/// const result = interpolant.evaluate( 1.5 );
/// ```
///
/// ```swift
/// var interpolant = DiscreteInterpolant([0, 1, 2], [1, 11, 2, 22, 3, 33], 2)
/// let result = interpolant.evaluate(1.5)
/// ```
public struct DiscreteInterpolant: Interpolant, Sendable {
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
        copySampleValue_(i1 - 1)
    }
}
