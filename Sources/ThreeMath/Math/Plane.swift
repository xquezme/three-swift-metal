import CoreGraphics
import Foundation
import ThreeMacros

/// A two-dimensional surface in 3D space represented by a unit normal and a constant.
///
/// ```js
/// const plane = new THREE.Plane( new THREE.Vector3( 0, 1, 0 ), 0 );
/// const distance = plane.distanceToPoint( new THREE.Vector3( 0, 2, 0 ) );
/// ```
///
/// ```swift
/// let plane = Plane(Vector3(0, 1, 0), 0)
/// let distance = plane.distanceToPoint(Vector3(0, 2, 0))
/// ```
@ThreeMemberwiseInit
public struct Plane: Sendable, Equatable, Hashable {
    /// A serialized representation of a plane.
    ///
    /// ```js
    /// const json = plane.toJSON();
    /// ```
    ///
    /// ```swift
    /// let json = plane.toJSON()
    /// ```
    @ThreeMemberwiseInit
    public struct JSON: Sendable, Equatable, Hashable {
        public var normal: [CGFloat]
        public var constant: CGFloat
    }

    /// The type flag corresponding to Three.js `isPlane`.
    public var isPlane: Bool { true }

    /// A unit length vector defining the normal of the plane.
    @ThreeInit(label: "_", default: Vector3(1, 0, 0))
    public var normal: Vector3

    /// The signed distance from the origin to the plane.
    @ThreeInit(label: "_", default: 0)
    public var constant: CGFloat

    @discardableResult
    public mutating func set(_ normal: Vector3, _ constant: CGFloat) -> Self {
        self.normal.copy(normal)
        self.constant = constant
        return self
    }

    @discardableResult
    public mutating func setComponents(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self {
        normal.set(x, y, z)
        constant = w
        return self
    }

    @discardableResult
    public mutating func setFromNormalAndCoplanarPoint(_ normal: Vector3, _ point: Vector3) -> Self {
        self.normal.copy(normal)
        constant = -point.dot(self.normal)
        return self
    }

    @discardableResult
    public mutating func setFromCoplanarPoints(_ a: Vector3, _ b: Vector3, _ c: Vector3) -> Self {
        var v1 = Vector3()
        var v2 = Vector3()
        v1.subVectors(c, b)
        v2.subVectors(a, b)
        v1.cross(v2)
        v1.normalize()
        return setFromNormalAndCoplanarPoint(v1, a)
    }

    @discardableResult
    public mutating func copy(_ plane: Plane) -> Self {
        normal.copy(plane.normal)
        constant = plane.constant
        return self
    }

    @discardableResult
    public mutating func normalize() -> Self {
        let inverseNormalLength = 1.0 / normal.length()
        normal.multiplyScalar(inverseNormalLength)
        constant *= inverseNormalLength
        return self
    }

    @discardableResult
    public mutating func negate() -> Self {
        constant *= -1
        normal.negate()
        return self
    }

    public func distanceToPoint(_ point: Vector3) -> CGFloat {
        normal.dot(point) + constant
    }

    public func distanceToSphere(_ sphere: Sphere) -> CGFloat {
        distanceToPoint(sphere.center) - sphere.radius
    }

    @discardableResult
    public func projectPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3 {
        target.copy(point)
        return target.addScaledVector(normal, -distanceToPoint(point))
    }

    @discardableResult
    public func intersectLine(_ line: Line3, _ target: inout Vector3, _ clampToLine: Bool = true) -> Vector3? {
        var direction = Vector3()
        line.delta(&direction)

        let denominator = normal.dot(direction)
        if denominator == 0 {
            if distanceToPoint(line.start) == 0 {
                return target.copy(line.start)
            }
            return nil
        }

        let t = -(line.start.dot(normal) + constant) / denominator
        if clampToLine && (t < 0 || t > 1) {
            return nil
        }

        target.copy(line.start)
        return target.addScaledVector(direction, t)
    }

    public func intersectsLine(_ line: Line3) -> Bool {
        let startSign = distanceToPoint(line.start)
        let endSign = distanceToPoint(line.end)
        return (startSign < 0 && endSign > 0) || (endSign < 0 && startSign > 0)
    }

    public func intersectsBox(_ box: Box3) -> Bool {
        box.intersectsPlane(self)
    }

    public func intersectsSphere(_ sphere: Sphere) -> Bool {
        sphere.intersectsPlane(self)
    }

    @discardableResult
    public func coplanarPoint(_ target: inout Vector3) -> Vector3 {
        target.copy(normal)
        return target.multiplyScalar(-constant)
    }

    @discardableResult
    public mutating func applyMatrix4(_ matrix: Matrix4, _ optionalNormalMatrix: Matrix3? = nil) -> Self {
        let normalMatrix: Matrix3
        if let optionalNormalMatrix {
            normalMatrix = optionalNormalMatrix
        } else {
            var computed = Matrix3()
            computed.getNormalMatrix(matrix)
            normalMatrix = computed
        }

        var referencePoint = Vector3()
        coplanarPoint(&referencePoint)
        referencePoint.applyMatrix4(matrix)

        normal.applyMatrix3(normalMatrix)
        normal.normalize()

        constant = -referencePoint.dot(normal)
        return self
    }

    @discardableResult
    public mutating func translate(_ offset: Vector3) -> Self {
        constant -= offset.dot(normal)
        return self
    }

    public func equals(_ plane: Plane) -> Bool {
        plane.normal.equals(normal) && plane.constant == constant
    }

    public func clone() -> Plane {
        var plane = Plane()
        plane.copy(self)
        return plane
    }

    public func toJSON() -> JSON {
        JSON(normal: normal.toArray(), constant: constant)
    }

    @discardableResult
    public mutating func fromJSON(_ json: JSON) -> Self {
        normal.fromArray(json.normal)
        constant = json.constant
        return self
    }
}
