import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Loads STL geometry from ASCII or binary files.
///
/// The loader returns a non-indexed `BufferGeometry` with `position` and
/// `normal` attributes. Binary files using the "Magics" header color extension
/// also produce a `color` attribute and expose `hasColors` and `alpha` on the
/// geometry. ASCII files containing multiple solids add one geometry group per
/// solid and store the solid names in `userData["groupNames"]`.
///
/// ```js
/// const loader = new STLLoader();
/// const geometry = await loader.loadAsync( 'models/stl/slotted_disk.stl' );
/// scene.add( new THREE.Mesh( geometry ) );
/// ```
///
/// ```swift
/// let loader = STLLoader()
/// let geometry = try await loader.loadAsync("models/stl/slotted_disk.stl") as? BufferGeometry
/// scene.add(Mesh(geometry ?? BufferGeometry()))
/// ```
@MainActor
open class STLLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading an STL file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.stl', ( geometry ) => console.log( geometry ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.stl") { geometry in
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

    /// Loads an STL file asynchronously.
    ///
    /// ```js
    /// const geometry = await loader.loadAsync( 'model.stl' );
    /// ```
    ///
    /// ```swift
    /// let geometry = try await loader.loadAsync("model.stl") as? BufferGeometry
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
            throw LoaderError("STLLoader: No geometry was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses binary or ASCII STL bytes and returns the resulting geometry.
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
        if STLLoader.isBinary(bytes) {
            return try STLLoader.parseBinary(bytes)
        }
        let text = LoaderUtils.decodeText(data, "text/plain; charset=utf-8")
        return STLLoader.parseASCII(text)
    }

    /// Parses ASCII STL text and returns the resulting geometry.
    public func parse(_ text: String) throws -> BufferGeometry {
        try parse(Data(text.utf8))
    }

    /// Parses STL data through the untyped `Loader` entry point.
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
                    let error = LoaderError("STLLoader: Expected binary STL data for \"\(url)\".")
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

    private static func isBinary(_ bytes: [UInt8]) -> Bool {
        if bytes.count >= 84 {
            let faces = readUInt32(bytes, 80)
            let expected = 84 + Int(faces) * 50
            if expected == bytes.count {
                return true
            }
        }

        let solid: [UInt8] = [115, 111, 108, 105, 100]
        for offset in 0..<5 where offset + solid.count <= bytes.count {
            if Array(bytes[offset..<(offset + solid.count)]) == solid {
                return false
            }
        }
        return true
    }

    private static func parseBinary(_ bytes: [UInt8]) throws -> BufferGeometry {
        guard bytes.count >= 84 else {
            throw LoaderError("STLLoader: Unexpected end of binary STL data.")
        }
        let faces = Int(readUInt32(bytes, 80))
        let expected = 84 + faces * 50
        guard bytes.count >= expected else {
            throw LoaderError("STLLoader: Unexpected end of binary STL data.")
        }

        var hasColors = false
        var defaultR: CGFloat = 0
        var defaultG: CGFloat = 0
        var defaultB: CGFloat = 0
        var alpha: CGFloat = 1

        for index in 0...70 where index + 9 < 80 {
            if bytes[index] == 0x43,
                bytes[index + 1] == 0x4F,
                bytes[index + 2] == 0x4C,
                bytes[index + 3] == 0x4F,
                bytes[index + 4] == 0x52,
                bytes[index + 5] == 0x3D
            {
                hasColors = true
                defaultR = CGFloat(bytes[index + 6]) / 255
                defaultG = CGFloat(bytes[index + 7]) / 255
                defaultB = CGFloat(bytes[index + 8]) / 255
                alpha = CGFloat(bytes[index + 9]) / 255
            }
        }

        let vertexCount = faces * 9
        var vertices = [CGFloat](repeating: 0, count: vertexCount)
        var normals = [CGFloat](repeating: 0, count: vertexCount)
        var colors: [CGFloat] = hasColors ? [CGFloat](repeating: 0, count: vertexCount) : []

        var color = Color()
        for face in 0..<faces {
            let start = 84 + face * 50
            let normalX = readFloat32(bytes, start)
            let normalY = readFloat32(bytes, start + 4)
            let normalZ = readFloat32(bytes, start + 8)

            var r: CGFloat = 0
            var g: CGFloat = 0
            var b: CGFloat = 0
            if hasColors {
                let packedColor = UInt16(bytes[start + 48]) | (UInt16(bytes[start + 49]) << 8)
                if packedColor & 0x8000 == 0 {
                    r = CGFloat(packedColor & 0x1F) / 31
                    g = CGFloat((packedColor >> 5) & 0x1F) / 31
                    b = CGFloat((packedColor >> 10) & 0x1F) / 31
                } else {
                    r = defaultR
                    g = defaultG
                    b = defaultB
                }
            }

            for vertex in 1...3 {
                let vertexStart = start + vertex * 12
                let component = face * 9 + (vertex - 1) * 3
                vertices[component] = readFloat32(bytes, vertexStart)
                vertices[component + 1] = readFloat32(bytes, vertexStart + 4)
                vertices[component + 2] = readFloat32(bytes, vertexStart + 8)

                normals[component] = normalX
                normals[component + 1] = normalY
                normals[component + 2] = normalZ

                if hasColors {
                    color.setRGB(r, g, b, SRGBColorSpace)
                    colors[component] = color.r
                    colors[component + 1] = color.g
                    colors[component + 2] = color.b
                }
            }
        }

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))
        if hasColors {
            geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
            geometry.hasColors = true
            geometry.alpha = alpha
        }
        return geometry
    }

    private static func parseASCII(_ text: String) -> BufferGeometry {
        let geometry = BufferGeometry()
        let solidMatches = matches(of: "solid([\\s\\S]*?)endsolid", in: text)
        let namePattern = "solid\\s(.+)"
        let facePattern = "facet([\\s\\S]*?)endfacet"
        let floatPattern = "\\s+([+-]?(?:\\d*)(?:\\.\\d*)?(?:[eE][+-]?\\d+)?)"
        let normalPattern = "normal" + floatPattern + floatPattern + floatPattern
        let vertexPattern = "vertex" + floatPattern + floatPattern + floatPattern

        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var groupNames: [String] = []
        var normal = Vector3()
        var groupCount = 0
        var endVertex = 0

        for solidMatch in solidMatches {
            let startVertex = endVertex
            let solid = solidMatch
            let firstNameMatch = firstMatch(of: namePattern, in: solid)
            let name: String
            if let firstNameMatch, let range = Range(firstNameMatch.range(at: 1), in: solid) {
                name = String(solid[range])
            } else {
                name = ""
            }
            groupNames.append(name)

            for facet in matches(of: facePattern, in: solid) {
                let normalMatches = matchesWithGroups(of: normalPattern, in: facet)
                if let last = normalMatches.last, last.count >= 3 {
                    normal.x = last[0]
                    normal.y = last[1]
                    normal.z = last[2]
                }

                for vertex in matchesWithGroups(of: vertexPattern, in: facet) where vertex.count >= 3 {
                    vertices.append(vertex[0])
                    vertices.append(vertex[1])
                    vertices.append(vertex[2])
                    normals.append(normal.x)
                    normals.append(normal.y)
                    normals.append(normal.z)
                    endVertex += 1
                }
            }

            geometry.userData["groupNames"] = groupNames
            geometry.addGroup(startVertex, endVertex - startVertex, groupCount)
            groupCount += 1
        }

        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))
        return geometry
    }

    private static func readUInt32(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    private static func readFloat32(_ bytes: [UInt8], _ offset: Int) -> CGFloat {
        CGFloat(floatBits: readUInt32(bytes, offset))
    }

    private static func matches(of pattern: String, in text: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        return regex.matches(in: text, range: range).map { ns.substring(with: $0.range) }
    }

    private static func firstMatch(of pattern: String, in text: String) -> NSTextCheckingResult? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        return regex.firstMatch(in: text, range: range)
    }

    private static func matchesWithGroups(of pattern: String, in text: String) -> [[CGFloat]] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        return regex.matches(in: text, range: range).compactMap { match in
            guard match.numberOfRanges >= 4 else { return nil }
            var values: [CGFloat] = []
            for index in 1...3 {
                guard let swiftRange = Range(match.range(at: index), in: text) else { return nil }
                values.append(CGFloat(text[swiftRange]) ?? 0)
            }
            return values
        }
    }
}

extension BufferGeometry {
    /// Whether the geometry carries STL vertex colors.
    public var hasColors: Bool {
        get { userData["hasColors"] as? Bool ?? false }
        set { userData["hasColors"] = newValue }
    }

    /// The STL header alpha value associated with vertex colors.
    public var alpha: CGFloat {
        get { userData["alpha"] as? CGFloat ?? 1 }
        set { userData["alpha"] = newValue }
    }
}
