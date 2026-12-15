import CoreGraphics
import Foundation

/// Applies one separable, depth-aware blur pass to a texture node.
@MainActor
public func depthAwareBlur(
    _ inputNode: TextureNode,
    _ depthNode: TextureNode,
    _ directionNode: Node,
    near: CGFloat,
    far: CGFloat,
    sharpness: Node? = nil,
    radius: Node? = nil,
    logarithmicDepth: Bool = false,
) -> Node {
    let sharpnessNode = sharpness ?? float(2)
    let radiusNode = radius ?? float(1)
    let baseUV = uv()
    let nearNode = float(near)
    let farNode = float(far)
    func viewZ(_ coordinate: Node) -> Node {
        let depth = TextureNode(depthNode.texture, uvNode: coordinate).x
        if logarithmicDepth {
            return pow(farNode.add(float(1)), depth).sub(float(1)).negate()
        }
        let numerator = nearNode.mul(farNode)
        let denominator = farNode.sub(nearNode).mul(depth).sub(farNode)
        return numerator.div(denominator)
    }
    let centerViewZ = viewZ(baseUV)
    var sum: Node?
    var weightSum: Node?
    for i in -2...2 {
        let fi = float(CGFloat(i))
        let sampleUV = baseUV.add(directionNode.mul(fi))
        let spatial = exp(fi.mul(fi).mul(-0.5))
        let depthDelta = abs(viewZ(sampleUV).sub(centerViewZ)).div(radiusNode).mul(sharpnessNode).negate()
        let depthWeight = exp(depthDelta)
        let weight = spatial.mul(depthWeight)
        let sample = TextureNode(inputNode.texture, uvNode: sampleUV).x.mul(weight)
        sum = sum.map { $0.add(sample) } ?? sample
        weightSum = weightSum.map { $0.add(weight) } ?? weight
    }
    return (sum ?? float(0)).div(max(weightSum ?? float(1), float(0.0001)))
}
