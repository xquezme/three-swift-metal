import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Performs a depth-aware blend between a base scene and a secondary effect.
@MainActor
public func depthAwareBlend(
    _ baseNode: TextureNode,
    _ blendNode: TextureNode,
    _ depthNode: TextureNode,
    near: CGFloat,
    far: CGFloat,
    blendColor: Color = Color(0xffffff),
    edgeRadius: CGFloat = 2,
    edgeStrength: CGFloat = 2,
    logarithmicDepth: Bool = false,
) -> Node {
    let uvNode = baseNode.uvNode
    let nearNode = float(near)
    let farNode = float(far)
    func linearDepth(_ sampleUV: Node) -> Node {
        let depth = TextureNode(depthNode.texture, uvNode: sampleUV).x
        let viewZ: Node
        if logarithmicDepth {
            viewZ = pow(farNode.add(float(1)), depth).sub(float(1)).negate()
        } else {
            viewZ = nearNode.mul(farNode).div(farNode.sub(nearNode).mul(depth).sub(farNode))
        }
        return viewZ.negate().sub(nearNode).div(farNode.sub(nearNode)).clamp(0, 1)
    }
    let correctDepth = linearDepth(uvNode)
    let radiusNode = float(edgeRadius)
    let pixelStep = vec2(1 / 16, 1 / 16)
    let offsets: [(CGFloat, CGFloat)] = [
        (0.493393, 0.394269), (0.798547, 0.885922), (0.259143, 0.650754), (0.605322, 0.023588),
        (-0.574681, 0.137452), (-0.430397, -0.638423), (-0.849487, -0.366258), (0.170621, -0.569941),
    ]
    var pushX: Node?
    var pushY: Node?
    var countNode: Node?
    for offset in offsets {
        let ox = float(offset.0).mul(radiusNode)
        let oy = float(offset.1).mul(radiusNode)
        let sampleUV = uvNode.add(vec2(ox.mul(pixelStep.x), oy.mul(pixelStep.y)))
        let sampleDepth = linearDepth(sampleUV)
        let close = abs(sampleDepth.sub(correctDepth)).lessThan(float(0.05).mul(correctDepth))
        let addX = select(close, ox, float(0))
        let addY = select(close, oy, float(0))
        let addCount = select(close, float(1), float(0))
        pushX = pushX.map { $0.add(addX) } ?? addX
        pushY = pushY.map { $0.add(addY) } ?? addY
        countNode = countNode.map { $0.add(addCount) } ?? addCount
    }
    let safeCount = max(countNode ?? float(1), float(1))
    let pushDir = vec2((pushX ?? float(0)).div(safeCount), (pushY ?? float(0)).div(safeCount))
    let pushedUV = uvNode.add(pushDir.mul(float(edgeStrength)).mul(pixelStep))
    let sampleUV = select(lengthSq(pushDir).greaterThan(float(0)), pushedUV, uvNode)
    let bestChoice = TextureNode(blendNode.texture, uvNode: sampleUV).x
    let baseColor = TextureNode(baseNode.texture, uvNode: uvNode)
    return vec4(mix(baseColor, vec4(blendColor, 1), bestChoice))
}
