import CoreGraphics
import ThreeMath

private struct ShapePathEntry {
    enum Role {
        case outer
        case hole
    }

    let subPath: Path
    let points: [Vector2]
    let boundingBox: Box2
    let interiorPoint: Vector2
    let absArea: CGFloat
    let order: Int
    var winding: Int
    var container: Int?
    var exclude: Bool = false
    var role: Role?
}

private func pointInPolygon(_ p: Vector2, _ polygon: [Vector2]) -> Bool {
    var inside = false
    let n = polygon.count
    guard n > 0 else { return false }

    var j = n - 1
    for i in 0..<n {
        let a = polygon[i]
        let b = polygon[j]

        if (a.y > p.y) != (b.y > p.y),
            p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x
        {
            inside.toggle()
        }

        j = i
    }

    return inside
}

private func getInteriorPoint(_ polygon: [Vector2], _ boundingBox: Box2) -> Vector2 {
    var point = Vector2()
    boundingBox.getCenter(&point)

    if pointInPolygon(point, polygon) {
        return point
    }

    let y = point.y
    var intercepts: [CGFloat] = []
    let n = polygon.count

    for i in 0..<n {
        let a = polygon[i]
        let b = polygon[(i + 1) % n]

        if (a.y > y) != (b.y > y) {
            let x = a.x + (y - a.y) * (b.x - a.x) / (b.y - a.y)
            intercepts.append(x)
        }
    }

    if intercepts.count > 1 {
        intercepts.sort()
        point.x = (intercepts[0] + intercepts[1]) / 2
    }

    return point
}

/// A series of paths that can be converted into an array of shapes.
@MainActor
public class ShapePath {
    /// The type used for type detection.
    public var type: String = "ShapePath"

    /// The color of the shape path.
    public var color = Color()

    /// The paths generated for this shape path.
    public var subPaths: [Path] = []

    /// The current path being generated.
    public var currentPath: Path?

    /// Custom data attached to the shape path, such as SVG style information.
    public var userData: [String: Any] = [:]

    public init() {}

    /// Creates a new path and moves its current point to the given coordinates.
    @discardableResult
    public func moveTo(_ x: CGFloat, _ y: CGFloat) -> Self {
        let path = Path()
        currentPath = path
        subPaths.append(path)
        path.moveTo(x, y)
        return self
    }

    /// Adds a line segment to the current path.
    @discardableResult
    public func lineTo(_ x: CGFloat, _ y: CGFloat) -> Self {
        guard let currentPath else { return self }
        currentPath.lineTo(x, y)
        return self
    }

    /// Adds a quadratic Bezier segment to the current path.
    @discardableResult
    public func quadraticCurveTo(_ aCPx: CGFloat, _ aCPy: CGFloat, _ aX: CGFloat, _ aY: CGFloat) -> Self {
        guard let currentPath else { return self }
        currentPath.quadraticCurveTo(aCPx, aCPy, aX, aY)
        return self
    }

    /// Adds a cubic Bezier segment to the current path.
    @discardableResult
    public func bezierCurveTo(
        _ aCP1x: CGFloat,
        _ aCP1y: CGFloat,
        _ aCP2x: CGFloat,
        _ aCP2y: CGFloat,
        _ aX: CGFloat,
        _ aY: CGFloat,
    ) -> Self {
        guard let currentPath else { return self }
        currentPath.bezierCurveTo(aCP1x, aCP1y, aCP2x, aCP2y, aX, aY)
        return self
    }

    /// Adds a spline through the given points to the current path.
    @discardableResult
    public func splineThru(_ pts: [Vector2]) -> Self {
        guard let currentPath else { return self }
        currentPath.splineThru(pts)
        return self
    }

    /// Converts the sub-paths into an array of shapes using their winding and fill rule.
    public func toShapes() -> [Shape] {
        var fillRule = "nonzero"
        if let style = userData["style"] as? [String: Any],
            let value = style["fillRule"] as? String
        {
            fillRule = value
        }

        if fillRule != "nonzero" && fillRule != "evenodd" {
            print("Fill-rule \"\(fillRule)\" is not supported, falling back to \"nonzero\".")
            fillRule = "nonzero"
        }

        let usesNonzero = fillRule == "nonzero"
        let isInside: (Int) -> Bool = { winding in
            usesNonzero ? winding != 0 : (winding & 1) != 0
        }

        var entries: [ShapePathEntry] = []

        for (index, subPath) in subPaths.enumerated() {
            let points = subPath.getPoints()
            if points.count < 3 { continue }

            let area = PolygonUtils.area(points)
            if area == 0 { continue }

            var boundingBox = Box2()
            for point in points {
                boundingBox.expandByPoint(point)
            }

            entries.append(
                ShapePathEntry(
                    subPath: subPath,
                    points: points,
                    boundingBox: boundingBox,
                    interiorPoint: getInteriorPoint(points, boundingBox),
                    absArea: abs(area),
                    order: index,
                    winding: area < 0 ? -1 : 1,
                )
            )
        }

        entries.sort {
            if $0.absArea == $1.absArea {
                return $0.order < $1.order
            }
            return $0.absArea > $1.absArea
        }

        for i in entries.indices {
            var entry = entries[i]
            var containerWinding = 0

            if i > 0 {
                for j in stride(from: i - 1, through: 0, by: -1) {
                    let candidate = entries[j]
                    if !candidate.boundingBox.containsBox(entry.boundingBox) { continue }
                    if !pointInPolygon(entry.interiorPoint, candidate.points) { continue }

                    entry.container = candidate.exclude ? candidate.container : j
                    containerWinding = candidate.winding
                    entry.winding += containerWinding
                    break
                }
            }

            if isInside(entry.winding) == isInside(containerWinding) {
                entry.exclude = true
            }

            entries[i] = entry
        }

        for i in entries.indices {
            if entries[i].exclude { continue }
            if entries[i].container == nil {
                entries[i].role = .outer
            } else if let container = entries[i].container, entries[container].role == .hole {
                entries[i].role = .outer
            } else {
                entries[i].role = .hole
            }
        }

        var shapes: [Shape] = []
        var shapeByEntry: [Int: Shape] = [:]

        for i in entries.indices {
            if entries[i].exclude || entries[i].role != .outer { continue }
            let shape = Shape()
            shape.curves = entries[i].subPath.curves
            shapes.append(shape)
            shapeByEntry[i] = shape
        }

        for i in entries.indices {
            if entries[i].exclude || entries[i].role != .hole { continue }
            guard let container = entries[i].container, let shape = shapeByEntry[container] else {
                continue
            }
            let hole = Path()
            hole.curves = entries[i].subPath.curves
            shape.holes.append(hole)
        }

        return shapes
    }
}
