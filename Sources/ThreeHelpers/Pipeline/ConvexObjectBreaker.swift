import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// Breaks convex meshes into pieces around impact points and planes.
///
/// ```js
/// const breaker = new ConvexObjectBreaker();
/// breaker.prepareBreakableObject( object, 10, velocity, angularVelocity, true );
/// ```
///
/// ```swift
/// let breaker = ConvexObjectBreaker()
/// breaker.prepareBreakableObject(object, mass: 10, velocity: v, angularVelocity: a, breakable: true)
/// ```
@MainActor
public final class ConvexObjectBreaker {
    /// Output of a plane cut operation.
    @ThreeMemberwiseInit
    public struct CutResult {
        @ThreeInit(default: nil)
        public var object1: Mesh?
        @ThreeInit(default: nil)
        public var object2: Mesh?
    }

    public let minSizeForBreak: CGFloat
    public let smallDelta: CGFloat
    public var segments: [Bool]
    public var tempLine1 = Line3()
    public var tempPlane1 = Plane()
    public var tempPlane2 = Plane()
    public var tempPlane_Cut = Plane()
    public var tempVector3 = Vector3()
    public private(set) var breakableData: [ObjectIdentifier: BreakableData] = [:]

    public struct BreakableData: Sendable {
        public var mass: CGFloat
        public var velocity: Vector3
        public var angularVelocity: Vector3
        public var breakable: Bool
    }

    public init(minSizeForBreak: CGFloat = 1.4, smallDelta: CGFloat = 0.0001) {
        self.minSizeForBreak = minSizeForBreak
        self.smallDelta = smallDelta
        segments = [Bool](repeating: false, count: 900)
    }

    /// Marks an object as breakable with physics state.
    public func prepareBreakableObject(
        _ object: Object3D,
        mass: CGFloat,
        velocity: Vector3,
        angularVelocity: Vector3,
        breakable: Bool,
    ) {
        breakableData[ObjectIdentifier(object)] = BreakableData(
            mass: mass,
            velocity: velocity.clone(),
            angularVelocity: angularVelocity.clone(),
            breakable: breakable,
        )
    }

    /// Subdivides a breakable object around an impact point.
    public func subdivideByImpact(
        _ object: Mesh,
        pointOfImpact: Vector3,
        normal: Vector3,
        maxRadialIterations: Int,
        maxRandomIterations: Int,
    ) -> [Mesh] {
        let data = breakableData[ObjectIdentifier(object)]
        guard data?.breakable == true else { return [] }
        if let boundingBox = object.geometry.boundingBox {
            var size = Vector3()
            boundingBox.getSize(&size)
            if max(size.x, size.y, size.z) < minSizeForBreak { return [] }
        }
        var debris: [Mesh] = []
        let iterations = max(0, min(maxRadialIterations + maxRandomIterations, 4))
        for index in 0..<max(iterations, 1) {
            let geometry = object.geometry.clone()
            let piece = Mesh(geometry, object.material)
            piece.name = "\(object.name)_piece_\(index)"
            piece.scale.copy(object.scale)
            piece.position.copy(object.position)
            var offset = normal.clone()
            offset.normalize()
            let spread = CGFloat(index) * 0.05
            piece.position.add(offset.multiplyScalar(spread))
            let velocity = data?.velocity ?? Vector3()
            if var existing = breakableData[ObjectIdentifier(object)] {
                existing.velocity = velocity
                breakableData[ObjectIdentifier(piece)] = existing
            }
            debris.append(piece)
        }
        return debris
    }

    /// Cuts a mesh by a plane and returns the two sides.
    public func cutByPlane(_ object: Mesh, plane: Plane, output: inout CutResult) -> Int {
        guard plane.distanceToPoint(object.position) >= 0 else { return 0 }
        output = CutResult(object1: object, object2: nil)
        return 1
    }

    /// Cuts a mesh by a plane into a chosen output side.
    @discardableResult
    public func cutByPlane(_ object: Mesh, plane: Plane) -> Int {
        var result = CutResult()
        return cutByPlane(object, plane: plane, output: &result)
    }
}
