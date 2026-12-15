import CoreGraphics
import Foundation

/// A simplex noise generator based on Stefan Gustavson's algorithm.
///
/// ```js
/// const simplex = new SimplexNoise();
/// const value = simplex.noise( 1, 2 );
/// ```
///
/// ```swift
/// let simplex = SimplexNoise()
/// let value = simplex.noise(1, 2)
/// ```
public struct SimplexNoise: Sendable {
    /// The 3D gradient table used by 2D and 3D noise.
    public let grad3: [SIMD3<Double>]

    /// The 4D gradient table used by 4D noise.
    public let grad4: [SIMD4<Double>]

    /// The base permutation table.
    public let p: [Int]

    /// The doubled permutation table.
    public let perm: [Int]

    /// The simplex lookup table for 4D noise.
    public let simplex: [SIMD4<Int>]

    private static let defaultGrad3: [SIMD3<Double>] = [
        SIMD3(1, 1, 0), SIMD3(-1, 1, 0), SIMD3(1, -1, 0), SIMD3(-1, -1, 0),
        SIMD3(1, 0, 1), SIMD3(-1, 0, 1), SIMD3(1, 0, -1), SIMD3(-1, 0, -1),
        SIMD3(0, 1, 1), SIMD3(0, -1, 1), SIMD3(0, 1, -1), SIMD3(0, -1, -1),
    ]

    private static let defaultGrad4: [SIMD4<Double>] = [
        SIMD4(0, 1, 1, 1), SIMD4(0, 1, 1, -1), SIMD4(0, 1, -1, 1), SIMD4(0, 1, -1, -1),
        SIMD4(0, -1, 1, 1), SIMD4(0, -1, 1, -1), SIMD4(0, -1, -1, 1), SIMD4(0, -1, -1, -1),
        SIMD4(1, 0, 1, 1), SIMD4(1, 0, 1, -1), SIMD4(1, 0, -1, 1), SIMD4(1, 0, -1, -1),
        SIMD4(-1, 0, 1, 1), SIMD4(-1, 0, 1, -1), SIMD4(-1, 0, -1, 1), SIMD4(-1, 0, -1, -1),
        SIMD4(1, 1, 0, 1), SIMD4(1, 1, 0, -1), SIMD4(1, -1, 0, 1), SIMD4(1, -1, 0, -1),
        SIMD4(-1, 1, 0, 1), SIMD4(-1, 1, 0, -1), SIMD4(-1, -1, 0, 1), SIMD4(-1, -1, 0, -1),
        SIMD4(1, 1, 1, 0), SIMD4(1, 1, -1, 0), SIMD4(1, -1, 1, 0), SIMD4(1, -1, -1, 0),
        SIMD4(-1, 1, 1, 0), SIMD4(-1, 1, -1, 0), SIMD4(-1, -1, 1, 0), SIMD4(-1, -1, -1, 0),
    ]

    private static let defaultSimplex: [SIMD4<Int>] = [
        SIMD4(0, 1, 2, 3), SIMD4(0, 1, 3, 2), SIMD4(0, 0, 0, 0), SIMD4(0, 2, 3, 1),
        SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(1, 2, 3, 0),
        SIMD4(0, 2, 1, 3), SIMD4(0, 0, 0, 0), SIMD4(0, 3, 1, 2), SIMD4(0, 3, 2, 1),
        SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(1, 3, 2, 0),
        SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0),
        SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0),
        SIMD4(1, 2, 0, 3), SIMD4(0, 0, 0, 0), SIMD4(1, 3, 0, 2), SIMD4(0, 0, 0, 0),
        SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(2, 3, 0, 1), SIMD4(2, 3, 1, 0),
        SIMD4(1, 0, 2, 3), SIMD4(1, 0, 3, 2), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0),
        SIMD4(0, 0, 0, 0), SIMD4(2, 0, 3, 1), SIMD4(0, 0, 0, 0), SIMD4(2, 1, 3, 0),
        SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0),
        SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0),
        SIMD4(2, 0, 1, 3), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0),
        SIMD4(3, 0, 1, 2), SIMD4(3, 0, 2, 1), SIMD4(0, 0, 0, 0), SIMD4(3, 1, 2, 0),
        SIMD4(2, 1, 0, 3), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0), SIMD4(0, 0, 0, 0),
        SIMD4(3, 1, 0, 2), SIMD4(0, 0, 0, 0), SIMD4(3, 2, 0, 1), SIMD4(3, 2, 1, 0),
    ]

    /// Creates a simplex noise generator.
    ///
    /// - Parameter random: A generator that returns values in the range `0..<1`.
    ///   Defaults to `CGFloat.random(in: 0..<1)`.
    public init(random: () -> CGFloat = { CGFloat.random(in: 0..<1) }) {
        grad3 = Self.defaultGrad3
        grad4 = Self.defaultGrad4
        simplex = Self.defaultSimplex
        var table: [Int] = []
        table.reserveCapacity(256)
        for _ in 0..<256 {
            table.append(Int(floor(random() * 256)))
        }
        p = table
        var doubled: [Int] = []
        doubled.reserveCapacity(512)
        for index in 0..<512 {
            doubled.append(table[index & 255])
        }
        perm = doubled
    }

    /// Returns 2D simplex noise at the given point.
    public func noise(_ xin: CGFloat, _ yin: CGFloat) -> CGFloat {
        let squareRootOfThree = CGFloat(3).squareRoot()
        let F2 = 0.5 * (squareRootOfThree - 1.0)
        let s = (xin + yin) * F2
        let i = floor(xin + s)
        let j = floor(yin + s)
        let G2 = (3.0 - squareRootOfThree) / 6.0
        let t = (i + j) * G2
        let X0 = i - t
        let Y0 = j - t
        let x0 = xin - X0
        let y0 = yin - Y0

        let i1: Int
        let j1: Int
        if x0 > y0 {
            i1 = 1
            j1 = 0
        } else {
            i1 = 0
            j1 = 1
        }

        let x1 = x0 - CGFloat(i1) + G2
        let y1 = y0 - CGFloat(j1) + G2
        let x2 = x0 - 1.0 + 2.0 * G2
        let y2 = y0 - 1.0 + 2.0 * G2

        let ii = Int(i) & 255
        let jj = Int(j) & 255
        let gi0 = perm[ii + perm[jj]] % 12
        let gi1 = perm[ii + i1 + perm[jj + j1]] % 12
        let gi2 = perm[ii + 1 + perm[jj + 1]] % 12

        var n0: CGFloat = 0
        var n1: CGFloat = 0
        var n2: CGFloat = 0
        var t0 = 0.5 - x0 * x0 - y0 * y0
        if t0 >= 0 {
            t0 *= t0
            n0 = t0 * t0 * dot2(grad3[gi0], x0, y0)
        }
        var t1 = 0.5 - x1 * x1 - y1 * y1
        if t1 >= 0 {
            t1 *= t1
            n1 = t1 * t1 * dot2(grad3[gi1], x1, y1)
        }
        var t2 = 0.5 - x2 * x2 - y2 * y2
        if t2 >= 0 {
            t2 *= t2
            n2 = t2 * t2 * dot2(grad3[gi2], x2, y2)
        }
        return 70.0 * (n0 + n1 + n2)
    }

    /// Returns 3D simplex noise at the given point.
    public func noise3d(_ xin: CGFloat, _ yin: CGFloat, _ zin: CGFloat) -> CGFloat {
        let F3: CGFloat = 1.0 / 3.0
        let s = (xin + yin + zin) * F3
        let i = floor(xin + s)
        let j = floor(yin + s)
        let k = floor(zin + s)
        let G3: CGFloat = 1.0 / 6.0
        let t = (i + j + k) * G3
        let X0 = i - t
        let Y0 = j - t
        let Z0 = k - t
        let x0 = xin - X0
        let y0 = yin - Y0
        let z0 = zin - Z0

        let i1: Int
        let j1: Int
        let k1: Int
        let i2: Int
        let j2: Int
        let k2: Int
        if x0 >= y0 {
            if y0 >= z0 {
                i1 = 1
                j1 = 0
                k1 = 0
                i2 = 1
                j2 = 1
                k2 = 0
            } else if x0 >= z0 {
                i1 = 1
                j1 = 0
                k1 = 0
                i2 = 1
                j2 = 0
                k2 = 1
            } else {
                i1 = 0
                j1 = 0
                k1 = 1
                i2 = 1
                j2 = 0
                k2 = 1
            }
        } else {
            if y0 < z0 {
                i1 = 0
                j1 = 0
                k1 = 1
                i2 = 0
                j2 = 1
                k2 = 1
            } else if x0 < z0 {
                i1 = 0
                j1 = 1
                k1 = 0
                i2 = 0
                j2 = 1
                k2 = 1
            } else {
                i1 = 0
                j1 = 1
                k1 = 0
                i2 = 1
                j2 = 1
                k2 = 0
            }
        }

        let x1 = x0 - CGFloat(i1) + G3
        let y1 = y0 - CGFloat(j1) + G3
        let z1 = z0 - CGFloat(k1) + G3
        let x2 = x0 - CGFloat(i2) + 2.0 * G3
        let y2 = y0 - CGFloat(j2) + 2.0 * G3
        let z2 = z0 - CGFloat(k2) + 2.0 * G3
        let x3 = x0 - 1.0 + 3.0 * G3
        let y3 = y0 - 1.0 + 3.0 * G3
        let z3 = z0 - 1.0 + 3.0 * G3

        let ii = Int(i) & 255
        let jj = Int(j) & 255
        let kk = Int(k) & 255
        let gi0 = perm[ii + perm[jj + perm[kk]]] % 12
        let gi1 = perm[ii + i1 + perm[jj + j1 + perm[kk + k1]]] % 12
        let gi2 = perm[ii + i2 + perm[jj + j2 + perm[kk + k2]]] % 12
        let gi3 = perm[ii + 1 + perm[jj + 1 + perm[kk + 1]]] % 12

        var n0: CGFloat = 0
        var n1: CGFloat = 0
        var n2: CGFloat = 0
        var n3: CGFloat = 0
        var t0 = 0.6 - x0 * x0 - y0 * y0 - z0 * z0
        if t0 >= 0 {
            t0 *= t0
            n0 = t0 * t0 * dot3(grad3[gi0], x0, y0, z0)
        }
        var t1 = 0.6 - x1 * x1 - y1 * y1 - z1 * z1
        if t1 >= 0 {
            t1 *= t1
            n1 = t1 * t1 * dot3(grad3[gi1], x1, y1, z1)
        }
        var t2 = 0.6 - x2 * x2 - y2 * y2 - z2 * z2
        if t2 >= 0 {
            t2 *= t2
            n2 = t2 * t2 * dot3(grad3[gi2], x2, y2, z2)
        }
        var t3 = 0.6 - x3 * x3 - y3 * y3 - z3 * z3
        if t3 >= 0 {
            t3 *= t3
            n3 = t3 * t3 * dot3(grad3[gi3], x3, y3, z3)
        }
        return 32.0 * (n0 + n1 + n2 + n3)
    }

    /// Returns 4D simplex noise at the given point.
    public func noise4d(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> CGFloat {
        let squareRootOfFive = CGFloat(5).squareRoot()
        let F4 = (squareRootOfFive - 1.0) / 4.0
        let G4 = (5.0 - squareRootOfFive) / 20.0
        let s = (x + y + z + w) * F4
        let i = floor(x + s)
        let j = floor(y + s)
        let k = floor(z + s)
        let l = floor(w + s)
        let t = (i + j + k + l) * G4
        let X0 = i - t
        let Y0 = j - t
        let Z0 = k - t
        let W0 = l - t
        let x0 = x - X0
        let y0 = y - Y0
        let z0 = z - Z0
        let w0 = w - W0

        let c1: Int = x0 > y0 ? 32 : 0
        let c2: Int = x0 > z0 ? 16 : 0
        let c3: Int = y0 > z0 ? 8 : 0
        let c4: Int = x0 > w0 ? 4 : 0
        let c5: Int = y0 > w0 ? 2 : 0
        let c6: Int = z0 > w0 ? 1 : 0
        let c = c1 + c2 + c3 + c4 + c5 + c6
        let row = simplex[c]

        let i1 = row[0] >= 3 ? 1 : 0
        let j1 = row[1] >= 3 ? 1 : 0
        let k1 = row[2] >= 3 ? 1 : 0
        let l1 = row[3] >= 3 ? 1 : 0
        let i2 = row[0] >= 2 ? 1 : 0
        let j2 = row[1] >= 2 ? 1 : 0
        let k2 = row[2] >= 2 ? 1 : 0
        let l2 = row[3] >= 2 ? 1 : 0
        let i3 = row[0] >= 1 ? 1 : 0
        let j3 = row[1] >= 1 ? 1 : 0
        let k3 = row[2] >= 1 ? 1 : 0
        let l3 = row[3] >= 1 ? 1 : 0

        let x1 = x0 - CGFloat(i1) + G4
        let y1 = y0 - CGFloat(j1) + G4
        let z1 = z0 - CGFloat(k1) + G4
        let w1 = w0 - CGFloat(l1) + G4
        let x2 = x0 - CGFloat(i2) + 2.0 * G4
        let y2 = y0 - CGFloat(j2) + 2.0 * G4
        let z2 = z0 - CGFloat(k2) + 2.0 * G4
        let w2 = w0 - CGFloat(l2) + 2.0 * G4
        let x3 = x0 - CGFloat(i3) + 3.0 * G4
        let y3 = y0 - CGFloat(j3) + 3.0 * G4
        let z3 = z0 - CGFloat(k3) + 3.0 * G4
        let w3 = w0 - CGFloat(l3) + 3.0 * G4
        let x4 = x0 - 1.0 + 4.0 * G4
        let y4 = y0 - 1.0 + 4.0 * G4
        let z4 = z0 - 1.0 + 4.0 * G4
        let w4 = w0 - 1.0 + 4.0 * G4

        let ii = Int(i) & 255
        let jj = Int(j) & 255
        let kk = Int(k) & 255
        let ll = Int(l) & 255
        let gi0 = perm[ii + perm[jj + perm[kk + perm[ll]]]] % 32
        let gi1 = perm[ii + i1 + perm[jj + j1 + perm[kk + k1 + perm[ll + l1]]]] % 32
        let gi2 = perm[ii + i2 + perm[jj + j2 + perm[kk + k2 + perm[ll + l2]]]] % 32
        let gi3 = perm[ii + i3 + perm[jj + j3 + perm[kk + k3 + perm[ll + l3]]]] % 32
        let gi4 = perm[ii + 1 + perm[jj + 1 + perm[kk + 1 + perm[ll + 1]]]] % 32

        var n0: CGFloat = 0
        var n1: CGFloat = 0
        var n2: CGFloat = 0
        var n3: CGFloat = 0
        var n4: CGFloat = 0
        var t0 = 0.6 - x0 * x0 - y0 * y0 - z0 * z0 - w0 * w0
        if t0 >= 0 {
            t0 *= t0
            n0 = t0 * t0 * dot4(grad4[gi0], x0, y0, z0, w0)
        }
        var t1 = 0.6 - x1 * x1 - y1 * y1 - z1 * z1 - w1 * w1
        if t1 >= 0 {
            t1 *= t1
            n1 = t1 * t1 * dot4(grad4[gi1], x1, y1, z1, w1)
        }
        var t2 = 0.6 - x2 * x2 - y2 * y2 - z2 * z2 - w2 * w2
        if t2 >= 0 {
            t2 *= t2
            n2 = t2 * t2 * dot4(grad4[gi2], x2, y2, z2, w2)
        }
        var t3 = 0.6 - x3 * x3 - y3 * y3 - z3 * z3 - w3 * w3
        if t3 >= 0 {
            t3 *= t3
            n3 = t3 * t3 * dot4(grad4[gi3], x3, y3, z3, w3)
        }
        var t4 = 0.6 - x4 * x4 - y4 * y4 - z4 * z4 - w4 * w4
        if t4 >= 0 {
            t4 *= t4
            n4 = t4 * t4 * dot4(grad4[gi4], x4, y4, z4, w4)
        }
        return 27.0 * (n0 + n1 + n2 + n3 + n4)
    }

    private func dot2(_ g: SIMD3<Double>, _ x: CGFloat, _ y: CGFloat) -> CGFloat {
        g[0] * x + g[1] * y
    }

    private func dot3(_ g: SIMD3<Double>, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
        g[0] * x + g[1] * y + g[2] * z
    }

    private func dot4(_ g: SIMD4<Double>, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> CGFloat {
        g[0] * x + g[1] * y + g[2] * z + g[3] * w
    }
}
