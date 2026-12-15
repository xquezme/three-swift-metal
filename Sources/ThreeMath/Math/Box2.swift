import CoreGraphics
import Foundation
import ThreeMacros

/// An axis-aligned bounding box in 2D space.
///
/// ```js
/// const box = new THREE.Box2();
/// box.setFromCenterAndSize( new THREE.Vector2( 0, 0 ), new THREE.Vector2( 2, 2 ) );
/// const center = box.getCenter( new THREE.Vector2() );
/// ```
///
/// ```swift
/// var box = Box2()
/// box.setFromCenterAndSize(Vector2(0, 0), Vector2(2, 2))
/// var center = Vector2()
/// box.getCenter(&center)
/// ```
@ThreeMemberwiseInit
public struct Box2: Sendable, Equatable, Hashable {
    /// The type flag corresponding to Three.js `isBox2`.
    public var isBox2: Bool { true }

    /// The lower boundary of the box.
    @ThreeInit(label: "_", default: Vector2(CGFloat.infinity, CGFloat.infinity))
    public var min: Vector2

    /// The upper boundary of the box.
    @ThreeInit(label: "_", default: Vector2(-CGFloat.infinity, -CGFloat.infinity))
    public var max: Vector2

    @discardableResult
    public mutating func set(_ min: Vector2, _ max: Vector2) -> Self {
        self.min.copy(min)
        self.max.copy(max)
        return self
    }

    @discardableResult
    public mutating func setFromPoints(_ points: [Vector2]) -> Self {
        makeEmpty()
        for point in points {
            expandByPoint(point)
        }
        return self
    }

    @discardableResult
    public mutating func setFromCenterAndSize(_ center: Vector2, _ size: Vector2) -> Self {
        var halfSize = size.clone()
        halfSize.multiplyScalar(0.5)
        min.copy(center)
        min.sub(halfSize)
        max.copy(center)
        max.add(halfSize)
        return self
    }

    public func clone() -> Box2 {
        var box = Box2()
        box.copy(self)
        return box
    }

    @discardableResult
    public mutating func copy(_ box: Box2) -> Self {
        min.copy(box.min)
        max.copy(box.max)
        return self
    }

    @discardableResult
    public mutating func makeEmpty() -> Self {
        min.set(CGFloat.infinity, CGFloat.infinity)
        max.set(-CGFloat.infinity, -CGFloat.infinity)
        return self
    }

    public func isEmpty() -> Bool {
        max.x < min.x || max.y < min.y
    }

    @discardableResult
    public func getCenter(_ target: inout Vector2) -> Vector2 {
        if isEmpty() {
            return target.set(0, 0)
        }
        target.addVectors(min, max)
        return target.multiplyScalar(0.5)
    }

    @discardableResult
    public func getSize(_ target: inout Vector2) -> Vector2 {
        if isEmpty() {
            return target.set(0, 0)
        }
        return target.subVectors(max, min)
    }

    @discardableResult
    public mutating func expandByPoint(_ point: Vector2) -> Self {
        min.min(point)
        max.max(point)
        return self
    }

    @discardableResult
    public mutating func expandByVector(_ vector: Vector2) -> Self {
        min.sub(vector)
        max.add(vector)
        return self
    }

    @discardableResult
    public mutating func expandByScalar(_ scalar: CGFloat) -> Self {
        min.addScalar(-scalar)
        max.addScalar(scalar)
        return self
    }

    public func containsPoint(_ point: Vector2) -> Bool {
        point.x >= min.x && point.x <= max.x && point.y >= min.y && point.y <= max.y
    }

    public func containsBox(_ box: Box2) -> Bool {
        min.x <= box.min.x && box.max.x <= max.x && min.y <= box.min.y && box.max.y <= max.y
    }

    @discardableResult
    public func getParameter(_ point: Vector2, _ target: inout Vector2) -> Vector2 {
        target.set(
            (point.x - min.x) / (max.x - min.x),
            (point.y - min.y) / (max.y - min.y),
        )
        return target
    }

    public func intersectsBox(_ box: Box2) -> Bool {
        box.max.x >= min.x && box.min.x <= max.x && box.max.y >= min.y && box.min.y <= max.y
    }

    @discardableResult
    public func clampPoint(_ point: Vector2, _ target: inout Vector2) -> Vector2 {
        target.copy(point)
        return target.clamp(min, max)
    }

    public func distanceToPoint(_ point: Vector2) -> CGFloat {
        var target = Vector2()
        _ = clampPoint(point, &target)
        return target.distanceTo(point)
    }

    @discardableResult
    public mutating func intersect(_ box: Box2) -> Self {
        min.max(box.min)
        max.min(box.max)
        if isEmpty() { makeEmpty() }
        return self
    }

    @discardableResult
    public mutating func union(_ box: Box2) -> Self {
        min.min(box.min)
        max.max(box.max)
        return self
    }

    @discardableResult
    public mutating func translate(_ offset: Vector2) -> Self {
        min.add(offset)
        max.add(offset)
        return self
    }

    public func equals(_ box: Box2) -> Bool {
        box.min.equals(min) && box.max.equals(max)
    }
}
