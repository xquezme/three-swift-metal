import CoreGraphics
import Foundation
import ThreeMacros

/// A point in 3D space represented with spherical coordinates.
///
/// ```js
/// const spherical = new THREE.Spherical( 10, Math.PI / 4, Math.PI / 2 );
/// const v = new THREE.Vector3().setFromSpherical( spherical );
/// ```
///
/// ```swift
/// let spherical = Spherical(10, .pi / 4, .pi / 2)
/// let v = Vector3().setFromSpherical(spherical)
/// ```
@ThreeMemberwiseInit
public struct Spherical: Sendable, Equatable, Hashable {
    /// The Euclidean distance from the point to the origin.
    @ThreeInit(label: "_", default: 1)
    public var radius: CGFloat
    /// The polar angle in radians from the y axis.
    @ThreeInit(label: "_", default: 0)
    public var phi: CGFloat
    /// The azimuthal angle in radians around the y axis.
    @ThreeInit(label: "_", default: 0)
    public var theta: CGFloat

    @discardableResult
    public mutating func set(_ radius: CGFloat, _ phi: CGFloat, _ theta: CGFloat) -> Self {
        self.radius = radius
        self.phi = phi
        self.theta = theta
        return self
    }

    @discardableResult
    public mutating func copy(_ other: Spherical) -> Self {
        radius = other.radius
        phi = other.phi
        theta = other.theta
        return self
    }

    @discardableResult
    public mutating func makeSafe() -> Self {
        let eps: CGFloat = 0.000001
        phi = MathUtils.clamp(phi, eps, .pi - eps)
        return self
    }

    @discardableResult
    public mutating func setFromVector3(_ v: Vector3) -> Self {
        setFromCartesianCoords(v.x, v.y, v.z)
    }

    @discardableResult
    public mutating func setFromCartesianCoords(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        radius = (x * x + y * y + z * z).squareRoot()
        if radius == 0 {
            theta = 0
            phi = 0
        } else {
            theta = atan2(x, z)
            phi = acos(MathUtils.clamp(y / radius, -1, 1))
        }
        return self
    }

    public func clone() -> Spherical {
        Spherical(radius, phi, theta)
    }
}
