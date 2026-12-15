import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMath

private let md2Normals: [CGFloat] = [
    -0.525731, 0, 0.850651, -0.442863, 0.238856, 0.864188,
    -0.295242, 0, 0.955423, -0.309017, 0.5, 0.809017,
    -0.16246, 0.262866, 0.951056, 0, 0, 1,
    0, 0.850651, 0.525731, -0.147621, 0.716567, 0.681718,
    0.147621, 0.716567, 0.681718, 0, 0.525731, 0.850651,
    0.309017, 0.5, 0.809017, 0.525731, 0, 0.850651,
    0.295242, 0, 0.955423, 0.442863, 0.238856, 0.864188,
    0.16246, 0.262866, 0.951056, -0.681718, 0.147621, 0.716567,
    -0.809017, 0.309017, 0.5, -0.587785, 0.425325, 0.688191,
    -0.850651, 0.525731, 0, -0.864188, 0.442863, 0.238856,
    -0.716567, 0.681718, 0.147621, -0.688191, 0.587785, 0.425325,
    -0.5, 0.809017, 0.309017, -0.238856, 0.864188, 0.442863,
    -0.425325, 0.688191, 0.587785, -0.716567, 0.681718, -0.147621,
    -0.5, 0.809017, -0.309017, -0.525731, 0.850651, 0,
    0, 0.850651, -0.525731, -0.238856, 0.864188, -0.442863,
    0, 0.955423, -0.295242, -0.262866, 0.951056, -0.16246,
    0, 1, 0, 0, 0.955423, 0.295242,
    -0.262866, 0.951056, 0.16246, 0.238856, 0.864188, 0.442863,
    0.262866, 0.951056, 0.16246, 0.5, 0.809017, 0.309017,
    0.238856, 0.864188, -0.442863, 0.262866, 0.951056, -0.16246,
    0.5, 0.809017, -0.309017, 0.850651, 0.525731, 0,
    0.716567, 0.681718, 0.147621, 0.716567, 0.681718, -0.147621,
    0.525731, 0.850651, 0, 0.425325, 0.688191, 0.587785,
    0.864188, 0.442863, 0.238856, 0.688191, 0.587785, 0.425325,
    0.809017, 0.309017, 0.5, 0.681718, 0.147621, 0.716567,
    0.587785, 0.425325, 0.688191, 0.955423, 0.295242, 0,
    1, 0, 0, 0.951056, 0.16246, 0.262866,
    0.850651, -0.525731, 0, 0.955423, -0.295242, 0,
    0.864188, -0.442863, 0.238856, 0.951056, -0.16246, 0.262866,
    0.809017, -0.309017, 0.5, 0.681718, -0.147621, 0.716567,
    0.850651, 0, 0.525731, 0.864188, 0.442863, -0.238856,
    0.809017, 0.309017, -0.5, 0.951056, 0.16246, -0.262866,
    0.525731, 0, -0.850651, 0.681718, 0.147621, -0.716567,
    0.681718, -0.147621, -0.716567, 0.850651, 0, -0.525731,
    0.809017, -0.309017, -0.5, 0.864188, -0.442863, -0.238856,
    0.951056, -0.16246, -0.262866, 0.147621, 0.716567, -0.681718,
    0.309017, 0.5, -0.809017, 0.425325, 0.688191, -0.587785,
    0.442863, 0.238856, -0.864188, 0.587785, 0.425325, -0.688191,
    0.688191, 0.587785, -0.425325, -0.147621, 0.716567, -0.681718,
    -0.309017, 0.5, -0.809017, 0, 0.525731, -0.850651,
    -0.525731, 0, -0.850651, -0.442863, 0.238856, -0.864188,
    -0.295242, 0, -0.955423, -0.16246, 0.262866, -0.951056,
    0, 0, -1, 0.295242, 0, -0.955423,
    0.16246, 0.262866, -0.951056, -0.442863, -0.238856, -0.864188,
    -0.309017, -0.5, -0.809017, -0.16246, -0.262866, -0.951056,
    0, -0.850651, -0.525731, -0.147621, -0.716567, -0.681718,
    0.147621, -0.716567, -0.681718, 0, -0.525731, -0.850651,
    0.309017, -0.5, -0.809017, 0.442863, -0.238856, -0.864188,
    0.16246, -0.262866, -0.951056, 0.238856, -0.864188, -0.442863,
    0.5, -0.809017, -0.309017, 0.425325, -0.688191, -0.587785,
    0.716567, -0.681718, -0.147621, 0.688191, -0.587785, -0.425325,
    0.587785, -0.425325, -0.688191, 0, -0.955423, -0.295242,
    0, -1, 0, 0.262866, -0.951056, -0.16246,
    0, -0.850651, 0.525731, 0, -0.955423, 0.295242,
    0.238856, -0.864188, 0.442863, 0.262866, -0.951056, 0.16246,
    0.5, -0.809017, 0.309017, 0.716567, -0.681718, 0.147621,
    0.525731, -0.850651, 0, -0.238856, -0.864188, -0.442863,
    -0.5, -0.809017, -0.309017, -0.262866, -0.951056, -0.16246,
    -0.850651, -0.525731, 0, -0.716567, -0.681718, -0.147621,
    -0.716567, -0.681718, 0.147621, -0.525731, -0.850651, 0,
    -0.5, -0.809017, 0.309017, -0.238856, -0.864188, 0.442863,
    -0.262866, -0.951056, 0.16246, -0.864188, -0.442863, 0.238856,
    -0.809017, -0.309017, 0.5, -0.688191, -0.587785, 0.425325,
    -0.681718, -0.147621, 0.716567, -0.442863, -0.238856, 0.864188,
    -0.587785, -0.425325, 0.688191, -0.309017, -0.5, 0.809017,
    -0.147621, -0.716567, 0.681718, -0.425325, -0.688191, 0.587785,
    -0.16246, -0.262866, 0.951056, 0.442863, -0.238856, 0.864188,
    0.16246, -0.262866, 0.951056, 0.309017, -0.5, 0.809017,
    0.147621, -0.716567, 0.681718, 0, -0.525731, 0.850651,
    0.425325, -0.688191, 0.587785, 0.587785, -0.425325, 0.688191,
    0.688191, -0.587785, 0.425325, -0.955423, 0.295242, 0,
    -0.951056, 0.16246, 0.262866, -1, 0, 0,
    -0.850651, 0, 0.525731, -0.955423, -0.295242, 0,
    -0.951056, -0.16246, 0.262866, -0.864188, 0.442863, -0.238856,
    -0.951056, 0.16246, -0.262866, -0.809017, 0.309017, -0.5,
    -0.864188, -0.442863, -0.238856, -0.951056, -0.16246, -0.262866,
    -0.809017, -0.309017, -0.5, -0.681718, 0.147621, -0.716567,
    -0.681718, -0.147621, -0.716567, -0.850651, 0, -0.525731,
    -0.688191, 0.587785, -0.425325, -0.587785, 0.425325, -0.688191,
    -0.425325, 0.688191, -0.587785, -0.425325, -0.688191, -0.587785,
    -0.587785, -0.425325, -0.688191, -0.688191, -0.587785, -0.425325,
]

private struct MD2Header {
    let ident: Int32
    let version: Int32
    let skinWidth: Int32
    let skinHeight: Int32
    let frameSize: Int32
    let numSkins: Int32
    let numVertices: Int32
    let numST: Int32
    let numTris: Int32
    let numGLCommands: Int32
    let numFrames: Int32
    let offsetST: Int32
    let offsetTris: Int32
    let offsetFrames: Int32
    let offsetEnd: Int32
}

private struct MD2Frame {
    let name: String
    var vertices: [CGFloat] = []
    var normals: [CGFloat] = []
}

private func md2Int32(_ bytes: [UInt8], _ offset: Int) -> Int32 {
    let raw =
        UInt32(bytes[offset])
        | (UInt32(bytes[offset + 1]) << 8)
        | (UInt32(bytes[offset + 2]) << 16)
        | (UInt32(bytes[offset + 3]) << 24)
    return Int32(bitPattern: raw)
}

private func md2UInt16(_ bytes: [UInt8], _ offset: Int) -> Int {
    Int(UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8))
}

private func md2Int16(_ bytes: [UInt8], _ offset: Int) -> Int {
    Int(Int16(bitPattern: UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)))
}

private func md2Float32(_ bytes: [UInt8], _ offset: Int) -> CGFloat {
    CGFloat(
        floatBits: UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    )
}

/// Loads Quake II MD2 animated meshes.
///
/// The loader builds a non-indexed `BufferGeometry` with `position`, `normal`,
/// and `uv` attributes. Every frame is stored as a morph target named after
/// the frame, `morphTargetsRelative` is `false`, and the geometry exposes
/// animation clips created from the frame sequence at 10 frames per second.
///
/// ```js
/// const loader = new MD2Loader();
/// const geometry = await loader.loadAsync( './models/md2/ogro/ogro.md2' );
///
/// const animations = geometry.animations;
/// ```
///
/// ```swift
/// let loader = MD2Loader()
/// let geometry = try await loader.loadAsync("models/md2/ogro/ogro.md2") as? BufferGeometry
/// let animations = geometry?.animations ?? []
/// ```
@MainActor
open class MD2Loader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading an MD2 file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.md2', ( geometry ) => console.log( geometry ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.md2") { geometry in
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

    /// Loads an MD2 file asynchronously.
    ///
    /// ```js
    /// const geometry = await loader.loadAsync( 'model.md2' );
    /// ```
    ///
    /// ```swift
    /// let geometry = try await loader.loadAsync("model.md2") as? BufferGeometry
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
            throw LoaderError("MD2Loader: No geometry was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses MD2 bytes and returns the resulting geometry.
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
        guard bytes.count >= 68 else {
            throw LoaderError("MD2Loader: Not a valid MD2 file.")
        }

        let header = MD2Header(
            ident: md2Int32(bytes, 0),
            version: md2Int32(bytes, 4),
            skinWidth: md2Int32(bytes, 8),
            skinHeight: md2Int32(bytes, 12),
            frameSize: md2Int32(bytes, 16),
            numSkins: md2Int32(bytes, 20),
            numVertices: md2Int32(bytes, 24),
            numST: md2Int32(bytes, 28),
            numTris: md2Int32(bytes, 32),
            numGLCommands: md2Int32(bytes, 36),
            numFrames: md2Int32(bytes, 40),
            offsetST: md2Int32(bytes, 48),
            offsetTris: md2Int32(bytes, 52),
            offsetFrames: md2Int32(bytes, 56),
            offsetEnd: md2Int32(bytes, 64),
        )

        guard header.ident == 844_121_161, header.version == 8 else {
            throw LoaderError("MD2Loader: Not a valid MD2 file.")
        }
        guard header.offsetEnd == Int32(bytes.count) else {
            throw LoaderError("MD2Loader: Corrupted MD2 file.")
        }
        guard header.numFrames > 0 else {
            throw LoaderError("MD2Loader: MD2 file contains no frames.")
        }
        guard header.numVertices >= 0, header.numST >= 0, header.numTris >= 0,
            header.frameSize >= 40 + header.numVertices * 4
        else {
            throw LoaderError("MD2Loader: Invalid MD2 header values.")
        }
        guard header.numST <= 0 || (header.skinWidth > 0 && header.skinHeight > 0) else {
            throw LoaderError("MD2Loader: Invalid skin dimensions.")
        }
        let stEnd = Int(header.offsetST) + Int(header.numST) * 4
        let triEnd = Int(header.offsetTris) + Int(header.numTris) * 12
        let frameEnd = Int(header.offsetFrames) + Int(header.numFrames) * Int(header.frameSize)
        guard header.offsetST >= 0, stEnd <= bytes.count,
            header.offsetTris >= 0, triEnd <= bytes.count,
            header.offsetFrames >= 0, frameEnd <= bytes.count
        else {
            throw LoaderError("MD2Loader: Truncated MD2 data.")
        }

        var uvsTemp: [CGFloat] = []
        uvsTemp.reserveCapacity(Int(header.numST) * 2)
        var offset = Int(header.offsetST)
        for _ in 0..<Int(header.numST) {
            let u = md2Int16(bytes, offset)
            let v = md2Int16(bytes, offset + 2)
            uvsTemp.append(CGFloat(u) / CGFloat(header.skinWidth))
            uvsTemp.append(1 - CGFloat(v) / CGFloat(header.skinHeight))
            offset += 4
        }

        var vertexIndices: [Int] = []
        var uvIndices: [Int] = []
        vertexIndices.reserveCapacity(Int(header.numTris) * 3)
        uvIndices.reserveCapacity(Int(header.numTris) * 3)
        offset = Int(header.offsetTris)
        for _ in 0..<Int(header.numTris) {
            for component in 0..<3 {
                let index = md2UInt16(bytes, offset + component * 2)
                guard index < Int(header.numVertices) else {
                    throw LoaderError("MD2Loader: Triangle vertex index out of range.")
                }
                vertexIndices.append(index)
            }
            for component in 0..<3 {
                let index = md2UInt16(bytes, offset + 6 + component * 2)
                guard index < Int(header.numST) else {
                    throw LoaderError("MD2Loader: Triangle texture coordinate index out of range.")
                }
                uvIndices.append(index)
            }
            offset += 12
        }

        var frames: [MD2Frame] = []
        frames.reserveCapacity(Int(header.numFrames))
        offset = Int(header.offsetFrames)
        for _ in 0..<Int(header.numFrames) {
            let scaleX = md2Float32(bytes, offset)
            let scaleY = md2Float32(bytes, offset + 4)
            let scaleZ = md2Float32(bytes, offset + 8)
            let translateX = md2Float32(bytes, offset + 12)
            let translateY = md2Float32(bytes, offset + 16)
            let translateZ = md2Float32(bytes, offset + 20)
            offset += 24

            var nameBytes: [UInt8] = []
            for index in 0..<16 {
                let character = bytes[offset + index]
                if character == 0 { break }
                nameBytes.append(character)
            }
            let name = String(decoding: nameBytes, as: UTF8.self)
            offset += 16

            var frame = MD2Frame(name: name)
            frame.vertices.reserveCapacity(Int(header.numVertices) * 3)
            frame.normals.reserveCapacity(Int(header.numVertices) * 3)
            for _ in 0..<Int(header.numVertices) {
                let rawX = CGFloat(bytes[offset])
                let rawY = CGFloat(bytes[offset + 1])
                let rawZ = CGFloat(bytes[offset + 2])
                let normalIndex = Int(bytes[offset + 3])
                offset += 4
                guard normalIndex < md2Normals.count / 3 else {
                    throw LoaderError("MD2Loader: Invalid normal index.")
                }
                let x = rawX * scaleX + translateX
                let y = rawY * scaleY + translateY
                let z = rawZ * scaleZ + translateZ
                frame.vertices.append(x)
                frame.vertices.append(z)
                frame.vertices.append(y)
                frame.normals.append(md2Normals[normalIndex * 3])
                frame.normals.append(md2Normals[normalIndex * 3 + 2])
                frame.normals.append(md2Normals[normalIndex * 3 + 1])
            }
            frames.append(frame)
        }

        let geometry = BufferGeometry()
        let first = frames[0]
        var positions: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []
        let vertexCount = vertexIndices.count
        positions.reserveCapacity(vertexCount * 3)
        normals.reserveCapacity(vertexCount * 3)
        uvs.reserveCapacity(vertexCount * 2)
        for index in 0..<vertexCount {
            let vertexBase = vertexIndices[index] * 3
            positions.append(first.vertices[vertexBase])
            positions.append(first.vertices[vertexBase + 1])
            positions.append(first.vertices[vertexBase + 2])
            normals.append(first.normals[vertexBase])
            normals.append(first.normals[vertexBase + 1])
            normals.append(first.normals[vertexBase + 2])
            let uvBase = uvIndices[index] * 2
            uvs.append(uvsTemp[uvBase])
            uvs.append(uvsTemp[uvBase + 1])
        }
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))
        geometry.setAttribute("uv", Float32BufferAttribute(uvs, 2))

        var morphPositions: [any GeometryAttribute] = []
        var morphNormals: [any GeometryAttribute] = []
        for frame in frames {
            if frame.vertices.count > 0 {
                var values: [CGFloat] = []
                values.reserveCapacity(vertexCount * 3)
                for index in 0..<vertexCount {
                    let vertexBase = vertexIndices[index] * 3
                    values.append(frame.vertices[vertexBase])
                    values.append(frame.vertices[vertexBase + 1])
                    values.append(frame.vertices[vertexBase + 2])
                }
                let attribute = Float32BufferAttribute(values, 3)
                attribute.name = frame.name
                morphPositions.append(attribute)
            }
            if frame.normals.count > 0 {
                var values: [CGFloat] = []
                values.reserveCapacity(vertexCount * 3)
                for index in 0..<vertexCount {
                    let vertexBase = vertexIndices[index] * 3
                    values.append(frame.normals[vertexBase])
                    values.append(frame.normals[vertexBase + 1])
                    values.append(frame.normals[vertexBase + 2])
                }
                let attribute = Float32BufferAttribute(values, 3)
                attribute.name = frame.name
                morphNormals.append(attribute)
            }
        }
        geometry.morphAttributes["position"] = morphPositions
        geometry.morphAttributes["normal"] = morphNormals
        geometry.morphTargetsRelative = false
        geometry.animations = AnimationClip.CreateClipsFromMorphTargetSequences(morphPositions, 10, false)
        return geometry
    }

    /// Parses MD2 data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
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
                    let error = LoaderError("MD2Loader: Expected binary MD2 data for \"\(url)\".")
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

extension BufferGeometry {
    /// The animation clips created from an MD2 file's morph target frames.
    public var animations: [AnimationClip] {
        get { userData["animations"] as? [AnimationClip] ?? [] }
        set { userData["animations"] = newValue }
    }
}
