import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

private struct PLYProperty {
    let name: String
    let type: String
    let countType: String?
    let itemType: String?
}

private struct PLYElement {
    let name: String
    let count: Int
    let properties: [PLYProperty]
}

private struct PLYHeader {
    var format: String?
    var version: String?
    var comments: [String] = []
    var elements: [PLYElement] = []
    var headerLength: Int = 0
    var objInfo: String = ""
}

private struct PLYAttributeDescriptor {
    let names: [String]
    let type: String
    let usage: Bool
}

private struct PLYTexcoordDescriptor {
    let type: String
    let usage: Bool
}

private struct PLYCustomDescriptor {
    let type: String
    let usage: Bool
}

private struct PLYElementDescriptor {
    let position: PLYAttributeDescriptor
    let normal: PLYAttributeDescriptor
    let uv: PLYAttributeDescriptor
    let texcoord: PLYTexcoordDescriptor
    let color: PLYAttributeDescriptor
    let custom: [String: PLYCustomDescriptor]
}

private enum PLYValue {
    case number(Double)
    case list([Double])
}

private struct PLYBuffer {
    var indices: [Int] = []
    var vertices: [Double] = []
    var normals: [Double] = []
    var uvs: [Double] = []
    var faceVertexUvs: [Double] = []
    var colors: [Double] = []
    var faceVertexColors: [Double] = []
    var descriptors: [String: PLYElementDescriptor] = [:]
    var custom: [String: [Double]] = [:]
}

/// Loads PLY geometry from ASCII and binary little- or big-endian files.
///
/// Vertex properties `x`/`y`/`z`, `nx`/`ny`/`nz`, `s`/`t`, and
/// `red`/`green`/`blue` map to the `position`, `normal`, `uv`, and `color`
/// attributes. Triangular and quad faces are converted to indices, and
/// per-face texture coordinates and colors trigger conversion to non-indexed
/// geometry. Additional properties can be mapped with the mapping setters.
///
/// ```js
/// const loader = new PLYLoader();
/// const geometry = await loader.loadAsync( './models/ply/ascii/dolphins.ply' );
/// scene.add( new THREE.Mesh( geometry ) );
/// ```
///
/// ```swift
/// let loader = PLYLoader()
/// let geometry = try await loader.loadAsync("models/ply/ascii/dolphins.ply") as? BufferGeometry
/// scene.add(Mesh(geometry ?? BufferGeometry()))
/// ```
@MainActor
open class PLYLoader: Loader {
    /// Maps source property names to standard PLY property names.
    public var propertyNameMapping: [String: String] = [:]

    /// Maps custom attribute names to lists of source property names.
    public var customPropertyMapping: [String: [String]] = [:]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets a mapping from custom property names to standard names.
    ///
    /// ```js
    /// loader.setPropertyNameMapping( { diffuse_red: 'red', diffuse_green: 'green', diffuse_blue: 'blue' } );
    /// ```
    ///
    /// ```swift
    /// loader.setPropertyNameMapping(["diffuse_red": "red", "diffuse_green": "green", "diffuse_blue": "blue"])
    /// ```
    public func setPropertyNameMapping(_ mapping: [String: String]) {
        propertyNameMapping = mapping
    }

    /// Maps vertex properties to custom buffer attributes.
    ///
    /// ```js
    /// loader.setCustomPropertyNameMapping( { customAttribute: [ 'custom_property_a', 'custom_property_b' ] } );
    /// ```
    ///
    /// ```swift
    /// loader.setCustomPropertyNameMapping(["customAttribute": ["custom_property_a", "custom_property_b"]])
    /// ```
    public func setCustomPropertyNameMapping(_ mapping: [String: [String]]) {
        customPropertyMapping = mapping
    }

    /// Starts loading a PLY file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.ply', ( geometry ) => console.log( geometry ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.ply") { geometry in
    ///     print(geometry.attributes.keys)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((BufferGeometry) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { geometry in callback(geometry) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a PLY file asynchronously.
    ///
    /// ```js
    /// const geometry = await loader.loadAsync( 'model.ply' );
    /// ```
    ///
    /// ```swift
    /// let geometry = try await loader.loadAsync("model.ply") as? BufferGeometry
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: BufferGeometry?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { geometry in
                    result = geometry
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("PLYLoader: No geometry was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses PLY bytes and returns the resulting geometry.
    ///
    /// ```js
    /// const geometry = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let geometry = try loader.parse(data)
    /// ```
    public func parse(_ data: Data) throws -> BufferGeometry {
        let bytes = [UInt8](data)
        let extracted = try PLYLoader.extractHeader(bytes)
        let header = try parseHeader(extracted.lines, headerLength: extracted.headerLength)

        var buffer = createBuffer()
        if header.format == "ascii" {
            let bodyBytes = bytes[extracted.headerLength...]
            let text = String(decoding: bodyBytes, as: UTF8.self)
            let tokens = text.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            parseASCII(tokens, header: header, buffer: &buffer)
        } else {
            try parseBinary(bytes, header: header, buffer: &buffer)
        }
        return postProcess(buffer)
    }

    /// Parses ASCII PLY text and returns the resulting geometry.
    public func parse(_ text: String) throws -> BufferGeometry {
        try parse(Data(text.utf8))
    }

    /// Parses PLY data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            return try? parse(data)
        }
        if let text = data as? String {
            return try? parse(text)
        }
        return nil
    }

    private func startLoad(
        _ url: String,
        onLoad: ((BufferGeometry) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("PLYLoader: Expected binary PLY data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }

    private static func extractHeader(_ bytes: [UInt8]) throws -> (lines: [String], headerLength: Int) {
        var index = 0
        var lines: [String] = []
        var lineBytes: [UInt8] = []
        var foundEnd = false

        while index < bytes.count {
            let byte = bytes[index]
            index += 1
            if byte == 0x0D || byte == 0x0A {
                if byte == 0x0D, index < bytes.count, bytes[index] == 0x0A {
                    index += 1
                }
                let line = String(decoding: lineBytes, as: UTF8.self)
                lineBytes.removeAll(keepingCapacity: true)
                if line.trimmingCharacters(in: .whitespaces) == "end_header" {
                    foundEnd = true
                    break
                }
                lines.append(line)
            } else {
                lineBytes.append(byte)
            }
        }

        guard foundEnd else {
            throw LoaderError("PLYLoader: Missing end_header in PLY header.")
        }
        guard let first = lines.first?.trimmingCharacters(in: .whitespaces), first == "ply" else {
            throw LoaderError("PLYLoader: Invalid PLY header.")
        }
        return (lines, index)
    }

    private func parseHeader(_ lines: [String], headerLength: Int) throws -> PLYHeader {
        var header = PLYHeader()
        header.headerLength = headerLength
        var currentElement: (name: String, count: Int, properties: [PLYProperty])?

        func flushElement() {
            if let element = currentElement {
                header.elements.append(
                    PLYElement(name: element.name, count: element.count, properties: element.properties)
                )
                currentElement = nil
            }
        }

        for rawLine in lines {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            var tokens = line.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            guard let lineType = tokens.first else { continue }
            tokens.removeFirst()
            let lineValue = tokens.joined(separator: " ")

            switch lineType {
            case "format":
                guard let format = tokens.first else {
                    throw LoaderError("PLYLoader: Missing format in PLY header.")
                }
                header.format = format
                header.version = tokens.count > 1 ? tokens[1] : ""
            case "comment":
                header.comments.append(lineValue)
            case "element":
                flushElement()
                guard tokens.count >= 2, let count = Int(tokens[1]), count >= 0 else {
                    throw LoaderError("PLYLoader: Invalid element declaration \"\(line)\".")
                }
                currentElement = (name: tokens[0], count: count, properties: [])
            case "property":
                guard currentElement != nil else {
                    throw LoaderError("PLYLoader: Property declared before element.")
                }
                guard let property = makeProperty(tokens) else {
                    throw LoaderError("PLYLoader: Invalid property declaration \"\(line)\".")
                }
                currentElement?.properties.append(property)
            case "obj_info":
                header.objInfo = lineValue
            default:
                break
            }
        }
        flushElement()

        guard let format = header.format, ["ascii", "binary_little_endian", "binary_big_endian"].contains(format) else {
            throw LoaderError("PLYLoader: Missing or unsupported PLY format.")
        }
        guard header.elements.contains(where: { $0.name == "vertex" }) else {
            throw LoaderError("PLYLoader: Missing vertex element in PLY header.")
        }
        return header
    }

    private func makeProperty(_ tokens: [String]) -> PLYProperty? {
        guard !tokens.isEmpty else { return nil }
        if tokens[0] == "list" {
            guard tokens.count >= 4,
                PLYLoader.typeSize(tokens[1]) != nil,
                PLYLoader.typeSize(tokens[2]) != nil
            else { return nil }
            let name = propertyNameMapping[tokens[3]] ?? tokens[3]
            return PLYProperty(name: name, type: "list", countType: tokens[1], itemType: tokens[2])
        }
        guard tokens.count >= 2, PLYLoader.typeSize(tokens[0]) != nil else { return nil }
        let name = propertyNameMapping[tokens[1]] ?? tokens[1]
        return PLYProperty(name: name, type: tokens[0], countType: nil, itemType: nil)
    }

    private func createBuffer() -> PLYBuffer {
        var buffer = PLYBuffer()
        for key in customPropertyMapping.keys {
            buffer.custom[key] = []
        }
        return buffer
    }

    private static func typeSize(_ type: String) -> Int? {
        switch type {
        case "int8", "char", "uint8", "uchar":
            return 1
        case "int16", "short", "uint16", "ushort":
            return 2
        case "int32", "int", "uint32", "uint", "float32", "float":
            return 4
        case "float64", "double":
            return 8
        default:
            return nil
        }
    }

    private static func isFloatType(_ type: String) -> Bool {
        type == "float" || type == "float32" || type == "double" || type == "float64"
    }

    private static func isIntegerType(_ type: String) -> Bool {
        !isFloatType(type) && typeSize(type) != nil
    }

    private static func typedArrayKind(_ type: String) -> MathUtils.TypedArrayKind {
        switch type {
        case "int8", "char":
            return .int8
        case "uint8", "uchar":
            return .uint8
        case "int16", "short":
            return .int16
        case "uint16", "ushort":
            return .uint16
        case "int32", "int":
            return .int32
        case "uint32", "uint":
            return .uint32
        default:
            return .float32
        }
    }

    private static func colorScale(_ type: String) -> Double {
        switch type {
        case "uchar", "uint8":
            return 1.0 / 255.0
        case "ushort", "uint16":
            return 1.0 / 65535.0
        case "float", "float32", "double", "float64":
            return 1
        default:
            return 1.0 / 255.0
        }
    }

    private static func makeAttribute(
        _ values: [Double],
        type: String,
        itemSize: Int,
        normalized: Bool = false,
    ) -> BufferAttribute {
        let kind = typedArrayKind(type)
        let floats = values.map { CGFloat($0) }
        return BufferAttribute(TypedArray(floats, kind: kind), itemSize, normalized)
    }

    private func descriptor(for properties: [PLYProperty]) -> PLYElementDescriptor {
        func find(_ names: [String]) -> PLYProperty? {
            for name in names {
                if let property = properties.first(where: { $0.name == name }) {
                    return property
                }
            }
            return nil
        }

        let x = find(["x", "px", "posx"])
        let y = find(["y", "py", "posy"])
        let z = find(["z", "pz", "posz"])
        let nx = find(["nx", "normalx"])
        let ny = find(["ny", "normaly"])
        let nz = find(["nz", "normalz"])
        let s = find(["s", "u", "texture_u", "tx"])
        let t = find(["t", "v", "texture_v", "ty"])
        let r = find(["red", "diffuse_red", "r", "diffuse_r"])
        let g = find(["green", "diffuse_green", "g", "diffuse_g"])
        let b = find(["blue", "diffuse_blue", "b", "diffuse_b"])
        let texcoord = find(["texcoord"])

        var custom: [String: PLYCustomDescriptor] = [:]
        for (attribute, names) in customPropertyMapping {
            let matched = names.map { name in properties.first(where: { $0.name == name }) }
            let types = matched.compactMap { $0?.type }
            let uniform = !types.isEmpty && types.allSatisfy { $0 == types[0] }
            custom[attribute] = PLYCustomDescriptor(
                type: uniform ? types[0] : "float32",
                usage: matched.allSatisfy { $0 != nil },
            )
        }

        return PLYElementDescriptor(
            position: PLYAttributeDescriptor(
                names: [x?.name ?? "x", y?.name ?? "y", z?.name ?? "z"],
                type: x?.type ?? "float32",
                usage: x != nil && y != nil && z != nil,
            ),
            normal: PLYAttributeDescriptor(
                names: [nx?.name ?? "nx", ny?.name ?? "ny", nz?.name ?? "nz"],
                type: nx?.type ?? "float32",
                usage: nx != nil && ny != nil && nz != nil,
            ),
            uv: PLYAttributeDescriptor(
                names: [s?.name ?? "s", t?.name ?? "t"],
                type: s?.type ?? "float32",
                usage: s != nil && t != nil,
            ),
            texcoord: PLYTexcoordDescriptor(
                type: texcoord?.itemType ?? "float32",
                usage: texcoord != nil,
            ),
            color: PLYAttributeDescriptor(
                names: [r?.name ?? "red", g?.name ?? "green", b?.name ?? "blue"],
                type: r?.type ?? "uchar",
                usage: r != nil && g != nil && b != nil,
            ),
            custom: custom,
        )
    }

    private func parseASCII(
        _ tokens: [String],
        header: PLYHeader,
        buffer: inout PLYBuffer,
    ) {
        var tokenIndex = 0

        func nextNumber(_ type: String) -> Double? {
            guard tokenIndex < tokens.count else { return nil }
            let token = tokens[tokenIndex]
            tokenIndex += 1
            if PLYLoader.isIntegerType(type) {
                guard let value = Double(token) else { return nil }
                return Double(Int(value))
            }
            return Double(token)
        }

        func parseElement(_ properties: [PLYProperty]) -> [String: PLYValue]? {
            var element: [String: PLYValue] = [:]
            for property in properties {
                guard tokenIndex < tokens.count else { return nil }
                if property.type == "list" {
                    guard let countValue = nextNumber(property.countType ?? "uchar") else { return nil }
                    let count = Int(countValue)
                    guard count >= 0 else { return nil }
                    var list: [Double] = []
                    list.reserveCapacity(count)
                    for _ in 0..<count {
                        guard let value = nextNumber(property.itemType ?? "float32") else { return nil }
                        list.append(value)
                    }
                    element[property.name] = .list(list)
                } else {
                    guard let value = nextNumber(property.type) else { return nil }
                    element[property.name] = .number(value)
                }
            }
            return element
        }

        loop: for elementDescription in header.elements {
            let elementDescriptor = descriptor(for: elementDescription.properties)
            buffer.descriptors[elementDescription.name] = elementDescriptor
            for _ in 0..<elementDescription.count {
                guard let element = parseElement(elementDescription.properties) else { break loop }
                handleElement(&buffer, elementDescription.name, element, elementDescriptor)
            }
        }
    }

    private func parseBinary(
        _ bytes: [UInt8],
        header: PLYHeader,
        buffer: inout PLYBuffer,
    ) throws {
        let littleEndian = header.format == "binary_little_endian"
        var offset = header.headerLength

        func read(_ type: String) throws -> Double {
            guard let size = PLYLoader.typeSize(type), offset + size <= bytes.count else {
                throw LoaderError("PLYLoader: Unexpected end of binary data.")
            }
            let start = offset
            offset += size

            func unsigned(_ count: Int) -> UInt64 {
                var value: UInt64 = 0
                if littleEndian {
                    for index in 0..<count {
                        value |= UInt64(bytes[start + index]) << UInt64(index * 8)
                    }
                } else {
                    for index in 0..<count {
                        value = (value << 8) | UInt64(bytes[start + index])
                    }
                }
                return value
            }

            switch type {
            case "int8", "char":
                return Double(Int8(bitPattern: bytes[start]))
            case "uint8", "uchar":
                return Double(bytes[start])
            case "int16", "short":
                return Double(Int16(bitPattern: UInt16(truncatingIfNeeded: unsigned(2))))
            case "uint16", "ushort":
                return Double(UInt16(truncatingIfNeeded: unsigned(2)))
            case "int32", "int":
                return Double(Int32(bitPattern: UInt32(truncatingIfNeeded: unsigned(4))))
            case "uint32", "uint":
                return Double(UInt32(truncatingIfNeeded: unsigned(4)))
            case "float32", "float":
                return Double(CGFloat(floatBits: UInt32(truncatingIfNeeded: unsigned(4))))
            case "float64", "double":
                return Double(bitPattern: unsigned(8))
            default:
                throw LoaderError("PLYLoader: Unsupported property type \"\(type)\".")
            }
        }

        for elementDescription in header.elements {
            let elementDescriptor = descriptor(for: elementDescription.properties)
            buffer.descriptors[elementDescription.name] = elementDescriptor

            for _ in 0..<elementDescription.count {
                var element: [String: PLYValue] = [:]
                for property in elementDescription.properties {
                    if property.type == "list" {
                        let countValue = try read(property.countType ?? "uchar")
                        let count = Int(countValue)
                        guard count >= 0 else {
                            throw LoaderError("PLYLoader: Invalid list count in binary data.")
                        }
                        var list: [Double] = []
                        list.reserveCapacity(count)
                        for _ in 0..<count {
                            list.append(try read(property.itemType ?? "float32"))
                        }
                        element[property.name] = .list(list)
                    } else {
                        element[property.name] = .number(try read(property.type))
                    }
                }
                handleElement(&buffer, elementDescription.name, element, elementDescriptor)
            }
        }
    }

    private func number(_ element: [String: PLYValue], _ name: String) -> Double {
        if case .number(let value)? = element[name] {
            return value
        }
        return 0
    }

    private func handleElement(
        _ buffer: inout PLYBuffer,
        _ elementName: String,
        _ element: [String: PLYValue],
        _ descriptor: PLYElementDescriptor,
    ) {
        if elementName == "vertex" {
            if descriptor.position.usage {
                buffer.vertices.append(number(element, descriptor.position.names[0]))
                buffer.vertices.append(number(element, descriptor.position.names[1]))
                buffer.vertices.append(number(element, descriptor.position.names[2]))
            }
            if descriptor.normal.usage {
                buffer.normals.append(number(element, descriptor.normal.names[0]))
                buffer.normals.append(number(element, descriptor.normal.names[1]))
                buffer.normals.append(number(element, descriptor.normal.names[2]))
            }
            if descriptor.uv.usage {
                buffer.uvs.append(number(element, descriptor.uv.names[0]))
                buffer.uvs.append(number(element, descriptor.uv.names[1]))
            }
            if descriptor.color.usage {
                let scale = CGFloat(PLYLoader.colorScale(descriptor.color.type))
                let isFloat = PLYLoader.isFloatType(descriptor.color.type)
                var color = Color()
                color.setRGB(
                    CGFloat(number(element, descriptor.color.names[0])) * scale,
                    CGFloat(number(element, descriptor.color.names[1])) * scale,
                    CGFloat(number(element, descriptor.color.names[2])) * scale,
                    SRGBColorSpace,
                )
                if isFloat {
                    buffer.colors.append(Double(color.r))
                    buffer.colors.append(Double(color.g))
                    buffer.colors.append(Double(color.b))
                } else {
                    let inverseScale = 1 / scale
                    buffer.colors.append(Double((color.r * inverseScale).rounded()))
                    buffer.colors.append(Double((color.g * inverseScale).rounded()))
                    buffer.colors.append(Double((color.b * inverseScale).rounded()))
                }
            }
            for (attribute, names) in customPropertyMapping {
                for propertyName in names {
                    buffer.custom[attribute, default: []].append(number(element, propertyName))
                }
            }
        } else if elementName == "face" {
            let vertexIndices: [Int]
            if case .list(let values)? = element["vertex_indices"] ?? element["vertex_index"] {
                vertexIndices = values.map { Int($0) }
            } else {
                vertexIndices = []
            }
            let texcoord: [Double]
            if case .list(let values)? = element["texcoord"] {
                texcoord = values
            } else {
                texcoord = []
            }

            if vertexIndices.count == 3 {
                buffer.indices.append(contentsOf: vertexIndices)
                if texcoord.count == 6 {
                    buffer.faceVertexUvs.append(contentsOf: texcoord[0..<6])
                }
            } else if vertexIndices.count == 4 {
                buffer.indices.append(contentsOf: [vertexIndices[0], vertexIndices[1], vertexIndices[2]])
                buffer.indices.append(contentsOf: [vertexIndices[0], vertexIndices[2], vertexIndices[3]])
                if texcoord.count == 8 {
                    buffer.faceVertexUvs.append(contentsOf: [
                        texcoord[0], texcoord[1],
                        texcoord[2], texcoord[3],
                        texcoord[4], texcoord[5],
                        texcoord[0], texcoord[1],
                        texcoord[4], texcoord[5],
                        texcoord[6], texcoord[7],
                    ])
                }
            }

            if descriptor.color.usage {
                let scale = CGFloat(PLYLoader.colorScale(descriptor.color.type))
                var color = Color()
                color.setRGB(
                    CGFloat(number(element, descriptor.color.names[0])) * scale,
                    CGFloat(number(element, descriptor.color.names[1])) * scale,
                    CGFloat(number(element, descriptor.color.names[2])) * scale,
                    SRGBColorSpace,
                )
                let inverseScale = 1 / scale
                let r = Double(color.r * inverseScale)
                let g = Double(color.g * inverseScale)
                let b = Double(color.b * inverseScale)
                buffer.faceVertexColors.append(contentsOf: [r, g, b, r, g, b, r, g, b])
                if vertexIndices.count == 4 {
                    buffer.faceVertexColors.append(contentsOf: [r, g, b, r, g, b, r, g, b])
                }
            }
        }
    }

    private func postProcess(_ buffer: PLYBuffer) -> BufferGeometry {
        var geometry = BufferGeometry()
        let vertexDescriptor = buffer.descriptors["vertex"]

        if !buffer.indices.isEmpty {
            geometry.setIndex(buffer.indices)
        }

        let positionType = vertexDescriptor?.position.type ?? "float32"
        geometry.setAttribute(
            "position",
            PLYLoader.makeAttribute(buffer.vertices, type: positionType, itemSize: 3),
        )

        if !buffer.normals.isEmpty {
            let normalType = vertexDescriptor?.normal.type ?? "float32"
            geometry.setAttribute(
                "normal",
                PLYLoader.makeAttribute(buffer.normals, type: normalType, itemSize: 3),
            )
        }

        if !buffer.uvs.isEmpty {
            let uvType = vertexDescriptor?.uv.type ?? "float32"
            geometry.setAttribute(
                "uv",
                PLYLoader.makeAttribute(buffer.uvs, type: uvType, itemSize: 2),
            )
        }

        if !buffer.colors.isEmpty {
            let colorType = vertexDescriptor?.color.type ?? "uchar"
            let normalized = !PLYLoader.isFloatType(colorType)
            geometry.setAttribute(
                "color",
                PLYLoader.makeAttribute(buffer.colors, type: colorType, itemSize: 3, normalized: normalized),
            )
        }

        for (attribute, _) in customPropertyMapping {
            guard let values = buffer.custom[attribute], !values.isEmpty else { continue }
            let type = vertexDescriptor?.custom[attribute]?.type ?? "float32"
            let itemSize = customPropertyMapping[attribute]?.count ?? 1
            geometry.setAttribute(
                attribute,
                PLYLoader.makeAttribute(values, type: type, itemSize: itemSize),
            )
        }

        if !buffer.faceVertexUvs.isEmpty || !buffer.faceVertexColors.isEmpty {
            geometry = geometry.toNonIndexed()
            if !buffer.faceVertexUvs.isEmpty {
                let uvType = buffer.descriptors["face"]?.texcoord.type ?? "float32"
                geometry.setAttribute(
                    "uv",
                    PLYLoader.makeAttribute(buffer.faceVertexUvs, type: uvType, itemSize: 2),
                )
            }
            if !buffer.faceVertexColors.isEmpty {
                let colorType = buffer.descriptors["face"]?.color.type ?? "uchar"
                let normalized = !PLYLoader.isFloatType(colorType)
                geometry.setAttribute(
                    "color",
                    PLYLoader.makeAttribute(
                        buffer.faceVertexColors,
                        type: colorType,
                        itemSize: 3,
                        normalized: normalized,
                    ),
                )
            }
        }

        geometry.computeBoundingSphere()
        return geometry
    }
}
