import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// The generated STL output.
///
/// The Three.js exporter returns either a string or an `ArrayBuffer`; this
/// value carries both representations without type erasure.
///
/// ```js
/// const data = exporter.parse( mesh, { binary: true } );
/// ```
///
/// ```swift
/// let result = STLExporter().parse(mesh, STLExporter.Options(binary: true))
/// let data = result.data
/// ```
public enum STLExportResult: Sendable, Equatable {
    /// ASCII STL text.
    case ascii(String)

    /// Binary STL bytes.
    case binary(Data)

    /// The ASCII text when the result is `.ascii`, otherwise `nil`.
    public var string: String? {
        if case .ascii(let value) = self { return value }
        return nil
    }

    /// The binary data when the result is `.binary`, otherwise `nil`.
    public var data: Data? {
        if case .binary(let value) = self { return value }
        return nil
    }
}

/// An exporter for STL.
///
/// STL files describe only the surface geometry of a three-dimensional object without
/// any representation of color, texture or other common model attributes. The STL format
/// specifies both ASCII and binary representations, with binary being more compact.
/// STL files contain no scale information or indexes, and the units are arbitrary.
///
/// ```js
/// const exporter = new STLExporter();
/// const data = exporter.parse( mesh, { binary: true } );
/// ```
///
/// ```swift
/// let exporter = STLExporter()
/// let data = exporter.parse(mesh, STLExporter.Options(binary: true))
/// ```
@MainActor
public final class STLExporter {
    /// Export options of `STLExporter`.
    ///
    /// ```js
    /// const options = { binary: true };
    /// ```
    ///
    /// ```swift
    /// let options = STLExporter.Options(binary: true)
    /// ```
    @ThreeMemberwiseInit
    public struct Options: Sendable, Equatable {
        /// Whether to export in binary format or ASCII.
        @ThreeInit(default: false)
        public var binary: Bool
    }

    /// Creates a new STL exporter.
    public init() {}

    /// Parses the given 3D object and generates the STL output.
    ///
    /// If the 3D object is composed of multiple children and geometry, they are merged into
    /// a single mesh in the file.
    ///
    /// ```js
    /// const exporter = new STLExporter();
    /// const data = exporter.parse( mesh, { binary: true } );
    /// ```
    ///
    /// ```swift
    /// let exporter = STLExporter()
    /// let data = exporter.parse(mesh, STLExporter.Options(binary: true))
    /// ```
    public func parse(_ scene: Object3D, _ options: Options = Options()) -> STLExportResult {
        var meshes:
            [(object: Object3D, geometry: BufferGeometry, position: any GeometryAttribute, index: BufferAttribute?)] =
                []
        var triangleCount = 0

        scene.traverse { object in
            guard let mesh = object as? Mesh else { return }
            let geometry = mesh.geometry
            guard let position = geometry.getAttribute("position") else { return }
            let index = geometry.getIndex()
            let count = index?.count ?? position.count
            triangleCount += count / 3
            meshes.append((mesh, geometry, position, index))
        }

        var buffer = LittleEndianBuffer()
        var ascii = ""
        if options.binary {
            buffer.append([UInt8](repeating: 0, count: 80))
            buffer.append(UInt32(triangleCount))
        } else {
            ascii = "solid exported\n"
        }

        var vA = Vector3()
        var vB = Vector3()
        var vC = Vector3()
        var cb = Vector3()
        var ab = Vector3()
        var normal = Vector3()

        func writeNormal(_ value: Vector3) {
            if options.binary {
                buffer.append(value.x)
                buffer.append(value.y)
                buffer.append(value.z)
            } else {
                ascii += "\tfacet normal \(exportNumber(value.x)) \(exportNumber(value.y)) \(exportNumber(value.z))\n"
                ascii += "\t\touter loop\n"
            }
        }

        func writeVertex(_ value: Vector3) {
            if options.binary {
                buffer.append(value.x)
                buffer.append(value.y)
                buffer.append(value.z)
            } else {
                ascii += "\t\t\tvertex \(exportNumber(value.x)) \(exportNumber(value.y)) \(exportNumber(value.z))\n"
            }
        }

        func writeFace(
            _ a: Int,
            _ b: Int,
            _ c: Int,
            _ position: any GeometryAttribute,
            _ object: Object3D,
        ) {
            let x = position.getX(a)
            let y = position.getY(a)
            let z = position.getZ(a)
            vA.set(x, y, z)
            vB.set(position.getX(b), position.getY(b), position.getZ(b))
            vC.set(position.getX(c), position.getY(c), position.getZ(c))

            if let skinned = object as? SkinnedMesh {
                skinned.applyBoneTransform(a, &vA)
                skinned.applyBoneTransform(b, &vB)
                skinned.applyBoneTransform(c, &vC)
            }

            vA.applyMatrix4(object.matrixWorld)
            vB.applyMatrix4(object.matrixWorld)
            vC.applyMatrix4(object.matrixWorld)

            cb.subVectors(vC, vB)
            ab.subVectors(vA, vB)
            cb.cross(ab)
            cb.normalize()
            normal.copy(cb)
            normal.normalize()

            writeNormal(normal)
            writeVertex(vA)
            writeVertex(vB)
            writeVertex(vC)

            if options.binary {
                buffer.append(UInt16(0))
            } else {
                ascii += "\t\tendloop\n"
                ascii += "\tendfacet\n"
            }
        }

        for entry in meshes {
            if let index = entry.index {
                var j = 0
                while j + 2 < index.count {
                    writeFace(
                        Int(index.getX(j)),
                        Int(index.getX(j + 1)),
                        Int(index.getX(j + 2)),
                        entry.position,
                        entry.object,
                    )
                    j += 3
                }
            } else {
                var j = 0
                while j + 2 < entry.position.count {
                    writeFace(j, j + 1, j + 2, entry.position, entry.object)
                    j += 3
                }
            }
        }

        if options.binary {
            return .binary(Data(buffer.bytes))
        }
        ascii += "endsolid exported\n"
        return .ascii(ascii)
    }
}
