import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// A series of vertex pairs forming line segments for wide-line rendering.
///
/// ```js
/// const geometry = new LineSegmentsGeometry();
/// geometry.setPositions( positions );
/// ```
///
/// ```swift
/// let geometry = LineSegmentsGeometry()
/// geometry.setPositions(positions)
/// ```
@MainActor
@ThreeFlag("isLineSegmentsGeometry")
open class LineSegmentsGeometry: InstancedBufferGeometry {
    public required override init() {
        super.init()
        type = "LineSegmentsGeometry"
        let positions: [CGFloat] = [-1, 2, 0, 1, 2, 0, -1, 1, 0, 1, 1, 0, -1, 0, 0, 1, 0, 0, -1, -1, 0, 1, -1, 0]
        let uvs: [CGFloat] = [-1, 2, 1, 2, -1, 1, 1, 1, -1, -1, 1, -1, -1, -2, 1, -2]
        let index = [0, 2, 1, 2, 3, 1, 2, 4, 3, 4, 5, 3, 4, 6, 5, 6, 7, 5]
        setIndex(index)
        setAttribute("position", Float32BufferAttribute(positions, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    /// Applies a matrix to the instance start and end positions.
    @discardableResult
    open override func applyMatrix4(_ matrix: Matrix4) -> Self {
        if let start = attributes["instanceStart"] as? InterleavedBufferAttribute,
            let end = attributes["instanceEnd"] as? InterleavedBufferAttribute
        {
            start.applyMatrix4(matrix)
            end.applyMatrix4(matrix)
            start.needsUpdate = true
        }
        if boundingBox != nil {
            computeBoundingBox()
        }
        if boundingSphere != nil {
            computeBoundingSphere()
        }
        return self
    }

    /// Sets segment start and end positions from a flat array.
    @discardableResult
    open func setPositions(_ array: [CGFloat]) -> Self {
        let buffer = InstancedInterleavedBuffer(TypedArray(array, kind: .float32), 6, 1)
        setAttribute("instanceStart", InterleavedBufferAttribute(buffer, 3, 0))
        setAttribute("instanceEnd", InterleavedBufferAttribute(buffer, 3, 3))
        instanceCount = CGFloat(attributes["instanceStart"]?.count ?? 0)
        computeBoundingBox()
        computeBoundingSphere()
        return self
    }

    /// Sets segment start and end colors from a flat array.
    @discardableResult
    open func setColors(_ array: [CGFloat]) -> Self {
        let buffer = InstancedInterleavedBuffer(TypedArray(array, kind: .float32), 6, 1)
        setAttribute("instanceColorStart", InterleavedBufferAttribute(buffer, 3, 0))
        setAttribute("instanceColorEnd", InterleavedBufferAttribute(buffer, 3, 3))
        return self
    }

    /// Configures the geometry from a wireframe geometry.
    @discardableResult
    public func fromWireframeGeometry(_ geometry: WireframeGeometry) -> Self {
        setPositions(geometry.attributes["position"]?.array.toArray() ?? [])
        return self
    }

    /// Configures the geometry from an edges geometry.
    @discardableResult
    public func fromEdgesGeometry(_ geometry: EdgesGeometry) -> Self {
        setPositions(geometry.attributes["position"]?.array.toArray() ?? [])
        return self
    }

    /// Configures the geometry from a mesh wireframe.
    @discardableResult
    public func fromMesh(_ mesh: Mesh) -> Self {
        fromWireframeGeometry(WireframeGeometry(mesh.geometry))
        return self
    }

    /// Configures the geometry from non-indexed line segments.
    @discardableResult
    public func fromLineSegments(_ lineSegments: LineSegments) -> Self {
        setPositions(lineSegments.geometry.attributes["position"]?.array.toArray() ?? [])
        return self
    }

    open override func computeBoundingBox() {
        var box = boundingBox ?? Box3()
        if let start = attributes["instanceStart"] as? any BufferAttributeReadable,
            let end = attributes["instanceEnd"] as? any BufferAttributeReadable
        {
            box.setFromBufferAttribute(start)
            var endBox = Box3()
            endBox.setFromBufferAttribute(end)
            box.union(endBox)
        }
        boundingBox = box
    }

    open override func computeBoundingSphere() {
        if boundingBox == nil {
            computeBoundingBox()
        }
        var sphere = boundingSphere ?? Sphere()
        if let start = attributes["instanceStart"] as? InterleavedBufferAttribute,
            let end = attributes["instanceEnd"] as? InterleavedBufferAttribute,
            let box = boundingBox
        {
            var center = Vector3()
            box.getCenter(&center)
            var maxRadiusSq: CGFloat = 0
            var vector = Vector3()
            for i in 0..<start.count {
                vector.x = start.getX(i)
                vector.y = start.getY(i)
                vector.z = start.getZ(i)
                maxRadiusSq = max(maxRadiusSq, center.distanceToSquared(vector))
                vector.x = end.getX(i)
                vector.y = end.getY(i)
                vector.z = end.getZ(i)
                maxRadiusSq = max(maxRadiusSq, center.distanceToSquared(vector))
            }
            sphere.center = center
            sphere.radius = sqrt(maxRadiusSq)
            if sphere.radius.isNaN {
                ThreeCore.error(
                    "THREE.LineSegmentsGeometry.computeBoundingSphere(): Computed radius is NaN. The instanced position data is likely to have NaN values."
                )
            }
        }
        boundingSphere = sphere
    }
}

/// A chain of vertices forming a polyline for wide-line rendering.
///
/// ```js
/// const geometry = new LineGeometry();
/// geometry.setFromPoints( points );
/// ```
///
/// ```swift
/// let geometry = LineGeometry()
/// geometry.setFromPoints(points)
/// ```
@MainActor
@ThreeFlag("isLineGeometry")
public final class LineGeometry: LineSegmentsGeometry {
    public required init() {
        super.init()
        type = "LineGeometry"
    }

    @discardableResult
    public override func setPositions(_ array: [CGFloat]) -> Self {
        let length = array.count - 3
        var points = [CGFloat](repeating: 0, count: 2 * max(0, length))
        if length > 0 {
            var i = 0
            while i < length {
                points[2 * i] = array[i]
                points[2 * i + 1] = array[i + 1]
                points[2 * i + 2] = array[i + 2]
                points[2 * i + 3] = array[i + 3]
                points[2 * i + 4] = array[i + 4]
                points[2 * i + 5] = array[i + 5]
                i += 3
            }
        }
        super.setPositions(points)
        return self
    }

    @discardableResult
    public override func setColors(_ array: [CGFloat]) -> Self {
        let length = array.count - 3
        var colors = [CGFloat](repeating: 0, count: 2 * max(0, length))
        if length > 0 {
            var i = 0
            while i < length {
                colors[2 * i] = array[i]
                colors[2 * i + 1] = array[i + 1]
                colors[2 * i + 2] = array[i + 2]
                colors[2 * i + 3] = array[i + 3]
                colors[2 * i + 4] = array[i + 4]
                colors[2 * i + 5] = array[i + 5]
                i += 3
            }
        }
        super.setColors(colors)
        return self
    }

    /// Sets positions from a sequence of points.
    @discardableResult
    public override func setFromPoints(_ points: [Vector3]) -> Self {
        let count = max(0, points.count - 1)
        var positions = [CGFloat](repeating: 0, count: 6 * count)
        for i in 0..<count {
            positions[6 * i] = points[i].x
            positions[6 * i + 1] = points[i].y
            positions[6 * i + 2] = points[i].z
            positions[6 * i + 3] = points[i + 1].x
            positions[6 * i + 4] = points[i + 1].y
            positions[6 * i + 5] = points[i + 1].z
        }
        super.setPositions(positions)
        return self
    }

    /// Sets positions from a sequence of 2D points.
    @discardableResult
    public func setFromPoints(_ points: [Vector2]) -> Self {
        setFromPoints(points.map { Vector3($0.x, $0.y, 0) })
    }

    /// Configures the geometry from a non-indexed line geometry.
    @discardableResult
    public func fromLine(_ line: Line) -> Self {
        setPositions(line.geometry.attributes["position"]?.array.toArray() ?? [])
        return self
    }
}

/// A line segments geometry built from a wireframe geometry for wide-line rendering.
///
/// ```js
/// const geometry = new WireframeGeometry2( mesh.geometry );
/// ```
///
/// ```swift
/// let geometry = WireframeGeometry2(mesh.geometry)
/// ```
@MainActor
@ThreeFlag("isWireframeGeometry2")
public final class WireframeGeometry2: LineSegmentsGeometry {
    public init(_ geometry: BufferGeometry) {
        super.init()
        type = "WireframeGeometry2"
        fromWireframeGeometry(WireframeGeometry(geometry))
    }

    public required init() {
        super.init()
        type = "WireframeGeometry2"
    }
}
