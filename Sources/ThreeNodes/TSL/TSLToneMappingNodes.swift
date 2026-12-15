import CoreGraphics
import Foundation
import ThreeMath

@MainActor
private func toneMappingMatrix3(
    _ r0: (CGFloat, CGFloat, CGFloat),
    _ r1: (CGFloat, CGFloat, CGFloat),
    _ r2: (CGFloat, CGFloat, CGFloat),
) -> Matrix3 {
    Matrix3(
        r0.0,
        r0.1,
        r0.2,
        r1.0,
        r1.1,
        r1.2,
        r2.0,
        r2.1,
        r2.2,
    )
}

@MainActor
private func toneMappingMatrix3(
    columns c0: (CGFloat, CGFloat, CGFloat),
    _ c1: (CGFloat, CGFloat, CGFloat),
    _ c2: (CGFloat, CGFloat, CGFloat),
) -> Matrix3 {
    var matrix = Matrix3()
    matrix.elements = [
        c0.0, c0.1, c0.2,
        c1.0, c1.1, c1.2,
        c2.0, c2.1, c2.2,
    ]
    return matrix
}

/// Applies linear tone mapping with exposure.
///
/// ```js
/// const color = linearToneMapping( vec3( 0.25 ), float( 2 ) );
/// ```
///
/// ```swift
/// let color = linearToneMapping(vec3(0.25, 0.25, 0.25), float(2))
/// ```
@MainActor
public func linearToneMapping(_ color: Node, _ exposure: Node) -> Node {
    let c = vec3(color)
    return c.mul(exposure).clamp(0.0, 1.0)
}

/// Applies Reinhard tone mapping with exposure.
///
/// ```js
/// const color = reinhardToneMapping( vec3( 3 ), float( 1 ) );
/// ```
///
/// ```swift
/// let color = reinhardToneMapping(vec3(3, 3, 3), float(1))
/// ```
@MainActor
public func reinhardToneMapping(_ color: Node, _ exposure: Node) -> Node {
    let c = vec3(color).mul(exposure)
    return c.div(c.add(1.0)).clamp(0.0, 1.0)
}

/// Applies Cineon tone mapping with exposure.
///
/// ```js
/// const color = cineonToneMapping( vec3( 0.204 ), float( 1 ) );
/// ```
///
/// ```swift
/// let color = cineonToneMapping(vec3(0.204, 0.204, 0.204), float(1))
/// ```
@MainActor
public func cineonToneMapping(_ color: Node, _ exposure: Node) -> Node {
    let c = vec3(color).mul(exposure).sub(0.004).max(0.0)
    let a = c.mul(c.mul(6.2).add(0.5))
    let b = c.mul(c.mul(6.2).add(1.7)).add(0.06)
    return a.div(b).pow(2.2)
}

/// Applies ACES filmic tone mapping with exposure.
///
/// ```js
/// const color = acesFilmicToneMapping( vec3( 0.18 ), float( 1 ) );
/// ```
///
/// ```swift
/// let color = acesFilmicToneMapping(vec3(0.18, 0.18, 0.18), float(1))
/// ```
@MainActor
public func acesFilmicToneMapping(_ color: Node, _ exposure: Node) -> Node {
    let inputMatrix = mat3(
        toneMappingMatrix3(
            (0.59719, 0.35458, 0.04823),
            (0.07600, 0.90834, 0.01566),
            (0.02840, 0.13383, 0.83777),
        )
    )
    let outputMatrix = mat3(
        toneMappingMatrix3(
            (1.60475, -0.53108, -0.07367),
            (-0.10208, 1.10813, -0.00605),
            (-0.00327, -0.07276, 1.07602),
        )
    )

    var result = vec3(color).mul(exposure).div(0.6)
    result = inputMatrix.mul(result)
    result = rrtAndODTFit(result)
    result = outputMatrix.mul(result)
    return result.clamp(0.0, 1.0)
}

@MainActor
private func rrtAndODTFit(_ color: Node) -> Node {
    let a = color.mul(color.add(0.0245786)).sub(0.000090537)
    let b = color.mul(color.mul(0.983729).add(0.4329510)).add(0.238081)
    return a.div(b)
}

/// Applies AgX tone mapping with exposure.
///
/// ```js
/// const color = agxToneMapping( vec3( 0.18 ), float( 1 ) );
/// ```
///
/// ```swift
/// let color = agxToneMapping(vec3(0.18, 0.18, 0.18), float(1))
/// ```
@MainActor
public func agxToneMapping(_ color: Node, _ exposure: Node) -> Node {
    let linearRec2020ToLinearSRGB = mat3(
        toneMappingMatrix3(
            columns: (1.6605, -0.1246, -0.0182),
            (-0.5876, 1.1329, -0.1006),
            (-0.0728, -0.0083, 1.1187),
        )
    )
    let linearSRGBToLinearRec2020 = mat3(
        toneMappingMatrix3(
            columns: (0.6274, 0.0691, 0.0164),
            (0.3293, 0.9195, 0.0880),
            (0.0433, 0.0113, 0.8956),
        )
    )
    let agxInsetMatrix = mat3(
        toneMappingMatrix3(
            columns: (0.856627153315983, 0.137318972929847, 0.11189821299995),
            (0.0951212405381588, 0.761241990602591, 0.0767994186031903),
            (0.0482516061458583, 0.101439036467562, 0.811302368396859),
        )
    )
    let agxOutsetMatrix = mat3(
        toneMappingMatrix3(
            columns: (1.1271005818144368, -0.1413297634984383, -0.14132976349843826),
            (-0.11060664309660323, 1.157823702216272, -0.11060664309660294),
            (-0.016493938717834573, -0.016493938717834257, 1.2519364065950405),
        )
    )
    let agxMinEv = float(-12.47393)
    let agxMaxEv = float(4.026069)

    var result = vec3(color).mul(exposure)
    result = linearSRGBToLinearRec2020.mul(result)
    result = agxInsetMatrix.mul(result)
    result = result.max(1e-10)
    result = log2(result)
    result = result.sub(agxMinEv).div(agxMaxEv.sub(agxMinEv))
    result = result.clamp(0.0, 1.0)
    result = agxDefaultContrastApprox(result)
    result = agxOutsetMatrix.mul(result)
    result = result.max(0.0).pow(vec3(2.2, 2.2, 2.2))
    result = linearRec2020ToLinearSRGB.mul(result)
    return result.clamp(0.0, 1.0)
}

@MainActor
private func agxDefaultContrastApprox(_ x: Node) -> Node {
    let x2 = x.mul(x)
    let x4 = x2.mul(x2)
    let term1 = float(15.5).mul(x4.mul(x2))
    let term2 = float(40.14).mul(x4.mul(x))
    let term3 = float(31.96).mul(x4)
    let term4 = float(6.868).mul(x2.mul(x))
    let term5 = float(0.4298).mul(x2)
    let term6 = float(0.1191).mul(x)
    return term1.sub(term2).add(term3.sub(term4).add(term5.add(term6.sub(0.00232))))
}

/// Applies neutral tone mapping with exposure.
///
/// ```js
/// const color = neutralToneMapping( vec3( 0.1, 0.2, 0.3 ), float( 1 ) );
/// ```
///
/// ```swift
/// let color = neutralToneMapping(vec3(0.1, 0.2, 0.3), float(1))
/// ```
@MainActor
public func neutralToneMapping(_ color: Node, _ exposure: Node) -> Node {
    let startCompression = float(0.8 - 0.04)
    let desaturation = float(0.15)

    let c = vec3(color).mul(exposure)
    let x = c.r.min(c.g.min(c.b))
    let offset = select(
        x.lessThan(0.08),
        x.sub(float(6.25).mul(x.mul(x))),
        float(0.04),
    )
    let offsetColor = c.sub(offset)
    let peak = offsetColor.r.max(offsetColor.g.max(offsetColor.b))

    let d = float(1).sub(startCompression)
    let newPeak = oneMinus(d.mul(d).div(peak.add(d.sub(startCompression))))
    let compressed = offsetColor.mul(newPeak.div(peak))
    let g = oneMinus(float(1).div(desaturation.mul(peak.sub(newPeak)).add(1.0)))
    let mixed = mix(compressed, vec3(newPeak), g)

    return select(peak.lessThan(startCompression), offsetColor, mixed)
}
