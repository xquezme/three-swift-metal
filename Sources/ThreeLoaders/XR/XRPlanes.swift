import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

/// A container that turns detected XR planes into thin box meshes.
///
/// ```js
/// const planes = new XRPlanes( renderer );
/// scene.add( planes );
/// ```
///
/// ```swift
/// let planes = XRPlanes()
/// scene.add(planes)
/// ```
@MainActor
public final class XRPlanes: Object3D {
    /// A detected plane polygon and pose.
    @ThreeMemberwiseInit
    public struct Plane {
        /// The stable plane identifier used for change tracking.
        public var id: String
        /// The polygon points in plane space.
        public var polygon: [Vector3]
        /// The plane pose matrix.
        @ThreeInit(default: Matrix4())
        public var matrix: Matrix4
    }

    /// The tracked planes and their meshes.
    public private(set) var currentPlanes: [String: Mesh] = [:]
    private var lastPlaneIds: Set<String> = []

    /// Creates a plane container.
    ///
    /// - Parameter renderer: An optional renderer for API compatibility.
    public init(renderer: MetalRenderer? = nil) {
        super.init()
    }

    /// Creates an empty plane container.
    public required init() {
        super.init()
    }

    /// Updates the plane meshes from the currently detected planes.
    ///
    /// Dispatches `planeschanged` when any mesh is added or removed.
    public func updatePlanes(_ planes: [Plane]) {
        let incoming = Set(planes.map(\.id))
        var changed = false
        for (id, mesh) in currentPlanes where !incoming.contains(id) {
            mesh.geometry.dispose()
            mesh.material.dispose()
            remove(mesh)
            currentPlanes.removeValue(forKey: id)
            changed = true
        }
        for plane in planes where currentPlanes[plane.id] == nil {
            var minX = CGFloat.greatestFiniteMagnitude
            var maxX = -CGFloat.greatestFiniteMagnitude
            var minZ = CGFloat.greatestFiniteMagnitude
            var maxZ = -CGFloat.greatestFiniteMagnitude
            for point in plane.polygon {
                minX = min(minX, point.x)
                maxX = max(maxX, point.x)
                minZ = min(minZ, point.z)
                maxZ = max(maxZ, point.z)
            }
            let width = maxX - minX
            let height = maxZ - minZ
            let geometry = BoxGeometry(width, 0.01, height)
            let material = MeshBasicMaterial()
            let gray = 0xffffff * CGFloat.random(in: 0...1)
            material.color = Color(gray, gray, gray)
            let mesh = Mesh(geometry, material)
            mesh.position.setFromMatrixPosition(plane.matrix)
            mesh.quaternion.setFromRotationMatrix(plane.matrix)
            add(mesh)
            currentPlanes[plane.id] = mesh
            changed = true
        }
        lastPlaneIds = incoming
        if changed {
            dispatchEvent("planeschanged")
        }
    }
}
