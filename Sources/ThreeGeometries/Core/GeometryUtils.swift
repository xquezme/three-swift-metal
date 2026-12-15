import CoreGraphics
import Foundation
import ThreeMath

/// Procedural space-filling curve helpers.
///
/// ```js
/// const points = GeometryUtils.hilbert2D();
/// ```
///
/// ```swift
/// let points = GeometryUtils.hilbert2D()
/// ```
public enum GeometryUtils: Sendable {
    /// Generates points on a 2D Hilbert curve in the XZ plane.
    public static func hilbert2D(
        center: Vector3 = Vector3(0, 0, 0),
        size: CGFloat = 10,
        iterations: Int = 1,
        v0: Int = 0,
        v1: Int = 1,
        v2: Int = 2,
        v3: Int = 3,
    ) -> [Vector3] {
        let half = size / 2
        let corners = [
            Vector3(center.x - half, center.y, center.z - half),
            Vector3(center.x - half, center.y, center.z + half),
            Vector3(center.x + half, center.y, center.z + half),
            Vector3(center.x + half, center.y, center.z - half),
        ]
        let points = [corners[v0], corners[v1], corners[v2], corners[v3]]
        var remaining = iterations
        remaining -= 1
        if remaining >= 0 {
            return hilbert2D(center: points[0], size: half, iterations: remaining, v0: v0, v1: v3, v2: v2, v3: v1)
                + hilbert2D(center: points[1], size: half, iterations: remaining, v0: v0, v1: v1, v2: v2, v3: v3)
                + hilbert2D(center: points[2], size: half, iterations: remaining, v0: v0, v1: v1, v2: v2, v3: v3)
                + hilbert2D(center: points[3], size: half, iterations: remaining, v0: v2, v1: v1, v2: v0, v3: v3)
        }
        return points
    }

    /// Generates points on a 3D Hilbert curve.
    public static func hilbert3D(
        center: Vector3 = Vector3(0, 0, 0),
        size: CGFloat = 10,
        iterations: Int = 1,
        v0: Int = 0,
        v1: Int = 1,
        v2: Int = 2,
        v3: Int = 3,
        v4: Int = 4,
        v5: Int = 5,
        v6: Int = 6,
        v7: Int = 7,
    ) -> [Vector3] {
        let half = size / 2
        let corners = [
            Vector3(center.x - half, center.y + half, center.z - half),
            Vector3(center.x - half, center.y + half, center.z + half),
            Vector3(center.x - half, center.y - half, center.z + half),
            Vector3(center.x - half, center.y - half, center.z - half),
            Vector3(center.x + half, center.y - half, center.z - half),
            Vector3(center.x + half, center.y - half, center.z + half),
            Vector3(center.x + half, center.y + half, center.z + half),
            Vector3(center.x + half, center.y + half, center.z - half),
        ]
        let points = [
            corners[v0], corners[v1], corners[v2], corners[v3], corners[v4], corners[v5], corners[v6], corners[v7],
        ]
        var remaining = iterations
        remaining -= 1
        if remaining >= 0 {
            return hilbert3D(
                center: points[0],
                size: half,
                iterations: remaining,
                v0: v0,
                v1: v3,
                v2: v4,
                v3: v7,
                v4: v6,
                v5: v5,
                v6: v2,
                v7: v1,
            )
                + hilbert3D(
                    center: points[1],
                    size: half,
                    iterations: remaining,
                    v0: v0,
                    v1: v7,
                    v2: v6,
                    v3: v1,
                    v4: v2,
                    v5: v5,
                    v6: v4,
                    v7: v3,
                )
                + hilbert3D(
                    center: points[2],
                    size: half,
                    iterations: remaining,
                    v0: v0,
                    v1: v7,
                    v2: v6,
                    v3: v1,
                    v4: v2,
                    v5: v5,
                    v6: v4,
                    v7: v3,
                )
                + hilbert3D(
                    center: points[3],
                    size: half,
                    iterations: remaining,
                    v0: v2,
                    v1: v3,
                    v2: v0,
                    v3: v1,
                    v4: v6,
                    v5: v7,
                    v6: v4,
                    v7: v5,
                )
                + hilbert3D(
                    center: points[4],
                    size: half,
                    iterations: remaining,
                    v0: v2,
                    v1: v3,
                    v2: v0,
                    v3: v1,
                    v4: v6,
                    v5: v7,
                    v6: v4,
                    v7: v5,
                )
                + hilbert3D(
                    center: points[5],
                    size: half,
                    iterations: remaining,
                    v0: v4,
                    v1: v3,
                    v2: v2,
                    v3: v5,
                    v4: v6,
                    v5: v1,
                    v6: v0,
                    v7: v7,
                )
                + hilbert3D(
                    center: points[6],
                    size: half,
                    iterations: remaining,
                    v0: v4,
                    v1: v3,
                    v2: v2,
                    v3: v5,
                    v4: v6,
                    v5: v1,
                    v6: v0,
                    v7: v7,
                )
                + hilbert3D(
                    center: points[7],
                    size: half,
                    iterations: remaining,
                    v0: v6,
                    v1: v5,
                    v2: v2,
                    v3: v1,
                    v4: v0,
                    v5: v3,
                    v6: v4,
                    v7: v7,
                )
        }
        return points
    }

    /// Generates Gosper island points in the XY plane as flat `x, y, z` values.
    public static func gosper(size: CGFloat = 1) -> [CGFloat] {
        func fractalize(axiom: String, steps: Int, rules: [Character: String]) -> String {
            var input = axiom
            for _ in 0..<steps {
                var output = ""
                for character in input {
                    output += rules[character] ?? String(character)
                }
                input = output
            }
            return input
        }
        func points(from fractal: String, size: CGFloat, angle: CGFloat) -> [CGFloat] {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var heading: CGFloat = 0
            var path: [CGFloat] = [0, 0, 0]
            for character in fractal {
                switch character {
                case "+":
                    heading += angle
                case "-":
                    heading -= angle
                case "F":
                    x += size * cos(heading)
                    y += -size * sin(heading)
                    path.append(contentsOf: [x, y, 0])
                default:
                    break
                }
            }
            return path
        }
        let fractal = fractalize(
            axiom: "A",
            steps: 4,
            rules: ["A": "A+BF++BF-FA--FAFA-BF+", "B": "-FA+BFBF++BF+FA--FA-B"],
        )
        return points(from: fractal, size: size, angle: CGFloat.pi / 3)
    }
}
