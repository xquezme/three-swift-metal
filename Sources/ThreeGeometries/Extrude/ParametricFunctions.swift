import CoreGraphics
import Foundation
import ThreeMath

/// Parametric surface functions for `ParametricGeometry`.
///
/// ```js
/// const geometry = new ParametricGeometry( ParametricFunctions.klein, 10, 10 );
/// ```
///
/// ```swift
/// let geometry = ParametricGeometry(ParametricFunctions.klein, 10, 10)
/// ```
public enum ParametricFunctions: Sendable {
    /// Returns a point on a Klein bottle.
    public static func klein(_ u: CGFloat, _ v: CGFloat) -> Vector3 {
        var uu = u * CGFloat.pi
        let vv = v * 2 * CGFloat.pi
        uu *= 2
        let x: CGFloat
        let z: CGFloat
        if uu < CGFloat.pi {
            x = 3 * cos(uu) * (1 + sin(uu)) + (2 * (1 - cos(uu) / 2)) * cos(uu) * cos(vv)
            z = -8 * sin(uu) - 2 * (1 - cos(uu) / 2) * sin(uu) * cos(vv)
        } else {
            x = 3 * cos(uu) * (1 + sin(uu)) + (2 * (1 - cos(uu) / 2)) * cos(vv + CGFloat.pi)
            z = -8 * sin(uu)
        }
        let y = -2 * (1 - cos(uu) / 2) * sin(vv)
        return Vector3(x, y, z)
    }

    /// Returns a point on a flat plane.
    public static func plane(_ u: CGFloat, _ v: CGFloat) -> Vector3 {
        Vector3(u, 0, v)
    }

    /// Returns a point on a flat Möbius strip.
    public static func mobius(_ u: CGFloat, _ t: CGFloat) -> Vector3 {
        let uu = u - 0.5
        let v = 2 * CGFloat.pi * t
        let a: CGFloat = 2
        let x = cos(v) * (a + uu * cos(v / 2))
        let y = sin(v) * (a + uu * cos(v / 2))
        let z = uu * sin(v / 2)
        return Vector3(x, y, z)
    }

    /// Returns a point on a volumetric Möbius strip.
    public static func mobius3d(_ u: CGFloat, _ t: CGFloat) -> Vector3 {
        let uu = u * CGFloat.pi * 2
        let tt = t * 2 * CGFloat.pi
        let phi = uu / 2
        let major: CGFloat = 2.25
        let a: CGFloat = 0.125
        let b: CGFloat = 0.65
        var x = a * cos(tt) * cos(phi) - b * sin(tt) * sin(phi)
        let z = a * cos(tt) * sin(phi) + b * sin(tt) * cos(phi)
        let y = (major + x) * sin(uu)
        x = (major + x) * cos(uu)
        return Vector3(x, y, z)
    }
}
