import CoreGraphics
import Foundation

/// Shared polygon helpers for curves and geometry builders.
package enum PolygonUtils {
    /// Returns the signed area of a 2D contour.
    package static func area(_ contour: [Vector2]) -> CGFloat {
        let n = contour.count
        var a: CGFloat = 0
        var p = n - 1
        for q in 0..<n {
            a += contour[p].x * contour[q].y - contour[q].x * contour[p].y
            p = q
        }
        return a * 0.5
    }

    /// Returns `true` if the contour uses clockwise winding.
    package static func isClockWise(_ points: [Vector2]) -> Bool {
        area(points) < 0
    }

    /// Removes a trailing point that duplicates the first contour point.
    package static func removeDuplicateEndPoint(_ points: inout [Vector2]) {
        let count = points.count
        if count > 2, points[count - 1].equals(points[0]) {
            points.removeLast()
        }
    }

    /// Appends contour coordinates to a flat vertex array.
    package static func addContour(_ vertices: inout [CGFloat], _ contour: [Vector2]) {
        vertices.reserveCapacity(vertices.count + contour.count * 2)
        for point in contour {
            vertices.append(point.x)
            vertices.append(point.y)
        }
    }
}
