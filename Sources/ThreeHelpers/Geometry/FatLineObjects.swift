import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Material parameters for fat lines.
///
/// ```js
/// const material = new LineMaterial( { color: 0xff0000, linewidth: 5 } );
/// ```
///
/// ```swift
/// let material = LineMaterial()
/// material.color = Color(0xff0000)
/// material.linewidth = 5
/// ```
@MainActor
open class LineMaterial: LineBasicMaterial {
    /// Line width in pixels or world units.
    public var worldUnits: Bool = false
    /// Whether dashed line spacing is enabled.
    public var dashed: Bool = false
    /// Scale for dash distances.
    public var dashScale: CGFloat = 1
    /// Length of dashes in pixels.
    public var dashSize: CGFloat = 1
    /// Length of gaps in pixels.
    public var gapSize: CGFloat = 1
    /// Offset into the dash pattern.
    public var dashOffset: CGFloat = 0
    /// Viewport resolution for screen-space line width.
    public var resolution = Vector2(1, 1)

    public required init() {
        super.init()
        type = "LineMaterial"
    }
}

/// A mesh that renders line segments as screen-space or world-space quads.
///
/// ```js
/// const lines = new LineSegments2( geometry, material );
/// ```
///
/// ```swift
/// let lines = LineSegments2(geometry: geometry, material: material)
/// ```
@MainActor
open class LineSegments2: Mesh {
    /// Whether this object is a fat line segments mesh.
    public let isLineSegments2: Bool = true
    /// Line segment distances for dashed rendering.
    public var lineDistances: [CGFloat] = []

    public required init() {
        super.init()
        geometry = LineSegmentsGeometry()
        material = LineMaterial()
        type = "LineSegments2"
    }

    /// Creates a line segments mesh with the given geometry and material.
    public init(geometry: LineSegmentsGeometry, material: LineMaterial = LineMaterial()) {
        super.init()
        self.geometry = geometry
        self.material = material
        type = "LineSegments2"
    }

    /// Sets segment start and end positions.
    @discardableResult
    public func setPositions(_ array: [CGFloat]) -> Self {
        (geometry as? LineSegmentsGeometry)?.setPositions(array)
        computeLineDistances()
        return self
    }

    /// Sets segment start and end colors.
    @discardableResult
    public func setColors(_ array: [CGFloat]) -> Self {
        (geometry as? LineSegmentsGeometry)?.setColors(array)
        return self
    }

    /// Computes cumulative line distances for dashed lines.
    public func computeLineDistances() {
        guard let geometry = geometry as? LineSegmentsGeometry else { return }
        guard let startAttr = geometry.attributes["instanceStart"] as? InterleavedBufferAttribute,
            let endAttr = geometry.attributes["instanceEnd"] as? InterleavedBufferAttribute
        else {
            return
        }
        let segmentCount = startAttr.count
        var startDistances = [CGFloat](repeating: 0, count: segmentCount)
        var endDistances = [CGFloat](repeating: 0, count: segmentCount)
        var length: CGFloat = 0
        for index in 0..<segmentCount {
            let sx = startAttr.getX(index)
            let sy = startAttr.getY(index)
            let sz = startAttr.getZ(index)
            let ex = endAttr.getX(index)
            let ey = endAttr.getY(index)
            let ez = endAttr.getZ(index)
            let dx = ex - sx
            let dy = ey - sy
            let dz = ez - sz
            let segmentLength = sqrt(dx * dx + dy * dy + dz * dz)
            startDistances[index] = length
            length += segmentLength
            endDistances[index] = length
        }
        lineDistances = startDistances + endDistances
        let buffer = InterleavedBuffer(
            TypedArray(kind: .float32, length: segmentCount * 2),
            2,
        )
        let values = zip(startDistances, endDistances).flatMap { [$0, $1] }
        for (index, value) in values.enumerated() { buffer.array.setElement(at: index, value) }
        geometry.setAttribute("instanceDistanceStart", InterleavedBufferAttribute(buffer, 1, 0))
        geometry.setAttribute("instanceDistanceEnd", InterleavedBufferAttribute(buffer, 1, 1))
    }
}

/// A connected polyline rendered as fat line segments.
///
/// ```js
/// const line = new Line2( geometry, material );
/// ```
///
/// ```swift
/// let line = Line2(geometry: geometry, material: material)
/// ```
@MainActor
public final class Line2: LineSegments2 {
    /// Whether this object is a fat line.
    public let isLine2: Bool = true

    public required init() {
        super.init()
        geometry = LineGeometry()
        type = "Line2"
    }

    public override init(geometry: LineSegmentsGeometry, material: LineMaterial = LineMaterial()) {
        super.init()
        self.geometry = geometry
        self.material = material
        type = "Line2"
    }

    /// Creates a line from polyline points.
    public convenience init(points: [Vector3], material: LineMaterial = LineMaterial()) {
        let geometry = LineGeometry()
        geometry.setFromPoints(points)
        self.init(geometry: geometry, material: material)
        computeLineDistances()
    }
}

/// A fat wireframe mesh generated from a source geometry.
///
/// ```js
/// const wireframe = new Wireframe( geometry );
/// ```
///
/// ```swift
/// let wireframe = Wireframe(geometry: geometry)
/// ```
@MainActor
public final class Wireframe: LineSegments2 {
    /// Whether this object is a fat wireframe.
    public let isWireframe: Bool = true

    public required init() {
        super.init()
        type = "Wireframe"
    }

    /// Creates a wireframe from an arbitrary mesh geometry.
    public override init(geometry: BufferGeometry, material: LineMaterial = LineMaterial()) {
        let wireGeometry = WireframeGeometry2(geometry)
        super.init()
        self.geometry = wireGeometry
        self.material = material
        type = "Wireframe"
    }
}
