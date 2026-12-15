import CoreGraphics
import Foundation

/// Computes a soft-particle opacity node from scene depth and view-space position.
@MainActor
public func softParticles(
    opacity: Node? = nil,
    distance: Node? = nil,
    contrast: Node? = nil,
    viewportDepth: TextureNode,
    cameraNear: CGFloat,
    cameraFar: CGFloat,
) -> Node {
    let opacityNode = opacity ?? float(1)
    let distanceNode = distance ?? float(1)
    let contrastNode = contrast ?? float(2)
    let nearNode = float(cameraNear)
    let farNode = float(cameraFar)
    let sceneDepth = TextureNode(viewportDepth.texture, uvNode: uv()).x
    let sceneViewZ = nearNode.mul(farNode).div(farNode.sub(nearNode).mul(sceneDepth).sub(farNode))
    let depthDelta = positionView().z.sub(sceneViewZ).div(distanceNode).saturate()
    let aboveHalf = depthDelta.greaterThan(0.5)
    let folded = select(aboveHalf, oneMinus(depthDelta), depthDelta)
    let output = folded.mul(2).saturate().pow(contrastNode).mul(0.5)
    let curve = select(aboveHalf, oneMinus(output), output)
    return opacityNode.mul(curve)
}
