import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A MagicaVoxel model chunk.
@ThreeMemberwiseInit
public struct VOXChunk: Sendable, Equatable {
    /// The voxel grid dimensions.
    @ThreeMemberwiseInit
    public struct Size: Sendable, Equatable {
        @ThreeInit(default: 0)
        public var x: Int
        @ThreeInit(default: 0)
        public var y: Int
        @ThreeInit(default: 0)
        public var z: Int
    }

    /// The 256-entry color palette applied to the chunk.
    @ThreeInit(default: VOXChunk.defaultPalette)
    public var palette: [UInt32]
    /// The chunk dimensions.
    public var size: Size = Size()
    /// Raw voxel records grouped as `x`, `y`, `z`, color index bytes.
    @ThreeInit(default: [])
    public var data: [UInt8]

    /// The default 256-entry MagicaVoxel palette.
    public static let defaultPalette: [UInt32] = [
        0x0000_0000, 0xffff_ffff, 0xffcc_ffff, 0xff99_ffff, 0xff66_ffff, 0xff33_ffff, 0xff00_ffff, 0xffff_ccff,
        0xffcc_ccff, 0xff99_ccff, 0xff66_ccff, 0xff33_ccff, 0xff00_ccff, 0xffff_99ff, 0xffcc_99ff, 0xff99_99ff,
        0xff66_99ff, 0xff33_99ff, 0xff00_99ff, 0xffff_66ff, 0xffcc_66ff, 0xff99_66ff, 0xff66_66ff, 0xff33_66ff,
        0xff00_66ff, 0xffff_33ff, 0xffcc_33ff, 0xff99_33ff, 0xff66_33ff, 0xff33_33ff, 0xff00_33ff, 0xffff_00ff,
        0xffcc_00ff, 0xff99_00ff, 0xff66_00ff, 0xff33_00ff, 0xff00_00ff, 0xffff_ffcc, 0xffcc_ffcc, 0xff99_ffcc,
        0xff66_ffcc, 0xff33_ffcc, 0xff00_ffcc, 0xffff_cccc, 0xffcc_cccc, 0xff99_cccc, 0xff66_cccc, 0xff33_cccc,
        0xff00_cccc, 0xffff_99cc, 0xffcc_99cc, 0xff99_99cc, 0xff66_99cc, 0xff33_99cc, 0xff00_99cc, 0xffff_66cc,
        0xffcc_66cc, 0xff99_66cc, 0xff66_66cc, 0xff33_66cc, 0xff00_66cc, 0xffff_33cc, 0xffcc_33cc, 0xff99_33cc,
        0xff66_33cc, 0xff33_33cc, 0xff00_33cc, 0xffff_00cc, 0xffcc_00cc, 0xff99_00cc, 0xff66_00cc, 0xff33_00cc,
        0xff00_00cc, 0xffff_ff99, 0xffcc_ff99, 0xff99_ff99, 0xff66_ff99, 0xff33_ff99, 0xff00_ff99, 0xffff_cc99,
        0xffcc_cc99, 0xff99_cc99, 0xff66_cc99, 0xff33_cc99, 0xff00_cc99, 0xffff_9999, 0xffcc_9999, 0xff99_9999,
        0xff66_9999, 0xff33_9999, 0xff00_9999, 0xffff_6699, 0xffcc_6699, 0xff99_6699, 0xff66_6699, 0xff33_6699,
        0xff00_6699, 0xffff_3399, 0xffcc_3399, 0xff99_3399, 0xff66_3399, 0xff33_3399, 0xff00_3399, 0xffff_0099,
        0xffcc_0099, 0xff99_0099, 0xff66_0099, 0xff33_0099, 0xff00_0099, 0xffff_ff66, 0xffcc_ff66, 0xff99_ff66,
        0xff66_ff66, 0xff33_ff66, 0xff00_ff66, 0xffff_cc66, 0xffcc_cc66, 0xff99_cc66, 0xff66_cc66, 0xff33_cc66,
        0xff00_cc66, 0xffff_9966, 0xffcc_9966, 0xff99_9966, 0xff66_9966, 0xff33_9966, 0xff00_9966, 0xffff_6666,
        0xffcc_6666, 0xff99_6666, 0xff66_6666, 0xff33_6666, 0xff00_6666, 0xffff_3366, 0xffcc_3366, 0xff99_3366,
        0xff66_3366, 0xff33_3366, 0xff00_3366, 0xffff_0066, 0xffcc_0066, 0xff99_0066, 0xff66_0066, 0xff33_0066,
        0xff00_0066, 0xffff_ff33, 0xffcc_ff33, 0xff99_ff33, 0xff66_ff33, 0xff33_ff33, 0xff00_ff33, 0xffff_cc33,
        0xffcc_cc33, 0xff99_cc33, 0xff66_cc33, 0xff33_cc33, 0xff00_cc33, 0xffff_9933, 0xffcc_9933, 0xff99_9933,
        0xff66_9933, 0xff33_9933, 0xff00_9933, 0xffff_6633, 0xffcc_6633, 0xff99_6633, 0xff66_6633, 0xff33_6633,
        0xff00_6633, 0xffff_3333, 0xffcc_3333, 0xff99_3333, 0xff66_3333, 0xff33_3333, 0xff00_3333, 0xffff_0033,
        0xffcc_0033, 0xff99_0033, 0xff66_0033, 0xff33_0033, 0xff00_0033, 0xffff_ff00, 0xffcc_ff00, 0xff99_ff00,
        0xff66_ff00, 0xff33_ff00, 0xff00_ff00, 0xffff_cc00, 0xffcc_cc00, 0xff99_cc00, 0xff66_cc00, 0xff33_cc00,
        0xff00_cc00, 0xffff_9900, 0xffcc_9900, 0xff99_9900, 0xff66_9900, 0xff33_9900, 0xff00_9900, 0xffff_6600,
        0xffcc_6600, 0xff99_6600, 0xff66_6600, 0xff33_6600, 0xff00_6600, 0xffff_3300, 0xffcc_3300, 0xff99_3300,
        0xff66_3300, 0xff33_3300, 0xff00_3300, 0xffff_0000, 0xffcc_0000, 0xff99_0000, 0xff66_0000, 0xff33_0000,
        0xff00_00ee, 0xff00_00dd, 0xff00_00bb, 0xff00_00aa, 0xff00_0088, 0xff00_0077, 0xff00_0055, 0xff00_0044,
        0xff00_0022, 0xff00_0011, 0xff00_ee00, 0xff00_dd00, 0xff00_bb00, 0xff00_aa00, 0xff00_8800, 0xff00_7700,
        0xff00_5500, 0xff00_4400, 0xff00_2200, 0xff00_1100, 0xffee_0000, 0xffdd_0000, 0xffbb_0000, 0xffaa_0000,
        0xff88_0000, 0xff77_0000, 0xff55_0000, 0xff44_0000, 0xff22_0000, 0xff11_0000, 0xffee_eeee, 0xffdd_dddd,
        0xffbb_bbbb, 0xffaa_aaaa, 0xff88_8888, 0xff77_7777, 0xff55_5555, 0xff44_4444, 0xff22_2222, 0xff11_1111,
    ]
}

/// The result of parsing a MagicaVoxel file.
///
/// `chunks` contains each `SIZE`/`XYZI` model chunk, and `scene` is the object
/// graph assembled from the file's `nTRN`, `nGRP`, and `nSHP` nodes when present.
///
/// ```js
/// const loader = new VOXLoader();
/// const result = await loader.loadAsync( 'models/vox/monu10.vox' );
/// scene.add( result.scene );
/// ```
///
/// ```swift
/// let loader = VOXLoader()
/// let result = try await loader.loadAsync("models/vox/monu10.vox") as? VOXResult
/// if let model = result?.scene {
///     scene.add(model)
/// }
/// ```
@MainActor
public final class VOXResult {
    /// The model chunks in file order.
    public let chunks: [VOXChunk]
    /// The scene graph built from the file's node chunks, or `nil` when none exist.
    public var scene: Object3D?

    public init(chunks: [VOXChunk], scene: Object3D? = nil) {
        self.chunks = chunks
        self.scene = scene
    }
}

private struct VOXNode {
    enum Kind {
        case transform(
            childNodeId: Int,
            frames: [(rotation: Matrix4?, translation: Vector3?)],
            attributes: [String: String],
        )
        case group(childIds: [Int], attributes: [String: String])
        case shape(models: [(modelId: Int, attributes: [String: String])], attributes: [String: String])
    }

    let id: Int
    let kind: Kind
}

private struct VOXScanner {
    let bytes: [UInt8]
    var offset: Int

    mutating func readUInt8() throws -> UInt8 {
        guard offset < bytes.count else { throw LoaderError("VOXLoader: Unexpected end of file.") }
        defer { offset += 1 }
        return bytes[offset]
    }

    mutating func readUInt32() throws -> UInt32 {
        guard offset + 4 <= bytes.count else { throw LoaderError("VOXLoader: Unexpected end of file.") }
        defer { offset += 4 }
        return UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    mutating func readInt32() throws -> Int32 {
        Int32(bitPattern: try readUInt32())
    }

    mutating func readString() throws -> String {
        let size = Int(try readUInt32())
        guard size >= 0, offset + size <= bytes.count else {
            throw LoaderError("VOXLoader: Truncated string chunk.")
        }
        let value = String(decoding: bytes[offset..<(offset + size)], as: UTF8.self)
        offset += size
        return value
    }

    mutating func readDictionary() throws -> [String: String] {
        let count = Int(try readUInt32())
        guard count >= 0, count < 10_000 else {
            throw LoaderError("VOXLoader: Invalid dictionary count.")
        }
        var dictionary: [String: String] = [:]
        for _ in 0..<count {
            let key = try readString()
            let value = try readString()
            dictionary[key] = value
        }
        return dictionary
    }
}

/// Loads MagicaVoxel `.vox` models, palettes, and scene graphs.
///
/// The loader parses the VOX header and chunk stream (`SIZE`, `XYZI`, `RGBA`,
/// `nTRN`, `nGRP`, `nSHP`), applies the palette, and builds a scene graph from
/// node chunks. `VOXLoader.buildMesh(_:)` performs greedy meshing into a
/// `Mesh`, and `VOXLoader.buildData3DTexture(_:)` fills a red-channel
/// `Data3DTexture`.
///
/// ```js
/// const loader = new VOXLoader();
/// const result = await loader.loadAsync( 'models/vox/monu10.vox' );
///
/// scene.add( result.scene.children[ 0 ] );
/// ```
///
/// ```swift
/// let loader = VOXLoader()
/// let result = try await loader.loadAsync("models/vox/monu10.vox") as? VOXResult
/// if let model = result?.scene {
///     scene.add(model)
/// }
/// ```
@MainActor
open class VOXLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a VOX file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.vox', ( result ) => console.log( result.chunks ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.vox") { result in
    ///     print(result.chunks.count)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((VOXResult) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { result in callback(result) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a VOX file asynchronously.
    ///
    /// ```js
    /// const result = await loader.loadAsync( 'model.vox' );
    /// ```
    ///
    /// ```swift
    /// let result = try await loader.loadAsync("model.vox") as? VOXResult
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: VOXResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { loaded in
                    result = loaded
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("VOXLoader: No model was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses VOX bytes and returns chunks and an optional scene graph.
    ///
    /// ```js
    /// const result = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let result = try loader.parse(data)
    /// ```
    public func parse(_ data: Data) throws -> VOXResult {
        let bytes = [UInt8](data)
        guard bytes.count >= 8 else {
            throw LoaderError("VOXLoader: Invalid VOX file.")
        }
        var header = VOXScanner(bytes: bytes, offset: 0)
        let magic = try header.readUInt32()
        let version = try header.readUInt32()
        guard magic == 542_658_390 else {
            throw LoaderError("VOXLoader: Invalid VOX file.")
        }
        guard version == 150 || version == 200 else {
            throw LoaderError("VOXLoader: Invalid VOX file. Unsupported version: \(version).")
        }

        var chunks: [VOXChunk] = []
        var nodes: [Int: VOXNode] = [:]
        var palette = VOXChunk.defaultPalette
        var offset = 8

        while offset < bytes.count {
            guard offset + 12 <= bytes.count else {
                throw LoaderError("VOXLoader: Truncated chunk header.")
            }
            let id = String(decoding: bytes[offset..<(offset + 4)], as: UTF8.self)
            offset += 4
            var scanner = VOXScanner(bytes: bytes, offset: offset)
            let chunkSize = Int(try scanner.readUInt32())
            _ = try scanner.readUInt32()
            let contentStart = scanner.offset
            guard chunkSize >= 0, contentStart + chunkSize <= bytes.count else {
                throw LoaderError("VOXLoader: Truncated \(id) chunk.")
            }
            let nextChunk = contentStart + chunkSize

            switch id {
            case "SIZE":
                let x = Int(try scanner.readUInt32())
                let y = Int(try scanner.readUInt32())
                let z = Int(try scanner.readUInt32())
                chunks.append(VOXChunk(palette: palette, size: .init(x: x, y: y, z: z)))
            case "XYZI":
                let numVoxels = Int(try scanner.readUInt32())
                guard numVoxels >= 0, scanner.offset + numVoxels * 4 <= bytes.count else {
                    throw LoaderError("VOXLoader: Truncated XYZI chunk.")
                }
                guard !chunks.isEmpty else {
                    throw LoaderError("VOXLoader: XYZI chunk without a preceding SIZE chunk.")
                }
                chunks[chunks.count - 1].data = Array(bytes[scanner.offset..<(scanner.offset + numVoxels * 4)])
            case "RGBA":
                var newPalette = [UInt32](repeating: 0, count: 257)
                for index in 0..<256 {
                    newPalette[index + 1] = try scanner.readUInt32()
                }
                palette = Array(newPalette.prefix(256))
                if !chunks.isEmpty {
                    chunks[chunks.count - 1].palette = palette
                }
            case "nTRN":
                let nodeId = Int(try scanner.readUInt32())
                let attributes = try scanner.readDictionary()
                let childNodeId = Int(try scanner.readUInt32())
                _ = try scanner.readUInt32()
                _ = try scanner.readInt32()
                let numFrames = Int(try scanner.readUInt32())
                guard numFrames >= 0, numFrames < 10_000 else {
                    throw LoaderError("VOXLoader: Invalid frame count.")
                }
                var frames: [(rotation: Matrix4?, translation: Vector3?)] = []
                for _ in 0..<numFrames {
                    let frameDictionary = try scanner.readDictionary()
                    var rotation: Matrix4?
                    if let rotationText = frameDictionary["_r"], let byte = Int(rotationText) {
                        rotation = decodeRotation(byte)
                    }
                    var translation: Vector3?
                    if let translationText = frameDictionary["_t"] {
                        let parts = translationText.split(whereSeparator: { $0.isWhitespace }).compactMap {
                            CGFloat($0)
                        }
                        if parts.count >= 3 {
                            translation = Vector3(parts[0], parts[1], parts[2])
                        }
                    }
                    frames.append((rotation, translation))
                }
                nodes[nodeId] = VOXNode(
                    id: nodeId,
                    kind: .transform(childNodeId: childNodeId, frames: frames, attributes: attributes),
                )
            case "nGRP":
                let nodeId = Int(try scanner.readUInt32())
                let attributes = try scanner.readDictionary()
                let numChildren = Int(try scanner.readUInt32())
                guard numChildren >= 0, numChildren < 10_000 else {
                    throw LoaderError("VOXLoader: Invalid child count.")
                }
                var childIds: [Int] = []
                for _ in 0..<numChildren {
                    childIds.append(Int(try scanner.readUInt32()))
                }
                nodes[nodeId] = VOXNode(
                    id: nodeId,
                    kind: .group(childIds: childIds, attributes: attributes),
                )
            case "nSHP":
                let nodeId = Int(try scanner.readUInt32())
                let attributes = try scanner.readDictionary()
                let numModels = Int(try scanner.readUInt32())
                guard numModels >= 0, numModels < 10_000 else {
                    throw LoaderError("VOXLoader: Invalid model count.")
                }
                var models: [(modelId: Int, attributes: [String: String])] = []
                for _ in 0..<numModels {
                    let modelId = Int(try scanner.readUInt32())
                    let modelAttributes = try scanner.readDictionary()
                    models.append((modelId, modelAttributes))
                }
                nodes[nodeId] = VOXNode(
                    id: nodeId,
                    kind: .shape(models: models, attributes: attributes),
                )
            default:
                break
            }
            offset = nextChunk
        }

        for index in chunks.indices {
            chunks[index].palette = palette
        }

        var scene: Object3D?
        if !nodes.isEmpty {
            scene = try buildObject(0, nodes: nodes, chunks: chunks)
        }
        return VOXResult(chunks: chunks, scene: scene)
    }

    /// Parses VOX data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
    }

    /// Builds a greedy-meshed `Mesh` from a voxel chunk.
    ///
    /// ```js
    /// const mesh = buildMesh( chunk );
    /// ```
    ///
    /// ```swift
    /// let mesh = VOXLoader.buildMesh(chunk)
    /// ```
    public static func buildMesh(_ chunk: VOXChunk) -> Mesh {
        let sx = max(chunk.size.x, 0)
        let sy = max(chunk.size.y, 0)
        let sz = max(chunk.size.z, 0)
        let volumeCount = sx * sy * sz
        var volume = [UInt8](repeating: 0, count: volumeCount)
        let data = chunk.data
        var index = 0
        while index + 3 < data.count {
            let x = Int(data[index])
            let y = Int(data[index + 1])
            let z = Int(data[index + 2])
            let color = data[index + 3]
            let volumeIndex = x + y * sx + z * sx * sy
            if x >= 0, x < sx, y >= 0, y < sy, z >= 0, z < sz, volumeIndex < volumeCount {
                volume[volumeIndex] = color
            }
            index += 4
        }

        var vertices: [CGFloat] = []
        var indices: [Int] = []
        var colors: [CGFloat] = []
        var hasColors = false
        var faceColor = Color()
        let dims = [sx, sy, sz]

        for d in 0..<3 {
            let u = (d + 1) % 3
            let v = (d + 2) % 3
            let dimsD = dims[d]
            let dimsU = dims[u]
            let dimsV = dims[v]
            guard dimsU > 0, dimsV > 0 else { continue }
            var q = [0, 0, 0]
            q[d] = 1
            var mask = [Int16](repeating: 0, count: dimsU * dimsV)

            for slice in 0...dimsD {
                mask = [Int16](repeating: 0, count: dimsU * dimsV)
                for vv in 0..<dimsV {
                    for uu in 0..<dimsU {
                        var position = [0, 0, 0]
                        position[d] = slice
                        position[u] = uu
                        position[v] = vv
                        let x0 = position[0]
                        let y0 = position[1]
                        let z0 = position[2]
                        let behind: UInt8
                        if slice > 0 {
                            let bx = x0 - q[0]
                            let by = y0 - q[1]
                            let bz = z0 - q[2]
                            let behindIndex = bx + by * sx + bz * sx * sy
                            behind = behindIndex >= 0 && behindIndex < volumeCount ? volume[behindIndex] : 0
                        } else {
                            behind = 0
                        }
                        let infront: UInt8
                        if slice < dimsD {
                            let frontIndex = x0 + y0 * sx + z0 * sx * sy
                            infront = frontIndex >= 0 && frontIndex < volumeCount ? volume[frontIndex] : 0
                        } else {
                            infront = 0
                        }
                        let maskIndex = vv * dimsU + uu
                        if behind > 0 && infront == 0 {
                            mask[maskIndex] = Int16(behind)
                        } else if infront > 0 && behind == 0 {
                            mask[maskIndex] = -Int16(infront)
                        } else {
                            mask[maskIndex] = 0
                        }
                    }
                }

                for vv in 0..<dimsV {
                    var uu = 0
                    while uu < dimsU {
                        let maskIndex = vv * dimsU + uu
                        let cell = mask[maskIndex]
                        if cell == 0 {
                            uu += 1
                            continue
                        }
                        var width = 1
                        while uu + width < dimsU, mask[maskIndex + width] == cell {
                            width += 1
                        }
                        var height = 1
                        var done = false
                        while vv + height < dimsV, !done {
                            for k in 0..<width {
                                if mask[maskIndex + k + height * dimsU] != cell {
                                    done = true
                                    break
                                }
                            }
                            if !done { height += 1 }
                        }

                        var position = [0, 0, 0]
                        position[d] = slice
                        position[u] = uu
                        position[v] = vv
                        var du = [0, 0, 0]
                        var dv = [0, 0, 0]
                        du[u] = width
                        dv[v] = height

                        let colorIndex = Int(abs(Int(cell)))
                        let hex = colorIndex < chunk.palette.count ? chunk.palette[colorIndex] : 0
                        let r = CGFloat(hex & 0xff) / 255
                        let g = CGFloat((hex >> 8) & 0xff) / 255
                        let b = CGFloat((hex >> 16) & 0xff) / 255
                        if r > 0 || g > 0 || b > 0 { hasColors = true }
                        faceColor.setRGB(r, g, b, SRGBColorSpace)

                        func toThree(_ p: [Int]) -> [CGFloat] {
                            [
                                CGFloat(p[0]) - CGFloat(sx) / 2,
                                CGFloat(p[2]) - CGFloat(sz) / 2,
                                -CGFloat(p[1]) + CGFloat(sy) / 2,
                            ]
                        }
                        let v0 = toThree(position)
                        let v1 = toThree([
                            position[0] + du[0], position[1] + du[1], position[2] + du[2],
                        ])
                        let v2 = toThree([
                            position[0] + du[0] + dv[0],
                            position[1] + du[1] + dv[1],
                            position[2] + du[2] + dv[2],
                        ])
                        let v3 = toThree([
                            position[0] + dv[0], position[1] + dv[1], position[2] + dv[2],
                        ])
                        let base = vertices.count / 3
                        if cell > 0 {
                            vertices.append(contentsOf: v0)
                            vertices.append(contentsOf: v1)
                            vertices.append(contentsOf: v2)
                            vertices.append(contentsOf: v3)
                        } else {
                            vertices.append(contentsOf: v0)
                            vertices.append(contentsOf: v3)
                            vertices.append(contentsOf: v2)
                            vertices.append(contentsOf: v1)
                        }
                        indices.append(contentsOf: [base, base + 1, base + 2, base, base + 2, base + 3])
                        for _ in 0..<4 {
                            colors.append(faceColor.r)
                            colors.append(faceColor.g)
                            colors.append(faceColor.b)
                        }

                        for hh in 0..<height {
                            for ww in 0..<width {
                                mask[maskIndex + ww + hh * dimsU] = 0
                            }
                        }
                        uu += width
                    }
                }
            }
        }

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setIndex(indices)
        geometry.computeVertexNormals()
        let material = MeshStandardMaterial()
        if hasColors {
            geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
            material.vertexColors = true
        }
        return Mesh(geometry, material)
    }

    /// Builds a red-channel `Data3DTexture` occupancy volume from a voxel chunk.
    ///
    /// ```js
    /// const texture = buildData3DTexture( chunk );
    /// ```
    ///
    /// ```swift
    /// let texture = VOXLoader.buildData3DTexture(chunk)
    /// ```
    public static func buildData3DTexture(_ chunk: VOXChunk) -> Data3DTexture {
        let sx = max(chunk.size.x, 0)
        let sy = max(chunk.size.y, 0)
        let sz = max(chunk.size.z, 0)
        var array = [UInt8](repeating: 0, count: sx * sy * sz)
        var index = 0
        while index + 3 < chunk.data.count {
            let x = Int(chunk.data[index])
            let y = Int(chunk.data[index + 1])
            let z = Int(chunk.data[index + 2])
            let offset = x + y * sx + z * sx * sy
            if x >= 0, x < sx, y >= 0, y < sy, z >= 0, z < sz, offset < array.count {
                array[offset] = 255
            }
            index += 4
        }
        let texture = Data3DTexture(TypedArray.uint8(array), sx, sy, sz)
        texture.format = RedFormat
        texture.minFilter = NearestFilter
        texture.magFilter = LinearFilter
        texture.unpackAlignment = 1
        texture.needsUpdate = true
        return texture
    }

    private func buildObject(
        _ nodeId: Int,
        nodes: [Int: VOXNode],
        chunks: [VOXChunk],
    ) throws -> Object3D? {
        guard let node = nodes[nodeId] else { return nil }
        switch node.kind {
        case .transform(let childNodeId, let frames, let attributes):
            let child = try buildObject(childNodeId, nodes: nodes, chunks: chunks)
            if case .shape(let models, _)? = nodes[childNodeId]?.kind, models.count == 1 {
                let modelId = models[0].modelId
                guard modelId >= 0, modelId < chunks.count else {
                    throw LoaderError("VOXLoader: Shape references missing model \(modelId).")
                }
                let mesh = Self.buildMesh(chunks[modelId])
                applyTransform(mesh, attributes: attributes, frames: frames)
                return mesh
            }
            guard let child else { return nil }
            let frame = frames.first
            let hasTransform = frame?.rotation != nil || frame?.translation != nil
            if !hasTransform {
                if let name = attributes["_name"] {
                    child.name = name
                }
                return child
            }
            let group = Group()
            applyTransform(group, attributes: attributes, frames: frames)
            group.add(child)
            return group
        case .group(let childIds, _):
            let group = Group()
            for childId in childIds {
                if let child = try buildObject(childId, nodes: nodes, chunks: chunks) {
                    group.add(child)
                }
            }
            return group
        case .shape(let models, _):
            if models.count == 1 {
                let modelId = models[0].modelId
                guard modelId >= 0, modelId < chunks.count else {
                    throw LoaderError("VOXLoader: Shape references missing model \(modelId).")
                }
                return Self.buildMesh(chunks[modelId])
            }
            let group = Group()
            for model in models {
                guard model.modelId >= 0, model.modelId < chunks.count else {
                    throw LoaderError("VOXLoader: Shape references missing model \(model.modelId).")
                }
                group.add(Self.buildMesh(chunks[model.modelId]))
            }
            return group
        }
    }

    private func applyTransform(
        _ object: Object3D,
        attributes: [String: String],
        frames: [(rotation: Matrix4?, translation: Vector3?)],
    ) {
        if let name = attributes["_name"] {
            object.name = name
        }
        guard let frame = frames.first else { return }
        if let rotation = frame.rotation {
            object.applyMatrix4(rotation)
        }
        if let translation = frame.translation {
            object.position.set(translation.x, translation.z, -translation.y)
        }
    }

    private func decodeRotation(_ byte: Int) -> Matrix4 {
        let index1 = byte & 0x3
        let index2 = (byte >> 2) & 0x3
        let sign1: CGFloat = (byte >> 4) & 0x1 != 0 ? -1 : 1
        let sign2: CGFloat = (byte >> 5) & 0x1 != 0 ? -1 : 1
        let sign3: CGFloat = (byte >> 6) & 0x1 != 0 ? -1 : 1
        let index3 = 3 - index1 - index2
        var r = [
            [CGFloat](repeating: 0, count: 3), [CGFloat](repeating: 0, count: 3), [CGFloat](repeating: 0, count: 3),
        ]
        r[0][index1] = sign1
        r[1][index2] = sign2
        r[2][index3] = sign3
        var matrix = Matrix4()
        matrix.set(
            r[0][0],
            r[0][2],
            -r[0][1],
            0,
            r[2][0],
            r[2][2],
            -r[2][1],
            0,
            -r[1][0],
            -r[1][2],
            r[1][1],
            0,
            0,
            0,
            0,
            1,
        )
        return matrix
    }

    private func startLoad(
        _ url: String,
        onLoad: ((VOXResult) -> Void)?,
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
                    let error = LoaderError("VOXLoader: Expected binary VOX data for \"\(url)\".")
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
