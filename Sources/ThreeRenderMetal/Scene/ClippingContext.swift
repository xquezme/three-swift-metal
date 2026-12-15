import Foundation
import ThreeMath
import ThreeObjects

/// Tracks union and intersection clipping planes for a scene and its clipping groups.
///
/// ```js
/// const context = new ClippingContext();
/// context.updateGlobal( scene, camera );
/// ```
///
/// ```swift
/// let context = ClippingContext()
/// context.updateGlobal(scene, camera)
/// ```
@MainActor
public final class ClippingContext {
    private static var nextID = 0

    /// The context identifier.
    public let id: Int
    /// The context version. It increases when the plane layout changes.
    public var version = 0
    /// Whether clipping uses the intersection of the planes instead of their union.
    public var clipIntersection: Bool?
    /// A cache key for the current plane layout.
    public var cacheKey = ""
    /// Whether the shadow pass is active.
    public var shadowPass = false
    /// The view matrix used to project clipping planes.
    public var viewMatrix = Matrix4()
    /// The normal matrix used to project clipping planes.
    public var viewNormalMatrix = Matrix3()
    /// The intersection planes.
    public var intersectionPlanes: [Vector4] = []
    /// The union planes.
    public var unionPlanes: [Vector4] = []
    /// The parent context version used for the last update.
    public var parentVersion: Int?
    private var groupContexts: [ObjectIdentifier: ClippingContext] = [:]

    /// Creates a clipping context.
    public init(parentContext: ClippingContext? = nil) {
        id = Self.nextID
        Self.nextID += 1
        if let parentContext {
            viewMatrix = parentContext.viewMatrix
            viewNormalMatrix = parentContext.viewNormalMatrix
            shadowPass = parentContext.shadowPass
        }
    }

    /// Projects source clipping planes into destination vectors.
    public func projectPlanes(_ source: [Plane], _ destination: inout [Vector4], _ offset: Int) {
        for (index, sourcePlane) in source.enumerated() {
            var plane = sourcePlane
            plane.applyMatrix4(viewMatrix, viewNormalMatrix)
            let normal = plane.normal
            guard offset + index < destination.count else { continue }
            destination[offset + index].set(-normal.x, -normal.y, -normal.z, plane.constant)
        }
    }

    /// Updates the view matrix from the scene and camera.
    public func updateGlobal(_ scene: Scene, _ camera: Camera) {
        shadowPass = false
        if camera is ArrayCamera {
            viewMatrix.identity()
        } else {
            viewMatrix.copy(camera.matrixWorldInverse)
        }
        viewNormalMatrix.getNormalMatrix(viewMatrix)
    }

    /// Updates this context from a parent context and a clipping group.
    public func update(_ parentContext: ClippingContext, _ clippingGroup: ClippingGroup) {
        viewMatrix = parentContext.viewMatrix
        viewNormalMatrix = parentContext.viewNormalMatrix
        var didChange = false
        if parentContext.version != parentVersion {
            intersectionPlanes = parentContext.intersectionPlanes
            unionPlanes = parentContext.unionPlanes
            parentVersion = parentContext.version
        }
        if clippingGroup.clipIntersection {
            unionPlanes = parentContext.unionPlanes
        } else {
            intersectionPlanes = parentContext.intersectionPlanes
        }
        if clipIntersection != clippingGroup.clipIntersection {
            clipIntersection = clippingGroup.clipIntersection
            if clippingGroup.clipIntersection {
                unionPlanes.removeLast(max(0, unionPlanes.count - parentContext.unionPlanes.count))
            } else {
                intersectionPlanes.removeLast(
                    max(0, intersectionPlanes.count - parentContext.intersectionPlanes.count)
                )
            }
        }
        let sourcePlanes = clippingGroup.clippingPlanes
        let offset: Int
        if clipIntersection == true {
            offset = parentContext.intersectionPlanes.count
            let needed = offset + sourcePlanes.count
            if intersectionPlanes.count != needed {
                intersectionPlanes = Array(intersectionPlanes.prefix(offset))
                intersectionPlanes.append(
                    contentsOf: Array(repeating: Vector4(), count: needed - intersectionPlanes.count)
                )
                didChange = true
            }
            projectPlanes(sourcePlanes, &intersectionPlanes, offset)
        } else {
            offset = parentContext.unionPlanes.count
            let needed = offset + sourcePlanes.count
            if unionPlanes.count != needed {
                unionPlanes = Array(unionPlanes.prefix(offset))
                unionPlanes.append(contentsOf: Array(repeating: Vector4(), count: needed - unionPlanes.count))
                didChange = true
            }
            projectPlanes(sourcePlanes, &unionPlanes, offset)
        }
        if didChange {
            version += 1
            cacheKey = "\(id):\(intersectionPlanes.count):\(unionPlanes.count)"
        }
    }

    /// Returns the context for a clipping group.
    public func getGroupContext(_ clippingGroup: ClippingGroup) -> ClippingContext {
        if shadowPass && !clippingGroup.clipShadows { return self }
        let key = ObjectIdentifier(clippingGroup)
        if let existing = groupContexts[key] {
            existing.update(self, clippingGroup)
            return existing
        }
        let context = ClippingContext(parentContext: self)
        groupContexts[key] = context
        context.update(self, clippingGroup)
        return context
    }

    /// The number of union clipping planes.
    public var unionClippingCount: Int { unionPlanes.count }
}
