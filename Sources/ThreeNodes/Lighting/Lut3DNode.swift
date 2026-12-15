import CoreGraphics
import Foundation
import ThreeCore
import ThreeTextures

/// Creates a 3D texture sampling node.
@MainActor
public func texture3D(_ texture: Texture, _ uvNode: Node? = nil) -> TextureNode {
    let node = TextureNode(texture, uvNode: uvNode)
    node.is3D = true
    return node
}

/// Applies a 3D lookup table color grading effect to a color node.
@MainActor
public func lut3D(
    _ inputNode: Node,
    _ lutNode: TextureNode,
    size: CGFloat,
    intensity: Node? = nil,
) -> Node {
    let intensityNode = intensity ?? float(1)
    let pixelWidth = float(1).div(size)
    let halfPixelWidth = float(0.5).div(size)
    let uvw = vec3(halfPixelWidth).add(inputNode.xyz.mul(float(1).sub(pixelWidth)))
    let sampled = texture3D(lutNode.texture!, uvw)
    let lutValue = vec4(sampled.xyz, inputNode.w)
    return vec4(mix(inputNode, lutValue, intensityNode))
}
