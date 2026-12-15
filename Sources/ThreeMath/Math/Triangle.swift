import CoreGraphics
import Foundation
import ThreeMacros

/// A geometric triangle defined by three corner vertices.
///
/// ```js
/// const triangle = new THREE.Triangle(
///   new THREE.Vector3( 0, 0, 0 ),
///   new THREE.Vector3( 1, 0, 0 ),
///   new THREE.Vector3( 0, 1, 0 )
/// );
/// const area = triangle.getArea();
/// ```
///
/// ```swift
/// let triangle = Triangle(
///     Vector3(0, 0, 0),
///     Vector3(1, 0, 0),
///     Vector3(0, 1, 0)
/// )
/// let area = triangle.getArea()
/// ```
@ThreeMemberwiseInit
public struct Triangle: Sendable, Equatable, Hashable {
    /// The first corner of the triangle.
    @ThreeInit(label: "_", default: Vector3())
    public var a: Vector3

    /// The second corner of the triangle.
    @ThreeInit(label: "_", default: Vector3())
    public var b: Vector3

    /// The third corner of the triangle.
    @ThreeInit(label: "_", default: Vector3())
    public var c: Vector3

    @discardableResult
    public static func getNormal(_ a: Vector3, _ b: Vector3, _ c: Vector3, _ target: inout Vector3) -> Vector3 {
        target.subVectors(c, b)
        var v0 = Vector3()
        v0.subVectors(a, b)
        target.cross(v0)

        let targetLengthSq = target.lengthSq()
        if targetLengthSq > 0 {
            return target.multiplyScalar(1 / targetLengthSq.squareRoot())
        }

        return target.set(0, 0, 0)
    }

    @discardableResult
    public static func getBarycoord(
        _ point: Vector3,
        _ a: Vector3,
        _ b: Vector3,
        _ c: Vector3,
        _ target: inout Vector3,
    ) -> Vector3? {
        var v0 = Vector3()
        v0.subVectors(c, a)
        var v1 = Vector3()
        v1.subVectors(b, a)
        var v2 = Vector3()
        v2.subVectors(point, a)

        let dot00 = v0.dot(v0)
        let dot01 = v0.dot(v1)
        let dot02 = v0.dot(v2)
        let dot11 = v1.dot(v1)
        let dot12 = v1.dot(v2)

        let denom = dot00 * dot11 - dot01 * dot01

        if denom == 0 {
            target.set(0, 0, 0)
            return nil
        }

        let invDenom = 1 / denom
        let u = (dot11 * dot02 - dot01 * dot12) * invDenom
        let v = (dot00 * dot12 - dot01 * dot02) * invDenom

        return target.set(1 - u - v, v, u)
    }

    public static func containsPoint(_ point: Vector3, _ a: Vector3, _ b: Vector3, _ c: Vector3) -> Bool {
        var barycoord = Vector3()
        if Triangle.getBarycoord(point, a, b, c, &barycoord) == nil {
            return false
        }
        return barycoord.x >= 0 && barycoord.y >= 0 && (barycoord.x + barycoord.y) <= 1
    }

    @discardableResult
    public static func getInterpolation(
        _ point: Vector3,
        _ p1: Vector3,
        _ p2: Vector3,
        _ p3: Vector3,
        _ v1: Vector3,
        _ v2: Vector3,
        _ v3: Vector3,
        _ target: inout Vector3,
    ) -> Vector3? {
        var barycoord = Vector3()
        if Triangle.getBarycoord(point, p1, p2, p3, &barycoord) == nil {
            target.set(0, 0, 0)
            return nil
        }

        target.setScalar(0)
        target.addScaledVector(v1, barycoord.x)
        target.addScaledVector(v2, barycoord.y)
        target.addScaledVector(v3, barycoord.z)
        return target
    }

    @discardableResult
    public static func getInterpolation(
        _ point: Vector3,
        _ p1: Vector3,
        _ p2: Vector3,
        _ p3: Vector3,
        _ v1: Vector4,
        _ v2: Vector4,
        _ v3: Vector4,
        _ target: inout Vector4,
    ) -> Vector4? {
        var barycoord = Vector3()
        if Triangle.getBarycoord(point, p1, p2, p3, &barycoord) == nil {
            target.setScalar(0)
            return nil
        }

        target.setScalar(0)
        target.addScaledVector(v1, barycoord.x)
        target.addScaledVector(v2, barycoord.y)
        target.addScaledVector(v3, barycoord.z)
        return target
    }

    @discardableResult
    public static func getInterpolatedAttribute(
        _ attr: any BufferAttributeReadable,
        _ i1: Int,
        _ i2: Int,
        _ i3: Int,
        _ barycoord: Vector3,
        _ target: inout Vector3,
    ) -> Vector3 {
        var v40 = Vector4()
        var v41 = Vector4()
        var v42 = Vector4()

        v40.setScalar(0)
        v41.setScalar(0)
        v42.setScalar(0)

        v40.fromBufferAttribute(attr, i1)
        v41.fromBufferAttribute(attr, i2)
        v42.fromBufferAttribute(attr, i3)

        target.setScalar(0)
        target.addScaledVector(v40, barycoord.x)
        target.addScaledVector(v41, barycoord.y)
        target.addScaledVector(v42, barycoord.z)
        return target
    }

    public static func isFrontFacing(_ a: Vector3, _ b: Vector3, _ c: Vector3, _ direction: Vector3) -> Bool {
        var v0 = Vector3()
        v0.subVectors(c, b)
        var v1 = Vector3()
        v1.subVectors(a, b)
        v0.cross(v1)
        return v0.dot(direction) < 0
    }

    @discardableResult
    public mutating func set(_ a: Vector3, _ b: Vector3, _ c: Vector3) -> Self {
        self.a.copy(a)
        self.b.copy(b)
        self.c.copy(c)
        return self
    }

    @discardableResult
    public mutating func setFromPointsAndIndices(_ points: [Vector3], _ i0: Int, _ i1: Int, _ i2: Int) -> Self {
        a.copy(points[i0])
        b.copy(points[i1])
        c.copy(points[i2])
        return self
    }

    @discardableResult
    public mutating func setFromAttributeAndIndices(
        _ attribute: any BufferAttributeReadable,
        _ i0: Int,
        _ i1: Int,
        _ i2: Int,
    ) -> Self {
        a.fromBufferAttribute(attribute, i0)
        b.fromBufferAttribute(attribute, i1)
        c.fromBufferAttribute(attribute, i2)
        return self
    }

    public func clone() -> Triangle {
        var triangle = Triangle()
        triangle.copy(self)
        return triangle
    }

    @discardableResult
    public mutating func copy(_ triangle: Triangle) -> Self {
        a.copy(triangle.a)
        b.copy(triangle.b)
        c.copy(triangle.c)
        return self
    }

    public func getArea() -> CGFloat {
        var v0 = Vector3()
        v0.subVectors(c, b)
        var v1 = Vector3()
        v1.subVectors(a, b)
        v0.cross(v1)
        return v0.length() * 0.5
    }

    @discardableResult
    public func getMidpoint(_ target: inout Vector3) -> Vector3 {
        target.addVectors(a, b)
        target.add(c)
        return target.multiplyScalar(1 / 3)
    }

    @discardableResult
    public func getNormal(_ target: inout Vector3) -> Vector3 {
        Triangle.getNormal(a, b, c, &target)
    }

    @discardableResult
    public func getPlane(_ target: inout Plane) -> Plane {
        target.setFromCoplanarPoints(a, b, c)
    }

    @discardableResult
    public func getBarycoord(_ point: Vector3, _ target: inout Vector3) -> Vector3? {
        Triangle.getBarycoord(point, a, b, c, &target)
    }

    @discardableResult
    public func getInterpolation(
        _ point: Vector3,
        _ v1: Vector3,
        _ v2: Vector3,
        _ v3: Vector3,
        _ target: inout Vector3,
    ) -> Vector3? {
        Triangle.getInterpolation(point, a, b, c, v1, v2, v3, &target)
    }

    @discardableResult
    public func getInterpolation(
        _ point: Vector3,
        _ v1: Vector4,
        _ v2: Vector4,
        _ v3: Vector4,
        _ target: inout Vector4,
    ) -> Vector4? {
        Triangle.getInterpolation(point, a, b, c, v1, v2, v3, &target)
    }

    public func containsPoint(_ point: Vector3) -> Bool {
        Triangle.containsPoint(point, a, b, c)
    }

    public func isFrontFacing(_ direction: Vector3) -> Bool {
        Triangle.isFrontFacing(a, b, c, direction)
    }

    public func intersectsBox(_ box: Box3) -> Bool {
        box.intersectsTriangle(self)
    }

    @discardableResult
    public func closestPointToPoint(_ p: Vector3, _ target: inout Vector3) -> Vector3 {
        let a = self.a
        let b = self.b
        let c = self.c

        var vab = Vector3()
        vab.subVectors(b, a)
        var vac = Vector3()
        vac.subVectors(c, a)
        var vap = Vector3()
        vap.subVectors(p, a)
        let d1 = vab.dot(vap)
        let d2 = vac.dot(vap)
        if d1 <= 0 && d2 <= 0 {
            return target.copy(a)
        }

        var vbp = Vector3()
        vbp.subVectors(p, b)
        let d3 = vab.dot(vbp)
        let d4 = vac.dot(vbp)
        if d3 >= 0 && d4 <= d3 {
            return target.copy(b)
        }

        let vc = d1 * d4 - d3 * d2
        if vc <= 0 && d1 >= 0 && d3 <= 0 && d1 - d3 > 0 {
            let v = d1 / (d1 - d3)
            target.copy(a)
            return target.addScaledVector(vab, v)
        }

        var vcp = Vector3()
        vcp.subVectors(p, c)
        let d5 = vab.dot(vcp)
        let d6 = vac.dot(vcp)
        if d6 >= 0 && d5 <= d6 {
            return target.copy(c)
        }

        let vb = d5 * d2 - d1 * d6
        if vb <= 0 && d2 >= 0 && d6 <= 0 {
            let w = d2 / (d2 - d6)
            target.copy(a)
            return target.addScaledVector(vac, w)
        }

        let va = d3 * d6 - d5 * d4
        if va <= 0 && (d4 - d3) >= 0 && (d5 - d6) >= 0 {
            var vbc = Vector3()
            vbc.subVectors(c, b)
            let w = (d4 - d3) / ((d4 - d3) + (d5 - d6))
            target.copy(b)
            return target.addScaledVector(vbc, w)
        }

        let denom = 1 / (va + vb + vc)
        let v = vb * denom
        let w = vc * denom

        target.copy(a)
        target.addScaledVector(vab, v)
        return target.addScaledVector(vac, w)
    }

    public func equals(_ triangle: Triangle) -> Bool {
        triangle.a.equals(a) && triangle.b.equals(b) && triangle.c.equals(c)
    }
}
