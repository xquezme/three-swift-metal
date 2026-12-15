import CoreGraphics
import Foundation
import ThreeMath

@MainActor
private func defaultLuminanceCoefficients(_ colorSpace: ColorSpace = ColorManagement.workingColorSpace) -> Node {
    var target = Vector3()
    ColorManagement.getLuminanceCoefficients(&target, colorSpace)
    return vec3(target)
}

/// Computes the luminance of an RGB color.
///
/// ```js
/// const value = luminance( vec3( 1, 0, 0 ), vec3( 0.2126, 0.7152, 0.0722 ) );
/// ```
///
/// ```swift
/// let value = luminance(vec3(1, 0, 0), vec3(0.2126, 0.7152, 0.0722))
/// ```
@MainActor
public func luminance(_ color: Node, _ luminanceCoefficients: Node? = nil) -> Node {
    let coefficients = luminanceCoefficients ?? defaultLuminanceCoefficients()
    return dot(color, coefficients)
}

/// Computes the grayscale luminance of an RGB color.
///
/// ```js
/// const gray = grayscale( vec3( 1, 0, 0 ) );
/// ```
///
/// ```swift
/// let gray = grayscale(vec3(1, 0, 0))
/// ```
@MainActor
public func grayscale(_ color: Node, _ luminanceCoefficients: Node? = nil) -> Node {
    let c = vec3(color)
    let coefficients = luminanceCoefficients ?? defaultLuminanceCoefficients()
    return luminance(c.rgb, coefficients)
}

/// Super-saturates or desaturates an RGB color.
///
/// ```js
/// const result = saturation( colorNode, float( 0 ) );
/// ```
///
/// ```swift
/// let result = saturation(colorNode, float(0))
/// ```
@MainActor
public func saturation(
    _ color: Node,
    _ adjustment: Node? = nil,
    _ luminanceCoefficients: Node? = nil,
) -> Node {
    let c = vec3(color)
    let adj = adjustment ?? float(1)
    let coefficients = luminanceCoefficients ?? defaultLuminanceCoefficients()
    return mix(luminance(c.rgb, coefficients), c.rgb, adj).max(0.0)
}

/// Selectively enhances the intensity of less saturated RGB colors.
///
/// ```js
/// const result = vibrance( vec3( 0.2, 0.5, 0.8 ), float( 0.5 ) );
/// ```
///
/// ```swift
/// let result = vibrance(vec3(0.2, 0.5, 0.8), float(0.5))
/// ```
@MainActor
public func vibrance(_ color: Node, _ adjustment: Node? = nil) -> Node {
    let c = vec3(color)
    let adj = adjustment ?? float(0)
    let average = c.r.add(c.g).add(c.b).div(3.0)
    let mx = c.r.max(c.g.max(c.b))
    let amt = mx.sub(average).mul(adj).mul(-3.0)
    return mix(c.rgb, mx, amt).max(0.0)
}

/// Rotates the hue of an RGB color by an angle in radians.
///
/// ```js
/// const rotated = hue( colorNode, float( Math.PI ) );
/// ```
///
/// ```swift
/// let rotated = hue(colorNode, float(CGFloat.pi))
/// ```
@MainActor
public func hue(_ color: Node, _ adjustment: Node? = nil) -> Node {
    let c = vec3(color)
    let adj = adjustment ?? float(1)
    let k = vec3(0.57735, 0.57735, 0.57735)
    let cosAngle = adj.cos()
    let sinAngle = adj.sin()
    let rotated = c.rgb.mul(cosAngle).add(
        k.cross(c.rgb).mul(sinAngle).add(
            k.mul(dot(k, c.rgb).mul(cosAngle.oneMinus()))
        )
    )
    return rotated.max(0.0)
}

/// Applies a Color Decision List (CDL) grade to an RGBA color.
///
/// ```js
/// const graded = cdl( colorNode, vec3( 1 ), vec3( 0 ), vec3( 1 ), float( 1 ) );
/// ```
///
/// ```swift
/// let graded = cdl(colorNode, vec3(1, 1, 1), vec3(0, 0, 0), vec3(1, 1, 1), float(1))
/// ```
@MainActor
public func cdl(
    _ color: Node,
    _ slope: Node? = nil,
    _ offset: Node? = nil,
    _ power: Node? = nil,
    _ saturation: Node? = nil,
    _ luminanceCoefficients: Node? = nil,
) -> Node {
    let c = vec4(color)
    let slopeNode = vec3(slope ?? vec3(1, 1, 1))
    let offsetNode = vec3(offset ?? vec3(0, 0, 0))
    let powerNode = vec3(power ?? vec3(1, 1, 1))
    let saturationNode = saturation ?? float(1)
    let coefficients = vec3(luminanceCoefficients ?? defaultLuminanceCoefficients(LinearSRGBColorSpace))

    let luma = dot(c.rgb, coefficients)
    let v = c.rgb.mul(slopeNode).add(offsetNode).max(0.0)
    let pv = v.pow(powerNode)
    let vr = select(v.x.greaterThan(0.0), pv.x, v.x)
    let vg = select(v.y.greaterThan(0.0), pv.y, v.y)
    let vb = select(v.z.greaterThan(0.0), pv.z, v.z)
    let graded = vec3(vr, vg, vb)
    let saturated = luma.add(graded.sub(luma).mul(saturationNode)).max(0.0)

    return vec4(saturated, c.a)
}

/// Posterizes a value into a smaller number of steps.
///
/// ```js
/// const result = posterize( float( 0.37 ), float( 4 ) );
/// ```
///
/// ```swift
/// let result = posterize(float(0.37), float(4))
/// ```
@MainActor
public func posterize(_ source: Node, _ steps: Node) -> Node {
    source.mul(steps).floor().div(steps)
}

/// Remaps a value from one range into another range.
///
/// ```js
/// const result = remap( float( 0.4 ), float( 0.3 ), float( 0.5 ) );
/// ```
///
/// ```swift
/// let result = remap(float(0.4), float(0.3), float(0.5))
/// ```
@MainActor
public func remap(
    _ node: Node,
    _ inLowNode: Node,
    _ inHighNode: Node,
    _ outLowNode: Node? = nil,
    _ outHighNode: Node? = nil,
) -> Node {
    let outLow = outLowNode ?? float(0)
    let outHigh = outHighNode ?? float(1)
    let t = node.sub(inLowNode).div(inHighNode.sub(inLowNode))
    return t.mul(outHigh.sub(outLow)).add(outLow)
}

/// Remaps a value from one range into another range and clamps the result.
///
/// ```js
/// const result = remapClamp( float( 20 ), float( 0 ), float( 10 ), float( 0 ), float( 1 ) );
/// ```
///
/// ```swift
/// let result = remapClamp(float(20), float(0), float(10), float(0), float(1))
/// ```
@MainActor
public func remapClamp(
    _ node: Node,
    _ inLowNode: Node,
    _ inHighNode: Node,
    _ outLowNode: Node? = nil,
    _ outHighNode: Node? = nil,
) -> Node {
    let outLow = outLowNode ?? float(0)
    let outHigh = outHighNode ?? float(1)
    let t = node.sub(inLowNode).div(inHighNode.sub(inLowNode)).clamp(0.0, 1.0)
    return t.mul(outHigh.sub(outLow)).add(outLow)
}

/// Remaps the unit interval with a gain shape controlled by `k`.
///
/// ```js
/// const result = gain( float( 0.2 ), float( 1 ) );
/// ```
///
/// ```swift
/// let result = gain(float(0.2), float(1))
/// ```
@MainActor
public func gain(_ x: Node, _ k: Node) -> Node {
    let lower = x.mul(2.0).pow(k).mul(0.5)
    let upper = oneMinus(oneMinus(x).mul(2.0).pow(k).mul(0.5))
    return select(x.lessThan(0.5), lower, upper)
}

/// Remaps the unit interval with independent control of each side of the curve.
///
/// ```js
/// const result = pcurve( float( 0.3 ), float( 2 ), float( 3 ) );
/// ```
///
/// ```swift
/// let result = pcurve(float(0.3), float(2), float(3))
/// ```
@MainActor
public func pcurve(_ x: Node, _ a: Node, _ b: Node) -> Node {
    let xa = x.pow(a)
    let denominator = xa.add(oneMinus(x).pow(b))
    return xa.div(denominator).pow(float(1).div(a))
}
