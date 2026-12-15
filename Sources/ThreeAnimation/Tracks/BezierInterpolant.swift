import CoreGraphics
import Foundation
import ThreeMath

/// A cubic Bezier interpolant driven by explicit in/out tangent control points.
///
/// Tangent arrays store `[time, value]` pairs per keyframe and component.
///
/// ```js
/// const interpolant = new THREE.BezierInterpolant( [ 0, 1 ], [ 0, 1 ], 1 );
/// ```
///
/// ```swift
/// var interpolant = BezierInterpolant([0, 1], [0, 1], 1)
/// ```
public struct BezierInterpolant: Interpolant, Sendable {
    public var parameterPositions: [CGFloat]
    public var _cachedIndex: Int
    public var resultBuffer: [CGFloat]
    public var sampleValues: [CGFloat]
    public var valueSize: Int
    public var settings: InterpolantSettings?

    /// The incoming tangent control points.
    public var inTangents: [CGFloat]?

    /// The outgoing tangent control points.
    public var outTangents: [CGFloat]?

    public init(
        _ parameterPositions: [CGFloat],
        _ sampleValues: [CGFloat],
        _ sampleSize: Int,
        _ resultBuffer: [CGFloat]? = nil,
        inTangents: [CGFloat]? = nil,
        outTangents: [CGFloat]? = nil,
    ) {
        self.parameterPositions = parameterPositions
        self._cachedIndex = 0
        self.resultBuffer = resultBuffer ?? Array(repeating: 0, count: sampleSize)
        self.sampleValues = sampleValues
        self.valueSize = sampleSize
        self.settings = nil
        self.inTangents = inTangents
        self.outTangents = outTangents
    }

    public mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat] {
        let values = sampleValues
        let stride = valueSize
        let offset1 = i1 * stride
        let offset0 = offset1 - stride

        resultBuffer.ensureSize(stride)

        guard let inTangents, let outTangents else {
            let weight1 = (t - t0) / (t1 - t0)
            let weight0 = 1 - weight1
            for i in 0..<stride {
                resultBuffer[i] = values[offset0 + i] * weight0 + values[offset1 + i] * weight1
            }
            return resultBuffer
        }

        let tangentStride = stride * 2
        let i0 = i1 - 1

        for i in 0..<stride {
            let v0 = values[offset0 + i]
            let v1 = values[offset1 + i]

            let outOffset = i0 * tangentStride + i * 2
            let c0x = outTangents[outOffset]
            let c0y = outTangents[outOffset + 1]

            let inOffset = i1 * tangentStride + i * 2
            let c1x = inTangents[inOffset]
            let c1y = inTangents[inOffset + 1]

            let s = solveBezierParameter(t, t0, c0x, c1x, t1)
            resultBuffer[i] = cubicBezier(s, v0, c0y, c1y, v1)
        }

        return resultBuffer
    }
}

private func cubicBezier(_ s: CGFloat, _ p0: CGFloat, _ p1: CGFloat, _ p2: CGFloat, _ p3: CGFloat) -> CGFloat {
    let k = 1 - s
    return k * k * k * p0 + 3 * k * k * s * p1 + 3 * k * s * s * p2 + s * s * s * p3
}

private func cubicBezierSlope(_ s: CGFloat, _ p0: CGFloat, _ p1: CGFloat, _ p2: CGFloat, _ p3: CGFloat) -> CGFloat {
    let k = 1 - s
    return 3 * k * k * (p1 - p0) + 6 * k * s * (p2 - p1) + 3 * s * s * (p3 - p2)
}

private func solveBezierParameter(_ x: CGFloat, _ x0: CGFloat, _ x1: CGFloat, _ x2: CGFloat, _ x3: CGFloat) -> CGFloat {
    var s = (x - x0) / (x3 - x0)
    if !s.isFinite {
        s = 0
    }
    for _ in 0..<8 {
        let error = cubicBezier(s, x0, x1, x2, x3) - x
        if abs(error) < 1e-10 { break }
        let slope = cubicBezierSlope(s, x0, x1, x2, x3)
        if abs(slope) < 1e-10 { break }
        s = max(0, min(1, s - error / slope))
    }
    return s
}
