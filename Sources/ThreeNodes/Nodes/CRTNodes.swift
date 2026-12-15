import Foundation
import ThreeCore
import ThreeTextures

/// Creates barrel-distorted UV coordinates for CRT display effects.
@MainActor
public func barrelUV(_ curvature: Node? = nil, _ coord: Node? = nil) -> Node {
    let curvatureNode = curvature ?? float(0.1)
    let coordNode = coord ?? uv()
    let centered = coordNode.sub(float(0.5)).mul(float(2.0))
    let r2 = dot(centered, centered)
    let distortion = float(1.0).sub(r2.mul(curvatureNode))
    let cornerDistortion = float(1.0).sub(curvatureNode.mul(float(2.0)))
    return centered.div(distortion).mul(cornerDistortion).mul(float(0.5)).add(float(0.5))
}

/// Returns 1 inside the 0...1 UV range and 0 outside it.
@MainActor
public func barrelMask(_ coord: Node) -> Node {
    let outOfBounds = coord.x.lessThan(0.0)
        .or(coord.x.greaterThan(1.0))
        .or(coord.y.lessThan(0.0))
        .or(coord.y.greaterThan(1.0))
    return select(outOfBounds, float(0.0), float(1.0))
}

@MainActor
private var bayer16Texture: DataTexture?

private func bayerMatrixValue(_ x: Int, _ y: Int, _ size: Int) -> Int {
    if size <= 1 { return 0 }
    let half = size / 2
    let quadrant = (x >= half ? 1 : 0) + (y >= half ? 2 : 0)
    let additions = [0, 2, 3, 1]
    return 4 * bayerMatrixValue(x % half, y % half, half) + additions[quadrant]
}

@MainActor
private func bayer16DataTexture() -> DataTexture {
    if let existing = bayer16Texture { return existing }
    var bytes = [UInt8](repeating: 0, count: 16 * 16 * 4)
    for y in 0..<16 {
        for x in 0..<16 {
            let value = UInt8(bayerMatrixValue(x, y, 16))
            let offset = (y * 16 + x) * 4
            bytes[offset] = value
            bytes[offset + 1] = value
            bytes[offset + 2] = value
            bytes[offset + 3] = 255
        }
    }
    let texture = DataTexture(TypedArray.uint8(bytes), 16, 16)
    texture.wrapS = RepeatWrapping
    texture.wrapT = RepeatWrapping
    texture.minFilter = NearestFilter
    texture.magFilter = NearestFilter
    texture.needsUpdate = true
    bayer16Texture = texture
    return texture
}

/// Samples a generated 16x16 Bayer matrix texture at the supplied UV.
@MainActor
public func bayer16(_ uvCoord: Node) -> Node {
    texture(bayer16DataTexture(), uvCoord)
}

/// Applies a 4x4 Bayer dither offset to a color node.
@MainActor
public func bayerDither(_ color: Node, _ steps: Node? = nil, screenPos: Node? = nil, screenSize: Node? = nil) -> Node {
    let stepsNode = steps ?? float(32)
    let sizeNode = screenSize ?? vec2(1, 1)
    let screen = (screenPos ?? uv()).mul(sizeNode)
    let x = floor(screen.x).mod(4)
    let y = floor(screen.y).mod(4)
    let bayer = floor(x.add(1)).mul(floor(y.add(1))).mul(17).mod(16).div(16).sub(0.5)
    let offset = bayer.div(stepsNode)
    return vec3(color.x.add(offset), color.y.add(offset), color.z.add(offset))
}
