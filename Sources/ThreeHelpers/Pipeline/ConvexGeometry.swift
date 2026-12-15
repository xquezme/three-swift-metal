import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Generates a convex hull mesh from a set of points.
///
/// ```js
/// const geometry = new ConvexGeometry( points );
/// ```
///
/// ```swift
/// let geometry = ConvexGeometry(points)
/// ```
@MainActor
public final class ConvexGeometry: BufferGeometry {
    public required override init() {
        super.init()
        type = "ConvexGeometry"
    }

    /// Creates a convex hull geometry from points.
    public init(_ points: [Vector3]) {
        super.init()
        type = "ConvexGeometry"
        setFromPoints(points)
    }

    /// Rebuilds the geometry from the given points.
    @discardableResult
    public override func setFromPoints(_ points: [Vector3]) -> Self {
        let hull = ConvexHull().setFromPoints(points)
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        for face in hull.faces {
            guard var edge = face.edge else { continue }
            let start = edge
            var guardCount = 0
            repeat {
                let point = edge.head().point
                vertices.append(contentsOf: [point.x, point.y, point.z])
                normals.append(contentsOf: [face.normal.x, face.normal.y, face.normal.z])
                guard let next = edge.next else { break }
                edge = next
                guardCount += 1
            } while edge !== start && guardCount < 64
        }
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        computeBoundingBox()
        computeBoundingSphere()
        return self
    }
}
