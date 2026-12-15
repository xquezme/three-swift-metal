import CoreGraphics
import Foundation
import ThreeMacros

/// A ray that emits from an origin in a direction.
///
/// ```js
/// const ray = new THREE.Ray( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 0, 0, - 1 ) );
/// const point = ray.at( 5, new THREE.Vector3() );
/// ```
///
/// ```swift
/// let ray = Ray(Vector3(0, 0, 0), Vector3(0, 0, -1))
/// var point = Vector3()
/// ray.at(5, &point)
/// ```
@ThreeMemberwiseInit
public struct Ray: Sendable, Equatable, Hashable {
    /// The origin of the ray.
    @ThreeInit(label: "_", default: Vector3())
    public var origin: Vector3

    /// The normalized direction of the ray.
    @ThreeInit(label: "_", default: Vector3(0, 0, -1))
    public var direction: Vector3

    @discardableResult
    public mutating func set(_ origin: Vector3, _ direction: Vector3) -> Self {
        self.origin.copy(origin)
        self.direction.copy(direction)
        return self
    }

    @discardableResult
    public mutating func copy(_ ray: Ray) -> Self {
        origin.copy(ray.origin)
        direction.copy(ray.direction)
        return self
    }

    @discardableResult
    public func at(_ t: CGFloat, _ target: inout Vector3) -> Vector3 {
        target.copy(origin)
        return target.addScaledVector(direction, t)
    }

    @discardableResult
    public mutating func lookAt(_ v: Vector3) -> Self {
        direction.copy(v)
        direction.sub(origin)
        direction.normalize()
        return self
    }

    @discardableResult
    public mutating func recast(_ t: CGFloat) -> Self {
        var point = Vector3()
        at(t, &point)
        origin.copy(point)
        return self
    }

    @discardableResult
    public func closestPointToPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3 {
        target.subVectors(point, origin)
        let directionDistance = target.dot(direction)

        if directionDistance < 0 {
            return target.copy(origin)
        }

        target.copy(origin)
        return target.addScaledVector(direction, directionDistance)
    }

    public func distanceToPoint(_ point: Vector3) -> CGFloat {
        distanceSqToPoint(point).squareRoot()
    }

    public func distanceSqToPoint(_ point: Vector3) -> CGFloat {
        var vector = Vector3()
        vector.subVectors(point, origin)
        let directionDistance = vector.dot(direction)

        if directionDistance < 0 {
            return origin.distanceToSquared(point)
        }

        vector.copy(origin)
        vector.addScaledVector(direction, directionDistance)
        return vector.distanceToSquared(point)
    }

    public func distanceSqToSegment(_ v0: Vector3, _ v1: Vector3) -> CGFloat {
        distanceSqToSegmentCore(v0, v1).distance
    }

    @discardableResult
    public func distanceSqToSegment(_ v0: Vector3, _ v1: Vector3, _ optionalPointOnRay: inout Vector3) -> CGFloat {
        let result = distanceSqToSegmentCore(v0, v1)
        optionalPointOnRay.copy(result.pointOnRay)
        return result.distance
    }

    @discardableResult
    public func distanceSqToSegment(
        _ v0: Vector3,
        _ v1: Vector3,
        _ optionalPointOnRay: inout Vector3,
        _ optionalPointOnSegment: inout Vector3,
    ) -> CGFloat {
        let result = distanceSqToSegmentCore(v0, v1)
        optionalPointOnRay.copy(result.pointOnRay)
        optionalPointOnSegment.copy(result.pointOnSegment)
        return result.distance
    }

    @discardableResult
    public func distanceSqToSegment(
        _ v0: Vector3,
        _ v1: Vector3,
        _ optionalPointOnRay: inout Vector3?,
        _ optionalPointOnSegment: inout Vector3?,
    ) -> CGFloat {
        let result = distanceSqToSegmentCore(v0, v1)
        if optionalPointOnRay != nil { optionalPointOnRay = result.pointOnRay }
        if optionalPointOnSegment != nil { optionalPointOnSegment = result.pointOnSegment }
        return result.distance
    }

    private func distanceSqToSegmentCore(
        _ v0: Vector3,
        _ v1: Vector3,
    ) -> (distance: CGFloat, pointOnRay: Vector3, pointOnSegment: Vector3) {
        var segCenter = Vector3()
        segCenter.copy(v0)
        segCenter.add(v1)
        segCenter.multiplyScalar(0.5)
        var segDir = Vector3()
        segDir.copy(v1)
        segDir.sub(v0)
        segDir.normalize()
        var diff = Vector3()
        diff.copy(origin)
        diff.sub(segCenter)

        let segExtent = v0.distanceTo(v1) * 0.5
        let a01 = -direction.dot(segDir)
        let b0 = diff.dot(direction)
        let b1 = -diff.dot(segDir)
        let c = diff.lengthSq()
        let det = abs(1 - a01 * a01)
        var s0: CGFloat = 0
        var s1: CGFloat = 0
        var sqrDist: CGFloat = 0
        var extDet: CGFloat = 0

        if det > 0 {
            s0 = a01 * b1 - b0
            s1 = a01 * b0 - b1
            extDet = segExtent * det

            if s0 >= 0 {
                if s1 >= -extDet {
                    if s1 <= extDet {
                        let invDet = 1 / det
                        s0 *= invDet
                        s1 *= invDet
                        sqrDist = s0 * (s0 + a01 * s1 + 2 * b0) + s1 * (a01 * s0 + s1 + 2 * b1) + c
                    } else {
                        s1 = segExtent
                        s0 = Swift.max(0, -(a01 * s1 + b0))
                        sqrDist = -s0 * s0 + s1 * (s1 + 2 * b1) + c
                    }
                } else {
                    s1 = -segExtent
                    s0 = Swift.max(0, -(a01 * s1 + b0))
                    sqrDist = -s0 * s0 + s1 * (s1 + 2 * b1) + c
                }
            } else {
                if s1 <= -extDet {
                    s0 = Swift.max(0, -(-a01 * segExtent + b0))
                    s1 = s0 > 0 ? -segExtent : Swift.min(Swift.max(-segExtent, -b1), segExtent)
                    sqrDist = -s0 * s0 + s1 * (s1 + 2 * b1) + c
                } else if s1 <= extDet {
                    s0 = 0
                    s1 = Swift.min(Swift.max(-segExtent, -b1), segExtent)
                    sqrDist = s1 * (s1 + 2 * b1) + c
                } else {
                    s0 = Swift.max(0, -(a01 * segExtent + b0))
                    s1 = s0 > 0 ? segExtent : Swift.min(Swift.max(-segExtent, -b1), segExtent)
                    sqrDist = -s0 * s0 + s1 * (s1 + 2 * b1) + c
                }
            }
        } else {
            s1 = a01 > 0 ? -segExtent : segExtent
            s0 = Swift.max(0, -(a01 * s1 + b0))
            sqrDist = -s0 * s0 + s1 * (s1 + 2 * b1) + c
        }

        var pointOnRay = Vector3()
        pointOnRay.copy(origin)
        pointOnRay.addScaledVector(direction, s0)
        var pointOnSegment = Vector3()
        pointOnSegment.copy(segCenter)
        pointOnSegment.addScaledVector(segDir, s1)

        return (sqrDist, pointOnRay, pointOnSegment)
    }

    @discardableResult
    public func intersectSphere(_ sphere: Sphere, _ target: inout Vector3) -> Vector3? {
        if sphere.radius < 0 { return nil }

        var vector = Vector3()
        vector.subVectors(sphere.center, origin)
        let tca = vector.dot(direction)
        let d2 = vector.dot(vector) - tca * tca
        let radius2 = sphere.radius * sphere.radius

        if d2 > radius2 { return nil }

        let thc = (radius2 - d2).squareRoot()
        let t0 = tca - thc
        let t1 = tca + thc

        if t1 < 0 { return nil }

        if t0 < 0 { return at(t1, &target) }

        return at(t0, &target)
    }

    public func intersectsSphere(_ sphere: Sphere) -> Bool {
        if sphere.radius < 0 { return false }
        return distanceSqToPoint(sphere.center) <= sphere.radius * sphere.radius
    }

    public func distanceToPlane(_ plane: Plane) -> CGFloat? {
        let denominator = plane.normal.dot(direction)

        if denominator == 0 {
            if plane.distanceToPoint(origin) == 0 {
                return 0
            }
            return nil
        }

        let t = -(origin.dot(plane.normal) + plane.constant) / denominator
        return t >= 0 ? t : nil
    }

    @discardableResult
    public func intersectPlane(_ plane: Plane, _ target: inout Vector3) -> Vector3? {
        let t = distanceToPlane(plane)
        if t == nil {
            return nil
        }
        return at(t!, &target)
    }

    public func intersectsPlane(_ plane: Plane) -> Bool {
        let distToPoint = plane.distanceToPoint(origin)
        if distToPoint == 0 {
            return true
        }

        let denominator = plane.normal.dot(direction)
        if denominator * distToPoint < 0 {
            return true
        }

        return false
    }

    @discardableResult
    public func intersectBox(_ box: Box3, _ target: inout Vector3) -> Vector3? {
        var tmin: CGFloat = 0
        var tmax: CGFloat = 0
        var tymin: CGFloat = 0
        var tymax: CGFloat = 0
        var tzmin: CGFloat = 0
        var tzmax: CGFloat = 0

        let invdirx = 1 / direction.x
        let invdiry = 1 / direction.y
        let invdirz = 1 / direction.z

        if invdirx >= 0 {
            tmin = (box.min.x - origin.x) * invdirx
            tmax = (box.max.x - origin.x) * invdirx
        } else {
            tmin = (box.max.x - origin.x) * invdirx
            tmax = (box.min.x - origin.x) * invdirx
        }

        if invdiry >= 0 {
            tymin = (box.min.y - origin.y) * invdiry
            tymax = (box.max.y - origin.y) * invdiry
        } else {
            tymin = (box.max.y - origin.y) * invdiry
            tymax = (box.min.y - origin.y) * invdiry
        }

        if tmin > tymax || tymin > tmax { return nil }

        if tymin > tmin || tmin.isNaN { tmin = tymin }
        if tymax < tmax || tmax.isNaN { tmax = tymax }

        if invdirz >= 0 {
            tzmin = (box.min.z - origin.z) * invdirz
            tzmax = (box.max.z - origin.z) * invdirz
        } else {
            tzmin = (box.max.z - origin.z) * invdirz
            tzmax = (box.min.z - origin.z) * invdirz
        }

        if tmin > tzmax || tzmin > tmax { return nil }

        if tzmin > tmin || tmin.isNaN { tmin = tzmin }
        if tzmax < tmax || tmax.isNaN { tmax = tzmax }

        if tmax < 0 { return nil }

        return at(tmin >= 0 ? tmin : tmax, &target)
    }

    public func intersectsBox(_ box: Box3) -> Bool {
        var target = Vector3()
        return intersectBox(box, &target) != nil
    }

    @discardableResult
    public func intersectTriangle(
        _ a: Vector3,
        _ b: Vector3,
        _ c: Vector3,
        _ backfaceCulling: Bool,
        _ target: inout Vector3,
    ) -> Vector3? {
        let dx = direction.x
        let dy = direction.y
        let dz = direction.z

        let aox = a.x - origin.x
        let aoy = a.y - origin.y
        let aoz = a.z - origin.z
        let box_ = b.x - origin.x
        let boy = b.y - origin.y
        let boz = b.z - origin.z
        let cox = c.x - origin.x
        let coy = c.y - origin.y
        let coz = c.z - origin.z

        let adx = abs(dx)
        let ady = abs(dy)
        let adz = abs(dz)

        var dkx: CGFloat = 0
        var dky: CGFloat = 0
        var dkz: CGFloat = 0
        var akx: CGFloat = 0
        var aky: CGFloat = 0
        var akz: CGFloat = 0
        var bkx: CGFloat = 0
        var bky: CGFloat = 0
        var bkz: CGFloat = 0
        var ckx: CGFloat = 0
        var cky: CGFloat = 0
        var ckz: CGFloat = 0

        if adx >= ady && adx >= adz {
            dkz = dx
            akz = aox
            bkz = box_
            ckz = cox

            if dx >= 0 {
                dkx = dy
                dky = dz
                akx = aoy
                aky = aoz
                bkx = boy
                bky = boz
                ckx = coy
                cky = coz
            } else {
                dkx = dz
                dky = dy
                akx = aoz
                aky = aoy
                bkx = boz
                bky = boy
                ckx = coz
                cky = coy
            }
        } else if ady >= adz {
            dkz = dy
            akz = aoy
            bkz = boy
            ckz = coy

            if dy >= 0 {
                dkx = dz
                dky = dx
                akx = aoz
                aky = aox
                bkx = boz
                bky = box_
                ckx = coz
                cky = cox
            } else {
                dkx = dx
                dky = dz
                akx = aox
                aky = aoz
                bkx = box_
                bky = boz
                ckx = cox
                cky = coz
            }
        } else {
            dkz = dz
            akz = aoz
            bkz = boz
            ckz = coz

            if dz >= 0 {
                dkx = dx
                dky = dy
                akx = aox
                aky = aoy
                bkx = box_
                bky = boy
                ckx = cox
                cky = coy
            } else {
                dkx = dy
                dky = dx
                akx = aoy
                aky = aox
                bkx = boy
                bky = box_
                ckx = coy
                cky = cox
            }
        }

        if dkz == 0 { return nil }

        let sx = dkx / dkz
        let sy = dky / dkz
        let sz = 1 / dkz

        let ax = akx - sx * akz
        let ay = aky - sy * akz
        let bx = bkx - sx * bkz
        let by = bky - sy * bkz
        let cx = ckx - sx * ckz
        let cy = cky - sy * ckz

        let u = cx * by - cy * bx
        let v = ax * cy - ay * cx
        let w = bx * ay - by * ax

        if backfaceCulling {
            if u < 0 || v < 0 || w < 0 { return nil }
        } else {
            if (u < 0 || v < 0 || w < 0) && (u > 0 || v > 0 || w > 0) { return nil }
        }

        let det = u + v + w

        if det == 0 { return nil }

        let tScaled = sz * (u * akz + v * bkz + w * ckz)

        if det > 0 ? tScaled < 0 : tScaled > 0 { return nil }

        return at(tScaled / det, &target)
    }

    @discardableResult
    public mutating func applyMatrix4(_ matrix4: Matrix4) -> Self {
        origin.applyMatrix4(matrix4)
        direction.transformDirection(matrix4)
        return self
    }

    public func equals(_ ray: Ray) -> Bool {
        ray.origin.equals(origin) && ray.direction.equals(direction)
    }

    public func clone() -> Ray {
        var ray = Ray()
        ray.copy(self)
        return ray
    }
}
