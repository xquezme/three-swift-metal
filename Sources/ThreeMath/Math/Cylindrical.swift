import CoreGraphics
import Foundation
import ThreeMacros

/// A point in 3D space represented with cylindrical coordinates.
///
/// ```js
/// const cylindrical = new THREE.Cylindrical( 10, Math.PI / 8, 20 );
/// const v = new THREE.Vector3().setFromCylindrical( cylindrical );
/// ```
///
/// ```swift
/// let cylindrical = Cylindrical(10, .pi / 8, 20)
/// let v = Vector3().setFromCylindrical(cylindrical)
/// ```
@ThreeMemberwiseInit
public struct Cylindrical: Sendable, Equatable, Hashable {
    /// The distance from the origin to the point in the x-z plane.
    @ThreeInit(label: "_", default: 1)
    public var radius: CGFloat
    /// The counterclockwise angle in radians from the positive z axis.
    @ThreeInit(label: "_", default: 0)
    public var theta: CGFloat
    /// The height above the x-z plane.
    @ThreeInit(label: "_", default: 0)
    public var y: CGFloat

    @discardableResult
    public mutating func set(_ radius: CGFloat, _ theta: CGFloat, _ y: CGFloat) -> Self {
        self.radius = radius
        self.theta = theta
        self.y = y
        return self
    }

    @discardableResult
    public mutating func copy(_ other: Cylindrical) -> Self {
        radius = other.radius
        theta = other.theta
        y = other.y
        return self
    }

    @discardableResult
    public mutating func setFromVector3(_ v: Vector3) -> Self {
        setFromCartesianCoords(v.x, v.y, v.z)
    }

    @discardableResult
    public mutating func setFromCartesianCoords(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        radius = (x * x + z * z).squareRoot()
        theta = atan2(x, z)
        self.y = y
        return self
    }

    public func clone() -> Cylindrical {
        Cylindrical(radius, theta, y)
    }
}
