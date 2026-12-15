import CoreGraphics
import Foundation

@MainActor
private func flooredMod(_ x: Node, _ y: Node) -> Node {
    x.sub(y.mul(x.div(y).floor()))
}

// MARK: - Alpha premultiplication

/// Scales the RGB channels of a color by its alpha channel.
@MainActor
public func premultiplyAlpha(_ color: Node) -> Node {
    vec4(color.rgb.mul(color.a), color.a)
}

/// Divides the RGB channels of a color by its alpha channel.
@MainActor
public func unpremultiplyAlpha(_ color: Node) -> Node {
    let unpremultiplied = vec4(color.rgb.div(color.a), color.a)
    return select(color.a.equal(float(0)), vec4(), unpremultiplied)
}

// MARK: - UV transforms

/// Rotates UV coordinates around a center point in radians.
@MainActor
public func rotateUV(_ uvNode: Node, _ rotation: Node, _ center: Node? = nil) -> Node {
    let centerNode = center ?? vec2(0.5, 0.5)
    return rotate(uvNode.sub(centerNode), rotation).add(centerNode)
}

/// Applies a spherical warp to UV coordinates.
@MainActor
public func spherizeUV(_ uvNode: Node, _ strength: Node, _ center: Node? = nil) -> Node {
    let centerNode = center ?? vec2(0.5, 0.5)
    let delta = uvNode.sub(centerNode)
    let delta2 = dot(delta, delta)
    let delta4 = delta2.mul(delta2)
    let deltaOffset = delta4.mul(strength)
    return uvNode.add(delta.mul(deltaOffset))
}

// MARK: - Procedural patterns

/// Creates a 2x2 checkerboard pattern from UV coordinates.
@MainActor
public func checker(_ coord: Node? = nil) -> Node {
    let source = coord ?? uv()
    let doubled = source.mul(2.0)
    let cx = doubled.x.floor()
    let cy = doubled.y.floor()
    return flooredMod(cx.add(cy), float(2)).sign()
}

// MARK: - Equirectangular mapping

/// Computes equirectangular UV coordinates from a direction vector.
@MainActor
public func equirectUV(_ direction: Node? = nil) -> Node {
    let dir = direction ?? positionWorldDirection()
    let zero = float(0)
    let angle = select(dir.x.equal(CGFloat(0)).and(dir.z.equal(CGFloat(0))), zero, atan(dir.z, dir.x))
    let u = angle.mul(CGFloat(1) / (CGFloat.pi * 2)).add(0.5)
    let v = dir.y.clamp(CGFloat(-1), CGFloat(1)).asin().mul(CGFloat(1) / CGFloat.pi).add(0.5)
    return vec2(u, v)
}

/// Computes a direction vector from equirectangular UV coordinates.
@MainActor
public func equirectDirection(_ uvNode: Node? = nil) -> Node {
    let coords = uvNode ?? uv()
    let theta = coords.x.sub(0.5).mul(CGFloat.pi * 2)
    let phi = coords.y.sub(0.5).mul(CGFloat.pi)
    let cosPhi = cos(phi)
    let x = cosPhi.mul(cos(theta))
    let y = sin(phi)
    let z = cosPhi.mul(sin(theta))
    return vec3(x, y, z)
}

// MARK: - Sprite sheets

/// Computes texture coordinates for an animated sprite sheet.
@MainActor
public func spritesheetUV(_ countNode: Node, _ uvNode: Node? = nil, _ frameNode: Node? = nil) -> Node {
    let coords = uvNode ?? uv()
    let frame = frameNode ?? float(0)
    let width = countNode.x
    let height = countNode.y
    let frameNum = flooredMod(frame, width.mul(height)).floor()
    let column = flooredMod(frameNum, width)
    let row = height.sub(frameNum.add(1).div(width).ceil())
    let scale = countNode.reciprocal()
    let uvFrameOffset = vec2(column, row)
    return coords.add(uvFrameOffset).mul(scale)
}

// MARK: - Post-processing utilities

/// Computes interleaved gradient noise from a 2D position.
@MainActor
public func interleavedGradientNoise(_ position: Node) -> Node {
    fract(float(52.9829189).mul(fract(dot(position, vec2(0.06711056, 0.00583715)))))
}

/// Returns a Vogel disk sample point for a sample index and rotation angle.
@MainActor
public func vogelDiskSample(_ sampleIndex: Node, _ samplesCount: Node, _ phi: Node) -> Node {
    let goldenAngle = float(2.399963229728653)
    let r = sqrt(float(sampleIndex).add(0.5).div(float(samplesCount)))
    let theta = float(sampleIndex).mul(goldenAngle).add(phi)
    return vec2(cos(theta), sin(theta)).mul(r)
}

/// Computes a screen-space UV position from a view-space position.
@MainActor
public func getScreenPosition(_ viewPosition: Node, _ projectionMatrix: Node) -> Node {
    let sampleClipPos = projectionMatrix.mul(vec4(viewPosition, 1.0))
    let sampleUv = sampleClipPos.xy.div(sampleClipPos.w).mul(0.5).add(0.5)
    return vec2(sampleUv.x, sampleUv.y.oneMinus())
}

/// Converts a clip-space position into a screen-space UV position.
@MainActor
public func getScreenPositionFromClip(_ clipPosition: Node) -> Node {
    let screen = clipPosition.xy.div(clipPosition.w).mul(0.5).add(0.5)
    return vec2(screen.x, screen.y.oneMinus())
}
