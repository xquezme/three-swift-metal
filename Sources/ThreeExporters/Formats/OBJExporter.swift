import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// An exporter for OBJ.
///
/// `OBJExporter` exports geometry data only. Materials are referenced by name with
/// `usemtl`, but no MTL file is written.
///
/// ```js
/// const exporter = new OBJExporter();
/// const data = exporter.parse( scene );
/// ```
///
/// ```swift
/// let exporter = OBJExporter()
/// let data = exporter.parse(scene)
/// ```
@MainActor
public final class OBJExporter {
    /// Creates a new OBJ exporter.
    public init() {}

    /// Parses the given 3D object and generates the OBJ output.
    ///
    /// If the 3D object is composed of multiple children and geometry, they are merged into
    /// a single mesh in the file. The object's world matrices are read as-is, matching the
    /// Three.js exporter.
    ///
    /// ```js
    /// const exporter = new OBJExporter();
    /// const data = exporter.parse( scene );
    /// ```
    ///
    /// ```swift
    /// let exporter = OBJExporter()
    /// let data = exporter.parse(scene)
    /// ```
    public func parse(_ object: Object3D) -> String {
        var output = ""
        var indexVertex = 0
        var indexVertexUvs = 0
        var indexNormals = 0

        var vertex = Vector3()
        var normal = Vector3()
        var normalMatrixWorld = Matrix3()

        func parseMesh(_ mesh: Mesh) {
            var nbVertex = 0
            var nbNormals = 0
            var nbVertexUvs = 0

            let geometry = mesh.geometry
            let vertices = geometry.getAttribute("position")
            let normals = geometry.getAttribute("normal")
            let uvs = geometry.getAttribute("uv")
            let colors = geometry.getAttribute("color")
            let indices = geometry.getIndex()

            output += "o \(mesh.name)\n"

            if mesh.materialArray == nil, !mesh.material.name.isEmpty {
                output += "usemtl \(mesh.material.name)\n"
            }

            if let vertices {
                for i in 0..<vertices.count {
                    vertex.set(vertices.getX(i), vertices.getY(i), vertices.getZ(i))
                    vertex.applyMatrix4(mesh.matrixWorld)
                    output += "v \(exportNumber(vertex.x)) \(exportNumber(vertex.y)) \(exportNumber(vertex.z))"
                    if let colors {
                        var color = attributeColor(colors, i)
                        colorToSRGB(&color)
                        output += " \(exportNumber(color.r)) \(exportNumber(color.g)) \(exportNumber(color.b))"
                    }
                    output += "\n"
                    nbVertex += 1
                }
            }

            if let uvs {
                for i in 0..<uvs.count {
                    output += "vt \(exportNumber(uvs.getX(i))) \(exportNumber(uvs.getY(i)))\n"
                    nbVertexUvs += 1
                }
            }

            if let normals {
                normalMatrixWorld.getNormalMatrix(mesh.matrixWorld)
                for i in 0..<normals.count {
                    normal.set(normals.getX(i), normals.getY(i), normals.getZ(i))
                    normal.applyMatrix3(normalMatrixWorld)
                    normal.normalize()
                    output += "vn \(exportNumber(normal.x)) \(exportNumber(normal.y)) \(exportNumber(normal.z))\n"
                    nbNormals += 1
                }
            }

            func faceElement(_ j: Int) -> String {
                let vertexIndex = indexVertex + j
                guard normals != nil || uvs != nil else {
                    return "\(vertexIndex)"
                }
                let textureIndex = uvs != nil ? "\(indexVertexUvs + j)" : ""
                let normalIndex = normals != nil ? "\(indexNormals + j)" : ""
                return "\(vertexIndex)/\(textureIndex)/\(normalIndex)"
            }

            if let indices {
                var i = 0
                while i + 2 < indices.count {
                    let a = faceElement(Int(indices.getX(i)) + 1)
                    let b = faceElement(Int(indices.getX(i + 1)) + 1)
                    let c = faceElement(Int(indices.getX(i + 2)) + 1)
                    output += "f \(a) \(b) \(c)\n"
                    i += 3
                }
            } else if let vertices {
                var i = 0
                while i + 2 < vertices.count {
                    let a = faceElement(i + 1)
                    let b = faceElement(i + 2)
                    let c = faceElement(i + 3)
                    output += "f \(a) \(b) \(c)\n"
                    i += 3
                }
            }

            indexVertex += nbVertex
            indexVertexUvs += nbVertexUvs
            indexNormals += nbNormals
        }

        func parseLine(_ line: Line) {
            var nbVertex = 0
            let geometry = line.geometry
            let vertices = geometry.getAttribute("position")
            let indices = geometry.getIndex()

            output += "o \(line.name)\n"

            if let vertices {
                for i in 0..<vertices.count {
                    vertex.set(vertices.getX(i), vertices.getY(i), vertices.getZ(i))
                    vertex.applyMatrix4(line.matrixWorld)
                    output += "v \(exportNumber(vertex.x)) \(exportNumber(vertex.y)) \(exportNumber(vertex.z))\n"
                    nbVertex += 1
                }
            }

            if line.type == "LineSegments" {
                if let indices {
                    var i = 0
                    while i < indices.count - 1 {
                        let j = Int(indices.getX(i)) + 1
                        let k = Int(indices.getX(i + 1)) + 1
                        output += "l \(indexVertex + j) \(indexVertex + k)\n"
                        i += 2
                    }
                } else if let vertices {
                    var j = 1
                    while j < vertices.count {
                        output += "l \(indexVertex + j) \(indexVertex + j + 1)\n"
                        j += 2
                    }
                }
            } else if line.type == "Line" {
                output += "l "
                if let indices {
                    for i in 0..<indices.count {
                        let j = Int(indices.getX(i)) + 1
                        output += "\(indexVertex + j) "
                    }
                } else if let vertices, vertices.count > 0 {
                    for j in 1...vertices.count {
                        output += "\(indexVertex + j) "
                    }
                }
                output += "\n"
            }

            indexVertex += nbVertex
        }

        func parsePoints(_ points: Points) {
            var nbVertex = 0
            let geometry = points.geometry
            let vertices = geometry.getAttribute("position")
            let colors = geometry.getAttribute("color")

            output += "o \(points.name)\n"

            if let vertices {
                for i in 0..<vertices.count {
                    vertex.set(vertices.getX(i), vertices.getY(i), vertices.getZ(i))
                    vertex.applyMatrix4(points.matrixWorld)
                    output += "v \(exportNumber(vertex.x)) \(exportNumber(vertex.y)) \(exportNumber(vertex.z))"
                    if let colors {
                        var color = attributeColor(colors, i)
                        colorToSRGB(&color)
                        output += " \(exportNumber(color.r)) \(exportNumber(color.g)) \(exportNumber(color.b))"
                    }
                    output += "\n"
                    nbVertex += 1
                }

                output += "p "
                if vertices.count > 0 {
                    for j in 1...vertices.count {
                        output += "\(indexVertex + j) "
                    }
                }
                output += "\n"
            }

            indexVertex += nbVertex
        }

        object.traverse { child in
            if let mesh = child as? Mesh {
                parseMesh(mesh)
            }
            if let line = child as? Line {
                parseLine(line)
            }
            if let points = child as? Points {
                parsePoints(points)
            }
        }

        return output
    }
}
