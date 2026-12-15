import Foundation

/// Applies sepia color grading to a color node.
@MainActor
public func sepia(_ color: Node) -> Node {
    let c = vec3(color)
    return vec4(
        dot(c, vec3(0.393, 0.769, 0.189)),
        dot(c, vec3(0.349, 0.686, 0.168)),
        dot(c, vec3(0.272, 0.534, 0.131)),
        color.a,
    )
}

/// Returns a radial gradient from center (white) to edges (black).
@MainActor
public func circle(_ scale: Node? = nil, _ softness: Node? = nil, _ coord: Node? = nil) -> Node {
    let scaleNode = scale ?? float(1.0)
    let softnessNode = softness ?? float(0.5)
    let coordNode = coord ?? uv()
    let centered = coordNode.sub(float(0.5))
    let dist = length(centered).mul(2.0)
    let outer = scaleNode
    let inner = scaleNode.sub(softnessNode.mul(scaleNode))
    return smoothstep(outer, inner, dist)
}

/// Applies a bleach bypass color effect to a color node.
@MainActor
public func bleach(_ color: Node, _ opacity: Node? = nil) -> Node {
    let opacityNode = opacity ?? float(1)
    let base = color
    let lum = dot(base.xyz, vec3(0.2126, 0.7152, 0.0722))
    let blend = vec3(lum)
    let l = min(float(1.0), max(float(0.0), float(10.0).mul(lum.sub(0.45))))
    let result1 = blend.mul(base.xyz).mul(2.0)
    let result2 = oneMinus(float(2.0).mul(oneMinus(blend)).mul(oneMinus(base.xyz)))
    let newColor = mix(result1, result2, l)
    let a2 = base.a.mul(opacityNode)
    let mixRGB = a2.mul(newColor).add(base.xyz.mul(oneMinus(a2)))
    return vec4(mixRGB, base.a)
}
