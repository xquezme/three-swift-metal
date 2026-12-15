import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry created by lofting a surface through cross sections.
///
/// ```js
/// const geometry = new LoftGeometry( sections, { capStart: true, capEnd: true } );
/// ```
///
/// ```swift
/// let geometry = LoftGeometry(sections, Options(capStart: true, capEnd: true))
/// ```
@MainActor
@ThreeFlag("isLoftGeometry")
public final class LoftGeometry: BufferGeometry {
    /// The loft options.
    @ThreeMemberwiseInit
    public struct Options: Sendable, Equatable {
        /// Whether each section is a closed ring.
        @ThreeInit(default: true)
        public var closed: Bool

        /// Whether the first section is capped.
        @ThreeInit(default: false)
        public var capStart: Bool

        /// Whether the last section is capped.
        @ThreeInit(default: false)
        public var capEnd: Bool
    }

    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        /// The cross sections used to generate the loft.
        @ThreeInit(default: [])
        public var sections: [[Vector3]]
        /// Whether each section is a closed ring.
        @ThreeInit(default: true)
        public var closed: Bool
        /// Whether the first section is capped.
        @ThreeInit(default: false)
        public var capStart: Bool
        /// Whether the last section is capped.
        @ThreeInit(default: false)
        public var capEnd: Bool
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    /// Creates a loft geometry from ordered cross sections.
    public init(_ sections: [[Vector3]] = [], _ options: Options = Options()) {
        parameters = Parameters(
            sections: sections,
            closed: options.closed,
            capStart: options.capStart,
            capEnd: options.capEnd,
        )
        super.init()
        type = "LoftGeometry"

        let rows = sections.count
        guard rows >= 2 else {
            ThreeCore.error("THREE.LoftGeometry: At least two sections are required.")
            return
        }
        let columns = sections[0].count
        guard columns > 0 else {
            ThreeCore.error("THREE.LoftGeometry: All sections must have the same number of points.")
            return
        }
        for index in 1..<rows where sections[index].count != columns {
            ThreeCore.error("THREE.LoftGeometry: All sections must have the same number of points.")
            return
        }
        let closed = options.closed
        let capStart = options.capStart
        let capEnd = options.capEnd

        let pointsPerRow = closed ? columns + 1 : columns
        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var uvs: [CGFloat] = []

        var rowU: [CGFloat] = [0]
        for i in 1..<rows {
            var distance: CGFloat = 0
            for j in 0..<columns {
                distance += sections[i][j].distanceTo(sections[i - 1][j])
            }
            rowU.append(rowU[i - 1] + distance / CGFloat(columns))
        }
        let totalU = rowU[rows - 1]
        let columnFromPoint = { (section: [Vector3], index: Int) in
            section[index % columns]
        }

        for i in 0..<rows {
            let section = sections[i]
            var colV = [CGFloat](repeating: 0, count: pointsPerRow)
            if pointsPerRow > 1 {
                for j in 1..<pointsPerRow {
                    colV[j] =
                        colV[j - 1]
                        + columnFromPoint(section, j).distanceTo(columnFromPoint(section, j - 1))
                }
            }
            let totalV = pointsPerRow > 0 ? colV[pointsPerRow - 1] : 0
            for j in 0..<pointsPerRow {
                let point = columnFromPoint(section, j)
                vertices.append(contentsOf: [point.x, point.y, point.z])
                let u = totalU > 0 ? rowU[i] / totalU : CGFloat(i) / CGFloat(rows - 1)
                let v: CGFloat
                if totalV > 0 {
                    v = colV[j] / totalV
                } else if pointsPerRow > 1 {
                    v = CGFloat(j) / CGFloat(pointsPerRow - 1)
                } else {
                    v = 0
                }
                uvs.append(contentsOf: [u, v])
            }
        }

        for i in 0..<(rows - 1) {
            for j in 0..<(pointsPerRow - 1) {
                let a = i * pointsPerRow + j
                let b = i * pointsPerRow + j + 1
                let c = (i + 1) * pointsPerRow + j + 1
                let d = (i + 1) * pointsPerRow + j
                indices.append(contentsOf: [a, b, d])
                indices.append(contentsOf: [b, c, d])
            }
        }

        func generateCap(_ sectionIndex: Int) {
            let section = sections[sectionIndex]
            var centroid = Vector3()
            var normal = Vector3()
            for i in 0..<columns {
                let p = section[i]
                let q = section[(i + 1) % columns]
                centroid.add(p)
                normal.x += (p.y - q.y) * (p.z + q.z)
                normal.y += (p.z - q.z) * (p.x + q.x)
                normal.z += (p.x - q.x) * (p.y + q.y)
            }
            centroid.divideScalar(CGFloat(columns))
            normal.normalize()

            let neighbor = sections[sectionIndex == 0 ? 1 : rows - 2]
            var direction = Vector3()
            for i in 0..<columns {
                direction.add(neighbor[i])
            }
            direction.divideScalar(CGFloat(columns))
            direction.sub(centroid)
            if normal.dot(direction) > 0 {
                normal.negate()
            }

            var tangent = Vector3(1, 0, 0)
            if abs(normal.x) > 0.9 {
                tangent.set(0, 1, 0)
            }
            var bitangent = Vector3()
            bitangent.crossVectors(normal, tangent)
            bitangent.normalize()
            tangent.crossVectors(bitangent, normal)

            var contour: [Vector2] = []
            var points = section
            var offset = Vector3()
            for i in 0..<columns {
                offset.subVectors(points[i], centroid)
                contour.append(Vector2(offset.dot(tangent), offset.dot(bitangent)))
            }
            if ShapeUtils.isClockWise(contour) {
                contour.reverse()
                points.reverse()
            }
            let faces = ShapeUtils.triangulateShape(contour, [])

            var minPoint = Vector2(CGFloat.infinity, CGFloat.infinity)
            var maxPoint = Vector2(-CGFloat.infinity, -CGFloat.infinity)
            for point in contour {
                minPoint.x = min(minPoint.x, point.x)
                minPoint.y = min(minPoint.y, point.y)
                maxPoint.x = max(maxPoint.x, point.x)
                maxPoint.y = max(maxPoint.y, point.y)
            }
            let width = max(maxPoint.x - minPoint.x, CGFloat.ulpOfOne)
            let height = max(maxPoint.y - minPoint.y, CGFloat.ulpOfOne)

            let indexOffset = vertices.count / 3
            for i in 0..<columns {
                let point = points[i]
                vertices.append(contentsOf: [point.x, point.y, point.z])
                uvs.append(contentsOf: [
                    (contour[i].x - minPoint.x) / width,
                    (contour[i].y - minPoint.y) / height,
                ])
            }
            for face in faces {
                indices.append(contentsOf: [indexOffset + face[0], indexOffset + face[1], indexOffset + face[2]])
            }
        }

        if capStart {
            generateCap(0)
        }
        if capEnd {
            generateCap(rows - 1)
        }

        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
        computeVertexNormals()

        if closed, let normals = attributes["normal"] as? BufferAttribute {
            for i in 0..<rows {
                let a = i * pointsPerRow
                let b = i * pointsPerRow + (pointsPerRow - 1)
                var averaged = Vector3(
                    normals.getX(a) + normals.getX(b),
                    normals.getY(a) + normals.getY(b),
                    normals.getZ(a) + normals.getZ(b),
                )
                averaged.normalize()
                normals.setXYZ(a, averaged.x, averaged.y, averaged.z)
                normals.setXYZ(b, averaged.x, averaged.y, averaged.z)
            }
        }
    }

    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? LoftGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> LoftGeometry {
        let cloned = LoftGeometry()
        return cloned.copy(self)
    }
}
