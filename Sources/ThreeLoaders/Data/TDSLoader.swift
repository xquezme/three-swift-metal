import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private enum TDSChunkID {
    static let main3DS: UInt16 = 0x4D4D
    static let mlidMagic: UInt16 = 0x3DAA
    static let cmagic: UInt16 = 0xC23D
    static let version: UInt16 = 0x0002
    static let colorF: UInt16 = 0x0010
    static let color24: UInt16 = 0x0011
    static let linearColor24: UInt16 = 0x0012
    static let linearColorF: UInt16 = 0x0013
    static let intPercentage: UInt16 = 0x0030
    static let floatPercentage: UInt16 = 0x0031
    static let meshData: UInt16 = 0x3D3D
    static let meshVersion: UInt16 = 0x3D3E
    static let masterScale: UInt16 = 0x0100
    static let materialEntry: UInt16 = 0xAFFF
    static let materialName: UInt16 = 0xA000
    static let materialAmbient: UInt16 = 0xA010
    static let materialDiffuse: UInt16 = 0xA020
    static let materialSpecular: UInt16 = 0xA030
    static let materialShininess: UInt16 = 0xA040
    static let materialTransparency: UInt16 = 0xA050
    static let materialTwoSided: UInt16 = 0xA081
    static let materialAdditive: UInt16 = 0xA083
    static let materialWire: UInt16 = 0xA085
    static let materialWireSize: UInt16 = 0xA087
    static let materialTextureMap: UInt16 = 0xA200
    static let materialSpecularMap: UInt16 = 0xA204
    static let materialOpacityMap: UInt16 = 0xA210
    static let materialBumpMap: UInt16 = 0xA230
    static let materialMapName: UInt16 = 0xA300
    static let materialMapVScale: UInt16 = 0xA356
    static let materialMapUScale: UInt16 = 0xA354
    static let materialMapVOffset: UInt16 = 0xA35A
    static let materialMapUOffset: UInt16 = 0xA358
    static let namedObject: UInt16 = 0x4000
    static let triangleObject: UInt16 = 0x4100
    static let pointArray: UInt16 = 0x4110
    static let faceArray: UInt16 = 0x4120
    static let meshMaterialGroup: UInt16 = 0x4130
    static let textureVertices: UInt16 = 0x4140
    static let meshMatrix: UInt16 = 0x4160
}

private struct TDSChunk {
    let id: UInt16
    let offset: Int
    let dataStart: Int
    let dataEnd: Int
}

private struct TDSReader {
    let bytes: [UInt8]

    func readChunk(at offset: Int, limit: Int) throws -> TDSChunk? {
        if offset == limit {
            return nil
        }
        guard offset >= 0, limit - offset >= 6, limit <= bytes.count else {
            throw LoaderError("TDSLoader: Truncated 3DS chunk header.")
        }
        let id = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
        let size =
            UInt32(bytes[offset + 2])
            | (UInt32(bytes[offset + 3]) << 8)
            | (UInt32(bytes[offset + 4]) << 16)
            | (UInt32(bytes[offset + 5]) << 24)
        let length = Int(size)
        guard length >= 6, length <= limit - offset else {
            throw LoaderError("TDSLoader: Invalid 3DS chunk size.")
        }
        return TDSChunk(id: id, offset: offset, dataStart: offset + 6, dataEnd: offset + length)
    }

    func subchunks(of chunk: TDSChunk, from start: Int? = nil) throws -> [TDSChunk] {
        var result: [TDSChunk] = []
        var position = start ?? chunk.dataStart
        while position < chunk.dataEnd {
            guard let sub = try readChunk(at: position, limit: chunk.dataEnd) else { break }
            result.append(sub)
            position = sub.dataEnd
        }
        guard position == chunk.dataEnd else {
            throw LoaderError("TDSLoader: Misaligned 3DS chunk.")
        }
        return result
    }

    func uint16(_ offset: Int) -> UInt16 {
        UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
    }

    func float(_ offset: Int) -> CGFloat {
        let raw =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        return CGFloat(floatBits: raw)
    }

    func string(from offset: Int, limit: Int) throws -> (value: String, next: Int) {
        var end = offset
        while end < limit, bytes[end] != 0 {
            end += 1
        }
        guard end < limit else {
            throw LoaderError("TDSLoader: Unterminated 3DS string.")
        }
        let value = String(decoding: bytes[offset..<end], as: UTF8.self)
        return (value, end + 1)
    }
}

/// Loads 3DS models, materials, textures, and mesh transforms.
///
/// The loader reads the 3DS binary chunk structure (including named objects,
/// triangle meshes, face material groups, local matrices, material entries,
/// and texture map chunks). Vertex normals are generated when the file does not
/// provide them.
///
/// ```js
/// const loader = new TDSLoader();
/// loader.setResourcePath( 'models/3ds/portalgun/textures/' );
/// const object = await loader.loadAsync( 'models/3ds/portalgun/portalgun.3ds' );
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = TDSLoader()
/// loader.setResourcePath("models/3ds/portalgun/textures/")
/// let object = try await loader.loadAsync("models/3ds/portalgun/portalgun.3ds")
/// scene.add(object)
/// ```
@MainActor
open class TDSLoader: Loader {
    /// Whether debug parsing messages should be emitted.
    public var debug: Bool = false

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a 3DS file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.3ds', ( group ) => scene.add( group ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.3ds") { group in
    ///     scene.add(group)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((Group) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { group in callback(group) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a 3DS file asynchronously through the untyped loader interface.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadGroupAsync(url, onProgress: onProgress)
    }

    /// Loads a 3DS file asynchronously.
    ///
    /// ```js
    /// const group = await loader.loadAsync( 'model.3ds' );
    /// ```
    ///
    /// ```swift
    /// let group = try await loader.loadAsync("model.3ds")
    /// ```
    public func loadAsync(_ url: String) async throws -> Group {
        try await loadGroupAsync(url, onProgress: nil)
    }

    /// Loads a 3DS file asynchronously while reporting progress.
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> Group {
        try await loadGroupAsync(url, onProgress: onProgress)
    }

    /// Parses 3DS bytes and returns the resulting group.
    ///
    /// ```js
    /// const group = loader.parse( arrayBuffer, 'models/3ds/' );
    /// ```
    ///
    /// ```swift
    /// let group = try loader.parse(data, "models/3ds/")
    /// ```
    public func parse(_ data: Data, _ path: String = "") throws -> Group {
        let bytes = [UInt8](data)
        let reader = TDSReader(bytes: bytes)
        guard let main = try reader.readChunk(at: 0, limit: bytes.count) else {
            throw LoaderError("TDSLoader: Empty 3DS data.")
        }
        guard
            main.id == TDSChunkID.main3DS
                || main.id == TDSChunkID.mlidMagic
                || main.id == TDSChunkID.cmagic
        else {
            throw LoaderError("TDSLoader: Invalid 3DS file header.")
        }

        let group = Group()
        var materials: [String: MeshPhongMaterial] = [:]
        var meshes: [Mesh] = []
        let basePath = resourcePath.isEmpty ? path : resourcePath

        for subchunk in try reader.subchunks(of: main) where subchunk.id == TDSChunkID.meshData {
            try parseMeshData(
                subchunk,
                reader: reader,
                basePath: basePath,
                group: group,
                materials: &materials,
                meshes: &meshes,
            )
        }

        for mesh in meshes {
            group.add(mesh)
        }
        return group
    }

    /// Parses 3DS data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data, "")
    }

    private func loadGroupAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> Group {
        var result: Group?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { group in
                    result = group
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("TDSLoader: No group was loaded for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Group) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let filePath = path.isEmpty ? LoaderUtils.extractUrlBase(url) : path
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
                    let error = LoaderError("TDSLoader: Expected binary 3DS data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data, filePath))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }

    private func parseMeshData(
        _ chunk: TDSChunk,
        reader: TDSReader,
        basePath: String,
        group: Group,
        materials: inout [String: MeshPhongMaterial],
        meshes: inout [Mesh],
    ) throws {
        for subchunk in try reader.subchunks(of: chunk) {
            switch subchunk.id {
            case TDSChunkID.masterScale:
                guard subchunk.dataEnd - subchunk.dataStart >= 4 else {
                    throw LoaderError("TDSLoader: Truncated master scale chunk.")
                }
                let scale = reader.float(subchunk.dataStart)
                group.scale.set(scale, scale, scale)
            case TDSChunkID.namedObject:
                let parsed = try reader.string(from: subchunk.dataStart, limit: subchunk.dataEnd)
                let objectName = parsed.value
                for objectChunk in try reader.subchunks(of: subchunk, from: parsed.next) {
                    if objectChunk.id == TDSChunkID.triangleObject {
                        let mesh = try parseMesh(objectChunk, reader: reader, materials: materials)
                        mesh.name = objectName
                        meshes.append(mesh)
                    }
                }
            case TDSChunkID.materialEntry:
                let material = try parseMaterial(subchunk, reader: reader, basePath: basePath)
                materials[material.name] = material
            default:
                break
            }
        }
    }

    private func parseMaterial(
        _ chunk: TDSChunk,
        reader: TDSReader,
        basePath: String,
    ) throws -> MeshPhongMaterial {
        let material = MeshPhongMaterial()
        for subchunk in try reader.subchunks(of: chunk) {
            switch subchunk.id {
            case TDSChunkID.materialName:
                material.name = try reader.string(from: subchunk.dataStart, limit: subchunk.dataEnd).value
            case TDSChunkID.materialWire:
                material.wireframe = true
            case TDSChunkID.materialWireSize:
                guard subchunk.dataStart < subchunk.dataEnd else {
                    throw LoaderError("TDSLoader: Truncated wireframe size chunk.")
                }
                material.wireframeLinewidth = CGFloat(reader.bytes[subchunk.dataStart])
            case TDSChunkID.materialTwoSided:
                material.side = DoubleSide
            case TDSChunkID.materialAdditive:
                material.blending = AdditiveBlending
            case TDSChunkID.materialDiffuse:
                material.color = try readColor(subchunk, reader: reader)
            case TDSChunkID.materialSpecular:
                material.specular = try readColor(subchunk, reader: reader)
            case TDSChunkID.materialAmbient:
                material.color = try readColor(subchunk, reader: reader)
            case TDSChunkID.materialShininess:
                let shininess = try readPercentage(subchunk, reader: reader)
                material.shininess = shininess * 100
            case TDSChunkID.materialTransparency:
                let transparency = try readPercentage(subchunk, reader: reader)
                material.opacity = 1 - transparency
                material.transparent = material.opacity < 1
            case TDSChunkID.materialTextureMap:
                material.map = try readMap(subchunk, reader: reader, basePath: basePath)
            case TDSChunkID.materialBumpMap:
                material.bumpMap = try readMap(subchunk, reader: reader, basePath: basePath)
            case TDSChunkID.materialOpacityMap:
                material.alphaMap = try readMap(subchunk, reader: reader, basePath: basePath)
            case TDSChunkID.materialSpecularMap:
                material.specularMap = try readMap(subchunk, reader: reader, basePath: basePath)
            default:
                break
            }
        }
        return material
    }

    private func readMap(
        _ chunk: TDSChunk,
        reader: TDSReader,
        basePath: String,
    ) throws -> Texture {
        var texture: Texture?
        var mapName: String?
        var pendingOffset = Vector2(0, 0)
        var pendingRepeat = Vector2(1, 1)
        for subchunk in try reader.subchunks(of: chunk) {
            switch subchunk.id {
            case TDSChunkID.materialMapName:
                mapName = try reader.string(from: subchunk.dataStart, limit: subchunk.dataEnd).value
            case TDSChunkID.materialMapUOffset:
                guard subchunk.dataEnd - subchunk.dataStart >= 4 else { continue }
                pendingOffset.x = reader.float(subchunk.dataStart)
            case TDSChunkID.materialMapVOffset:
                guard subchunk.dataEnd - subchunk.dataStart >= 4 else { continue }
                pendingOffset.y = reader.float(subchunk.dataStart)
            case TDSChunkID.materialMapUScale:
                guard subchunk.dataEnd - subchunk.dataStart >= 4 else { continue }
                pendingRepeat.x = reader.float(subchunk.dataStart)
            case TDSChunkID.materialMapVScale:
                guard subchunk.dataEnd - subchunk.dataStart >= 4 else { continue }
                pendingRepeat.y = reader.float(subchunk.dataStart)
            default:
                break
            }
        }
        if let mapName {
            let loader = TextureLoader(manager)
            loader.setPriority(priority)
            loader.setCache(cache)
            loader.setPath(basePath)
            loader.setCrossOrigin(crossOrigin)
            loader.setRequestHeader(requestHeader)
            loader.setWithCredentials(withCredentials)
            let loaded = loader.load(mapName)
            loaded.name = mapName
            loaded.userData["fileName"] = mapName
            texture = loaded
        }
        guard let texture else {
            throw LoaderError("TDSLoader: Texture map chunk is missing a file name.")
        }
        texture.offset = pendingOffset
        texture.`repeat` = pendingRepeat
        return texture
    }

    private func parseMesh(
        _ chunk: TDSChunk,
        reader: TDSReader,
        materials: [String: MeshPhongMaterial],
    ) throws -> Mesh {
        let geometry = BufferGeometry()
        let defaultMaterial = MeshPhongMaterial()
        let mesh = Mesh(geometry, defaultMaterial)
        mesh.name = "mesh"

        for subchunk in try reader.subchunks(of: chunk) {
            switch subchunk.id {
            case TDSChunkID.pointArray:
                guard subchunk.dataEnd - subchunk.dataStart >= 2 else {
                    throw LoaderError("TDSLoader: Truncated vertex chunk.")
                }
                let count = Int(reader.uint16(subchunk.dataStart))
                guard subchunk.dataStart + 2 + count * 12 <= subchunk.dataEnd else {
                    throw LoaderError("TDSLoader: Vertex data exceeds its chunk.")
                }
                var vertices: [CGFloat] = []
                vertices.reserveCapacity(count * 3)
                var offset = subchunk.dataStart + 2
                for _ in 0..<count {
                    vertices.append(reader.float(offset))
                    vertices.append(reader.float(offset + 4))
                    vertices.append(reader.float(offset + 8))
                    offset += 12
                }
                geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
            case TDSChunkID.textureVertices:
                guard subchunk.dataEnd - subchunk.dataStart >= 2 else {
                    throw LoaderError("TDSLoader: Truncated UV chunk.")
                }
                let count = Int(reader.uint16(subchunk.dataStart))
                guard subchunk.dataStart + 2 + count * 8 <= subchunk.dataEnd else {
                    throw LoaderError("TDSLoader: UV data exceeds its chunk.")
                }
                var uvs: [CGFloat] = []
                uvs.reserveCapacity(count * 2)
                var offset = subchunk.dataStart + 2
                for _ in 0..<count {
                    uvs.append(reader.float(offset))
                    uvs.append(reader.float(offset + 4))
                    offset += 8
                }
                geometry.setAttribute("uv", BufferAttribute(TypedArray(uvs, kind: .float32), 2))
            case TDSChunkID.faceArray:
                try parseFaceArray(
                    subchunk,
                    reader: reader,
                    mesh: mesh,
                    geometry: geometry,
                    materials: materials,
                    defaultMaterial: defaultMaterial,
                )
            case TDSChunkID.meshMatrix:
                guard subchunk.dataEnd - subchunk.dataStart >= 48 else {
                    throw LoaderError("TDSLoader: Truncated mesh matrix chunk.")
                }
                var values: [CGFloat] = []
                values.reserveCapacity(12)
                for index in 0..<12 {
                    values.append(reader.float(subchunk.dataStart + index * 4))
                }
                var matrix = Matrix4()
                var elements = matrix.elements
                elements[0] = values[0]
                elements[1] = values[6]
                elements[2] = values[3]
                elements[3] = values[9]
                elements[4] = values[2]
                elements[5] = values[8]
                elements[6] = values[5]
                elements[7] = values[11]
                elements[8] = values[1]
                elements[9] = values[7]
                elements[10] = values[4]
                elements[11] = values[10]
                elements[12] = 0
                elements[13] = 0
                elements[14] = 0
                elements[15] = 1
                matrix.elements = elements
                matrix.transpose()
                var inverse = matrix
                inverse.invert()
                geometry.applyMatrix4(inverse)
                var position = Vector3()
                var quaternion = Quaternion()
                var scale = Vector3(1, 1, 1)
                matrix.decompose(&position, &quaternion, &scale)
                mesh.position = position
                mesh.quaternion = quaternion
                mesh.scale = scale
            default:
                break
            }
        }

        geometry.computeVertexNormals()
        return mesh
    }

    private func parseFaceArray(
        _ chunk: TDSChunk,
        reader: TDSReader,
        mesh: Mesh,
        geometry: BufferGeometry,
        materials: [String: MeshPhongMaterial],
        defaultMaterial: MeshPhongMaterial,
    ) throws {
        guard chunk.dataEnd - chunk.dataStart >= 2 else {
            throw LoaderError("TDSLoader: Truncated face chunk.")
        }
        let faceCount = Int(reader.uint16(chunk.dataStart))
        let facesStart = chunk.dataStart + 2
        guard facesStart + faceCount * 8 <= chunk.dataEnd else {
            throw LoaderError("TDSLoader: Face data exceeds its chunk.")
        }
        var indices: [Int] = []
        indices.reserveCapacity(faceCount * 3)
        var offset = facesStart
        for _ in 0..<faceCount {
            indices.append(Int(reader.uint16(offset)))
            indices.append(Int(reader.uint16(offset + 2)))
            indices.append(Int(reader.uint16(offset + 4)))
            offset += 8
        }
        geometry.setIndex(indices)

        let remaining = offset
        var materialGroupNames: [String] = []
        var materialGroupCounts: [Int] = []
        if remaining < chunk.dataEnd {
            for subchunk in try reader.subchunks(of: chunk, from: remaining)
            where subchunk.id == TDSChunkID.meshMaterialGroup {
                let parsed = try reader.string(from: subchunk.dataStart, limit: subchunk.dataEnd)
                guard subchunk.dataEnd - parsed.next >= 2 else {
                    throw LoaderError("TDSLoader: Truncated material group chunk.")
                }
                let count = Int(reader.uint16(parsed.next))
                guard parsed.next + 2 + count * 2 <= subchunk.dataEnd else {
                    throw LoaderError("TDSLoader: Material group indices exceed their chunk.")
                }
                materialGroupNames.append(parsed.value)
                materialGroupCounts.append(count)
            }
        }

        guard !materialGroupNames.isEmpty else {
            mesh.material = defaultMaterial
            return
        }

        var groupMaterials: [Material] = []
        var start = 0
        for (index, name) in materialGroupNames.enumerated() {
            let count = materialGroupCounts[index] * 3
            geometry.addGroup(start, count, index)
            start += count
            if let material = materials[name] {
                groupMaterials.append(material)
            } else {
                groupMaterials.append(defaultMaterial)
            }
        }
        if groupMaterials.count == 1 {
            mesh.material = groupMaterials[0]
        } else {
            mesh.material = groupMaterials[0]
            mesh.materialArray = groupMaterials
        }
    }

    private func readColor(_ chunk: TDSChunk, reader: TDSReader) throws -> Color {
        guard let subchunk = try reader.readChunk(at: chunk.dataStart, limit: chunk.dataEnd) else {
            throw LoaderError("TDSLoader: Color chunk is empty.")
        }
        var color = Color()
        if subchunk.id == TDSChunkID.color24 || subchunk.id == TDSChunkID.linearColor24 {
            guard subchunk.dataEnd - subchunk.dataStart >= 3 else {
                throw LoaderError("TDSLoader: Truncated 24-bit color chunk.")
            }
            color.setRGB(
                CGFloat(reader.bytes[subchunk.dataStart]) / 255,
                CGFloat(reader.bytes[subchunk.dataStart + 1]) / 255,
                CGFloat(reader.bytes[subchunk.dataStart + 2]) / 255,
            )
        } else if subchunk.id == TDSChunkID.colorF || subchunk.id == TDSChunkID.linearColorF {
            guard subchunk.dataEnd - subchunk.dataStart >= 12 else {
                throw LoaderError("TDSLoader: Truncated float color chunk.")
            }
            color.setRGB(
                reader.float(subchunk.dataStart),
                reader.float(subchunk.dataStart + 4),
                reader.float(subchunk.dataStart + 8),
            )
        }
        return color
    }

    private func readPercentage(_ chunk: TDSChunk, reader: TDSReader) throws -> CGFloat {
        guard let subchunk = try reader.readChunk(at: chunk.dataStart, limit: chunk.dataEnd) else {
            throw LoaderError("TDSLoader: Percentage chunk is empty.")
        }
        switch subchunk.id {
        case TDSChunkID.intPercentage:
            guard subchunk.dataEnd - subchunk.dataStart >= 2 else {
                throw LoaderError("TDSLoader: Truncated percentage chunk.")
            }
            let raw = Int16(bitPattern: reader.uint16(subchunk.dataStart))
            return CGFloat(raw) / 100
        case TDSChunkID.floatPercentage:
            guard subchunk.dataEnd - subchunk.dataStart >= 4 else {
                throw LoaderError("TDSLoader: Truncated percentage chunk.")
            }
            return reader.float(subchunk.dataStart)
        default:
            return 0
        }
    }
}
