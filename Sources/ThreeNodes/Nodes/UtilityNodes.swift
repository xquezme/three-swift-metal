import CoreGraphics
import Foundation

/// Projects a world position onto a ground-clipped sphere for environment cube sampling.
@MainActor
public let getGroundProjectedNormal: FunctionNode = Fn(
    "getGroundProjectedNormal",
    inputs: [("radiusNode", "float"), ("heightNode", "float")],
    returnType: "vec3",
) { inputs, _ in
    let radius = inputs[0]
    let height = inputs[1]
    let p = positionWorld().sub(cameraPosition()).normalize()
    let camPos = cameraPosition().sub(vec3(float(0), height, float(0)))
    let b = camPos.dot(p)
    let c = camPos.dot(camPos).sub(radius.mul(radius))
    let h = b.mul(b).sub(c)
    let intersection = select(h.greaterThanEqual(0), h.sqrt().sub(b), float(-1))
    let up = vec3(float(0), float(1), float(0))
    let diskCenter = vec3(float(0), height.negate(), float(0))
    let d = p.dot(up)
    let o = camPos.sub(diskCenter)
    let safeD = select(d.lessThan(-1e-7), d, float(-1e-7))
    let t = up.dot(o).negate().div(safeD)
    let q = o.add(p.mul(t))
    let insideDisk = q.dot(q).lessThan(radius.mul(radius))
    let intersection2 = select(d.lessThanEqual(0).and(insideDisk), t, float(1e6))
    let projected = select(
        intersection.greaterThan(0),
        camPos.add(p.mul(min(intersection, intersection2))).div(radius),
        up,
    )
    return projected
}

/// Returns a function that samples texture-free analytic R2 noise.
@MainActor
public func bindAnalyticNoise(_ resolution: Node, seed: Int = 0) -> FunctionNode {
    let seedOffset = int(seed)
    let seedFloat = float(seed)
    let fn = Fn(
        inputs: [("uvCoord", "vec2"), ("sampleIndex", "int")],
        returnType: "vec4",
    ) { inputs, _ in
        let uvCoord = inputs[0]
        let sampleIndex = inputs[1]
        let index = int(sampleIndex).add(seedOffset)
        let tileSize = float(32)
        let screenPixel = uvCoord.mul(resolution).floor()
        let offset = fract(
            vec2(
                float(index).mul(0.7548776662),
                float(index).mul(0.5698402910),
            )
        ).mul(tileSize).floor()
        let coords = screenPixel.add(offset).mod(tileSize)
        let P: CGFloat = 1.32471795724474602596
        let t = coords.x.mul(1 / P).add(coords.y.mul(1 / (P * P))).add(seedFloat)
        return vec4(
            fract(t.mul(P).mul(1 / P)),
            fract(t.mul(P * 2).mul(1 / (P * P))),
            fract(t.mul(P * 3).mul(0.4198754210)),
            fract(t.mul(P * 4).mul(1 / (P * P * P))),
        )
    }
    return fn
}
