import Foundation

/// Darkens a base color using a blend color with a color-burn blend mode.
///
/// ```js
/// const result = blendBurn( baseColor, blendColor );
/// ```
///
/// ```swift
/// let result = blendBurn(baseColor, blendColor)
/// ```
@MainActor
public func blendBurn(_ base: Node, _ blend: Node) -> Node {
    let b = vec3(base)
    let e = vec3(blend)
    return b.oneMinus().div(e).min(1.0).oneMinus()
}

/// Lightens a base color using a blend color with a color-dodge blend mode.
///
/// ```js
/// const result = blendDodge( baseColor, blendColor );
/// ```
///
/// ```swift
/// let result = blendDodge(baseColor, blendColor)
/// ```
@MainActor
public func blendDodge(_ base: Node, _ blend: Node) -> Node {
    let b = vec3(base)
    let e = vec3(blend)
    return b.div(e.oneMinus()).min(1.0)
}

/// Lightens a base color using a blend color with a screen blend mode.
///
/// ```js
/// const result = blendScreen( baseColor, blendColor );
/// ```
///
/// ```swift
/// let result = blendScreen(baseColor, blendColor)
/// ```
@MainActor
public func blendScreen(_ base: Node, _ blend: Node) -> Node {
    let b = vec3(base)
    let e = vec3(blend)
    return b.oneMinus().mul(e.oneMinus()).oneMinus()
}

/// Increases contrast using a blend color with an overlay blend mode.
///
/// ```js
/// const result = blendOverlay( baseColor, blendColor );
/// ```
///
/// ```swift
/// let result = blendOverlay(baseColor, blendColor)
/// ```
@MainActor
public func blendOverlay(_ base: Node, _ blend: Node) -> Node {
    let b = vec3(base)
    let e = vec3(blend)
    let multiply = b.mul(2.0).mul(e)
    let screen = b.oneMinus().mul(2.0).mul(e.oneMinus()).oneMinus()
    return mix(multiply, screen, tslComponentStep(0.5, b))
}

/// Composites two RGBA colors with normal alpha blending.
///
/// ```js
/// const result = blendColor( baseColor, blendColor );
/// ```
///
/// ```swift
/// let result = blendColor(baseColor, blendColor)
/// ```
@MainActor
public func blendColor(_ base: Node, _ blend: Node) -> Node {
    let b = vec4(base)
    let e = vec4(blend)
    let outAlpha = e.a.add(b.a.mul(e.a.oneMinus()))
    let rgb = e.rgb.mul(e.a).add(b.rgb.mul(b.a).mul(e.a.oneMinus())).div(outAlpha)
    return vec4(rgb, outAlpha)
}
