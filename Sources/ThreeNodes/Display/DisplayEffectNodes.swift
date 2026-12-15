import CoreGraphics
import Foundation

/// Separates and offsets red, green, and blue channels for an RGB shift effect.
@MainActor
public func rgbShift(_ textureNode: TextureNode, _ amount: Node? = nil, _ angle: Node? = nil) -> Node {
    let uvNode = textureNode.uvNode
    let amountNode = amount ?? float(0.005)
    let angleNode = angle ?? float(0)
    let offset = vec2(cos(angleNode), sin(angleNode)).mul(amountNode)
    let cr = TextureNode(textureNode.texture, uvNode: uvNode.add(offset))
    let cga = TextureNode(textureNode.texture, uvNode: uvNode)
    let cb = TextureNode(textureNode.texture, uvNode: uvNode.sub(offset))
    return vec4(cr.x, cga.y, cb.z, cga.w)
}

/// Applies a dot-screen halftone pattern to a color node.
@MainActor
public func dotScreen(
    _ color: Node,
    angle: Node? = nil,
    scale: Node? = nil,
    screenSize: Node? = nil,
) -> Node {
    let angleNode = angle ?? float(1.57)
    let scaleNode = scale ?? float(1)
    let screen = screenSize ?? vec2(1, 1)
    let s = sin(angleNode)
    let c = cos(angleNode)
    let tex = uv().mul(screen)
    let point = vec2(c.mul(tex.x).sub(s.mul(tex.y)), s.mul(tex.x).add(c.mul(tex.y))).mul(scaleNode)
    let pattern = sin(point.x).mul(sin(point.y)).mul(4)
    let average = color.x.add(color.y).add(color.z).div(3)
    return vec4(vec3(average.mul(10).sub(5).add(pattern)), color.w)
}

/// Applies chromatic aberration by sampling red, green, and blue channels at scaled UVs.
@MainActor
public func chromaticAberration(
    _ textureNode: TextureNode,
    strength: Node? = nil,
    center: Node? = nil,
    scale: Node? = nil,
) -> Node {
    let uvNode = textureNode.uvNode
    let strengthNode = strength ?? float(1)
    let centerNode = center ?? vec2(0.5, 0.5)
    let scaleNode = scale ?? float(1.1)
    let offset = uvNode.sub(centerNode)
    let distance = length(offset)
    let redScale = float(1).add(scaleNode.mul(0.02).mul(strengthNode))
    let blueScale = float(1).sub(scaleNode.mul(0.02).mul(strengthNode))
    let aberration = strengthNode.mul(distance)
    let redUV = centerNode.add(offset.mul(redScale)).add(offset.mul(aberration).mul(0.01))
    let greenUV = centerNode.add(offset)
    let blueUV = centerNode.add(offset.mul(blueScale)).add(offset.mul(aberration).mul(-0.01))
    let r = TextureNode(textureNode.texture, uvNode: redUV).x
    let g = TextureNode(textureNode.texture, uvNode: greenUV).y
    let b = TextureNode(textureNode.texture, uvNode: blueUV).z
    let a = TextureNode(textureNode.texture, uvNode: uvNode).w
    return vec4(r, g, b, a)
}

/// Applies Sobel edge detection to a texture node and returns gradient magnitude.
@MainActor
public func sobel(_ textureNode: TextureNode) -> Node {
    let uvNode = textureNode.uvNode
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let coefficients: [(Int, Int, CGFloat, CGFloat)] = [
        (-1, -1, -1, -1), (0, -1, -2, 0), (1, -1, 1, 1),
        (-1, 0, 0, -2), (0, 0, 0, 0), (1, 0, 2, 0),
        (-1, 1, 1, -1), (0, 1, 2, 0), (1, 1, 1, 1),
    ]
    var gx: Node?
    var gy: Node?
    let luminanceWeights = vec3(0.2126, 0.7152, 0.0722)
    for (x, y, cx, cy) in coefficients {
        let sample = TextureNode(
            textureNode.texture,
            uvNode: uvNode.add(texel.mul(vec2(float(CGFloat(x)), float(CGFloat(y))))),
        )
        let lum = sample.xyz.dot(luminanceWeights)
        let gxTerm = lum.mul(float(cx))
        let gyTerm = lum.mul(float(cy))
        gx = gx.map { $0.add(gxTerm) } ?? gxTerm
        gy = gy.map { $0.add(gyTerm) } ?? gyTerm
    }
    let x = gx ?? float(0)
    let y = gy ?? float(0)
    let magnitude = x.mul(x).add(y.mul(y)).sqrt()
    return vec4(vec3(magnitude), float(1))
}

/// Creates a transition between two texture nodes with an optional transition mask texture.
@MainActor
public func transition(
    _ textureNodeA: TextureNode,
    _ textureNodeB: TextureNode,
    _ mixTextureNode: TextureNode,
    _ mixRatio: Node,
    _ threshold: Node,
    _ useTexture: Node,
) -> Node {
    let texelOne = TextureNode(textureNodeA.texture, uvNode: textureNodeA.uvNode)
    let texelTwo = TextureNode(textureNodeB.texture, uvNode: textureNodeB.uvNode)
    let transitionTexel = TextureNode(mixTextureNode.texture, uvNode: mixTextureNode.uvNode)
    let safeThreshold = max(threshold, float(1e-5))
    let r = mixRatio.mul(threshold.mul(2).add(1)).sub(threshold)
    let maskFactor = clamp(transitionTexel.x.sub(r).mul(float(1).div(safeThreshold)), 0, 1)
    let withTexture = mix(texelOne, texelTwo, maskFactor)
    let withoutTexture = mix(texelTwo, texelOne, mixRatio)
    return select(useTexture.greaterThan(0.5), withTexture, withoutTexture)
}

/// Applies contrast-adaptive RCAS sharpening to a texture node.
@MainActor
public func sharpen(
    _ textureNode: TextureNode,
    sharpness: Node? = nil,
    denoise: Node? = nil,
) -> Node {
    let sharpnessNode = sharpness ?? float(0.2)
    let denoiseNode = denoise ?? float(0)
    let uvNode = textureNode.uvNode
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    func sample(_ offsetX: CGFloat, _ offsetY: CGFloat) -> Node {
        let offset = texel.mul(vec2(offsetX, offsetY))
        return TextureNode(textureNode.texture, uvNode: uvNode.add(offset))
    }
    let e = sample(0, 0)
    let b = sample(0, -1)
    let d = sample(-1, 0)
    let f = sample(1, 0)
    let h = sample(0, 1)
    func luma(_ s: Node) -> Node {
        s.y.add(s.z.add(s.x).mul(0.5))
    }
    let bL = luma(b)
    let dL = luma(d)
    let eL = luma(e)
    let fL = luma(f)
    let hL = luma(h)
    let con = pow(float(2), sharpnessNode.negate())
    let mn4 = min(min(b.xyz, d.xyz), min(f.xyz, h.xyz))
    let mx4 = max(max(b.xyz, d.xyz), max(f.xyz, h.xyz))
    let hitMin = min(mn4, e.xyz).div(mx4.mul(4))
    let hitMax = oneMinus(max(mx4, e.xyz)).div(mn4.mul(4).sub(4))
    let lobeRGB = max(hitMin.negate(), hitMax)
    let lobe = max(float(-0.1875), min(max(lobeRGB.x, max(lobeRGB.y, lobeRGB.z)), float(0))).mul(con)
    let nz = bL.add(dL).add(fL).add(hL).mul(0.25).sub(eL)
    let nzRange = max(max(bL, dL), max(eL, max(fL, hL))).sub(min(min(bL, dL), min(eL, min(fL, hL))))
    let nzFactor = float(1).sub(abs(nz).div(max(nzRange, float(1.0 / 65536.0))).saturate().mul(0.5))
    let effectiveLobe = select(denoiseNode.greaterThan(0.5), lobe.mul(nzFactor), lobe)
    let sum = b.xyz.add(d.xyz).add(f.xyz).add(h.xyz)
    let result = sum.mul(effectiveLobe).add(e.xyz).div(effectiveLobe.mul(4).add(1))
    return vec4(result, e.w)
}

/// Applies horizontal CRT color bleeding to a texture node.
@MainActor
public func colorBleeding(_ textureNode: TextureNode, amount: Node? = nil) -> Node {
    let amountNode = amount ?? float(0.002)
    let uvNode = textureNode.uvNode
    func sample(_ offset: Node) -> Node {
        TextureNode(textureNode.texture, uvNode: uvNode.sub(offset))
    }
    let original = TextureNode(textureNode.texture, uvNode: uvNode)
    let left1 = sample(vec2(amountNode, float(0)))
    let left2 = sample(vec2(amountNode.mul(2), float(0)))
    let left3 = sample(vec2(amountNode.mul(3), float(0)))
    let r = original.x.add(left1.x.mul(0.4)).add(left2.x.mul(0.2)).add(left3.x.mul(0.1))
    let g = original.y.add(left1.y.mul(0.25)).add(left2.y.mul(0.1))
    let b = original.z.add(left1.z.mul(0.15))
    return vec3(clamp(r.div(1.7), 0, 1), clamp(g.div(1.35), 0, 1), clamp(b.div(1.15), 0, 1))
}

/// Applies animated CRT scanlines to a color node.
@MainActor
public func scanlines(
    _ color: Node,
    intensity: Node? = nil,
    count: Node? = nil,
    speed: Node? = nil,
    coord: Node? = nil,
    time: Node? = nil,
) -> Node {
    let intensityNode = intensity ?? float(0.3)
    let countNode = count ?? float(240)
    let speedNode = speed ?? float(0)
    let coordNode = coord ?? uv()
    let timeNode = time ?? float(0)
    let animatedY = coordNode.y.sub(timeNode.mul(speedNode))
    let scanline = sin(animatedY.mul(countNode))
    let scanlineIntensity = scanline.mul(0.5).add(0.5).mul(intensityNode)
    return color.mul(float(1).sub(scanlineIntensity))
}

/// Applies a radial CRT vignette to a color node.
@MainActor
public func vignette(
    _ color: Node,
    intensity: Node? = nil,
    smoothness: Node? = nil,
    coord: Node? = nil,
) -> Node {
    let intensityNode = intensity ?? float(0.4)
    let smoothnessNode = smoothness ?? float(0.5)
    let coordNode = coord ?? uv()
    let mask = circle(float(1.42), smoothnessNode, coordNode)
    let vignetteAmount = mix(float(1).sub(intensityNode), float(1), mask)
    return color.mul(vignetteAmount)
}

/// Applies a procedural film grain effect to a color node.
@MainActor
public func film(
    _ inputNode: Node,
    intensity: Node? = nil,
    uvNode: Node? = nil,
    time: Node? = nil,
) -> Node {
    let intensityNode = intensity
    let coord = uvNode ?? uv()
    let timeNode = time ?? float(0)
    let seed = fract(coord.add(timeNode))
    let noise = fract(sin(dot(seed, vec2(12.9898, 78.233))).mul(43758.5453))
    let base = inputNode.xyz
    var color = base.add(base.mul(clamp(noise.add(0.1), 0, 1)))
    if let intensityNode {
        color = mix(base, color, intensityNode)
    }
    return vec4(color, inputNode.w)
}

/// Applies a 16-tap bilateral denoise to a texture node using luminance, depth, and normal weights.
@MainActor
public func denoise(
    _ colorNode: TextureNode,
    depthNode: TextureNode,
    normalNode: TextureNode? = nil,
    lumaPhi: Node? = nil,
    depthPhi: Node? = nil,
    normalPhi: Node? = nil,
    radius: Int = 5,
) -> Node {
    let lumaPhiNode = lumaPhi ?? float(5)
    let depthPhiNode = depthPhi ?? float(5)
    let normalPhiNode = normalPhi ?? float(5)
    let uvNode = colorNode.uvNode
    let width = max(CGFloat(colorNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(colorNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let lumWeights = vec3(0.2126, 0.7152, 0.0722)
    let center = TextureNode(colorNode.texture, uvNode: uvNode)
    let centerLuma = center.xyz.dot(lumWeights)
    let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
    let centerNormal: Node? = normalNode.map { TextureNode($0.texture, uvNode: uvNode).xyz }
    var totalWeight: Node = float(1)
    var denoised: Node = center.xyz
    var seed: CGFloat = 0.173
    for sample in 0..<16 {
        seed = (seed + 0.6180339887).truncatingRemainder(dividingBy: 1)
        let angle = CGFloat(sample) * (2 * CGFloat.pi / 16)
        let ring = sqrt(seed)
        let offset = vec2(cos(float(angle)), sin(float(angle)))
            .mul(float(ring)).mul(float(CGFloat(radius))).mul(texel)
        let sampleUV = uvNode.add(offset)
        let sampleColor = TextureNode(colorNode.texture, uvNode: sampleUV)
        let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
        let lumaDiff = abs(sampleColor.xyz.dot(lumWeights).sub(centerLuma))
        let lumaSim = max(float(1).sub(lumaDiff.div(lumaPhiNode)), float(0))
        let depthDiff = abs(sampleDepth.sub(centerDepth))
        let depthSim = max(float(1).sub(depthDiff.div(depthPhiNode)), float(0))
        var weight: Node = lumaSim.mul(depthSim)
        if let centerNormal, let normalNode {
            let sampleNormal = TextureNode(normalNode.texture, uvNode: sampleUV).xyz
            let normalDiff = dot(centerNormal, sampleNormal)
            let normalSim = pow(max(normalDiff, float(0)), normalPhiNode)
            weight = weight.mul(normalSim)
        }
        denoised = denoised.add(sampleColor.xyz.mul(weight))
        totalWeight = totalWeight.add(weight)
    }
    let result = denoised.div(totalWeight)
    let alpha = TextureNode(colorNode.texture, uvNode: uvNode).w
    return vec4(result, alpha)
}

/// Applies a luminance-edge FXAA-style anti-aliasing filter to a texture node.
@MainActor
public func fxaa(_ textureNode: TextureNode) -> Node {
    let uvNode = textureNode.uvNode
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let lumWeights = vec3(0.2126, 0.7152, 0.0722)
    func sample(_ x: CGFloat, _ y: CGFloat) -> Node {
        TextureNode(textureNode.texture, uvNode: uvNode.add(texel.mul(vec2(x, y))))
    }
    let center = sample(0, 0)
    let north = sample(0, 1)
    let south = sample(0, -1)
    let east = sample(1, 0)
    let west = sample(-1, 0)
    let centerL = center.xyz.dot(lumWeights)
    let northL = north.xyz.dot(lumWeights)
    let southL = south.xyz.dot(lumWeights)
    let eastL = east.xyz.dot(lumWeights)
    let westL = west.xyz.dot(lumWeights)
    let lumaMin = min(centerL, min(min(northL, southL), min(eastL, westL)))
    let lumaMax = max(centerL, max(max(northL, southL), max(eastL, westL)))
    let contrast = lumaMax.sub(lumaMin)
    let edgeX = abs(westL.add(eastL).sub(centerL.mul(2)))
    let edgeY = abs(northL.add(southL).sub(centerL.mul(2)))
    let blendX = sample(0.5, 0).add(sample(-0.5, 0)).mul(0.5)
    let blendY = sample(0, 0.5).add(sample(0, -0.5)).mul(0.5)
    let blended = select(edgeX.greaterThan(edgeY), blendX, blendY)
    let weight = clamp(contrast.mul(4), 0, 1).mul(0.5)
    let filtered = mix(center, blended, weight)
    return select(contrast.lessThan(0.031), center, filtered)
}

/// Applies a morphological luminance-edge anti-aliasing filter to a texture node.
@MainActor
public func smaa(_ textureNode: TextureNode) -> Node {
    let uvNode = textureNode.uvNode
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let lumWeights = vec3(0.2126, 0.7152, 0.0722)
    func sample(_ x: CGFloat, _ y: CGFloat) -> Node {
        TextureNode(textureNode.texture, uvNode: uvNode.add(texel.mul(vec2(x, y))))
    }
    let center = sample(0, 0)
    let centerL = center.xyz.dot(lumWeights)
    var sum: Node = center.xyz
    var weights: Node = float(1)
    var minL = centerL
    var maxL = centerL
    let neighbors: [(CGFloat, CGFloat, CGFloat)] = [
        (-1, -1, 0.5), (0, -1, 1.0), (1, -1, 0.5),
        (-1, 0, 1.0), (1, 0, 1.0),
        (-1, 1, 0.5), (0, 1, 1.0), (1, 1, 0.5),
    ]
    for (x, y, weight) in neighbors {
        let tap = sample(x, y)
        let tapL = tap.xyz.dot(lumWeights)
        minL = min(minL, tapL)
        maxL = max(maxL, tapL)
        sum = sum.add(tap.xyz.mul(float(weight)))
        weights = weights.add(float(weight))
    }
    let contrast = maxL.sub(minL)
    let average = sum.div(weights)
    let weight = clamp(contrast.mul(2), 0, 0.5)
    let filtered = mix(center.xyz, average, weight)
    return vec4(select(contrast.lessThan(0.031), center.xyz, filtered), center.w)
}

/// Combines a current frame texture node with a previous frame texture node for an after-image trail.
@MainActor
public func afterImage(
    _ current: TextureNode,
    _ previous: TextureNode,
    damp: Node? = nil,
) -> Node {
    let dampNode = damp ?? float(0.96)
    let newTexel = TextureNode(current.texture, uvNode: current.uvNode)
    let oldTexel = TextureNode(previous.texture, uvNode: current.uvNode)
    let threshold = float(0.1)
    let mask = max(sign(oldTexel.xyz.sub(threshold)), float(0))
    let fadedOld = oldTexel.mul(dampNode.mul(mask))
    return max(newTexel, fadedOld)
}

/// Combines left and right texture nodes using alternating scanline rows for a parallax barrier display.
@MainActor
public func parallaxBarrierPass(_ left: TextureNode, _ right: TextureNode) -> Node {
    let uvNode = left.uvNode
    let height = max(CGFloat(left.texture?.height ?? 1), 1)
    let row = floor(uvNode.y.mul(float(height))).mod(float(2))
    let leftSample = TextureNode(left.texture, uvNode: uvNode)
    let rightSample = TextureNode(right.texture, uvNode: uvNode)
    return select(row.greaterThan(float(1)), leftSample, rightSample)
}

/// Combines left and right texture nodes side by side for a stereoscopic display.
@MainActor
public func stereoPass(_ left: TextureNode, _ right: TextureNode) -> Node {
    let uvNode = left.uvNode
    let isLeft = uvNode.x.lessThan(float(0.5))
    let localU = select(isLeft, uvNode.x.mul(2), uvNode.x.sub(0.5).mul(2))
    let localUV = vec2(localU, uvNode.y)
    let leftSample = TextureNode(left.texture, uvNode: localUV)
    let rightSample = TextureNode(right.texture, uvNode: localUV)
    return select(isLeft, leftSample, rightSample)
}

/// Combines left and right texture nodes using anaglyph color matrices.
@MainActor
public func anaglyphPass(
    _ left: TextureNode,
    _ right: TextureNode,
    algorithm: AnaglyphAlgorithm = .DUBOIS,
    colorMode: AnaglyphColorMode = .RED_CYAN,
) -> Node {
    let uvNode = left.uvNode
    let leftColor = TextureNode(left.texture, uvNode: uvNode)
    let rightColor = TextureNode(right.texture, uvNode: uvNode)
    let (lm, rm) = anaglyphMatrices(algorithm, colorMode)
    func row(_ m: [CGFloat], _ base: Node, _ row: Int) -> Node {
        base.x.mul(m[row * 3]).add(base.y.mul(m[row * 3 + 1])).add(base.z.mul(m[row * 3 + 2]))
    }
    let red = row(lm, leftColor, 0).add(row(rm, rightColor, 0))
    let green = row(lm, leftColor, 1).add(row(rm, rightColor, 1))
    let blue = row(lm, leftColor, 2).add(row(rm, rightColor, 2))
    let color = clamp(vec3(red, green, blue), float(0), float(1))
    return vec4(color, leftColor.w)
}

private func anaglyphSpec(_ r: [CGFloat], _ g: [CGFloat] = [0, 0, 0], _ b: [CGFloat] = [0, 0, 0]) -> [CGFloat] {
    r + g + b
}

private let anaglyphLum: [CGFloat] = [0.299, 0.587, 0.114]

private func anaglyphMatrices(_ algorithm: AnaglyphAlgorithm, _ mode: AnaglyphColorMode) -> ([CGFloat], [CGFloat]) {
    let L = anaglyphLum
    switch (algorithm, mode) {
    case (.TRUE, .RED_CYAN):
        return (anaglyphSpec([1, 0, 0]), anaglyphSpec([0, 0, 0], L, L))
    case (.TRUE, .MAGENTA_CYAN):
        return (anaglyphSpec([1, 0, 0], [0, 0, 0], [0, 0, 0.5]), anaglyphSpec([0, 0, 0], L, [0, 0, 0.5]))
    case (.TRUE, .MAGENTA_GREEN):
        return (anaglyphSpec([1, 0, 0], [0, 0, 0], L), anaglyphSpec([0, 0, 0], L))
    case (.GREY, .RED_CYAN):
        return (anaglyphSpec(L), anaglyphSpec([0, 0, 0], L, L))
    case (.GREY, .MAGENTA_CYAN):
        return (anaglyphSpec(L, [0, 0, 0], [0.15, 0.29, 0.06]), anaglyphSpec([0, 0, 0], L, [0.15, 0.29, 0.06]))
    case (.GREY, .MAGENTA_GREEN):
        return (anaglyphSpec(L, [0, 0, 0], L), anaglyphSpec([0, 0, 0], L))
    case (.COLOUR, .RED_CYAN):
        return (anaglyphSpec([1, 0, 0]), anaglyphSpec([0, 0, 0], [0, 1, 0], [0, 0, 1]))
    case (.COLOUR, .MAGENTA_CYAN):
        return (
            anaglyphSpec([1, 0, 0], [0, 0, 0], [0, 0, 0.5]), anaglyphSpec([0, 0, 0], [0, 1, 0], [0, 0, 0.5]),
        )
    case (.COLOUR, .MAGENTA_GREEN):
        return (anaglyphSpec([1, 0, 0], [0, 0, 0], [0, 0, 1]), anaglyphSpec([0, 0, 0], [0, 1, 0]))
    case (.HALF_COLOUR, .RED_CYAN):
        return (anaglyphSpec(L), anaglyphSpec([0, 0, 0], [0, 1, 0], [0, 0, 1]))
    case (.HALF_COLOUR, .MAGENTA_CYAN):
        return (
            anaglyphSpec(L, [0, 0, 0], [0.15, 0.29, 0.06]), anaglyphSpec([0, 0, 0], [0, 1, 0], [0.15, 0.29, 0.06]),
        )
    case (.HALF_COLOUR, .MAGENTA_GREEN):
        return (anaglyphSpec(L, [0, 0, 0], L), anaglyphSpec([0, 0, 0], [0, 1, 0]))
    case (.DUBOIS, .RED_CYAN):
        return (
            anaglyphSpec(
                [0.4561, 0.500484, 0.176381],
                [-0.0400822, -0.0378246, -0.0157589],
                [-0.0152161, -0.0205971, -0.00546856],
            ),
            anaglyphSpec(
                [-0.0434706, -0.0879388, -0.00155529],
                [0.378476, 0.73364, -0.0184503],
                [-0.0721527, -0.112961, 1.2264],
            ),
        )
    case (.DUBOIS, .MAGENTA_CYAN):
        return (
            anaglyphSpec(
                [0.4561, 0.500484, 0.176381],
                [-0.0400822, -0.0378246, -0.0157589],
                [0.088, 0.088, -0.003],
            ),
            anaglyphSpec(
                [-0.0434706, -0.0879388, -0.00155529],
                [0.378476, 0.73364, -0.0184503],
                [0.088, 0.088, 0.613],
            ),
        )
    case (.DUBOIS, .MAGENTA_GREEN):
        return (
            anaglyphSpec([0.4561, 0.500484, 0.176381], [0, 0, 0], [-0.0434706, -0.0879388, -0.00155529]),
            anaglyphSpec([0, 0, 0], [0.378476 + 0.4561, 0.73364 + 0.500484, -0.0184503 + 0.176381]),
        )
    case (.OPTIMISED, .RED_CYAN):
        return (anaglyphSpec([0, 0.7, 0.3]), anaglyphSpec([0, 0, 0], [0, 1, 0], [0, 0, 1]))
    case (.OPTIMISED, .MAGENTA_CYAN):
        return (
            anaglyphSpec([0, 0.7, 0.3], [0, 0, 0], [0, 0, 0.5]), anaglyphSpec([0, 0, 0], [0, 1, 0], [0, 0, 0.5]),
        )
    case (.OPTIMISED, .MAGENTA_GREEN):
        return (anaglyphSpec([0, 0.7, 0.3], [0, 0, 0], [0, 0, 1]), anaglyphSpec([0, 0, 0], [0, 1, 0]))
    case (.COMPROMISE, .RED_CYAN):
        return (
            anaglyphSpec([0.439, 0.447, 0.148]),
            anaglyphSpec([0, 0, 0], [0.095, 0.934, 0.005], [0.018, 0.028, 1.057]),
        )
    case (.COMPROMISE, .MAGENTA_CYAN):
        return (
            anaglyphSpec([0.439, 0.447, 0.148], [0, 0, 0], [0.009, 0.014, 0.074]),
            anaglyphSpec([0, 0, 0], [0.095, 0.934, 0.005], [0.009, 0.014, 0.528]),
        )
    case (.COMPROMISE, .MAGENTA_GREEN):
        return (
            anaglyphSpec([0.439, 0.447, 0.148], [0, 0, 0], [0.018, 0.028, 1.057]),
            anaglyphSpec([0, 0, 0], [0.095 + 0.439, 0.934 + 0.447, 0.005 + 0.148]),
        )
    }
}

/// Applies a depth-based disc blur to a color texture node.
@MainActor
public func dof(
    _ colorNode: TextureNode,
    depthNode: TextureNode,
    focusDistance: Node? = nil,
    bokehScale: Node? = nil,
) -> Node {
    let focus = focusDistance ?? float(0.5)
    let scale = bokehScale ?? float(1)
    let uvNode = colorNode.uvNode
    let width = max(CGFloat(colorNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(colorNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let center = TextureNode(colorNode.texture, uvNode: uvNode)
    let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
    let coc = clamp(abs(centerDepth.sub(focus)).mul(scale), float(0), float(1))
    let radius = max(coc.mul(float(4)), float(0))
    var sum: Node = center.xyz
    var weightSum: Node = float(1)
    for i in 0..<8 {
        let angle = CGFloat(i) * (2 * CGFloat.pi / 8)
        let offset = vec2(cos(float(angle)), sin(float(angle))).mul(radius).mul(texel)
        let sampleUV = uvNode.add(offset)
        let sampleColor = TextureNode(colorNode.texture, uvNode: sampleUV)
        let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
        let sampleCoc = clamp(abs(sampleDepth.sub(focus)).mul(scale), float(0), float(1))
        let weight = coc.mul(sampleCoc).mul(0.125)
        sum = sum.add(sampleColor.xyz.mul(weight))
        weightSum = weightSum.add(weight)
    }
    return vec4(sum.div(weightSum), center.w)
}

/// Applies radial god-ray accumulation toward a sun position over a texture node.
@MainActor
public func godrays(
    _ colorNode: TextureNode,
    sunPosition: Node? = nil,
    density: Node? = nil,
    decay: Node? = nil,
    weight: Node? = nil,
    exposure: Node? = nil,
    samples: Int = 16,
) -> Node {
    let sun = sunPosition ?? vec2(0.5, 0.5)
    let densityNode = density ?? float(1)
    let decayNode = decay ?? float(0.9)
    let weightNode = weight ?? float(0.4)
    let exposureNode = exposure ?? float(0.6)
    let uvNode = colorNode.uvNode
    let delta = sun.sub(uvNode).mul(densityNode).div(float(CGFloat(max(samples, 1))))
    var coord = uvNode
    var illuminationDecay: Node = float(1)
    var accumulation: Node = vec3(float(0))
    for _ in 0..<max(samples, 1) {
        coord = coord.add(delta)
        let tap = TextureNode(colorNode.texture, uvNode: coord).xyz
        let contribution = tap.mul(illuminationDecay).mul(weightNode)
        accumulation = accumulation.add(contribution)
        illuminationDecay = illuminationDecay.mul(decayNode)
    }
    let base = TextureNode(colorNode.texture, uvNode: uvNode)
    let rays = accumulation.div(float(CGFloat(max(samples, 1)))).mul(exposureNode)
    return vec4(base.xyz.add(rays), base.w)
}

/// Applies a sharpened spatial upscale filter to a texture node.
@MainActor
public func fsr1(_ textureNode: TextureNode, sharpness: Node? = nil) -> Node {
    let sharp = sharpness ?? float(0.5)
    let uvNode = textureNode.uvNode
    let width = max(CGFloat(textureNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(textureNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    func sample(_ x: CGFloat, _ y: CGFloat) -> Node {
        TextureNode(textureNode.texture, uvNode: uvNode.add(texel.mul(vec2(x, y))))
    }
    let center = sample(0, 0)
    let north = sample(0, 1)
    let south = sample(0, -1)
    let east = sample(1, 0)
    let west = sample(-1, 0)
    let cross = north.xyz.add(south).add(east).add(west).mul(0.25)
    let sharpened = center.xyz.add(center.xyz.sub(cross).mul(sharp))
    return vec4(max(sharpened, vec3(float(0))), center.w)
}

/// Blends current and history texture frames using a configurable damp factor.
@MainActor
public func temporalReproject(
    _ current: TextureNode,
    history: TextureNode,
    damp: Node? = nil,
) -> Node {
    let dampNode = damp ?? float(0.9)
    let uvNode = current.uvNode
    let currentColor = TextureNode(current.texture, uvNode: uvNode)
    let historyColor = TextureNode(history.texture, uvNode: uvNode)
    let blend = clamp(float(1).sub(dampNode), float(0), float(1))
    return mix(historyColor, currentColor, blend)
}

/// Applies a temporal anti-aliasing upscale blend between current and history texture nodes.
@MainActor
public func taau(
    _ current: TextureNode,
    history: TextureNode,
    damp: Node? = nil,
) -> Node {
    let dampNode = damp ?? float(0.9)
    let uvNode = current.uvNode
    let width = max(CGFloat(current.texture?.width ?? 1), 1)
    let height = max(CGFloat(current.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let center = TextureNode(current.texture, uvNode: uvNode)
    var minColor = center.xyz
    var maxColor = center.xyz
    for x in [-1.0, 0.0, 1.0] {
        for y in [-1.0, 0.0, 1.0] {
            if x == 0 && y == 0 { continue }
            let sample = TextureNode(current.texture, uvNode: uvNode.add(texel.mul(vec2(CGFloat(x), CGFloat(y)))))
            minColor = min(minColor, sample.xyz)
            maxColor = max(maxColor, sample.xyz)
        }
    }
    let historyColor = clamp(TextureNode(history.texture, uvNode: uvNode).xyz, minColor, maxColor)
    let blend = clamp(float(1).sub(dampNode), float(0), float(1))
    let color = mix(historyColor, center.xyz, blend)
    return vec4(color, center.w)
}

/// Applies temporal reprojection anti-aliasing with neighborhood color clamping.
@MainActor
public func traa(
    _ current: TextureNode,
    history: TextureNode,
    damp: Node? = nil,
) -> Node {
    taau(current, history: history, damp: damp)
}

/// Applies recurrent denoising by combining a denoised frame with an optional history texture.
@MainActor
public func recurrentDenoise(
    _ colorNode: TextureNode,
    depthNode: TextureNode,
    normalNode: TextureNode? = nil,
    history: TextureNode? = nil,
    radius: Int = 5,
) -> Node {
    let filtered = denoise(colorNode, depthNode: depthNode, normalNode: normalNode, radius: radius)
    guard let history else { return filtered }
    let historyColor = TextureNode(history.texture, uvNode: colorNode.uvNode)
    return mix(historyColor, filtered, float(0.9))
}

/// Applies pixelation and color posterization to a texture node.
@MainActor
public func retroPass(
    _ input: TextureNode,
    pixelSize: Int = 4,
    colorLevels: Node? = nil,
) -> Node {
    let size = max(pixelSize, 1)
    let levels = max(colorLevels ?? float(16), float(2))
    let uvNode = input.uvNode
    let width = max(CGFloat(input.texture?.width ?? 1), 1)
    let height = max(CGFloat(input.texture?.height ?? 1), 1)
    let grid = vec2(width / CGFloat(size), height / CGFloat(size))
    let snapped = floor(uvNode.mul(grid)).add(0.5).div(grid)
    let sample = TextureNode(input.texture, uvNode: snapped)
    let quantized = floor(sample.xyz.mul(levels)).div(levels)
    return vec4(quantized, sample.w)
}

/// Composites weighted blended OIT accumulation and revealage textures over a beauty texture.
@MainActor
public func oitPass(_ beauty: TextureNode, accum: TextureNode, revealage: TextureNode) -> Node {
    let uvNode = beauty.uvNode
    let beautySample = TextureNode(beauty.texture, uvNode: uvNode)
    let accumSample = TextureNode(accum.texture, uvNode: uvNode)
    let revealSample = TextureNode(revealage.texture, uvNode: uvNode)
    let accumAlpha = max(accumSample.w, float(1e-5))
    let accumColor = accumSample.xyz.div(accumAlpha)
    let reveal = clamp(revealSample.x, float(0), float(1))
    let color = mix(accumColor, beautySample.xyz, reveal)
    return vec4(color, beautySample.w)
}

/// Applies a depth- and normal-aware screen-space global illumination bounce over texture nodes.
@MainActor
public func ssgi(
    _ colorNode: TextureNode,
    depthNode: TextureNode,
    normalNode: TextureNode,
    radius: Node? = nil,
    intensity: Node? = nil,
) -> Node {
    let radiusNode = radius ?? float(4)
    let intensityNode = intensity ?? float(0.5)
    let uvNode = colorNode.uvNode
    let width = max(CGFloat(colorNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(colorNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let center = TextureNode(colorNode.texture, uvNode: uvNode)
    let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
    let centerNormal = TextureNode(normalNode.texture, uvNode: uvNode).xyz
    var indirect: Node = vec3(float(0))
    var weightSum: Node = float(0)
    for i in 0..<8 {
        let angle = CGFloat(i) * (2 * CGFloat.pi / 8)
        let offset = vec2(cos(float(angle)), sin(float(angle))).mul(radiusNode).mul(texel)
        let sampleUV = uvNode.add(offset)
        let sampleColor = TextureNode(colorNode.texture, uvNode: sampleUV)
        let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
        let sampleNormal = TextureNode(normalNode.texture, uvNode: sampleUV).xyz
        let depthDiff = abs(sampleDepth.sub(centerDepth))
        let depthWeight = max(float(1).sub(depthDiff.mul(float(10))), float(0))
        let normalWeight = max(dot(centerNormal, sampleNormal), float(0))
        let weight = depthWeight.mul(normalWeight).mul(0.125)
        indirect = indirect.add(sampleColor.xyz.mul(weight))
        weightSum = weightSum.add(weight)
    }
    let safeWeight = max(weightSum, float(1e-4))
    return vec4(center.xyz.add(indirect.div(safeWeight).mul(intensityNode)), center.w)
}

/// Applies a depth-thickness screen-space subsurface scattering tint over texture nodes.
@MainActor
public func sss(
    _ colorNode: TextureNode,
    depthNode: TextureNode,
    thickness: Node? = nil,
    tint: Node? = nil,
) -> Node {
    let thicknessNode = thickness ?? float(0.05)
    let tintNode = tint ?? vec3(1, 0.3, 0.1)
    let uvNode = colorNode.uvNode
    let width = max(CGFloat(colorNode.texture?.width ?? 1), 1)
    let height = max(CGFloat(colorNode.texture?.height ?? 1), 1)
    let texel = vec2(1 / width, 1 / height)
    let center = TextureNode(colorNode.texture, uvNode: uvNode)
    let centerDepth = TextureNode(depthNode.texture, uvNode: uvNode).x
    var scattered: Node = vec3(float(0))
    var weightSum: Node = float(0)
    for i in 0..<8 {
        let angle = CGFloat(i) * (2 * CGFloat.pi / 8)
        let offset = vec2(cos(float(angle)), sin(float(angle))).mul(float(4)).mul(texel)
        let sampleUV = uvNode.add(offset)
        let sampleColor = TextureNode(colorNode.texture, uvNode: sampleUV)
        let sampleDepth = TextureNode(depthNode.texture, uvNode: sampleUV).x
        let depthDelta = max(sampleDepth.sub(centerDepth), float(0))
        let weight = max(float(1).sub(depthDelta.div(thicknessNode)), float(0)).mul(0.125)
        scattered = scattered.add(sampleColor.xyz.mul(weight))
        weightSum = weightSum.add(weight)
    }
    let safeWeight = max(weightSum, float(1e-4))
    let scatter = scattered.div(safeWeight).mul(tintNode)
    return vec4(center.xyz.mul(0.5).add(scatter.mul(0.5)), center.w)
}
