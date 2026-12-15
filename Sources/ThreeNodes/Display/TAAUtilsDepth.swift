import CoreGraphics
import Foundation
import ThreeMath

/// Structure returned by `sampleCurrentDepth`.
@MainActor
public let taaCurrentDepthStructType: StructTypeNode = structType(
    [
        StructType.StructMember(name: "closestDepth", type: "float"),
        StructType.StructMember(name: "closestPositionTexel", type: "vec2"),
        StructType.StructMember(name: "farthestDepth", type: "float"),
    ],
    "TAACurrentDepth",
)

@MainActor
private func taaPerspectiveDepth(
    _ depth: Node,
    _ near: CGFloat,
    _ far: CGFloat,
    _ reversed: Bool,
    _ logarithmic: Bool,
) -> Node {
    let nearNode = float(near)
    let farNode = float(far)
    var d: Node = depth
    if reversed { d = oneMinus(d) }
    if logarithmic {
        let viewZ = pow(farNode.add(1), d).sub(1).negate()
        return nearNode.mul(farNode).div(viewZ).add(farNode).div(farNode.sub(nearNode))
    }
    return d
}

/// Samples the 3x3 neighborhood of a depth texel and returns closest/farthest depth.
@MainActor
public func sampleCurrentDepth(
    _ depthNode: TextureNode,
    _ positionTexel: Node,
    near: CGFloat,
    far: CGFloat,
    reversedDepth: Bool = false,
    logarithmicDepth: Bool = false,
) -> StructNode {
    var closestDepth: Node = float(2)
    var closestPosition: Node = vec2(float(0), float(0))
    var farthestDepth: Node = float(-1)
    for x in -1...1 {
        for y in -1...1 {
            let neighbor = positionTexel.add(vec2(float(CGFloat(x)), float(CGFloat(y))))
            let rawDepth = TextureNode(depthNode.texture, uvNode: neighbor).x
            let depth = taaPerspectiveDepth(rawDepth, near, far, reversedDepth, logarithmicDepth)
            let closer = depth.lessThan(closestDepth)
            closestDepth = select(closer, depth, closestDepth)
            closestPosition = select(closer, neighbor, closestPosition)
            farthestDepth = max(farthestDepth, depth)
        }
    }
    return structValue(
        taaCurrentDepthStructType,
        [
            "closestDepth": closestDepth,
            "closestPositionTexel": closestPosition,
            "farthestDepth": farthestDepth,
        ],
    )
}

/// Samples the previous depth buffer and reprojects it into the current view.
@MainActor
public func samplePreviousDepth(
    _ previousDepthNode: TextureNode,
    _ uvCoord: Node,
    previousCameraProjectionMatrixInverse: Node,
    previousCameraWorldMatrix: Node,
    cameraWorldMatrixInverse: Node,
    cameraNearFar: Node,
    orthographic: Bool = false,
    logarithmicDepth: Bool = false,
) -> Node {
    let nearNode = cameraNearFar.x
    let farNode = cameraNearFar.y
    var depth = TextureNode(previousDepthNode.texture, uvNode: uvCoord).x
    if logarithmicDepth {
        depth = pow(farNode.add(1), depth).sub(1).negate()
        depth = nearNode.mul(farNode).div(depth).add(farNode).div(farNode.sub(nearNode))
    }
    let ndc = uvCoord.mul(2).sub(float(1))
    let clip = vec4(ndc.x, ndc.y, depth.mul(2).sub(1), float(1))
    let view = previousCameraProjectionMatrixInverse.mul(clip)
    let viewPos = vec3(view.x.div(view.w), view.y.div(view.w), view.z.div(view.w))
    let world = previousCameraWorldMatrix.mul(vec4(viewPos, float(1)))
    let worldPos = vec3(world.x, world.y, world.z)
    let viewZ = cameraWorldMatrixInverse.mul(vec4(worldPos, float(1))).z
    if orthographic {
        return nearNode.sub(viewZ).div(farNode.sub(nearNode))
    }
    return nearNode.mul(farNode).div(viewZ).add(farNode).div(farNode.sub(nearNode))
}
