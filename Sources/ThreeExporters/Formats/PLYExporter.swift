import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// The generated PLY output.
///
/// The Three.js exporter returns either a string or an `ArrayBuffer`; this
/// value carries both representations without type erasure.
///
/// ```js
/// const data = exporter.parse( scene, options );
/// ```
///
/// ```swift
/// let result = PLYExporter().parse(scene, PLYExporter.Options(binary: true))
/// let data = result?.data
/// ```
public enum PLYExportResult: Sendable, Equatable {
    /// ASCII PLY text.
    case ascii(String)

    /// Binary PLY bytes, in the endianness selected by the export options.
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

/// An exporter for PLY.
///
/// PLY (Polygon or Stanford Triangle Format) is a file format for efficient delivery and
/// loading of simple, static 3D content in a dense format. Both binary and ASCII formats
/// are supported. PLY can store vertex positions, colors, normals and UV coordinates.
/// No textures or texture references are saved. Quantized attributes must be normalized.
///
/// ```js
/// const exporter = new PLYExporter();
/// const data = exporter.parse( scene, options );
/// ```
///
/// ```swift
/// let exporter = PLYExporter()
/// let data = exporter.parse(scene, nil, PLYExporter.Options(binary: true))
/// ```
@MainActor
public final class PLYExporter {
    /// Export options of `PLYExporter`.
    ///
    /// ```js
    /// const options = { binary: true, excludeAttributes: [ 'normal' ] };
    /// ```
    ///
    /// ```swift
    /// var options = PLYExporter.Options(binary: true)
    /// options.excludeAttributes = ["normal"]
    /// ```
    @ThreeMemberwiseInit
    public struct Options: Sendable, Equatable {
        /// Whether to export in binary format or ASCII.
        @ThreeInit(default: false)
        public var binary: Bool

        /// Properties to exclude: `"color"`, `"normal"`, `"uv"`, and `"index"`.
        @ThreeInit(default: [])
        public var excludeAttributes: [String]

        /// Whether the binary export uses little-endian byte order.
        @ThreeInit(default: false)
        public var littleEndian: Bool

        /// Maps custom buffer attribute names to PLY property names.
        @ThreeInit(default: [:])
        public var customPropertyMapping: [String: [String]]
    }

    /// Creates a new PLY exporter.
    public init() {}

    /// Parses the given 3D object and generates the PLY output.
    ///
    /// If the 3D object is composed of multiple children and geometry, they are merged into
    /// a single mesh in the file.
    ///
    /// ```js
    /// const exporter = new PLYExporter();
    /// const data = exporter.parse( scene, ( result ) => console.log( result ), options );
    /// ```
    ///
    /// ```swift
    /// let exporter = PLYExporter()
    /// let data = exporter.parse(scene, { result in print(result) }, PLYExporter.Options())
    /// ```
    @discardableResult
    public func parse(
        _ object: Object3D,
        _ onDone: ((PLYExportResult?) -> Void)? = nil,
        _ options: Options = Options(),
    ) -> PLYExportResult? {
        struct Entry {
            let object: Object3D
            let geometry: BufferGeometry
            let position: any GeometryAttribute
            let normals: (any GeometryAttribute)?
            let uvs: (any GeometryAttribute)?
            let colors: (any GeometryAttribute)?
            let index: BufferAttribute?
        }

        let customAttributeNames = options.customPropertyMapping.keys.sorted()
        var includeIndices = true
        var includeNormals = false
        var includeColors = false
        var includeUVs = false

        var positionType = PLYType.float
        var normalType = PLYType.float
        var uvType = PLYType.float
        var colorType = PLYType.uchar
        var customTypes: [String: PLYType] = [:]
        for name in customAttributeNames {
            customTypes[name] = .float
        }

        var vertexCount = 0
        var faceCount: Double = 0

        object.traverse { child in
            if let mesh = child as? Mesh {
                let geometry = mesh.geometry
                let vertices = geometry.getAttribute("position")
                let normals = geometry.getAttribute("normal")
                let uvs = geometry.getAttribute("uv")
                let colors = geometry.getAttribute("color")
                let indices = geometry.getIndex()

                guard let vertices else { return }

                vertexCount += vertices.count
                faceCount += Double(indices?.count ?? vertices.count) / 3.0
                positionType = PLYType(attribute: vertices)

                if let normals {
                    includeNormals = true
                    normalType = PLYType(attribute: normals)
                }
                if let uvs {
                    includeUVs = true
                    uvType = PLYType(attribute: uvs)
                }
                if let colors {
                    includeColors = true
                    colorType = PLYType(attribute: colors)
                }
                for name in customAttributeNames {
                    if let attribute = geometry.getAttribute(name) {
                        customTypes[name] = PLYType(attribute: attribute)
                    }
                }
            } else if let points = child as? Points {
                let geometry = points.geometry
                let vertices = geometry.getAttribute("position")
                let normals = geometry.getAttribute("normal")
                let colors = geometry.getAttribute("color")

                guard let vertices else { return }

                vertexCount += vertices.count
                positionType = PLYType(attribute: vertices)

                if let normals {
                    includeNormals = true
                    normalType = PLYType(attribute: normals)
                }
                if let colors {
                    includeColors = true
                    colorType = PLYType(attribute: colors)
                }
                for name in customAttributeNames {
                    if let attribute = geometry.getAttribute(name) {
                        customTypes[name] = PLYType(attribute: attribute)
                    }
                }
                includeIndices = false
            }
        }

        includeIndices = includeIndices && !options.excludeAttributes.contains("index")
        includeNormals = includeNormals && !options.excludeAttributes.contains("normal")
        includeColors = includeColors && !options.excludeAttributes.contains("color")
        includeUVs = includeUVs && !options.excludeAttributes.contains("uv")

        if includeIndices, faceCount != faceCount.rounded(.down) {
            return nil
        }

        let faceCountInt = Int(faceCount)
        let indexByteCount = 4

        var header = "ply\n"
        header +=
            "format \(options.binary ? (options.littleEndian ? "binary_little_endian" : "binary_big_endian") : "ascii") 1.0\n"
        header += "element vertex \(vertexCount)\n"
        header += "property \(positionType.name) x\n"
        header += "property \(positionType.name) y\n"
        header += "property \(positionType.name) z\n"

        if includeNormals {
            header += "property \(normalType.name) nx\n"
            header += "property \(normalType.name) ny\n"
            header += "property \(normalType.name) nz\n"
        }

        if includeUVs {
            header += "property \(uvType.name) s\n"
            header += "property \(uvType.name) t\n"
        }

        if includeColors {
            header += "property \(colorType.name) red\n"
            header += "property \(colorType.name) green\n"
            header += "property \(colorType.name) blue\n"
        }

        for name in customAttributeNames {
            let type = customTypes[name] ?? .float
            for propertyName in options.customPropertyMapping[name] ?? [] {
                header += "property \(type.name) \(propertyName)\n"
            }
        }

        if includeIndices {
            header += "element face \(faceCountInt)\n"
            header += "property list uchar int vertex_index\n"
        }

        header += "end_header\n"

        func traverseMeshes(_ callback: (Entry) -> Void) {
            object.traverse { child in
                if let mesh = child as? Mesh,
                    let position = mesh.geometry.getAttribute("position")
                {
                    let geometry = mesh.geometry
                    callback(
                        Entry(
                            object: mesh,
                            geometry: geometry,
                            position: position,
                            normals: geometry.getAttribute("normal"),
                            uvs: geometry.getAttribute("uv"),
                            colors: geometry.getAttribute("color"),
                            index: geometry.getIndex(),
                        )
                    )
                    return
                }
                if let points = child as? Points,
                    let position = points.geometry.getAttribute("position")
                {
                    callback(
                        Entry(
                            object: points,
                            geometry: points.geometry,
                            position: position,
                            normals: points.geometry.getAttribute("normal"),
                            uvs: nil,
                            colors: points.geometry.getAttribute("color"),
                            index: nil,
                        )
                    )
                }
            }
        }

        var result: PLYExportResult?
        var normalMatrix = Matrix3()
        var vertex = Vector3()

        if options.binary {
            let headerBytes = Array(header.utf8)
            let posWriter = PLYBinaryWriter(type: positionType)
            let normalWriter = includeNormals ? PLYBinaryWriter(type: normalType) : nil
            let uvWriter = includeUVs ? PLYBinaryWriter(type: uvType) : nil
            let colorWriter = includeColors ? PLYBinaryWriter(type: colorType) : nil
            let colorIsFloat = colorType.isFloat
            let colorScale = colorType.colorScale

            var customWriters: [String: PLYBinaryWriter] = [:]
            var customIsFloat: [String: Bool] = [:]
            var customStride = 0
            for name in customAttributeNames {
                let type = customTypes[name] ?? .float
                let writer = PLYBinaryWriter(type: type)
                customWriters[name] = writer
                customIsFloat[name] = type.isFloat
                customStride += (options.customPropertyMapping[name]?.count ?? 0) * writer.size
            }

            let vertexListLength =
                vertexCount
                * (3 * posWriter.size
                    + (includeNormals ? 3 * (normalWriter?.size ?? 0) : 0)
                    + (includeUVs ? 2 * (uvWriter?.size ?? 0) : 0)
                    + (includeColors ? 3 * (colorWriter?.size ?? 0) : 0)
                    + customStride)
            let faceListLength = includeIndices ? faceCountInt * (indexByteCount * 3 + 1) : 0
            var output = [UInt8](repeating: 0, count: headerBytes.count + vertexListLength + faceListLength)
            output.replaceSubrange(0..<headerBytes.count, with: headerBytes)

            var vOffset = headerBytes.count
            var fOffset = headerBytes.count + vertexListLength
            var writtenVertices = 0

            traverseMeshes { entry in
                let vertices = entry.position
                let normals = entry.normals
                let uvs = entry.uvs
                let colors = entry.colors
                let indices = entry.index

                normalMatrix.getNormalMatrix(entry.object.matrixWorld)

                for i in 0..<vertices.count {
                    vertex.set(vertices.getX(i), vertices.getY(i), vertices.getZ(i))
                    vertex.applyMatrix4(entry.object.matrixWorld)

                    posWriter.write(&output, vOffset, vertex.x, options.littleEndian)
                    vOffset += posWriter.size
                    posWriter.write(&output, vOffset, vertex.y, options.littleEndian)
                    vOffset += posWriter.size
                    posWriter.write(&output, vOffset, vertex.z, options.littleEndian)
                    vOffset += posWriter.size

                    if includeNormals, let normalWriter {
                        if let normals {
                            vertex.set(normals.getX(i), normals.getY(i), normals.getZ(i))
                            vertex.applyMatrix3(normalMatrix)
                            vertex.normalize()
                            normalWriter.write(&output, vOffset, vertex.x, options.littleEndian)
                            vOffset += normalWriter.size
                            normalWriter.write(&output, vOffset, vertex.y, options.littleEndian)
                            vOffset += normalWriter.size
                            normalWriter.write(&output, vOffset, vertex.z, options.littleEndian)
                            vOffset += normalWriter.size
                        } else {
                            normalWriter.write(&output, vOffset, 0, options.littleEndian)
                            vOffset += normalWriter.size
                            normalWriter.write(&output, vOffset, 0, options.littleEndian)
                            vOffset += normalWriter.size
                            normalWriter.write(&output, vOffset, 0, options.littleEndian)
                            vOffset += normalWriter.size
                        }
                    }

                    if includeUVs, let uvWriter {
                        if let uvs {
                            uvWriter.write(&output, vOffset, uvs.getX(i), options.littleEndian)
                            vOffset += uvWriter.size
                            uvWriter.write(&output, vOffset, uvs.getY(i), options.littleEndian)
                            vOffset += uvWriter.size
                        } else {
                            uvWriter.write(&output, vOffset, 0, options.littleEndian)
                            vOffset += uvWriter.size
                            uvWriter.write(&output, vOffset, 0, options.littleEndian)
                            vOffset += uvWriter.size
                        }
                    }

                    if includeColors, let colorWriter {
                        if let colors {
                            var color = attributeColor(colors, i)
                            colorToSRGB(&color)
                            let r = colorIsFloat ? color.r : (color.r * colorScale).rounded(.toNearestOrAwayFromZero)
                            let g = colorIsFloat ? color.g : (color.g * colorScale).rounded(.toNearestOrAwayFromZero)
                            let b = colorIsFloat ? color.b : (color.b * colorScale).rounded(.toNearestOrAwayFromZero)
                            colorWriter.write(&output, vOffset, r, options.littleEndian)
                            vOffset += colorWriter.size
                            colorWriter.write(&output, vOffset, g, options.littleEndian)
                            vOffset += colorWriter.size
                            colorWriter.write(&output, vOffset, b, options.littleEndian)
                            vOffset += colorWriter.size
                        } else {
                            let white = colorIsFloat ? CGFloat(1) : colorScale
                            colorWriter.write(&output, vOffset, white, options.littleEndian)
                            vOffset += colorWriter.size
                            colorWriter.write(&output, vOffset, white, options.littleEndian)
                            vOffset += colorWriter.size
                            colorWriter.write(&output, vOffset, white, options.littleEndian)
                            vOffset += colorWriter.size
                        }
                    }

                    for name in customAttributeNames {
                        guard let writer = customWriters[name] else { continue }
                        let propCount = options.customPropertyMapping[name]?.count ?? 0
                        let attribute = entry.geometry.getAttribute(name)
                        let isFloat = customIsFloat[name] ?? true
                        for c in 0..<propCount {
                            let raw = attribute != nil ? attributeComponent(attribute!, i, c) : 0
                            let value = isFloat ? raw : raw.rounded(.toNearestOrAwayFromZero)
                            writer.write(&output, vOffset, value, options.littleEndian)
                            vOffset += writer.size
                        }
                    }
                }

                if includeIndices {
                    if let indices {
                        var i = 0
                        while i + 2 < indices.count {
                            output[fOffset] = 3
                            fOffset += 1
                            output.writeUInt32(
                                UInt32(Int(indices.getX(i)) + writtenVertices),
                                at: fOffset,
                                littleEndian: options.littleEndian,
                            )
                            fOffset += indexByteCount
                            output.writeUInt32(
                                UInt32(Int(indices.getX(i + 1)) + writtenVertices),
                                at: fOffset,
                                littleEndian: options.littleEndian,
                            )
                            fOffset += indexByteCount
                            output.writeUInt32(
                                UInt32(Int(indices.getX(i + 2)) + writtenVertices),
                                at: fOffset,
                                littleEndian: options.littleEndian,
                            )
                            fOffset += indexByteCount
                            i += 3
                        }
                    } else {
                        var i = 0
                        while i + 2 < vertices.count {
                            output[fOffset] = 3
                            fOffset += 1
                            output.writeUInt32(
                                UInt32(writtenVertices + i),
                                at: fOffset,
                                littleEndian: options.littleEndian,
                            )
                            fOffset += indexByteCount
                            output.writeUInt32(
                                UInt32(writtenVertices + i + 1),
                                at: fOffset,
                                littleEndian: options.littleEndian,
                            )
                            fOffset += indexByteCount
                            output.writeUInt32(
                                UInt32(writtenVertices + i + 2),
                                at: fOffset,
                                littleEndian: options.littleEndian,
                            )
                            fOffset += indexByteCount
                            i += 3
                        }
                    }
                }

                writtenVertices += vertices.count
            }

            result = .binary(Data(output))
        } else {
            var writtenVertices = 0
            var vertexList = ""
            var faceList = ""

            let positionIsFloat = positionType.isFloat
            let normalIsFloat = normalType.isFloat
            let uvIsFloat = uvType.isFloat
            let colorIsFloat = colorType.isFloat
            let colorScale = colorType.colorScale
            var customIsFloat: [String: Bool] = [:]
            for name in customAttributeNames {
                customIsFloat[name] = (customTypes[name] ?? .float).isFloat
            }

            func encode(_ value: CGFloat, _ isFloat: Bool) -> String {
                if isFloat {
                    return exportNumber(value)
                }
                return String(Int(value.rounded(.toNearestOrAwayFromZero)))
            }

            traverseMeshes { entry in
                let vertices = entry.position
                let normals = entry.normals
                let uvs = entry.uvs
                let colors = entry.colors
                let indices = entry.index

                normalMatrix.getNormalMatrix(entry.object.matrixWorld)

                for i in 0..<vertices.count {
                    vertex.set(vertices.getX(i), vertices.getY(i), vertices.getZ(i))
                    vertex.applyMatrix4(entry.object.matrixWorld)

                    var line =
                        "\(encode(vertex.x, positionIsFloat)) \(encode(vertex.y, positionIsFloat)) \(encode(vertex.z, positionIsFloat))"

                    if includeNormals {
                        if let normals {
                            vertex.set(normals.getX(i), normals.getY(i), normals.getZ(i))
                            vertex.applyMatrix3(normalMatrix)
                            vertex.normalize()
                            line +=
                                " \(encode(vertex.x, normalIsFloat)) \(encode(vertex.y, normalIsFloat)) \(encode(vertex.z, normalIsFloat))"
                        } else {
                            line += " 0 0 0"
                        }
                    }

                    if includeUVs {
                        if let uvs {
                            line += " \(encode(uvs.getX(i), uvIsFloat)) \(encode(uvs.getY(i), uvIsFloat))"
                        } else {
                            line += " 0 0"
                        }
                    }

                    if includeColors {
                        if let colors {
                            var color = attributeColor(colors, i)
                            colorToSRGB(&color)
                            let r = colorIsFloat ? color.r : (color.r * colorScale).rounded(.toNearestOrAwayFromZero)
                            let g = colorIsFloat ? color.g : (color.g * colorScale).rounded(.toNearestOrAwayFromZero)
                            let b = colorIsFloat ? color.b : (color.b * colorScale).rounded(.toNearestOrAwayFromZero)
                            line += " \(encode(r, colorIsFloat)) \(encode(g, colorIsFloat)) \(encode(b, colorIsFloat))"
                        } else {
                            let white = colorIsFloat ? CGFloat(1) : colorScale
                            line +=
                                " \(encode(white, colorIsFloat)) \(encode(white, colorIsFloat)) \(encode(white, colorIsFloat))"
                        }
                    }

                    for name in customAttributeNames {
                        let propCount = options.customPropertyMapping[name]?.count ?? 0
                        let attribute = entry.geometry.getAttribute(name)
                        let isFloat = customIsFloat[name] ?? true
                        for c in 0..<propCount {
                            let raw = attribute != nil ? attributeComponent(attribute!, i, c) : 0
                            line += " \(encode(raw, isFloat))"
                        }
                    }

                    vertexList += line + "\n"
                }

                if includeIndices {
                    if let indices {
                        var i = 0
                        while i + 2 < indices.count {
                            let a = Int(indices.getX(i)) + writtenVertices
                            let b = Int(indices.getX(i + 1)) + writtenVertices
                            let c = Int(indices.getX(i + 2)) + writtenVertices
                            faceList += "3 \(a) \(b) \(c)\n"
                            i += 3
                        }
                    } else {
                        var i = 0
                        while i + 2 < vertices.count {
                            faceList +=
                                "3 \(writtenVertices + i) \(writtenVertices + i + 1) \(writtenVertices + i + 2)\n"
                            i += 3
                        }
                    }
                }

                writtenVertices += vertices.count
            }

            let text = "\(header)\(vertexList)\(includeIndices ? "\(faceList)\n" : "\n")"
            result = .ascii(text)
        }

        onDone?(result)
        return result
    }

    /// Parses the given 3D object and generates the PLY output.
    ///
    /// ```js
    /// const exporter = new PLYExporter();
    /// const data = exporter.parse( scene, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = PLYExporter()
    /// let data = exporter.parse(scene, options: PLYExporter.Options(binary: true))
    /// ```
    @discardableResult
    public func parse(_ object: Object3D, options: Options) -> PLYExportResult? {
        parse(object, nil, options)
    }

    /// Asynchronously parses the given 3D object and returns the PLY output.
    ///
    /// ```js
    /// const exporter = new PLYExporter();
    /// const data = exporter.parse( scene, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = PLYExporter()
    /// let data = exporter.parse(scene, options: PLYExporter.Options(binary: true))
    /// ```
    @discardableResult
    public func parseAsync(_ object: Object3D, _ options: Options = Options()) async -> PLYExportResult? {
        parse(object, nil, options)
    }
}

private enum PLYType: Sendable, Equatable {
    case char
    case uchar
    case short
    case ushort
    case int
    case uint
    case float
    case double

    @MainActor
    init(attribute: any GeometryAttribute) {
        if attribute.normalized {
            self = .float
            return
        }
        switch attribute.array.kind {
        case .int8:
            self = .char
        case .uint8, .uint8Clamped:
            self = .uchar
        case .int16:
            self = .short
        case .uint16:
            self = .ushort
        case .int32:
            self = .int
        case .uint32:
            self = .uint
        case .float32:
            self = .float
        case .float64:
            self = .double
        }
    }

    var name: String {
        switch self {
        case .char: "char"
        case .uchar: "uchar"
        case .short: "short"
        case .ushort: "ushort"
        case .int: "int"
        case .uint: "uint"
        case .float: "float"
        case .double: "double"
        }
    }

    var size: Int {
        switch self {
        case .char, .uchar: 1
        case .short, .ushort: 2
        case .int, .uint, .float: 4
        case .double: 8
        }
    }

    var isFloat: Bool {
        self == .float || self == .double
    }

    var colorScale: CGFloat {
        switch self {
        case .uchar: 255
        case .ushort: 65535
        default: 1
        }
    }
}

private struct PLYBinaryWriter {
    let type: PLYType
    let size: Int

    init(type: PLYType) {
        self.type = type
        size = type.size
    }

    func write(_ buffer: inout [UInt8], _ offset: Int, _ value: CGFloat, _ littleEndian: Bool) {
        switch type {
        case .char:
            buffer[offset] = UInt8(truncatingIfNeeded: Int8(truncatingIfNeeded: Int64(value.rounded(.towardZero))))
        case .uchar:
            buffer[offset] = UInt8(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
        case .short:
            let raw = UInt16(truncatingIfNeeded: Int16(truncatingIfNeeded: Int64(value.rounded(.towardZero))))
            buffer.writeUInt16(raw, at: offset, littleEndian: littleEndian)
        case .ushort:
            let raw = UInt16(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
            buffer.writeUInt16(raw, at: offset, littleEndian: littleEndian)
        case .int:
            let raw = UInt32(truncatingIfNeeded: Int32(truncatingIfNeeded: Int64(value.rounded(.towardZero))))
            buffer.writeUInt32(raw, at: offset, littleEndian: littleEndian)
        case .uint:
            let raw = UInt32(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
            buffer.writeUInt32(raw, at: offset, littleEndian: littleEndian)
        case .float:
            buffer.writeUInt32(value.floatBitPattern, at: offset, littleEndian: littleEndian)
        case .double:
            let bits = Double(value).bitPattern
            buffer.writeUInt64(bits, at: offset, littleEndian: littleEndian)
        }
    }
}

extension Array where Element == UInt8 {
    fileprivate mutating func writeUInt16(_ value: UInt16, at offset: Int, littleEndian: Bool) {
        if littleEndian {
            self[offset] = UInt8(truncatingIfNeeded: value)
            self[offset + 1] = UInt8(truncatingIfNeeded: value >> 8)
        } else {
            self[offset] = UInt8(truncatingIfNeeded: value >> 8)
            self[offset + 1] = UInt8(truncatingIfNeeded: value)
        }
    }

    fileprivate mutating func writeUInt32(_ value: UInt32, at offset: Int, littleEndian: Bool) {
        if littleEndian {
            self[offset] = UInt8(truncatingIfNeeded: value)
            self[offset + 1] = UInt8(truncatingIfNeeded: value >> 8)
            self[offset + 2] = UInt8(truncatingIfNeeded: value >> 16)
            self[offset + 3] = UInt8(truncatingIfNeeded: value >> 24)
        } else {
            self[offset] = UInt8(truncatingIfNeeded: value >> 24)
            self[offset + 1] = UInt8(truncatingIfNeeded: value >> 16)
            self[offset + 2] = UInt8(truncatingIfNeeded: value >> 8)
            self[offset + 3] = UInt8(truncatingIfNeeded: value)
        }
    }

    fileprivate mutating func writeUInt64(_ value: UInt64, at offset: Int, littleEndian: Bool) {
        if littleEndian {
            for index in 0..<8 {
                self[offset + index] = UInt8(truncatingIfNeeded: value >> UInt64(index * 8))
            }
        } else {
            for index in 0..<8 {
                self[offset + index] = UInt8(truncatingIfNeeded: value >> UInt64((7 - index) * 8))
            }
        }
    }
}
