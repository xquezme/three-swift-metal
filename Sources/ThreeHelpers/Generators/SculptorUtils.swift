import CoreGraphics
import Foundation
import ThreeMath

/// Geometry and intersection helpers used by sculpting tools.
///
/// ```js
/// const t = SculptorUtils.intersectionRayTriangle( origin, direction, a, b, c, hit );
/// ```
///
/// ```swift
/// let t = SculptorUtils.intersectionRayTriangle(origin, direction, a, b, c, &hit)
/// ```
@MainActor
public enum SculptorUtils {
    /// Sentinel triangle index.
    public static let TRI_INDEX: UInt32 = 4_294_967_295
    /// Maximum flag value.
    public static let MAX_FLAG: Int32 = 0x7fff_ffff

    private static var memoryBufferSize = 100_000

    /// Returns a reusable memory buffer size, growing it when required.
    public static func getMemory(_ byteLength: Int) -> Int {
        if memoryBufferSize < byteLength {
            memoryBufferSize = max(byteLength, memoryBufferSize * 2)
        }
        return memoryBufferSize
    }

    /// Replaces the first element equal to `oldValue`.
    public static func replaceElement<T: Equatable>(_ array: inout [T], _ oldValue: T, _ newValue: T) {
        for index in array.indices where array[index] == oldValue {
            array[index] = newValue
            return
        }
    }

    /// Removes the first occurrence of `value` by swapping with the last element.
    public static func removeElement<T: Equatable>(_ array: inout [T], _ value: T) {
        for index in array.indices where array[index] == value {
            array[index] = array[array.count - 1]
            array.removeLast()
            return
        }
    }

    /// Sorts and removes consecutive duplicate integers.
    public static func tidy(_ array: inout [Int]) {
        guard array.count >= 2 else { return }
        array.sort()
        var writeIndex = 1
        for index in 1..<array.count where array[writeIndex - 1] != array[index] {
            array[writeIndex] = array[index]
            writeIndex += 1
        }
        array.removeLast(array.count - writeIndex)
    }

    /// Returns the squared distance between two points.
    public static func sqrDist(_ a: Vector3, _ b: Vector3) -> CGFloat {
        let dx = a.x - b.x
        let dy = a.y - b.y
        let dz = a.z - b.z
        return dx * dx + dy * dy + dz * dz
    }

    /// Intersects a ray with a triangle and returns the ray distance, or `-1`.
    public static func intersectionRayTriangle(
        _ origin: Vector3,
        _ direction: Vector3,
        _ v1: Vector3,
        _ v2: Vector3,
        _ v3: Vector3,
        _ vertInter: inout Vector3,
    ) -> CGFloat {
        let eps: CGFloat = 1e-15
        let edge1 = Vector3(v2.x - v1.x, v2.y - v1.y, v2.z - v1.z)
        let edge2 = Vector3(v3.x - v1.x, v3.y - v1.y, v3.z - v1.z)
        let edge1Scale = max(abs(edge1.x), max(abs(edge1.y), abs(edge1.z)))
        let edge2Scale = max(abs(edge2.x), max(abs(edge2.y), abs(edge2.z)))
        let dirScale = max(abs(direction.x), max(abs(direction.y), abs(direction.z)))
        if edge1Scale == 0 || edge2Scale == 0 || dirScale == 0 || !edge1Scale.isFinite || !edge2Scale.isFinite
            || !dirScale.isFinite
        {
            return -1
        }
        let scaledEdge1 = Vector3(edge1.x / edge1Scale, edge1.y / edge1Scale, edge1.z / edge1Scale)
        let scaledEdge2 = Vector3(edge2.x / edge2Scale, edge2.y / edge2Scale, edge2.z / edge2Scale)
        let scaledDir = Vector3(direction.x / dirScale, direction.y / dirScale, direction.z / dirScale)
        let pvec = Vector3(
            scaledDir.y * scaledEdge2.z - scaledDir.z * scaledEdge2.y,
            scaledDir.z * scaledEdge2.x - scaledDir.x * scaledEdge2.z,
            scaledDir.x * scaledEdge2.y - scaledDir.y * scaledEdge2.x,
        )
        let det = scaledEdge1.dot(pvec)
        let detScale = scaledEdge1.length() * scaledEdge2.length() * scaledDir.length()
        if abs(det) <= eps * detScale { return -1 }
        let invDet = 1 / det
        var tvec = Vector3(origin.x - v1.x, origin.y - v1.y, origin.z - v1.z)
        let translationScale = max(abs(tvec.x), max(abs(tvec.y), abs(tvec.z)))
        if !translationScale.isFinite { return -1 }
        if translationScale != 0 {
            tvec = Vector3(tvec.x / translationScale, tvec.y / translationScale, tvec.z / translationScale)
        }
        let u = tvec.dot(pvec) * invDet * translationScale / edge1Scale
        if u < -eps || u > 1 + eps { return -1 }
        let qvec = Vector3(
            tvec.y * scaledEdge1.z - tvec.z * scaledEdge1.y,
            tvec.z * scaledEdge1.x - tvec.x * scaledEdge1.z,
            tvec.x * scaledEdge1.y - tvec.y * scaledEdge1.x,
        )
        let v = scaledDir.dot(qvec) * invDet * translationScale / edge2Scale
        if v < -eps || u + v > 1 + eps { return -1 }
        let t = scaledEdge2.dot(qvec) * invDet * translationScale / dirScale
        if t < -eps { return -1 }
        vertInter.set(
            origin.x + direction.x * t,
            origin.y + direction.y * t,
            origin.z + direction.z * t,
        )
        return t
    }

    /// Returns whether the distance from a point to a triangle is below a squared radius.
    public static func triangleInsideSphere(
        _ point: Vector3,
        _ radiusSquared: CGFloat,
        _ v1: Vector3,
        _ v2: Vector3,
        _ v3: Vector3,
    ) -> Bool {
        distanceSqToTriangle(point, v1, v2, v3) < radiusSquared
    }

    /// Returns the quadratic falloff weight for a distance in `0...1`.
    public static func falloff(_ dist: CGFloat) -> CGFloat {
        let d2 = dist * dist
        return 3 * d2 * d2 - 4 * d2 * dist + 1
    }

    private static func distanceSqToSegment(_ point: Vector3, _ v1: Vector3, _ v2: Vector3) -> CGFloat {
        let px = point.x - v1.x
        let py = point.y - v1.y
        let pz = point.z - v1.z
        let vx = v2.x - v1.x
        let vy = v2.y - v1.y
        let vz = v2.z - v1.z
        let lengthSquared = vx * vx + vy * vy + vz * vz
        if lengthSquared == 0 { return px * px + py * py + pz * pz }
        let t = (px * vx + py * vy + pz * vz) / lengthSquared
        if t < 0 { return px * px + py * py + pz * pz }
        if t > 1 {
            let dx = point.x - v2.x
            let dy = point.y - v2.y
            let dz = point.z - v2.z
            return dx * dx + dy * dy + dz * dz
        }
        let rx = px - t * vx
        let ry = py - t * vy
        let rz = pz - t * vz
        return rx * rx + ry * ry + rz * rz
    }

    private static func distanceSqToTriangle(_ point: Vector3, _ v1: Vector3, _ v2: Vector3, _ v3: Vector3) -> CGFloat {
        let abx = v2.x - v1.x
        let aby = v2.y - v1.y
        let abz = v2.z - v1.z
        let acx = v3.x - v1.x
        let acy = v3.y - v1.y
        let acz = v3.z - v1.z
        let crossX = aby * acz - abz * acy
        let crossY = abz * acx - abx * acz
        let crossZ = abx * acy - aby * acx
        let areaSquared = crossX * crossX + crossY * crossY + crossZ * crossZ
        let maxEdgeSquared = max(
            abx * abx + aby * aby + abz * abz,
            max(
                acx * acx + acy * acy + acz * acz,
                (v3.x - v2.x) * (v3.x - v2.x) + (v3.y - v2.y) * (v3.y - v2.y) + (v3.z - v2.z) * (v3.z - v2.z),
            ),
        )
        if areaSquared <= CGFloat.ulpOfOne * maxEdgeSquared * maxEdgeSquared {
            return min(
                distanceSqToSegment(point, v1, v2),
                min(distanceSqToSegment(point, v2, v3), distanceSqToSegment(point, v3, v1)),
            )
        }
        let apx = point.x - v1.x
        let apy = point.y - v1.y
        let apz = point.z - v1.z
        let d1 = abx * apx + aby * apy + abz * apz
        let d2 = acx * apx + acy * apy + acz * apz
        if d1 <= 0 && d2 <= 0 { return apx * apx + apy * apy + apz * apz }
        let bpx = point.x - v2.x
        let bpy = point.y - v2.y
        let bpz = point.z - v2.z
        let d3 = abx * bpx + aby * bpy + abz * bpz
        let d4 = acx * bpx + acy * bpy + acz * bpz
        if d3 >= 0 && d4 <= d3 { return bpx * bpx + bpy * bpy + bpz * bpz }
        let vc = d1 * d4 - d3 * d2
        if vc <= 0 && d1 >= 0 && d3 <= 0 {
            let v = d1 / (d1 - d3)
            let dx = apx - abx * v
            let dy = apy - aby * v
            let dz = apz - abz * v
            return dx * dx + dy * dy + dz * dz
        }
        let cpx = point.x - v3.x
        let cpy = point.y - v3.y
        let cpz = point.z - v3.z
        let d5 = abx * cpx + aby * cpy + abz * cpz
        let d6 = acx * cpx + acy * cpy + acz * cpz
        if d6 >= 0 && d5 <= d6 { return cpx * cpx + cpy * cpy + cpz * cpz }
        let vb = d5 * d2 - d1 * d6
        if vb <= 0 && d2 >= 0 && d6 <= 0 {
            let w = d2 / (d2 - d6)
            let dx = apx - acx * w
            let dy = apy - acy * w
            let dz = apz - acz * w
            return dx * dx + dy * dy + dz * dz
        }
        let va = d3 * d6 - d5 * d4
        if va <= 0 && d4 - d3 >= 0 && d5 - d6 >= 0 {
            let edgeX = v3.x - v2.x
            let edgeY = v3.y - v2.y
            let edgeZ = v3.z - v2.z
            let w = (d4 - d3) / (d4 - d3 + d5 - d6)
            let dx = bpx - edgeX * w
            let dy = bpy - edgeY * w
            let dz = bpz - edgeZ * w
            return dx * dx + dy * dy + dz * dz
        }
        let inverse = 1 / (va + vb + vc)
        let v = vb * inverse
        let w = vc * inverse
        let dx = apx - abx * v - acx * w
        let dy = apy - aby * v - acy * w
        let dz = apz - abz * v - acz * w
        return dx * dx + dy * dy + dz * dz
    }
}
