import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A polyhedron geometry built from a flat vertex array and index array,
/// projected onto a sphere and subdivided to the requested detail level.
@MainActor
@ThreeFlag("isPolyhedronGeometry")
open class PolyhedronGeometry: BufferGeometry {
    /// The constructor parameters used to generate the geometry.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable, Equatable {
        @ThreeInit(default: [])
        public var vertices: [CGFloat]
        @ThreeInit(default: [])
        public var indices: [Int]
        @ThreeInit(default: 1)
        public var radius: CGFloat
        @ThreeInit(default: 0)
        public var detail: Int
    }

    /// The constructor parameters used to generate the geometry.
    public var parameters: Parameters

    public init(
        _ vertices: [CGFloat] = [],
        _ indices: [Int] = [],
        _ radius: CGFloat = 1,
        _ detail: Int = 0,
    ) {
        parameters = Parameters(vertices: vertices, indices: indices, radius: radius, detail: detail)
        super.init()
        type = "PolyhedronGeometry"

        var vertexBuffer: [CGFloat] = []
        var uvBuffer: [CGFloat] = []

        func getVertexByIndex(_ index: Int, _ vertex: inout Vector3) {
            let stride = index * 3
            vertex.x = vertices[stride + 0]
            vertex.y = vertices[stride + 1]
            vertex.z = vertices[stride + 2]
        }

        func pushVertex(_ vertex: Vector3) {
            vertexBuffer.append(vertex.x)
            vertexBuffer.append(vertex.y)
            vertexBuffer.append(vertex.z)
        }

        func azimuth(_ vector: Vector3) -> CGFloat {
            atan2(vector.z, -vector.x)
        }

        func inclination(_ vector: Vector3) -> CGFloat {
            atan2(-vector.y, sqrt(vector.x * vector.x + vector.z * vector.z))
        }

        func correctUV(_ uv: Vector2, _ stride: Int, _ vector: Vector3, _ azimuthValue: CGFloat) {
            if azimuthValue < 0 && uv.x == 1 {
                uvBuffer[stride] = uv.x - 1
            }
            if vector.x == 0 && vector.z == 0 {
                uvBuffer[stride] = azimuthValue / 2 / .pi + 0.5
            }
        }

        func correctUVs() {
            var a = Vector3()
            var b = Vector3()
            var c = Vector3()
            var centroid = Vector3()
            var uvA = Vector2()
            var uvB = Vector2()
            var uvC = Vector2()

            var i = 0
            var j = 0
            while i < vertexBuffer.count {
                a.set(vertexBuffer[i + 0], vertexBuffer[i + 1], vertexBuffer[i + 2])
                b.set(vertexBuffer[i + 3], vertexBuffer[i + 4], vertexBuffer[i + 5])
                c.set(vertexBuffer[i + 6], vertexBuffer[i + 7], vertexBuffer[i + 8])

                uvA.set(uvBuffer[j + 0], uvBuffer[j + 1])
                uvB.set(uvBuffer[j + 2], uvBuffer[j + 3])
                uvC.set(uvBuffer[j + 4], uvBuffer[j + 5])

                centroid.copy(a)
                centroid.add(b)
                centroid.add(c)
                centroid.divideScalar(3)

                let azi = azimuth(centroid)
                correctUV(uvA, j + 0, a, azi)
                correctUV(uvB, j + 2, b, azi)
                correctUV(uvC, j + 4, c, azi)

                i += 9
                j += 6
            }
        }

        func correctSeam() {
            var i = 0
            while i < uvBuffer.count {
                let x0 = uvBuffer[i + 0]
                let x1 = uvBuffer[i + 2]
                let x2 = uvBuffer[i + 4]

                let maxValue = Swift.max(x0, x1, x2)
                let minValue = Swift.min(x0, x1, x2)

                if maxValue > 0.9 && minValue < 0.1 {
                    if x0 < 0.2 { uvBuffer[i + 0] += 1 }
                    if x1 < 0.2 { uvBuffer[i + 2] += 1 }
                    if x2 < 0.2 { uvBuffer[i + 4] += 1 }
                }
                i += 6
            }
        }

        func generateUVs() {
            var vertex = Vector3()
            var i = 0
            while i < vertexBuffer.count {
                vertex.x = vertexBuffer[i + 0]
                vertex.y = vertexBuffer[i + 1]
                vertex.z = vertexBuffer[i + 2]

                let u = azimuth(vertex) / 2 / .pi + 0.5
                let v = inclination(vertex) / .pi + 0.5
                uvBuffer.append(u)
                uvBuffer.append(1 - v)
                i += 3
            }

            correctUVs()
            correctSeam()
        }

        func subdivideFace(_ a: Vector3, _ b: Vector3, _ c: Vector3, _ detail: Int) {
            let cols = detail + 1
            var v: [[Vector3]] = []

            for i in 0...cols {
                var row: [Vector3] = []
                var aj = a.clone()
                aj.lerp(c, CGFloat(i) / CGFloat(cols))
                var bj = b.clone()
                bj.lerp(c, CGFloat(i) / CGFloat(cols))

                let rows = cols - i
                for j in 0...rows {
                    if j == 0 && i == cols {
                        row.append(aj)
                    } else {
                        var point = aj.clone()
                        point.lerp(bj, CGFloat(j) / CGFloat(rows))
                        row.append(point)
                    }
                }
                v.append(row)
            }

            for i in 0..<cols {
                let count = 2 * (cols - i) - 1
                for j in 0..<count {
                    let k = j / 2
                    if j % 2 == 0 {
                        pushVertex(v[i][k + 1])
                        pushVertex(v[i + 1][k])
                        pushVertex(v[i][k])
                    } else {
                        pushVertex(v[i][k + 1])
                        pushVertex(v[i + 1][k + 1])
                        pushVertex(v[i + 1][k])
                    }
                }
            }
        }

        func subdivide(_ detail: Int) {
            var a = Vector3()
            var b = Vector3()
            var c = Vector3()

            var i = 0
            while i < indices.count {
                getVertexByIndex(indices[i + 0], &a)
                getVertexByIndex(indices[i + 1], &b)
                getVertexByIndex(indices[i + 2], &c)
                subdivideFace(a, b, c, detail)
                i += 3
            }
        }

        func applyRadius(_ radius: CGFloat) {
            var vertex = Vector3()
            var i = 0
            while i < vertexBuffer.count {
                vertex.x = vertexBuffer[i + 0]
                vertex.y = vertexBuffer[i + 1]
                vertex.z = vertexBuffer[i + 2]

                vertex.normalize()
                vertex.multiplyScalar(radius)

                vertexBuffer[i + 0] = vertex.x
                vertexBuffer[i + 1] = vertex.y
                vertexBuffer[i + 2] = vertex.z
                i += 3
            }
        }

        subdivide(detail)
        applyRadius(radius)
        generateUVs()

        setAttribute("position", Float32BufferAttribute(vertexBuffer, 3))
        setAttribute("normal", Float32BufferAttribute(vertexBuffer, 3))
        setAttribute("uv", Float32BufferAttribute(uvBuffer, 2))

        if detail == 0 {
            computeVertexNormals()
        } else {
            normalizeNormals()
        }
    }

    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? PolyhedronGeometry {
            parameters = source.parameters
        }
        return self
    }

    public override func clone() -> PolyhedronGeometry {
        let cloned = PolyhedronGeometry()
        return cloned.copy(self)
    }

    override var parameterValues: [String: Any]? {
        [
            "vertices": parameters.vertices,
            "indices": parameters.indices,
            "radius": parameters.radius,
            "detail": parameters.detail,
        ]
    }
}
