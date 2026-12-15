import CoreGraphics
import Foundation
import ThreeMath

/// Returns a componentwise step mask that is `1` where `x >= edge`.
///
/// `MathNode` emits `step` operands in reverse order. Passing the value first keeps the
/// generated MSL call in the standard `step(edge, x)` order.
@MainActor
func tslComponentStep(_ edge: CGFloat, _ x: Node) -> Node {
    MathNode(MathNode.step, float(edge), x)
}

/// Converts an sRGB color to linear-sRGB.
///
/// ```js
/// const linear = sRGBTransferEOTF( vec3( 0.5 ) );
/// ```
///
/// ```swift
/// let linear = sRGBTransferEOTF(vec3(0.5, 0.5, 0.5))
/// ```
@MainActor
public func sRGBTransferEOTF(_ color: Node) -> Node {
    let c = vec3(color)
    let a = c.mul(0.9478672986).add(0.0521327014).pow(2.4)
    let b = c.mul(0.0773993808)
    let factor = oneMinus(tslComponentStep(0.04045, c))
    return mix(a, b, factor)
}

/// Converts a linear-sRGB color to sRGB.
///
/// ```js
/// const encoded = sRGBTransferOETF( vec3( 0.21404114 ) );
/// ```
///
/// ```swift
/// let encoded = sRGBTransferOETF(vec3(0.21404114, 0.21404114, 0.21404114))
/// ```
@MainActor
public func sRGBTransferOETF(_ color: Node) -> Node {
    let c = vec3(color)
    let a = c.pow(0.41666).mul(1.055).sub(0.055)
    let b = c.mul(12.92)
    let factor = oneMinus(tslComponentStep(0.0031308, c))
    return mix(a, b, factor)
}

/// Converts a color node from one color space to another.
///
/// ```js
/// const linear = convertColorSpace( colorNode, SRGBColorSpace, LinearSRGBColorSpace );
/// ```
///
/// ```swift
/// let linear = convertColorSpace(colorNode, SRGBColorSpace, LinearSRGBColorSpace)
/// ```
@MainActor
public func convertColorSpace(
    _ node: Node,
    _ sourceColorSpace: ColorSpace,
    _ targetColorSpace: ColorSpace,
) -> Node {
    colorSpaceNode(node, sourceColorSpace, targetColorSpace)
}

/// Converts a color node from the working color space to a target color space.
///
/// ```js
/// const output = workingToColorSpace( colorNode, SRGBColorSpace );
/// ```
///
/// ```swift
/// let output = workingToColorSpace(colorNode, SRGBColorSpace)
/// ```
@MainActor
public func workingToColorSpace(_ node: Node, _ targetColorSpace: ColorSpace) -> Node {
    colorSpaceNode(node, ColorManagement.workingColorSpace, targetColorSpace)
}

/// Converts a color node from a source color space to the working color space.
///
/// ```js
/// const working = colorSpaceToWorking( colorNode, SRGBColorSpace );
/// ```
///
/// ```swift
/// let working = colorSpaceToWorking(colorNode, SRGBColorSpace)
/// ```
@MainActor
public func colorSpaceToWorking(_ node: Node, _ sourceColorSpace: ColorSpace) -> Node {
    colorSpaceNode(node, sourceColorSpace, ColorManagement.workingColorSpace)
}

@MainActor
private func colorSpaceNode(_ node: Node, _ source: ColorSpace, _ target: ColorSpace) -> Node {
    if !ColorManagement.enabled
        || source == target
        || source == NoColorSpace
        || target == NoColorSpace
    {
        return node
    }

    var outputNode = node

    if ColorManagement.getTransfer(source) == SRGBTransfer {
        outputNode = vec4(sRGBTransferEOTF(outputNode.rgb), outputNode.a)
    }

    if ColorManagement.getPrimaries(source) != ColorManagement.getPrimaries(target) {
        var matrix = Matrix3()
        ColorManagement._getMatrix(&matrix, source, target)
        outputNode = vec4(mat3(matrix).mul(outputNode.rgb), outputNode.a)
    }

    if ColorManagement.getTransfer(target) == SRGBTransfer {
        outputNode = vec4(sRGBTransferOETF(outputNode.rgb), outputNode.a)
    }

    return outputNode
}
