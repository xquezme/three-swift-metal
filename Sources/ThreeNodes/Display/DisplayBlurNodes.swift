import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// Applies a multi-sample motion blur to a texture node.
@MainActor
public func motionBlur(_ inputNode: TextureNode, _ velocity: Node, _ numSamples: Int = 16) -> Node {
    let samples = max(1, numSamples)
    let baseUV = uv()
    func sampleAt(_ coordinate: Node) -> Node {
        TextureNode(inputNode.texture, uvNode: coordinate)
    }
    let first = sampleAt(baseUV)
    if samples == 1 { return first }
    var sum: Node = first
    for index in 1..<samples {
        let fraction: CGFloat = CGFloat(index) / CGFloat(samples - 1)
        let centered: Node = float(fraction).sub(float(0.5))
        let offset: Node = velocity.mul(centered)
        sum = sum.add(sampleAt(baseUV.add(offset)))
    }
    return sum.div(float(samples))
}

/// Applies a lens dirt effect by multiplying blurred scene color and a dirt texture.
@MainActor
public func lensDirt(
    _ textureNode: TextureNode,
    _ dirtTextureNode: TextureNode,
    _ intensity: Node? = nil,
    aspect: CGFloat = 1,
) -> Node {
    let intensityNode = intensity ?? float(1)
    let targetUV = textureNode.uvNode
    let dirtWidth = CGFloat(dirtTextureNode.texture?.width ?? 1)
    let dirtHeight = CGFloat(dirtTextureNode.texture?.height ?? 1)
    let dirtAspect = max(dirtWidth / max(dirtHeight, 1), 1e-6)
    let ratio = aspect / dirtAspect
    let dirtUV = targetUV.sub(float(0.5))
        .mul(vec2(min(ratio, 1), min(1 / ratio, 1)))
        .add(float(0.5))
    let dirt = TextureNode(dirtTextureNode.texture, uvNode: dirtUV).xyz
    let scene = TextureNode(textureNode.texture, uvNode: targetUV).xyz
    return vec4(dirt.mul(scene).mul(intensityNode), float(1))
}

/// Applies a random-tap hash blur to a texture node.
@MainActor
public func hashBlur(
    _ textureNode: TextureNode,
    _ bluramount: Node? = nil,
    repeats: Int = 45,
    premultipliedAlpha: Bool = false,
) -> Node {
    let amount = bluramount ?? float(0.1)
    let targetUV = textureNode.uvNode
    let count = max(1, repeats)
    let twoPi: CGFloat = 6.283185307179586
    func tap(_ coordinate: Node) -> Node {
        TextureNode(textureNode.texture, uvNode: coordinate)
    }
    var sum: Node?
    for index in 0..<count {
        let angle = float(twoPi * CGFloat(index) / CGFloat(count))
        let seed = dot(vec2(float(index), targetUV.x.add(targetUV.y)), vec2(12.9898, 78.233))
        let random = fract(sin(seed).mul(43758.5453))
        let radius = random.add(amount)
        let q = vec2(cos(angle), sin(angle)).mul(radius)
        let uv2 = targetUV.add(q.mul(amount))
        var sample = tap(uv2)
        if premultipliedAlpha {
            sample = sample.mul(sample.a)
        }
        if let existing = sum {
            sum = existing.add(sample)
        } else {
            sum = sample
        }
    }
    var result = (sum ?? tap(targetUV)).div(float(count))
    if premultipliedAlpha {
        let alpha = max(result.a, float(1e-5))
        result = vec4(result.xyz.div(alpha), result.a)
    }
    return result
}

/// Applies a single-pass box blur to a texture node.
@MainActor
public func boxBlur(
    _ textureNode: TextureNode,
    size: Int = 1,
    separation: Int = 1,
    premultipliedAlpha: Bool = false,
) -> Node {
    let targetUV = textureNode.uvNode
    let kernel = max(0, size)
    let sep = CGFloat(max(separation, 1))
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let pixelStep = vec2(1 / width, 1 / height)
    func tap(_ coordinate: Node) -> Node {
        var sample: Node = TextureNode(textureNode.texture, uvNode: coordinate)
        if premultipliedAlpha { sample = sample.mul(sample.a) }
        return sample
    }
    var sum: Node?
    var count = 0
    for i in -kernel...kernel {
        for j in -kernel...kernel {
            let offset = vec2(float(CGFloat(i)), float(CGFloat(j))).mul(pixelStep).mul(float(sep))
            let sample = tap(targetUV.add(offset))
            sum = sum.map { $0.add(sample) } ?? sample
            count += 1
        }
    }
    var result = (sum ?? tap(targetUV)).div(float(max(count, 1)))
    if premultipliedAlpha {
        let alpha = max(result.a, float(1e-5))
        result = vec4(result.xyz.div(alpha), result.a)
    }
    return result
}

/// Applies a radial screen-space blur around a center point.
@MainActor
public func radialBlur(
    _ textureNode: TextureNode,
    center: Node? = nil,
    weight: CGFloat = 0.9,
    decay: CGFloat = 0.95,
    count: Int = 32,
    exposure: CGFloat = 5,
    premultipliedAlpha: Bool = false,
) -> Node {
    let centerNode = center ?? vec2(0.5, 0.5)
    let baseUV = textureNode.uvNode
    let samples = max(1, count)
    let weightNode = float(weight)
    let decayNode = float(decay)
    func tap(_ coordinate: Node) -> Node {
        var sample: Node = TextureNode(textureNode.texture, uvNode: coordinate)
        if premultipliedAlpha { sample = sample.mul(sample.a) }
        return sample
    }
    let base = tap(baseUV)
    let offset = centerNode.sub(baseUV).div(float(samples))
    let noiseSeed = dot(baseUV, vec2(12.9898, 78.233))
    let noise = fract(sin(noiseSeed).mul(43758.5453))
    var currentUV: Node = baseUV.add(offset.mul(noise))
    var w: Node = weightNode
    var blur: Node?
    for _ in 0..<samples {
        currentUV = currentUV.add(offset)
        let sample = tap(currentUV).mul(w)
        blur = blur.map { $0.add(sample) } ?? sample
        w = w.mul(decayNode)
    }
    var result = (blur ?? tap(baseUV)).div(float(samples)).mul(float(exposure))
    let color = mix(result, base.mul(float(2)), float(0.5))
    result = color
    if premultipliedAlpha {
        let alpha = max(result.a, float(1e-5))
        result = vec4(result.xyz.div(alpha), result.a)
    }
    return result
}

/// Applies one separable Gaussian blur pass to a texture node.
@MainActor
public func gaussianBlur(
    _ textureNode: TextureNode,
    _ directionNode: Node? = nil,
    sigma: Int = 4,
    premultipliedAlpha: Bool = false,
) -> Node {
    let uvNode = textureNode.uvNode
    let direction = directionNode ?? vec2(1, 0)
    let kernelSize = max(1, 3 + 2 * sigma)
    let sigmaValue = CGFloat(kernelSize) / 3
    var coefficients: [CGFloat] = [1]
    var sum: CGFloat = 1
    for i in 1..<kernelSize {
        let w = exp(-0.5 * CGFloat(i * i) / (sigmaValue * sigmaValue))
        coefficients.append(w)
        sum += 2 * w
    }
    coefficients = coefficients.map { $0 / sum }
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let invSize = vec2(1 / width, 1 / height)
    func tap(_ coordinate: Node) -> Node {
        var sample: Node = TextureNode(textureNode.texture, uvNode: coordinate)
        if premultipliedAlpha { sample = sample.mul(sample.a) }
        return sample
    }
    var diffuse = tap(uvNode).mul(float(coefficients[0]))
    for i in 1..<kernelSize {
        let uvOffset = direction.mul(invSize.mul(float(CGFloat(i))))
        let sample = tap(uvNode.add(uvOffset)).add(tap(uvNode.sub(uvOffset))).mul(float(coefficients[i]))
        diffuse = diffuse.add(sample)
    }
    if premultipliedAlpha {
        let alpha = max(diffuse.a, float(1e-5))
        return vec4(diffuse.xyz.div(alpha), diffuse.a)
    }
    return diffuse
}

/// Deprecated premultiplied-alpha Gaussian blur wrapper.
@MainActor
public func premultipliedGaussianBlur(_ textureNode: TextureNode, _ directionNode: Node? = nil, sigma: Int = 4) -> Node
{
    gaussianBlur(textureNode, directionNode, sigma: sigma, premultipliedAlpha: true)
}

/// Applies one separable bilateral blur pass to a texture node.
@MainActor
public func bilateralBlur(
    _ textureNode: TextureNode,
    direction: Node? = nil,
    sigma: Int = 4,
    sigmaColor: CGFloat = 0.1,
) -> Node {
    let uvNode = textureNode.uvNode
    let directionNode = direction ?? vec2(1, 0)
    let kernelSize = max(1, sigma * 2 + 3)
    let sigmaSpatial = CGFloat(kernelSize) / 3
    var spatial: [CGFloat] = [1]
    var sum: CGFloat = 1
    for i in 1..<kernelSize {
        let w = exp(-0.5 * CGFloat(i * i) / (sigmaSpatial * sigmaSpatial))
        spatial.append(w)
        sum += 2 * w
    }
    spatial = spatial.map { $0 / sum }
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let invSize = vec2(1 / width, 1 / height)
    let lumWeights = vec3(0.2126, 0.7152, 0.0722)
    func sample(_ coordinate: Node) -> Node {
        TextureNode(textureNode.texture, uvNode: coordinate)
    }
    func luma(_ color: Node) -> Node {
        color.xyz.dot(lumWeights)
    }
    let center = sample(uvNode)
    let centerLum = luma(center)
    var weightSum: Node = float(spatial[0])
    var colorSum: Node = center.mul(float(spatial[0]))
    let colorFactor = float(-0.5 / (sigmaColor * sigmaColor))
    for i in 1..<kernelSize {
        let offset = directionNode.mul(invSize.mul(float(CGFloat(i))))
        let sample1 = sample(uvNode.add(offset))
        let sample2 = sample(uvNode.sub(offset))
        let diff1 = abs(luma(sample1).sub(centerLum))
        let diff2 = abs(luma(sample2).sub(centerLum))
        let w1 = float(spatial[i]).mul(exp(diff1.mul(diff1).mul(colorFactor)))
        let w2 = float(spatial[i]).mul(exp(diff2.mul(diff2).mul(colorFactor)))
        colorSum = colorSum.add(sample1.mul(w1)).add(sample2.mul(w2))
        weightSum = weightSum.add(w1).add(w2)
    }
    return colorSum.div(max(weightSum, float(0.0001)))
}
