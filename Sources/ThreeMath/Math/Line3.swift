import CoreGraphics
import Foundation
import ThreeMacros

/// A line segment in 3D space represented by a start and an end point.
///
/// ```js
/// const line = new THREE.Line3( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 1, 1, 1 ) );
/// const center = line.getCenter( new THREE.Vector3() );
/// ```
///
/// ```swift
/// let line = Line3(Vector3(0, 0, 0), Vector3(1, 1, 1))
/// var center = Vector3()
/// line.getCenter(&center)
/// ```
@ThreeMemberwiseInit
public struct Line3: Sendable, Equatable, Hashable {
    /// Start of the line segment.
    @ThreeInit(label: "_", default: Vector3())
    public var start: Vector3

    /// End of the line segment.
    @ThreeInit(label: "_", default: Vector3())
    public var end: Vector3

    @discardableResult
    public mutating func set(_ start: Vector3, _ end: Vector3) -> Self {
        self.start.copy(start)
        self.end.copy(end)
        return self
    }

    @discardableResult
    public mutating func copy(_ line: Line3) -> Self {
        start.copy(line.start)
        end.copy(line.end)
        return self
    }

    @discardableResult
    public func getCenter(_ target: inout Vector3) -> Vector3 {
        target.addVectors(start, end)
        return target.multiplyScalar(0.5)
    }

    @discardableResult
    public func delta(_ target: inout Vector3) -> Vector3 {
        target.subVectors(end, start)
        return target
    }

    public func distanceSq() -> CGFloat {
        start.distanceToSquared(end)
    }

    public func distance() -> CGFloat {
        start.distanceTo(end)
    }

    @discardableResult
    public func at(_ t: CGFloat, _ target: inout Vector3) -> Vector3 {
        target.subVectors(end, start)
        target.multiplyScalar(t)
        return target.add(start)
    }

    public func closestPointToPointParameter(_ point: Vector3, _ clampToLine: Bool) -> CGFloat {
        var startPoint = Vector3()
        startPoint.subVectors(point, start)
        var startEnd = Vector3()
        startEnd.subVectors(end, start)

        let startEnd2 = startEnd.dot(startEnd)
        if startEnd2 == 0 { return 0 }

        let startEndStartP = startEnd.dot(startPoint)
        var t = startEndStartP / startEnd2

        if clampToLine {
            t = MathUtils.clamp(t, 0, 1)
        }

        return t
    }

    @discardableResult
    public func closestPointToPoint(_ point: Vector3, _ clampToLine: Bool, _ target: inout Vector3) -> Vector3 {
        let t = closestPointToPointParameter(point, clampToLine)
        target.subVectors(end, start)
        target.multiplyScalar(t)
        return target.add(start)
    }

    public func distanceSqToLine3(_ line: Line3) -> CGFloat {
        var c1 = Vector3()
        var c2 = Vector3()
        return distanceSqToLine3(line, &c1, &c2)
    }

    public func distanceSqToLine3(_ line: Line3, _ c1: inout Vector3) -> CGFloat {
        var c2 = Vector3()
        return distanceSqToLine3(line, &c1, &c2)
    }

    public func distanceSqToLine3(_ line: Line3, _ c1: inout Vector3, _ c2: inout Vector3) -> CGFloat {
        let epsilon: CGFloat = 1e-8 * 1e-8
        var s: CGFloat = 0
        var t: CGFloat = 0

        let p1 = start
        let p2 = line.start
        let q1 = end
        let q2 = line.end

        var d1 = Vector3()
        d1.subVectors(q1, p1)
        var d2 = Vector3()
        d2.subVectors(q2, p2)
        var r = Vector3()
        r.subVectors(p1, p2)

        let a = d1.dot(d1)
        let e = d2.dot(d2)
        let f = d2.dot(r)

        if a <= epsilon && e <= epsilon {
            c1.copy(p1)
            c2.copy(p2)
            return c1.distanceToSquared(c2)
        }

        if a <= epsilon {
            s = 0
            t = f / e
            t = MathUtils.clamp(t, 0, 1)
        } else {
            let c = d1.dot(r)

            if e <= epsilon {
                t = 0
                s = MathUtils.clamp(-c / a, 0, 1)
            } else {
                let b = d1.dot(d2)
                let denom = a * e - b * b

                if denom != 0 {
                    s = MathUtils.clamp((b * f - c * e) / denom, 0, 1)
                } else {
                    s = 0
                }

                t = (b * s + f) / e

                if t < 0 {
                    t = 0
                    s = MathUtils.clamp(-c / a, 0, 1)
                } else if t > 1 {
                    t = 1
                    s = MathUtils.clamp((b - c) / a, 0, 1)
                }
            }
        }

        c1.copy(p1)
        c1.addScaledVector(d1, s)
        c2.copy(p2)
        c2.addScaledVector(d2, t)

        return c1.distanceToSquared(c2)
    }

    @discardableResult
    public func distanceSqToLine3(_ line: Line3, _ c1: inout Vector3?, _ c2: inout Vector3?) -> CGFloat {
        var point1 = Vector3()
        var point2 = Vector3()
        let result = distanceSqToLine3(line, &point1, &point2)
        if c1 != nil { c1 = point1 }
        if c2 != nil { c2 = point2 }
        return result
    }

    @discardableResult
    public mutating func applyMatrix4(_ matrix: Matrix4) -> Self {
        start.applyMatrix4(matrix)
        end.applyMatrix4(matrix)
        return self
    }

    public func equals(_ line: Line3) -> Bool {
        line.start.equals(start) && line.end.equals(end)
    }

    public func clone() -> Line3 {
        var line = Line3()
        line.copy(self)
        return line
    }
}
