import CoreGraphics
import Foundation
import ThreeMath

/// NURBS basis and evaluation utilities.
///
/// ```js
/// import * as NURBSUtils from 'three/addons/curves/NURBSUtils.js';
/// ```
///
/// ```swift
/// let span = NURBSUtils.findSpan(3, 0.5, knots)
/// ```
@MainActor
public enum NURBSUtils {
    /// Finds the knot span containing `u`.
    public static func findSpan(_ p: Int, _ u: CGFloat, _ U: [CGFloat]) -> Int {
        let n = U.count - p - 1
        if u >= U[n] { return n - 1 }
        if u <= U[p] { return p }
        var low = p
        var high = n
        var mid = (low + high) / 2
        while u < U[mid] || u >= U[mid + 1] {
            if u < U[mid] { high = mid } else { low = mid }
            mid = (low + high) / 2
        }
        return mid
    }

    /// Calculates the `p + 1` nonzero basis functions.
    public static func calcBasisFunctions(_ span: Int, _ u: CGFloat, _ p: Int, _ U: [CGFloat]) -> [CGFloat] {
        var N = [CGFloat](repeating: 0, count: p + 1)
        var left = [CGFloat](repeating: 0, count: p + 1)
        var right = [CGFloat](repeating: 0, count: p + 1)
        N[0] = 1
        if p == 0 { return N }
        for j in 1...p {
            left[j] = u - U[span + 1 - j]
            right[j] = U[span + j] - u
            var saved: CGFloat = 0
            for r in 0..<j {
                let rv = right[r + 1]
                let lv = left[j - r]
                let temp = N[r] / (rv + lv)
                N[r] = saved + rv * temp
                saved = lv * temp
            }
            N[j] = saved
        }
        return N
    }

    /// Evaluates a homogeneous B-spline curve point.
    public static func calcBSplinePoint(_ p: Int, _ U: [CGFloat], _ P: [Vector4], _ u: CGFloat) -> Vector4 {
        let span = findSpan(p, u, U)
        let N = calcBasisFunctions(span, u, p, U)
        var C = Vector4(0, 0, 0, 0)
        for j in 0...p {
            let point = P[span - p + j]
            let wNj = point.w * N[j]
            C.x += point.x * wNj
            C.y += point.y * wNj
            C.z += point.z * wNj
            C.w += point.w * N[j]
        }
        return C
    }

    /// Calculates basis function derivatives `[n + 1][p + 1]`.
    public static func calcBasisFunctionDerivatives(
        _ span: Int,
        _ u: CGFloat,
        _ p: Int,
        _ n: Int,
        _ U: [CGFloat],
    ) -> [[CGFloat]] {
        var ders = [[CGFloat]](repeating: [CGFloat](repeating: 0, count: p + 1), count: n + 1)
        var ndu = [[CGFloat]](repeating: [CGFloat](repeating: 0, count: p + 1), count: p + 1)
        ndu[0][0] = 1
        var left = [CGFloat](repeating: 0, count: p + 1)
        var right = [CGFloat](repeating: 0, count: p + 1)
        if p >= 1 {
            for j in 1...p {
                left[j] = u - U[span + 1 - j]
                right[j] = U[span + j] - u
                var saved: CGFloat = 0
                for r in 0..<j {
                    let rv = right[r + 1]
                    let lv = left[j - r]
                    ndu[j][r] = rv + lv
                    let temp = ndu[r][j - 1] / ndu[j][r]
                    ndu[r][j] = saved + rv * temp
                    saved = lv * temp
                }
                ndu[j][j] = saved
            }
        }
        for j in 0...p { ders[0][j] = ndu[j][p] }
        for r in 0...p {
            var s1 = 0
            var s2 = 1
            var a = [[CGFloat]](repeating: [CGFloat](repeating: 0, count: p + 1), count: 2)
            a[0][0] = 1
            if n >= 1 {
                for k in 1...n {
                    var d: CGFloat = 0
                    let rk = r - k
                    let pk = p - k
                    if r >= k {
                        a[s2][0] = a[s1][0] / ndu[pk + 1][rk]
                        d = a[s2][0] * ndu[rk][pk]
                    }
                    let j1 = rk >= -1 ? 1 : -rk
                    let j2 = r - 1 <= pk ? k - 1 : p - r
                    if j1 <= j2 {
                        for j in j1...j2 {
                            a[s2][j] = (a[s1][j] - a[s1][j - 1]) / ndu[pk + 1][rk + j]
                            d += a[s2][j] * ndu[rk + j][pk]
                        }
                    }
                    if r <= pk {
                        a[s2][k] = -a[s1][k - 1] / ndu[pk + 1][r]
                        d += a[s2][k] * ndu[r][pk]
                    }
                    ders[k][r] = d
                    let j = s1
                    s1 = s2
                    s2 = j
                }
            }
        }
        var r = CGFloat(p)
        if n >= 1 {
            for k in 1...n {
                for j in 0...p { ders[k][j] *= r }
                r *= CGFloat(p - k)
            }
        }
        return ders
    }

    /// Calculates homogeneous B-spline curve derivatives.
    public static func calcBSplineDerivatives(
        _ p: Int,
        _ U: [CGFloat],
        _ P: [Vector4],
        _ u: CGFloat,
        _ nd: Int,
    ) -> [Vector4] {
        let du = nd < p ? nd : p
        var CK = [Vector4](repeating: Vector4(0, 0, 0, 0), count: nd + 2)
        let span = findSpan(p, u, U)
        let nders = calcBasisFunctionDerivatives(span, u, p, du, U)
        let Pw = P.map { point -> Vector4 in
            let w = point.w
            return Vector4(point.x * w, point.y * w, point.z * w, point.w)
        }
        for k in 0...du {
            var point = Pw[span - p].clone()
            point.multiplyScalar(nders[k][0])
            if p >= 1 {
                for j in 1...p {
                    var term = Pw[span - p + j].clone()
                    term.multiplyScalar(nders[k][j])
                    point.add(term)
                }
            }
            CK[k] = point
        }
        if du + 1 <= nd + 1 {
            for k in du + 1...nd + 1 {
                CK[k] = Vector4(0, 0, 0, 0)
            }
        }
        return CK
    }

    /// Calculates `k! / (i! (k - i)!)`.
    public static func calcKoverI(_ k: Int, _ i: Int) -> CGFloat {
        var nom: CGFloat = 1
        if k >= 2 {
            for j in 2...k { nom *= CGFloat(j) }
        }
        var denom: CGFloat = 1
        if i >= 2 {
            for j in 2...i { denom *= CGFloat(j) }
        }
        if k - i >= 2 {
            for j in 2...(k - i) { denom *= CGFloat(j) }
        }
        return nom / denom
    }

    /// Calculates rational curve derivatives.
    public static func calcRationalCurveDerivatives(_ Pders: [Vector4]) -> [Vector3] {
        let nd = Pders.count
        var Aders: [Vector3] = []
        var wders: [CGFloat] = []
        for point in Pders {
            Aders.append(Vector3(point.x, point.y, point.z))
            wders.append(point.w)
        }
        var CK = [Vector3](repeating: Vector3(), count: nd)
        for k in 0..<nd {
            var v = Aders[k].clone()
            if k >= 1 {
                for i in 1...k {
                    var term = CK[k - i].clone()
                    term.multiplyScalar(calcKoverI(k, i) * wders[i])
                    v.sub(term)
                }
            }
            v.divideScalar(wders[0])
            CK[k] = v
        }
        return CK
    }

    /// Calculates rational NURBS curve derivatives.
    public static func calcNURBSDerivatives(
        _ p: Int,
        _ U: [CGFloat],
        _ P: [Vector4],
        _ u: CGFloat,
        _ nd: Int,
    ) -> [Vector3] {
        calcRationalCurveDerivatives(calcBSplineDerivatives(p, U, P, u, nd))
    }

    /// Evaluates a rational B-spline surface point.
    public static func calcSurfacePoint(
        _ p: Int,
        _ q: Int,
        _ U: [CGFloat],
        _ V: [CGFloat],
        _ P: [[Vector4]],
        _ u: CGFloat,
        _ v: CGFloat,
        _ target: inout Vector3,
    ) {
        let uspan = findSpan(p, u, U)
        let vspan = findSpan(q, v, V)
        let Nu = calcBasisFunctions(uspan, u, p, U)
        let Nv = calcBasisFunctions(vspan, v, q, V)
        var temp = [Vector4](repeating: Vector4(0, 0, 0, 0), count: q + 1)
        for l in 0...q {
            for k in 0...p {
                var point = P[uspan - p + k][vspan - q + l].clone()
                let w = point.w
                point.x *= w
                point.y *= w
                point.z *= w
                point.multiplyScalar(Nu[k])
                temp[l].add(point)
            }
        }
        var Sw = Vector4(0, 0, 0, 0)
        for l in 0...q {
            var term = temp[l].clone()
            term.multiplyScalar(Nv[l])
            Sw.add(term)
        }
        Sw.divideScalar(Sw.w)
        target.set(Sw.x, Sw.y, Sw.z)
    }

    /// Evaluates a rational B-spline volume point.
    public static func calcVolumePoint(
        _ p: Int,
        _ q: Int,
        _ r: Int,
        _ U: [CGFloat],
        _ V: [CGFloat],
        _ W: [CGFloat],
        _ P: [[[Vector4]]],
        _ u: CGFloat,
        _ v: CGFloat,
        _ w: CGFloat,
        _ target: inout Vector3,
    ) {
        let uspan = findSpan(p, u, U)
        let vspan = findSpan(q, v, V)
        let wspan = findSpan(r, w, W)
        let Nu = calcBasisFunctions(uspan, u, p, U)
        let Nv = calcBasisFunctions(vspan, v, q, V)
        let Nw = calcBasisFunctions(wspan, w, r, W)
        var temp = [[Vector4]](repeating: [Vector4](repeating: Vector4(0, 0, 0, 0), count: q + 1), count: r + 1)
        for m in 0...r {
            for l in 0...q {
                for k in 0...p {
                    var point = P[uspan - p + k][vspan - q + l][wspan - r + m].clone()
                    let weight = point.w
                    point.x *= weight
                    point.y *= weight
                    point.z *= weight
                    point.multiplyScalar(Nu[k])
                    temp[m][l].add(point)
                }
            }
        }
        var Sw = Vector4(0, 0, 0, 0)
        for m in 0...r {
            for l in 0...q {
                var term = temp[m][l].clone()
                term.multiplyScalar(Nw[m] * Nv[l])
                Sw.add(term)
            }
        }
        Sw.divideScalar(Sw.w)
        target.set(Sw.x, Sw.y, Sw.z)
    }
}
