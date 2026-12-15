import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

private struct PCDHeader {
    var data: String = ""
    var headerLength: Int = 0
    var fields: [String] = []
    var sizes: [Int] = []
    var types: [String] = []
    var counts: [Int] = []
    var width: Int?
    var height: Int?
    var points: Int = 0
    var offsets: [String: Int] = [:]
    var rowSize: Int = 0
}

/// Loads Point Cloud Data (`.pcd`) files into `Points`.
///
/// `x`, `y`, `z`, `rgb`, `normal_x`, `normal_y`, `normal_z`, `intensity`, and
/// `label` map to geometry attributes and a `PointsMaterial` of size `0.005`
/// with vertex colors enabled when RGB data is present.
///
/// ```js
/// const loader = new PCDLoader();
/// const points = await loader.loadAsync( './models/pcd/binary/Zaghetto.pcd' );
/// scene.add( points );
/// ```
///
/// ```swift
/// let loader = PCDLoader()
/// let points = try await loader.loadAsync("models/pcd/binary/Zaghetto.pcd") as? Points
/// scene.add(points ?? Points(BufferGeometry()))
/// ```
@MainActor
open class PCDLoader: Loader {
    /// Whether binary fields use little-endian byte order.
    public var littleEndian: Bool = true

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a PCD file from the given URL.
    ///
    /// ```js
    /// loader.load( 'cloud.pcd', ( points ) => console.log( points ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("cloud.pcd") { points in
    ///     print(points.geometry.attributes.keys)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((Points) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { points in callback(points) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a PCD file asynchronously.
    ///
    /// ```js
    /// const points = await loader.loadAsync( 'cloud.pcd' );
    /// ```
    ///
    /// ```swift
    /// let points = try await loader.loadAsync("cloud.pcd") as? Points
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Points?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { points in
                    result = points
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("PCDLoader: No point cloud was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses PCD bytes and returns a point cloud.
    ///
    /// ```js
    /// const points = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let points = try loader.parse(data)
    /// ```
    public func parse(_ data: Data) throws -> Points {
        let bytes = [UInt8](data)
        let header = try parseHeader(bytes)

        var position: [CGFloat] = []
        var normal: [CGFloat] = []
        var color: [CGFloat] = []
        var intensity: [CGFloat] = []
        var label: [Int32] = []

        let fieldIndices = Dictionary(uniqueKeysWithValues: header.fields.enumerated().map { ($1, $0) })
        let totalTokens = header.counts.reduce(0, +)

        switch header.data {
        case "ascii":
            let bodyText = String(decoding: bytes[header.headerLength...], as: UTF8.self)
            for rawLine in bodyText.split(whereSeparator: { $0.isNewline }) {
                let tokens = rawLine.split(whereSeparator: { $0.isWhitespace }).map(String.init)
                if tokens.isEmpty { continue }
                guard tokens.count >= totalTokens else {
                    throw LoaderError("PCDLoader: Malformed ASCII point row.")
                }
                if let xOffset = header.offsets["x"], let yOffset = header.offsets["y"],
                    let zOffset = header.offsets["z"]
                {
                    position.append(try pcdNumber(tokens[xOffset]))
                    position.append(try pcdNumber(tokens[yOffset]))
                    position.append(try pcdNumber(tokens[zOffset]))
                }
                if let rgbOffset = header.offsets["rgb"], let rgbIndex = fieldIndices["rgb"] {
                    let value = try pcdNumber(tokens[rgbOffset])
                    let bits: UInt32
                    if header.types[rgbIndex] == "F" {
                        bits = CGFloat(value).floatBitPattern
                    } else {
                        bits = UInt32(truncatingIfNeeded: Int64(value))
                    }
                    let red = CGFloat((bits >> 16) & 0xff) / 255
                    let green = CGFloat((bits >> 8) & 0xff) / 255
                    let blue = CGFloat(bits & 0xff) / 255
                    var colorValue = Color()
                    colorValue.setRGB(red, green, blue, SRGBColorSpace)
                    color.append(colorValue.r)
                    color.append(colorValue.g)
                    color.append(colorValue.b)
                }
                if let nx = header.offsets["normal_x"], let ny = header.offsets["normal_y"],
                    let nz = header.offsets["normal_z"]
                {
                    normal.append(try pcdNumber(tokens[nx]))
                    normal.append(try pcdNumber(tokens[ny]))
                    normal.append(try pcdNumber(tokens[nz]))
                }
                if let intensityOffset = header.offsets["intensity"] {
                    intensity.append(try pcdNumber(tokens[intensityOffset]))
                }
                if let labelOffset = header.offsets["label"] {
                    let value = try pcdNumber(tokens[labelOffset])
                    label.append(Int32(value))
                }
            }
        case "binary":
            let needed = header.headerLength + header.points * header.rowSize
            guard needed <= bytes.count else {
                throw LoaderError("PCDLoader: Unexpected end of binary data.")
            }
            for point in 0..<header.points {
                let row = header.headerLength + point * header.rowSize
                try readBinaryPoint(
                    bytes: bytes,
                    row: row,
                    header: header,
                    fieldIndices: fieldIndices,
                    position: &position,
                    normal: &normal,
                    color: &color,
                    intensity: &intensity,
                    label: &label,
                )
            }
        case "binary_compressed":
            guard header.headerLength + 8 <= bytes.count else {
                throw LoaderError("PCDLoader: Unexpected end of compressed header.")
            }
            let compressedSize = Int(pcdUInt32(bytes, header.headerLength))
            let decompressedSize = Int(pcdUInt32(bytes, header.headerLength + 4))
            guard header.headerLength + 8 + compressedSize <= bytes.count else {
                throw LoaderError("PCDLoader: Unexpected end of compressed data.")
            }
            let compressed = Array(bytes[(header.headerLength + 8)..<(header.headerLength + 8 + compressedSize)])
            let decompressed = try decompressLZF(compressed, outputLength: decompressedSize)
            guard decompressedSize >= header.points * header.rowSize else {
                throw LoaderError("PCDLoader: Compressed data does not match header layout.")
            }
            for point in 0..<header.points {
                if let xOffset = header.offsets["x"], let yOffset = header.offsets["y"],
                    let zOffset = header.offsets["z"]
                {
                    let xIndex = fieldIndices["x"] ?? 0
                    let yIndex = fieldIndices["y"] ?? 0
                    let zIndex = fieldIndices["z"] ?? 0
                    position.append(
                        CGFloat(
                            try readValue(
                                decompressed,
                                offset: header.points * xOffset + header.sizes[xIndex] * point,
                                type: header.types[xIndex],
                                size: header.sizes[xIndex],
                            )
                        )
                    )
                    position.append(
                        CGFloat(
                            try readValue(
                                decompressed,
                                offset: header.points * yOffset + header.sizes[yIndex] * point,
                                type: header.types[yIndex],
                                size: header.sizes[yIndex],
                            )
                        )
                    )
                    position.append(
                        CGFloat(
                            try readValue(
                                decompressed,
                                offset: header.points * zOffset + header.sizes[zIndex] * point,
                                type: header.types[zIndex],
                                size: header.sizes[zIndex],
                            )
                        )
                    )
                }
                if let rgbOffset = header.offsets["rgb"], let rgbIndex = fieldIndices["rgb"] {
                    let base = header.points * rgbOffset + header.sizes[rgbIndex] * point
                    guard base + 2 < decompressed.count else {
                        throw LoaderError("PCDLoader: Invalid compressed color data.")
                    }
                    let red = CGFloat(decompressed[base + 2]) / 255
                    let green = CGFloat(decompressed[base + 1]) / 255
                    let blue = CGFloat(decompressed[base]) / 255
                    var colorValue = Color()
                    colorValue.setRGB(red, green, blue, SRGBColorSpace)
                    color.append(colorValue.r)
                    color.append(colorValue.g)
                    color.append(colorValue.b)
                }
                if let nxOffset = header.offsets["normal_x"], let nyOffset = header.offsets["normal_y"],
                    let nzOffset = header.offsets["normal_z"]
                {
                    let xIndex = fieldIndices["normal_x"] ?? 0
                    let yIndex = fieldIndices["normal_y"] ?? 0
                    let zIndex = fieldIndices["normal_z"] ?? 0
                    normal.append(
                        CGFloat(
                            try readValue(
                                decompressed,
                                offset: header.points * nxOffset + header.sizes[xIndex] * point,
                                type: header.types[xIndex],
                                size: header.sizes[xIndex],
                            )
                        )
                    )
                    normal.append(
                        CGFloat(
                            try readValue(
                                decompressed,
                                offset: header.points * nyOffset + header.sizes[yIndex] * point,
                                type: header.types[yIndex],
                                size: header.sizes[yIndex],
                            )
                        )
                    )
                    normal.append(
                        CGFloat(
                            try readValue(
                                decompressed,
                                offset: header.points * nzOffset + header.sizes[zIndex] * point,
                                type: header.types[zIndex],
                                size: header.sizes[zIndex],
                            )
                        )
                    )
                }
                if let intensityOffset = header.offsets["intensity"], let index = fieldIndices["intensity"] {
                    intensity.append(
                        CGFloat(
                            try readValue(
                                decompressed,
                                offset: header.points * intensityOffset + header.sizes[index] * point,
                                type: header.types[index],
                                size: header.sizes[index],
                            )
                        )
                    )
                }
                if let labelOffset = header.offsets["label"], let index = fieldIndices["label"] {
                    let value = try readValue(
                        decompressed,
                        offset: header.points * labelOffset + header.sizes[index] * point,
                        type: header.types[index],
                        size: header.sizes[index],
                    )
                    label.append(Int32(value))
                }
            }
        default:
            throw LoaderError("PCDLoader: Unsupported DATA type \"\(header.data)\".")
        }

        let geometry = BufferGeometry()
        if !position.isEmpty {
            geometry.setAttribute("position", Float32BufferAttribute(position, 3))
        }
        if !normal.isEmpty {
            geometry.setAttribute("normal", Float32BufferAttribute(normal, 3))
        }
        if !color.isEmpty {
            geometry.setAttribute("color", Float32BufferAttribute(color, 3))
        }
        if !intensity.isEmpty {
            geometry.setAttribute("intensity", Float32BufferAttribute(intensity, 1))
        }
        if !label.isEmpty {
            geometry.setAttribute("label", Int32BufferAttribute(label, 1))
        }
        geometry.computeBoundingSphere()

        let material = PointsMaterial(parameters: .init(size: 0.005))
        if !color.isEmpty {
            material.vertexColors = true
        }
        return Points(geometry, material)
    }

    /// Parses PCD data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
    }

    private func parseHeader(_ bytes: [UInt8]) throws -> PCDHeader {
        var header = PCDHeader()
        var index = 0
        var lines: [String] = []
        var foundData = false

        while index < bytes.count {
            let lineStart = index
            while index < bytes.count, bytes[index] != 0x0A {
                index += 1
            }
            var lineBytes = Array(bytes[lineStart..<index])
            if let last = lineBytes.last, last == 0x0D {
                lineBytes.removeLast()
            }
            let line = String(decoding: lineBytes, as: UTF8.self)
            if index < bytes.count { index += 1 }
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty, !trimmed.hasPrefix("#") {
                let tokens = trimmed.split(whereSeparator: { $0.isWhitespace }).map(String.init)
                if tokens.first?.lowercased() == "data" {
                    guard tokens.count >= 2 else {
                        throw LoaderError("PCDLoader: Missing DATA type.")
                    }
                    header.data = tokens[1].lowercased()
                    header.headerLength = index
                    foundData = true
                    break
                }
            }
            lines.append(line)
        }
        guard foundData else {
            throw LoaderError("PCDLoader: Missing DATA line in PCD header.")
        }

        var width: Int?
        var height: Int?
        var points: Int?

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
            let tokens = trimmed.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            guard let key = tokens.first?.lowercased() else { continue }
            let values = Array(tokens.dropFirst())
            switch key {
            case "fields":
                header.fields = values
            case "size":
                header.sizes = try values.map { value in
                    guard let parsed = Int(value) else { throw LoaderError("PCDLoader: Invalid SIZE value.") }
                    return parsed
                }
            case "type":
                header.types = values
            case "count":
                header.counts = try values.map { value in
                    guard let parsed = Int(value) else { throw LoaderError("PCDLoader: Invalid COUNT value.") }
                    return parsed
                }
            case "width":
                width = Int(values.first ?? "")
            case "height":
                height = Int(values.first ?? "")
            case "points":
                points = Int(values.first ?? "")
            case "viewpoint", "version":
                break
            default:
                break
            }
        }

        guard !header.fields.isEmpty else {
            throw LoaderError("PCDLoader: Missing FIELDS in PCD header.")
        }
        guard header.sizes.count == header.fields.count, header.types.count == header.fields.count else {
            throw LoaderError("PCDLoader: FIELDS, SIZE, and TYPE counts must match.")
        }
        if header.counts.isEmpty {
            header.counts = [Int](repeating: 1, count: header.fields.count)
        }
        guard header.counts.count == header.fields.count else {
            throw LoaderError("PCDLoader: COUNT must match the number of FIELDS.")
        }
        if let points {
            header.points = points
        } else if let width, let height {
            header.points = width * height
        } else {
            throw LoaderError("PCDLoader: Missing POINTS or WIDTH/HEIGHT in PCD header.")
        }
        guard header.points >= 0 else {
            throw LoaderError("PCDLoader: Invalid point count.")
        }
        header.width = width
        header.height = height

        var offset = 0
        var tokenOffset = 0
        for index in 0..<header.fields.count {
            let size = header.sizes[index]
            let type = header.types[index]
            let count = header.counts[index]
            guard size > 0, count > 0 else {
                throw LoaderError("PCDLoader: Invalid field size or count.")
            }
            guard ["F", "I", "U"].contains(type) else {
                throw LoaderError("PCDLoader: Unsupported field type \"\(type)\".")
            }
            if header.data == "ascii" {
                header.offsets[header.fields[index]] = tokenOffset
                tokenOffset += count
            } else {
                header.offsets[header.fields[index]] = offset
                offset += size * count
            }
        }
        header.rowSize = offset
        guard header.data == "ascii" || header.rowSize > 0 else {
            throw LoaderError("PCDLoader: Invalid binary point layout.")
        }
        return header
    }

    private func pcdNumber(_ token: String) throws -> CGFloat {
        guard let value = Double(token) else {
            throw LoaderError("PCDLoader: Invalid numeric value \"\(token)\".")
        }
        return CGFloat(value)
    }

    private func readBinaryPoint(
        bytes: [UInt8],
        row: Int,
        header: PCDHeader,
        fieldIndices: [String: Int],
        position: inout [CGFloat],
        normal: inout [CGFloat],
        color: inout [CGFloat],
        intensity: inout [CGFloat],
        label: inout [Int32],
    ) throws {
        if let xOffset = header.offsets["x"], let yOffset = header.offsets["y"], let zOffset = header.offsets["z"] {
            let xIndex = fieldIndices["x"] ?? 0
            let yIndex = fieldIndices["y"] ?? 0
            let zIndex = fieldIndices["z"] ?? 0
            position.append(
                CGFloat(
                    try readValue(bytes, offset: row + xOffset, type: header.types[xIndex], size: header.sizes[xIndex])
                )
            )
            position.append(
                CGFloat(
                    try readValue(bytes, offset: row + yOffset, type: header.types[yIndex], size: header.sizes[yIndex])
                )
            )
            position.append(
                CGFloat(
                    try readValue(bytes, offset: row + zOffset, type: header.types[zIndex], size: header.sizes[zIndex])
                )
            )
        }
        if let rgbOffset = header.offsets["rgb"] {
            let red = CGFloat(bytes[row + rgbOffset + 2]) / 255
            let green = CGFloat(bytes[row + rgbOffset + 1]) / 255
            let blue = CGFloat(bytes[row + rgbOffset]) / 255
            var colorValue = Color()
            colorValue.setRGB(red, green, blue, SRGBColorSpace)
            color.append(colorValue.r)
            color.append(colorValue.g)
            color.append(colorValue.b)
        }
        if let nx = header.offsets["normal_x"], let ny = header.offsets["normal_y"], let nz = header.offsets["normal_z"]
        {
            let xIndex = fieldIndices["normal_x"] ?? 0
            let yIndex = fieldIndices["normal_y"] ?? 0
            let zIndex = fieldIndices["normal_z"] ?? 0
            normal.append(
                CGFloat(try readValue(bytes, offset: row + nx, type: header.types[xIndex], size: header.sizes[xIndex]))
            )
            normal.append(
                CGFloat(try readValue(bytes, offset: row + ny, type: header.types[yIndex], size: header.sizes[yIndex]))
            )
            normal.append(
                CGFloat(try readValue(bytes, offset: row + nz, type: header.types[zIndex], size: header.sizes[zIndex]))
            )
        }
        if let intensityOffset = header.offsets["intensity"], let index = fieldIndices["intensity"] {
            intensity.append(
                CGFloat(
                    try readValue(
                        bytes,
                        offset: row + intensityOffset,
                        type: header.types[index],
                        size: header.sizes[index],
                    )
                )
            )
        }
        if let labelOffset = header.offsets["label"], let index = fieldIndices["label"] {
            let value = try readValue(
                bytes,
                offset: row + labelOffset,
                type: header.types[index],
                size: header.sizes[index],
            )
            label.append(Int32(value))
        }
    }

    private func readValue(_ bytes: [UInt8], offset: Int, type: String, size: Int) throws -> Double {
        let needed = size
        guard offset >= 0, offset + needed <= bytes.count else {
            throw LoaderError("PCDLoader: Unexpected end of point data.")
        }
        func unsigned(_ count: Int) -> UInt64 {
            var value: UInt64 = 0
            if littleEndian {
                for index in 0..<count {
                    value |= UInt64(bytes[offset + index]) << UInt64(index * 8)
                }
            } else {
                for index in 0..<count {
                    value = (value << 8) | UInt64(bytes[offset + index])
                }
            }
            return value
        }
        switch type {
        case "F":
            if size == 8 {
                let value = unsigned(8)
                return Double(bitPattern: value)
            }
            guard size == 4 else {
                throw LoaderError("PCDLoader: Unsupported float field size \(size).")
            }
            return Double(CGFloat(floatBits: UInt32(truncatingIfNeeded: unsigned(4))))
        case "I":
            switch size {
            case 1:
                return Double(Int8(bitPattern: bytes[offset]))
            case 2:
                return Double(Int16(bitPattern: UInt16(truncatingIfNeeded: unsigned(2))))
            case 4:
                return Double(Int32(bitPattern: UInt32(truncatingIfNeeded: unsigned(4))))
            default:
                throw LoaderError("PCDLoader: Unsupported integer field size \(size).")
            }
        case "U":
            switch size {
            case 1:
                return Double(bytes[offset])
            case 2:
                return Double(UInt16(truncatingIfNeeded: unsigned(2)))
            case 4:
                return Double(UInt32(truncatingIfNeeded: unsigned(4)))
            default:
                throw LoaderError("PCDLoader: Unsupported integer field size \(size).")
            }
        default:
            throw LoaderError("PCDLoader: Unsupported field type \"\(type)\".")
        }
    }

    private func decompressLZF(_ input: [UInt8], outputLength: Int) throws -> [UInt8] {
        var output = [UInt8](repeating: 0, count: outputLength)
        var inPtr = 0
        var outPtr = 0
        let inLength = input.count
        if inLength == 0 {
            return output
        }
        repeat {
            let ctrl = Int(input[inPtr])
            inPtr += 1
            if ctrl < 32 {
                let length = ctrl + 1
                guard outPtr + length <= outputLength else {
                    throw LoaderError("PCDLoader: Output buffer is not large enough.")
                }
                guard inPtr + length <= inLength else {
                    throw LoaderError("PCDLoader: Invalid compressed data.")
                }
                for _ in 0..<length {
                    output[outPtr] = input[inPtr]
                    outPtr += 1
                    inPtr += 1
                }
            } else {
                var length = ctrl >> 5
                var reference = outPtr - ((ctrl & 0x1F) << 8) - 1
                guard inPtr < inLength else {
                    throw LoaderError("PCDLoader: Invalid compressed data.")
                }
                if length == 7 {
                    length += Int(input[inPtr])
                    inPtr += 1
                    guard inPtr < inLength else {
                        throw LoaderError("PCDLoader: Invalid compressed data.")
                    }
                }
                reference -= Int(input[inPtr])
                inPtr += 1
                guard outPtr + length + 2 <= outputLength else {
                    throw LoaderError("PCDLoader: Output buffer is not large enough.")
                }
                guard reference >= 0, reference < outPtr else {
                    throw LoaderError("PCDLoader: Invalid compressed data.")
                }
                for _ in 0..<(length + 2) {
                    output[outPtr] = output[reference]
                    outPtr += 1
                    reference += 1
                }
            }
        } while inPtr < inLength
        return output
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Points) -> Void)?,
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
                    let error = LoaderError("PCDLoader: Expected binary PCD data for \"\(url)\".")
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
}

private func pcdUInt32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
    UInt32(bytes[offset])
        | (UInt32(bytes[offset + 1]) << 8)
        | (UInt32(bytes[offset + 2]) << 16)
        | (UInt32(bytes[offset + 3]) << 24)
}
