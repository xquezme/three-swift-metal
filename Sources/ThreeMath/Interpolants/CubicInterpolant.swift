import CoreGraphics
import Foundation

/// A cubic spline interpolant with linear-slope Hermite tangents.
///
/// ```js
/// const interpolant = new THREE.CubicInterpolant( [ 0, 1, 2 ], [ 0, 1, 2 ], 1 );
/// const result = interpolant.evaluate( 0.5 );
/// ```
///
/// ```swift
/// var interpolant = CubicInterpolant([0, 1, 2], [0, 1, 2], 1)
/// let result = interpolant.evaluate(0.5)
/// ```
public struct CubicInterpolant: Interpolant, Sendable {
    public var parameterPositions: [CGFloat]
    public var _cachedIndex: Int
    public var resultBuffer: [CGFloat]
    public var sampleValues: [CGFloat]
    public var valueSize: Int
    public var settings: InterpolantSettings?

    private var weightPrev: CGFloat
    private var offsetPrev: Int
    private var weightNext: CGFloat
    private var offsetNext: Int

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
        self.weightPrev = 0
        self.offsetPrev = 0
        self.weightNext = 0
        self.offsetNext = 0
    }

    public mutating func intervalChanged_(_ i1: Int, _ t0: CGFloat, _ t1: CGFloat) {
        let pp = parameterPositions

        func ppAt(_ index: Int) -> CGFloat? {
            index >= 0 && index < pp.count ? pp[index] : nil
        }

        var iPrev = i1 - 2
        var iNext = i1 + 1
        var tPrev = ppAt(iPrev)
        var tNext = ppAt(iNext)

        if tPrev == nil {
            switch getSettings_().endingStart {
            case .zeroSlope:
                iPrev = i1
                tPrev = 2 * t0 - t1
            case .wrapAround:
                iPrev = pp.count - 2
                tPrev = t0 + pp[iPrev] - pp[iPrev + 1]
            case .zeroCurvature:
                iPrev = i1
                tPrev = t1
            }
        }

        if tNext == nil {
            switch getSettings_().endingEnd {
            case .zeroSlope:
                iNext = i1
                tNext = 2 * t1 - t0
            case .wrapAround:
                iNext = 1
                tNext = t1 + pp[1] - pp[0]
            case .zeroCurvature:
                iNext = i1 - 1
                tNext = t0
            }
        }

        let halfDt = (t1 - t0) * 0.5
        let stride = valueSize

        weightPrev = halfDt / (t0 - tPrev!)
        weightNext = halfDt / (tNext! - t1)
        offsetPrev = iPrev * stride
        offsetNext = iNext * stride
    }

    public mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat] {
        let stride = valueSize
        let values = sampleValues
        let o1 = i1 * stride
        let o0 = o1 - stride
        let oP = offsetPrev
        let oN = offsetNext
        let wP = weightPrev
        let wN = weightNext

        let p = (t - t0) / (t1 - t0)
        let pp = p * p
        let ppp = pp * p

        let sP = -wP * ppp + 2 * wP * pp - wP * p
        let s0 = (1 + wP) * ppp + (-1.5 - 2 * wP) * pp + (-0.5 + wP) * p + 1
        let s1 = (-1 - wN) * ppp + (1.5 + wN) * pp + 0.5 * p
        let sN = wN * ppp - wN * pp

        resultBuffer.ensureSize(stride)
        for i in 0..<stride {
            resultBuffer[i] =
                sP * values[oP + i] + s0 * values[o0 + i] + s1 * values[o1 + i] + sN * values[oN + i]
        }
        return resultBuffer
    }
}
