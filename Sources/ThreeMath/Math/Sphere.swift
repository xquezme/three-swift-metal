import CoreGraphics
import Foundation
import ThreeMacros

/// An analytical 3D sphere defined by a center and radius.
///
/// ```js
/// const sphere = new THREE.Sphere( new THREE.Vector3( 0, 0, 0 ), 5 );
/// const contains = sphere.containsPoint( new THREE.Vector3( 1, 0, 0 ) );
/// ```
///
/// ```swift
/// let sphere = Sphere(Vector3(0, 0, 0), 5)
/// let contains = sphere.containsPoint(Vector3(1, 0, 0))
/// ```
@ThreeMemberwiseInit
public struct Sphere: Sendable, Equatable, Hashable {
    /// A serialized representation of a bounding sphere.
    ///
    /// ```js
    /// const json = sphere.toJSON();
    /// ```
    ///
    /// ```swift
    /// let json = sphere.toJSON()
    /// ```
    @ThreeMemberwiseInit
    public struct JSON: Sendable, Equatable, Hashable {
        public var radius: CGFloat
        public var center: [CGFloat]
    }

    /// The type flag corresponding to Three.js `isSphere`.
    public var isSphere: Bool { true }

    /// The center of the sphere.
    @ThreeInit(label: "_", default: Vector3())
    public var center: Vector3

    /// The radius of the sphere.
    @ThreeInit(label: "_", default: -1)
    public var radius: CGFloat

    @discardableResult
    public mutating func set(_ center: Vector3, _ radius: CGFloat) -> Self {
        self.center.copy(center)
        self.radius = radius
        return self
    }

    @discardableResult
    public mutating func setFromPoints(_ points: [Vector3], _ optionalCenter: Vector3? = nil) -> Self {
        if let optionalCenter {
            center.copy(optionalCenter)
        } else {
            var box = Box3()
            box.setFromPoints(points)
            box.getCenter(&center)
        }

        var maxRadiusSq: CGFloat = 0
        for point in points {
            maxRadiusSq = Swift.max(maxRadiusSq, center.distanceToSquared(point))
        }

        radius = maxRadiusSq.squareRoot()
        return self
    }

    @discardableResult
    public mutating func copy(_ sphere: Sphere) -> Self {
        center.copy(sphere.center)
        radius = sphere.radius
        return self
    }

    public func isEmpty() -> Bool {
        radius < 0
    }

    @discardableResult
    public mutating func makeEmpty() -> Self {
        center.set(0, 0, 0)
        radius = -1
        return self
    }

    public func containsPoint(_ point: Vector3) -> Bool {
        point.distanceToSquared(center) <= radius * radius
    }

    public func distanceToPoint(_ point: Vector3) -> CGFloat {
        point.distanceTo(center) - radius
    }

    public func intersectsSphere(_ sphere: Sphere) -> Bool {
        let radiusSum = radius + sphere.radius
        return sphere.center.distanceToSquared(center) <= radiusSum * radiusSum
    }

    public func intersectsBox(_ box: Box3) -> Bool {
        box.intersectsSphere(self)
    }

    public func intersectsPlane(_ plane: Plane) -> Bool {
        abs(plane.distanceToPoint(center)) <= radius
    }

    @discardableResult
    public func clampPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3 {
        let deltaLengthSq = center.distanceToSquared(point)

        target.copy(point)

        if deltaLengthSq > radius * radius {
            target.sub(center)
            target.normalize()
            target.multiplyScalar(radius)
            target.add(center)
        }

        return target
    }

    @discardableResult
    public func getBoundingBox(_ target: inout Box3) -> Box3 {
        if isEmpty() {
            target.makeEmpty()
            return target
        }

        target.set(center, center)
        target.expandByScalar(radius)
        return target
    }

    @discardableResult
    public mutating func applyMatrix4(_ matrix: Matrix4) -> Self {
        center.applyMatrix4(matrix)
        radius = radius * matrix.getMaxScaleOnAxis()
        return self
    }

    @discardableResult
    public mutating func translate(_ offset: Vector3) -> Self {
        center.add(offset)
        return self
    }

    @discardableResult
    public mutating func expandByPoint(_ point: Vector3) -> Self {
        if isEmpty() {
            center.copy(point)
            radius = 0
            return self
        }

        var v1 = Vector3()
        v1.subVectors(point, center)
        let lengthSq = v1.lengthSq()

        if lengthSq > radius * radius {
            let length = lengthSq.squareRoot()
            let delta = (length - radius) * 0.5
            center.addScaledVector(v1, delta / length)
            radius += delta
        }

        return self
    }

    @discardableResult
    public mutating func union(_ sphere: Sphere) -> Self {
        if sphere.isEmpty() {
            return self
        }

        if isEmpty() {
            return copy(sphere)
        }

        if center.equals(sphere.center) {
            radius = Swift.max(radius, sphere.radius)
        } else {
            var v2 = Vector3()
            v2.subVectors(sphere.center, center)
            v2.setLength(sphere.radius)

            var v1 = Vector3()
            v1.copy(sphere.center)
            v1.add(v2)
            expandByPoint(v1)

            v1.copy(sphere.center)
            v1.sub(v2)
            expandByPoint(v1)
        }

        return self
    }

    public func equals(_ sphere: Sphere) -> Bool {
        sphere.center.equals(center) && sphere.radius == radius
    }

    public func clone() -> Sphere {
        var sphere = Sphere()
        sphere.copy(self)
        return sphere
    }

    public func toJSON() -> JSON {
        JSON(radius: radius, center: center.toArray())
    }

    @discardableResult
    public mutating func fromJSON(_ json: JSON) -> Self {
        radius = json.radius
        center.fromArray(json.center)
        return self
    }
}
