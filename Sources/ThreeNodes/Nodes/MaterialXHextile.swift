import CoreGraphics
import Foundation

private let HEXTILE_SQRT3_2 = CGFloat(sqrt(3.0)) * 2
private let HEXTILE_EPSILON: CGFloat = 1e-6
private let HEXTILE_PI_OVER_180 = CGFloat.pi / 180

@MainActor
private func hextileToRadians(_ degrees: Node) -> Node {
    degrees.mul(HEXTILE_PI_OVER_180)
}

@MainActor
private func hextileHash(_ point: Node) -> Node {
    let x = point.x
    let y = point.y
    let p3Base = vec3(x, y, x)
    let p3Scaled = p3Base.mul(vec3(0.1031, 0.103, 0.0973))
    let p3Fract = fract(p3Scaled)
    let p3YZX = vec3(p3Fract.y, p3Fract.z, p3Fract.x)
    let p3Offset = p3YZX.add(33.33)
    let p3 = p3Fract.add(p3Fract.dot(p3Offset))
    let lhs = vec2(p3.x, p3.x).add(vec2(p3.y, p3.z))
    let rhs = vec2(p3.z, p3.y)
    return fract(lhs.mul(rhs))
}

@MainActor
private func hextileSchlickGain(_ x: Node, _ r: Node) -> Node {
    let rr = clamp(r, 0.001, 0.999)
    let a = float(1).div(rr).sub(2).mul(float(1).sub(x.mul(2)))
    let low = x.div(a.add(1))
    let high = a.sub(x).div(a.sub(1))
    return mix(low, high, step(0.5, x))
}

@MainActor
private func hextileNormalizeBlendWeights(_ weights: Node) -> Node {
    let wx = weights.x
    let wy = weights.y
    let wz = weights.z
    let sum = wx.add(wy).add(wz)
    return weights.div(sum)
}

@MainActor
private func hextileRotate2d(_ point: Node, sine: Node, cosine: Node) -> Node {
    vec2(
        cosine.mul(point.x).sub(sine.mul(point.y)),
        sine.mul(point.x).add(cosine.mul(point.y)),
    )
}

@MainActor
private func hextileTileCenter(_ tileId: Node) -> Node {
    let scaled = tileId.div(HEXTILE_SQRT3_2)
    let sx = scaled.x
    let sy = scaled.y
    return vec2(sx.add(sy.mul(0.5)), sy.mul(0.8660254))
}

/// Computes MaterialX hextile blend weights from luminance and tile weights.
///
/// ```js
/// const weights = mxHextileComputeBlendWeights( luminanceWeights, tileWeights, falloff );
/// ```
///
/// ```swift
/// let weights = mxHextileComputeBlendWeights(luminanceWeights: l, tileWeights: t, falloff: f)
/// ```
@MainActor
public func mxHextileComputeBlendWeights(
    luminanceWeights: Node,
    tileWeights: Node,
    falloff: Node,
) -> Node {
    let weighted = luminanceWeights.mul(pow(tileWeights, vec3(7, 7, 7)))
    let normalized = hextileNormalizeBlendWeights(weighted)
    let gained = vec3(
        hextileSchlickGain(normalized.x, falloff),
        hextileSchlickGain(normalized.y, falloff),
        hextileSchlickGain(normalized.z, falloff),
    )
    let gainedNormalized = hextileNormalizeBlendWeights(gained)
    let applyFalloff = step(HEXTILE_EPSILON, abs(falloff.sub(0.5)))
    return mix(normalized, gainedNormalized, applyFalloff)
}

/// Computes three rotated/scaled hextile samples, derivatives, and blend weights.
///
/// ```js
/// const sample = mxHextileCoord( coord, rotation, rotationRange, scale, scaleRange, offset, offsetRange );
/// ```
///
/// ```swift
/// let sample = mxHextileCoord(coord: c, rotation: r, rotationRange: rr, scale: s, scaleRange: sr, offset: o, offsetRange: or)
/// ```
@MainActor
public func mxHextileCoord(
    coord: Node,
    rotation: Node,
    rotationRange: Node,
    scale: Node,
    scaleRange: Node,
    offset: Node,
    offsetRange: Node,
) -> (coords: [Node], ddx: [Node], ddy: [Node], weights: Node) {
    let st = coord.mul(HEXTILE_SQRT3_2)
    let stSkewed = vec2(st.x.add(st.y.mul(-0.57735027)), st.y.mul(1.15470054))
    let stFrac = fract(stSkewed)
    let tx = stFrac.x
    let ty = stFrac.y
    let tz = float(1).sub(tx).sub(ty)
    let s = step(0, float(0).sub(tz))
    let s2 = s.mul(2).sub(1)
    let w1 = float(0).sub(tz).mul(s2)
    let w2 = s.sub(ty.mul(s2))
    let w3 = s.sub(tx.mul(s2))
    let baseId = floor(stSkewed)
    let oneMinusS = float(1).sub(s)
    let id1 = baseId.add(vec2(s, s))
    let id2 = baseId.add(vec2(s, oneMinusS))
    let id3 = baseId.add(vec2(oneMinusS, s))
    let ctr1 = hextileTileCenter(id1)
    let ctr2 = hextileTileCenter(id2)
    let ctr3 = hextileTileCenter(id3)
    let seedOffset = vec2(0.12345, 0.12345)
    let rand1 = hextileHash(id1.add(seedOffset))
    let rand2 = hextileHash(id2.add(seedOffset))
    let rand3 = hextileHash(id3.add(seedOffset))
    let rr = vec2(hextileToRadians(rotationRange.x), hextileToRadians(rotationRange.y))
    let rrMin = rr.x
    let rrMax = rr.y
    let randX = vec3(rand1.x, rand2.x, rand3.x)
    let rotations = mix(vec3(rrMin, rrMin, rrMin), vec3(rrMax, rrMax, rrMax), randX.mul(rotation))
    let randY = vec3(rand1.y, rand2.y, rand3.y)
    let scaleMin = scaleRange.x
    let scaleMax = scaleRange.y
    let randomScale = mix(vec3(scaleMin, scaleMin, scaleMin), vec3(scaleMax, scaleMax, scaleMax), randY)
    let scales = mix(vec3(1, 1, 1), randomScale, s)
    let offsetMin = offsetRange.x
    let offsetMax = offsetRange.y
    let offset1 = mix(vec2(offsetMin, offsetMin), vec2(offsetMax, offsetMax), rand1.mul(offset))
    let offset2 = mix(vec2(offsetMin, offsetMin), vec2(offsetMax, offsetMax), rand2.mul(offset))
    let offset3 = mix(vec2(offsetMin, offsetMin), vec2(offsetMax, offsetMax), rand3.mul(offset))

    func sampleCoord(_ center: Node, _ randomOffset: Node, _ rotationValue: Node, _ sampleScale: Node) -> Node {
        let delta = coord.sub(center)
        let rotated = hextileRotate2d(delta, sine: sin(rotationValue), cosine: cos(rotationValue))
        let safeScale = max(sampleScale, HEXTILE_EPSILON)
        return rotated.div(vec2(safeScale, safeScale)).add(center).add(randomOffset)
    }
    func sampleDerivative(_ derivative: Node, _ rotationValue: Node, _ sampleScale: Node) -> Node {
        let rotated = hextileRotate2d(derivative, sine: sin(rotationValue), cosine: cos(rotationValue))
        let safeScale = max(sampleScale, HEXTILE_EPSILON)
        return rotated.div(vec2(safeScale, safeScale))
    }

    let ddx = dFdx(coord)
    let ddy = dFdy(coord)
    let coords = [
        sampleCoord(ctr1, offset1, rotations.x, scales.x),
        sampleCoord(ctr2, offset2, rotations.y, scales.y),
        sampleCoord(ctr3, offset3, rotations.z, scales.z),
    ]
    let ddxOut = [
        sampleDerivative(ddx, rotations.x, scales.x),
        sampleDerivative(ddx, rotations.y, scales.y),
        sampleDerivative(ddx, rotations.z, scales.z),
    ]
    let ddyOut = [
        sampleDerivative(ddy, rotations.x, scales.x),
        sampleDerivative(ddy, rotations.y, scales.y),
        sampleDerivative(ddy, rotations.z, scales.z),
    ]
    return (coords, ddxOut, ddyOut, vec3(w1, w2, w3))
}
