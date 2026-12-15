import CoreGraphics
import Foundation
import ThreeMacros

/// A capsule defined by a line segment and a radius.
///
/// ```js
/// const capsule = new Capsule( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 0, 1, 0 ), 1 );
/// const hits = capsule.intersectsBox( box );
/// ```
///
/// ```swift
/// let capsule = Capsule(Vector3(0, 0, 0), Vector3(0, 1, 0), 1)
/// let hits = capsule.intersectsBox(box)
/// ```
@ThreeMemberwiseInit
public struct Capsule: Sendable, Equatable, Hashable {
    /// The start point of the capsule's central segment.
    @ThreeInit(label: "_", default: Vector3(0, 0, 0))
    public var start: Vector3
    /// The end point of the capsule's central segment.
    @ThreeInit(label: "_", default: Vector3(0, 1, 0))
    public var end: Vector3
    /// The capsule radius.
    @ThreeInit(label: "_", default: 1)
    public var radius: CGFloat

    /// Returns a copy of this capsule.
    public func clone() -> Capsule {
        Capsule(start.clone(), end.clone(), radius)
    }

    /// Sets the capsule values.
    @discardableResult
    public mutating func set(_ start: Vector3, _ end: Vector3, _ radius: CGFloat) -> Self {
        self.start.copy(start)
        self.end.copy(end)
        self.radius = radius
        return self
    }

    /// Copies values from another capsule.
    @discardableResult
    public mutating func copy(_ capsule: Capsule) -> Self {
        start.copy(capsule.start)
        end.copy(capsule.end)
        radius = capsule.radius
        return self
    }

    /// Writes the capsule center into the target vector.
    @discardableResult
    public func getCenter(_ target: inout Vector3) -> Vector3 {
        target.copy(end)
        target.add(start)
        target.multiplyScalar(0.5)
        return target
    }

    /// Translates the capsule segment by the given vector.
    @discardableResult
    public mutating func translate(_ v: Vector3) -> Self {
        start.add(v)
        end.add(v)
        return self
    }

    /// Returns whether the capsule intersects an axis-aligned box.
    public func intersectsBox(_ box: Box3) -> Bool {
        Self.checkAABBAxis(
            start.x,
            start.y,
            end.x,
            end.y,
            box.min.x,
            box.max.x,
            box.min.y,
            box.max.y,
            radius,
        )
            && Self.checkAABBAxis(
                start.x,
                start.z,
                end.x,
                end.z,
                box.min.x,
                box.max.x,
                box.min.z,
                box.max.z,
                radius,
            )
            && Self.checkAABBAxis(
                start.y,
                start.z,
                end.y,
                end.z,
                box.min.y,
                box.max.y,
                box.min.z,
                box.max.z,
                radius,
            )
    }

    private static func checkAABBAxis(
        _ p1x: CGFloat,
        _ p1y: CGFloat,
        _ p2x: CGFloat,
        _ p2y: CGFloat,
        _ minx: CGFloat,
        _ maxx: CGFloat,
        _ miny: CGFloat,
        _ maxy: CGFloat,
        _ radius: CGFloat,
    ) -> Bool {
        (minx - p1x < radius || minx - p2x < radius)
            && (p1x - maxx < radius || p2x - maxx < radius)
            && (miny - p1y < radius || miny - p2y < radius)
            && (p1y - maxy < radius || p2y - maxy < radius)
    }
}
