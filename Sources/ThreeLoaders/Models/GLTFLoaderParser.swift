import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// The parser used by `GLTFLoader` to convert glTF JSON and binary data into
/// ThreeSwift objects.
///
/// The parser is exposed on the `GLTF` result and carries the decoded JSON
/// document in `json`.
///
/// ```js
/// const gltf = await loader.loadAsync( 'models/scene.gltf' );
/// console.log( gltf.parser.json.asset.version );
/// ```
///
/// ```swift
/// let gltf = try await loader.loadAsync("models/scene.gltf")
/// print(gltf.parser.json["asset"] ?? "")
/// ```
/// A glTF loader extension plugin.
@MainActor
public protocol GLTFLoaderExtension: AnyObject {
    /// The extension name.
    var name: String { get }
    /// Loads a mesh implemented by the extension, or returns `nil` to use the default loader.
    func loadMesh(_ meshIndex: Int) throws -> Object3D?
}

@MainActor
public final class GLTFParser {
    /// The raw glTF JSON document.
    public let json: [String: Any]

    static let baseSupportedExtensions: Set<String> = [
        "KHR_materials_unlit",
        "KHR_materials_emissive_strength",
        "KHR_texture_transform",
        "KHR_lights_punctual",
        "KHR_mesh_quantization",
    ]

    static let supportedExtensions: Set<String> = baseSupportedExtensions

    let dracoLoader: DRACOLoader?
    let ktx2Loader: KTX2Loader?
    let meshoptDecoder: MeshoptDecoder?

    let path: String
    let binaryChunk: Data?
    let manager: LoadingManager
    let crossOrigin: String
    let requestHeader: [String: String]
    let withCredentials: Bool
    let priority: String
    let cacheMode: String
    /// The file loader used for external resources.
    public let fileLoader: FileLoader
    /// The texture loader used for external images.
    public let textureLoader: TextureLoader

    var extensionsUsed: [String] = []
    var extensionsRequired: [String] = []

    var buffers: [[UInt8]] = []
    var imageResults: [Result<ImageSource, GLTFError>] = []
    var imageData: [Data?] = []
    var bufferViewCache: [Int: GLTFBufferView] = [:]
    var accessorCache: [Int: GLTFAccessor] = [:]

    var geometryCache: [String: BufferGeometry] = [:]
    var textureCache: [String: Texture] = [:]
    var materialCache: [Int: Material] = [:]
    var defaultMaterialValue: Material?
    var finalMaterialCache: [String: Material] = [:]
    var nodeCache: [Int: Object3D] = [:]
    var expandedNodes: Set<Int> = []
    var skinCache: [Int: Skeleton] = [:]
    var cameraCache: [Int: Camera] = [:]
    var cameraRefCounts: [Int: Int] = [:]
    var cameraUseCounts: [Int: Int] = [:]
    var lightCache: [Int: Light] = [:]
    var lightRefCounts: [Int: Int] = [:]
    var lightUseCounts: [Int: Int] = [:]
    var nodeNamesUsed: [String: Int] = [:]
    var loaderExtensions: [any GLTFLoaderExtension] = []
    var boneNodeIndices: Set<Int> = []
    var skinnedMeshIndices: Set<Int> = []

    init(
        json: [String: Any],
        path: String,
        binaryChunk: Data?,
        manager: LoadingManager,
        crossOrigin: String,
        requestHeader: [String: String],
        withCredentials: Bool,
        priority: String,
        cache: String,
        dracoLoader: DRACOLoader? = nil,
        ktx2Loader: KTX2Loader? = nil,
        meshoptDecoder: MeshoptDecoder? = nil,
    ) {
        self.json = json
        self.path = path
        self.binaryChunk = binaryChunk
        self.manager = manager
        self.crossOrigin = crossOrigin
        self.requestHeader = requestHeader
        self.withCredentials = withCredentials
        self.priority = priority
        self.cacheMode = cache
        self.dracoLoader = dracoLoader
        self.ktx2Loader = ktx2Loader
        self.meshoptDecoder = meshoptDecoder

        let loader = FileLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setResponseType("arraybuffer")
        loader.setRequestHeader(requestHeader)
        loader.setWithCredentials(withCredentials || crossOrigin == "use-credentials")
        self.fileLoader = loader
        let textureLoader = TextureLoader(manager)
        textureLoader.setWithCredentials(withCredentials)
        self.textureLoader = textureLoader
    }

    func parse() async throws -> GLTF {
        try validateAsset()
        try validateExtensions()
        prepareNodeMetadata()

        buffers = try await loadBuffers()
        imageResults = await loadImages()

        let sceneDefs = json["scenes"] as? [[String: Any]] ?? []
        var scenes: [Group] = []
        scenes.reserveCapacity(sceneDefs.count)
        for sceneDef in sceneDefs {
            scenes.append(try loadScene(sceneDef))
        }

        let animations = try loadAnimations()
        let cameras = try loadAllCameras()

        for scene in scenes {
            scene.updateMatrixWorld()
        }

        var rootUserData: [String: Any] = [:]
        assignExtras(to: &rootUserData, from: json)
        addUnknownExtensions(to: &rootUserData, from: json)

        let selectedScene: Group
        if let sceneIndex = JSONSupport.int(json["scene"]) {
            if scenes.isEmpty {
                selectedScene = Group()
            } else if sceneIndex >= 0, sceneIndex < scenes.count {
                selectedScene = scenes[sceneIndex]
            } else {
                throw GLTFError.invalidData("Default scene index \(sceneIndex) is out of range.")
            }
        } else {
            selectedScene = scenes.first ?? Group()
        }

        let asset = json["asset"] as? [String: Any] ?? [:]
        return GLTF(
            scene: selectedScene,
            scenes: scenes,
            cameras: cameras,
            animations: animations,
            asset: asset,
            parser: self,
            userData: rootUserData,
        )
    }

    private func validateAsset() throws {
        guard let asset = json["asset"] as? [String: Any],
            let version = JSONSupport.string(asset["version"])
        else {
            throw GLTFError.unsupportedVersion("Unsupported asset. glTF versions >= 2.0 are supported.")
        }
        let major = version.split(separator: ".").first.flatMap { Int($0) } ?? 0
        guard major >= 2 else {
            throw GLTFError.unsupportedVersion(
                "Unsupported asset version \"\(version)\". glTF versions >= 2.0 are supported."
            )
        }
    }

    func isSupportedExtension(_ name: String) -> Bool {
        if Self.baseSupportedExtensions.contains(name) {
            return true
        }
        if loaderExtensions.contains(where: { $0.name == name }) {
            return true
        }
        switch name {
        case "KHR_draco_mesh_compression":
            return dracoLoader != nil
        case "EXT_meshopt_compression", "KHR_meshopt_compression":
            return meshoptDecoder != nil
        case "KHR_texture_basisu":
            return ktx2Loader != nil
        default:
            return false
        }
    }

    private func validateExtensions() throws {
        extensionsUsed = stringArray(json["extensionsUsed"])
        extensionsRequired = stringArray(json["extensionsRequired"])
        for name in extensionsRequired where !isSupportedExtension(name) {
            throw GLTFError.unsupportedExtension(name)
        }
    }

    private func stringArray(_ value: Any?) -> [String] {
        guard let array = value as? [Any] else {
            return value as? [String] ?? []
        }
        return array.compactMap { $0 as? String }
    }

    private func loadBuffers() async throws -> [[UInt8]] {
        let defs = json["buffers"] as? [[String: Any]] ?? []
        var result: [[UInt8]] = []
        result.reserveCapacity(defs.count)

        for (index, def) in defs.enumerated() {
            if let type = JSONSupport.string(def["type"]), type != "arraybuffer" {
                throw GLTFError.invalidData("Buffer \(index) type \"\(type)\" is not supported.")
            }

            let uri = JSONSupport.string(def["uri"])
            let data: Data

            if let uri {
                if uri.hasPrefix("data:") {
                    data = try GLTFContainer.decodeDataURI(uri, context: "Buffer \(index)")
                } else {
                    let resolved = LoaderUtils.resolveURL(uri, path)
                    data = try await loadExternalData(resolved, description: "buffer \"\(uri)\"")
                }
            } else if index == 0, let binaryChunk {
                data = binaryChunk
            } else {
                throw GLTFError.missingResource(
                    "Buffer \(index) is missing a uri and no GLB binary chunk is available."
                )
            }

            if let declaredLength = JSONSupport.int(def["byteLength"]) {
                guard declaredLength >= 0 else {
                    throw GLTFError.invalidData("Buffer \(index) has a negative byteLength.")
                }
                guard data.count >= declaredLength else {
                    throw GLTFError.invalidData(
                        "Buffer \(index) byteLength \(declaredLength) exceeds the available \(data.count) bytes."
                    )
                }
                result.append(Array(data.prefix(declaredLength)))
            } else {
                result.append([UInt8](data))
            }
        }
        return result
    }

    private func loadExternalData(_ resolved: String, description: String) async throws -> Data {
        do {
            let value = try await fileLoader.loadAsync(resolved)
            guard let data = value as? Data else {
                throw GLTFError.missingResource("\(description) did not produce binary data.")
            }
            return data
        } catch let error as GLTFError {
            throw error
        } catch {
            throw GLTFError.missingResource("Failed to load \(description): \(error.localizedDescription)")
        }
    }

    private func loadImages() async -> [Result<ImageSource, GLTFError>] {
        let defs = json["images"] as? [[String: Any]] ?? []
        var results: [Result<ImageSource, GLTFError>] = []
        results.reserveCapacity(defs.count)
        imageData = []

        for (index, def) in defs.enumerated() {
            var rawData: Data?
            do {
                let data: Data
                if let bufferViewIndex = JSONSupport.int(def["bufferView"]) {
                    let view = try bufferView(bufferViewIndex)
                    data = Data(view.bytes)
                } else if let uri = JSONSupport.string(def["uri"]) {
                    if uri.hasPrefix("data:") {
                        data = try GLTFContainer.decodeDataURI(uri, context: "Image \(index)")
                    } else {
                        let resolved = LoaderUtils.resolveURL(uri, path)
                        data = try await loadExternalData(resolved, description: "image \"\(uri)\"")
                    }
                } else {
                    throw GLTFError.invalidData("Image \(index) is missing uri and bufferView.")
                }
                rawData = data
                results.append(.success(try GLTFContainer.decodeImage(data, index: index)))
            } catch let error as GLTFError {
                results.append(.failure(error))
            } catch {
                results.append(.failure(.imageDecodingFailed("Image \(index): \(error.localizedDescription)")))
            }
            imageData.append(rawData)
        }
        return results
    }

    func bufferView(_ index: Int) throws -> GLTFBufferView {
        if let cached = bufferViewCache[index] {
            return cached
        }
        let defs = json["bufferViews"] as? [[String: Any]] ?? []
        guard index >= 0, index < defs.count else {
            throw GLTFError.invalidData("BufferView \(index) is out of range.")
        }
        let def = defs[index]
        if let extensions = def["extensions"] as? [String: Any] {
            for name in ["EXT_meshopt_compression", "KHR_meshopt_compression"] where extensions[name] != nil {
                guard let meshoptDecoder else {
                    throw GLTFError.unsupportedExtension(name)
                }
                guard let extensionDef = extensions[name] as? [String: Any] else {
                    throw GLTFError.invalidData("BufferView \(index) has an invalid \(name) definition.")
                }
                let decoded = try decodeMeshoptBufferView(
                    index: index,
                    extensionDef: extensionDef,
                    decoder: meshoptDecoder,
                )
                let view = GLTFBufferView(
                    bytes: decoded,
                    byteStride: JSONSupport.int(def["byteStride"]),
                )
                bufferViewCache[index] = view
                return view
            }
        }
        guard let bufferIndex = JSONSupport.int(def["buffer"]),
            bufferIndex >= 0,
            bufferIndex < buffers.count
        else {
            throw GLTFError.invalidData("BufferView \(index) references a missing buffer.")
        }
        guard let byteLength = JSONSupport.int(def["byteLength"]), byteLength >= 0 else {
            throw GLTFError.invalidData("BufferView \(index) is missing a valid byteLength.")
        }
        let byteOffset = JSONSupport.int(def["byteOffset"]) ?? 0
        guard byteOffset >= 0, byteOffset + byteLength <= buffers[bufferIndex].count else {
            throw GLTFError.invalidData("BufferView \(index) exceeds the bounds of buffer \(bufferIndex).")
        }
        let byteStride = JSONSupport.int(def["byteStride"])
        if let byteStride, byteStride <= 0 {
            throw GLTFError.invalidData("BufferView \(index) has an invalid byteStride.")
        }
        let bytes = Array(buffers[bufferIndex][byteOffset..<(byteOffset + byteLength)])
        let view = GLTFBufferView(bytes: bytes, byteStride: byteStride)
        bufferViewCache[index] = view
        return view
    }

    private func decodeMeshoptBufferView(
        index: Int,
        extensionDef: [String: Any],
        decoder: MeshoptDecoder,
    ) throws -> [UInt8] {
        guard let bufferIndex = JSONSupport.int(extensionDef["buffer"]),
            bufferIndex >= 0,
            bufferIndex < buffers.count,
            let byteOffset = JSONSupport.int(extensionDef["byteOffset"]),
            byteOffset >= 0,
            let byteLength = JSONSupport.int(extensionDef["byteLength"]),
            byteLength >= 0,
            byteOffset + byteLength <= buffers[bufferIndex].count,
            let count = JSONSupport.int(extensionDef["count"]),
            count >= 0,
            let stride = JSONSupport.int(extensionDef["byteStride"]) ?? JSONSupport.int(extensionDef["stride"]),
            stride > 0,
            let mode = JSONSupport.string(extensionDef["mode"])
        else {
            throw GLTFError.invalidData("BufferView \(index) has an invalid meshopt extension definition.")
        }
        let filter = JSONSupport.string(extensionDef["filter"]) ?? "NONE"
        let source = Data(buffers[bufferIndex][byteOffset..<(byteOffset + byteLength)])
        do {
            return try decoder.decodeGltfBuffer(
                count: count,
                size: stride,
                source: source,
                mode: mode,
                filter: filter,
            )
        } catch {
            throw GLTFError.unsupportedFeature(
                "EXT_meshopt_compression: \(error.localizedDescription)"
            )
        }
    }

    func accessor(_ index: Int) throws -> GLTFAccessor {
        if let cached = accessorCache[index] {
            return cached
        }
        let defs = json["accessors"] as? [[String: Any]] ?? []
        guard index >= 0, index < defs.count else {
            throw GLTFError.invalidData("Accessor \(index) is out of range.")
        }
        let def = defs[index]
        guard let componentType = JSONSupport.int(def["componentType"]), let kind = Self.componentKind(componentType)
        else {
            throw GLTFError.invalidData("Accessor \(index) has an unsupported componentType.")
        }
        guard let typeName = JSONSupport.string(def["type"]), let itemSize = Self.typeSize(typeName) else {
            throw GLTFError.invalidData("Accessor \(index) has an unsupported type.")
        }
        guard let count = JSONSupport.int(def["count"]), count >= 0 else {
            throw GLTFError.invalidData("Accessor \(index) is missing a valid count.")
        }
        let normalized = JSONSupport.bool(def["normalized"]) ?? false
        let byteOffset = JSONSupport.int(def["byteOffset"]) ?? 0
        let elementBytes = loaderElementSize(kind)
        let itemBytes = elementBytes * itemSize
        guard byteOffset >= 0, byteOffset % elementBytes == 0 else {
            throw GLTFError.invalidData("Accessor \(index) has an invalid byteOffset.")
        }

        var attribute: any GeometryAttribute
        if let bufferViewIndex = JSONSupport.int(def["bufferView"]) {
            let view = try bufferView(bufferViewIndex)
            let strideBytes = view.byteStride ?? itemBytes
            guard strideBytes >= itemBytes, strideBytes % elementBytes == 0 else {
                throw GLTFError.invalidData("Accessor \(index) byteStride is smaller than its element size.")
            }
            if count > 0 {
                let lastEnd = byteOffset + (count - 1) * strideBytes + itemBytes
                guard lastEnd <= view.bytes.count else {
                    throw GLTFError.invalidData("Accessor \(index) data exceeds bufferView bounds.")
                }
            }

            if strideBytes == itemBytes {
                let array = try decodeTypedArray(
                    bytes: view.bytes,
                    offset: byteOffset,
                    count: count * itemSize,
                    componentType: componentType,
                    kind: kind,
                    accessorIndex: index,
                )
                attribute = BufferAttribute(array, itemSize, normalized)
            } else {
                let sliceIndex = byteOffset / strideBytes
                let startByte = sliceIndex * strideBytes
                let strideElements = strideBytes / elementBytes
                let rawCount = count * strideElements
                let neededEnd = startByte + rawCount * elementBytes
                guard neededEnd <= view.bytes.count else {
                    throw GLTFError.invalidData("Accessor \(index) interleaved data exceeds bufferView bounds.")
                }
                let array = try decodeTypedArray(
                    bytes: view.bytes,
                    offset: startByte,
                    count: rawCount,
                    componentType: componentType,
                    kind: kind,
                    accessorIndex: index,
                )
                let interleaved = InterleavedBuffer(array, strideElements)
                let offsetElements = (byteOffset % strideBytes) / elementBytes
                attribute = InterleavedBufferAttribute(interleaved, itemSize, offsetElements, normalized)
            }
        } else {
            let array = TypedArray(kind: kind, length: count * itemSize)
            attribute = BufferAttribute(array, itemSize, normalized)
        }

        if let sparse = def["sparse"] as? [String: Any] {
            attribute = try applySparse(
                sparse,
                to: attribute,
                itemSize: itemSize,
                count: count,
                elementBytes: elementBytes,
                itemBytes: itemBytes,
                componentType: componentType,
                kind: kind,
                normalized: normalized,
                accessorIndex: index,
            )
        }

        let values = flatValues(
            of: attribute,
            itemSize: itemSize,
            count: count,
            normalized: normalized,
            componentType: componentType,
        )
        let result = GLTFAccessor(
            attribute: attribute,
            values: values,
            itemSize: itemSize,
            count: count,
            typeName: typeName,
            componentType: componentType,
            normalized: normalized,
            min: JSONSupport.floats(def["min"]),
            max: JSONSupport.floats(def["max"]),
        )
        accessorCache[index] = result
        return result
    }

    private func applySparse(
        _ sparse: [String: Any],
        to baseAttribute: any GeometryAttribute,
        itemSize: Int,
        count: Int,
        elementBytes: Int,
        itemBytes: Int,
        componentType: Int,
        kind: MathUtils.TypedArrayKind,
        normalized: Bool,
        accessorIndex: Int,
    ) throws -> any GeometryAttribute {
        guard let sparseCount = JSONSupport.int(sparse["count"]), sparseCount >= 0,
            let indicesDef = sparse["indices"] as? [String: Any],
            let valuesDef = sparse["values"] as? [String: Any],
            let indicesBufferView = JSONSupport.int(indicesDef["bufferView"]),
            let valuesBufferView = JSONSupport.int(valuesDef["bufferView"]),
            let indicesComponentType = JSONSupport.int(indicesDef["componentType"]),
            [5121, 5123, 5125].contains(indicesComponentType)
        else {
            throw GLTFError.invalidData("Accessor \(accessorIndex) has an invalid sparse definition.")
        }

        let indicesView = try bufferView(indicesBufferView)
        let valuesView = try bufferView(valuesBufferView)
        let indicesOffset = JSONSupport.int(indicesDef["byteOffset"]) ?? 0
        let valuesOffset = JSONSupport.int(valuesDef["byteOffset"]) ?? 0
        let indexBytes = Self.componentSize(indicesComponentType)
        guard indicesOffset >= 0, valuesOffset >= 0,
            indicesOffset + sparseCount * indexBytes <= indicesView.bytes.count,
            valuesOffset + sparseCount * itemBytes <= valuesView.bytes.count
        else {
            throw GLTFError.invalidData("Accessor \(accessorIndex) sparse data exceeds bufferView bounds.")
        }

        let bufferAttribute: BufferAttribute
        if let existing = baseAttribute as? BufferAttribute {
            bufferAttribute = existing
        } else {
            bufferAttribute = baseAttribute.clone()
        }

        let storedNormalized = bufferAttribute.normalized
        bufferAttribute.normalized = false
        defer { bufferAttribute.normalized = storedNormalized }

        for sparseIndex in 0..<sparseCount {
            let indexOffset = indicesOffset + sparseIndex * indexBytes
            let targetIndex = try Self.readUnsignedIndex(
                indicesView.bytes,
                offset: indexOffset,
                componentType: indicesComponentType,
            )
            guard targetIndex >= 0, targetIndex < count else {
                throw GLTFError.invalidData("Accessor \(accessorIndex) sparse index \(targetIndex) is out of range.")
            }
            let valueBase = valuesOffset + sparseIndex * itemBytes
            for component in 0..<itemSize {
                let rawValue = try Self.readComponent(
                    valuesView.bytes,
                    offset: valueBase + component * elementBytes,
                    componentType: componentType,
                )
                bufferAttribute.array.setElement(at: targetIndex * itemSize + component, rawValue)
            }
        }

        return bufferAttribute
    }

    private func decodeTypedArray(
        bytes: [UInt8],
        offset: Int,
        count: Int,
        componentType: Int,
        kind: MathUtils.TypedArrayKind,
        accessorIndex: Int,
    ) throws -> TypedArray {
        let size = loaderElementSize(kind)
        guard offset >= 0, count >= 0, offset + count * size <= bytes.count else {
            throw GLTFError.invalidData("Accessor \(accessorIndex) data exceeds bufferView bounds.")
        }
        if count == 0 {
            return TypedArray(kind: kind, length: 0)
        }

        switch componentType {
        case 5120:
            var values = [CGFloat](repeating: 0, count: count)
            for i in 0..<count {
                values[i] = CGFloat(Int8(bitPattern: bytes[offset + i]))
            }
            return TypedArray(values, kind: .int8)
        case 5121:
            var values = [CGFloat](repeating: 0, count: count)
            for i in 0..<count {
                values[i] = CGFloat(bytes[offset + i])
            }
            return TypedArray(values, kind: .uint8)
        case 5122:
            var values = [CGFloat](repeating: 0, count: count)
            for i in 0..<count {
                let o = offset + i * 2
                let raw = UInt16(bytes[o]) | (UInt16(bytes[o + 1]) << 8)
                values[i] = CGFloat(Int16(bitPattern: raw))
            }
            return TypedArray(values, kind: .int16)
        case 5123:
            var values = [CGFloat](repeating: 0, count: count)
            for i in 0..<count {
                let o = offset + i * 2
                values[i] = CGFloat(UInt16(bytes[o]) | (UInt16(bytes[o + 1]) << 8))
            }
            return TypedArray(values, kind: .uint16)
        case 5125:
            var values: [UInt32] = []
            values.reserveCapacity(count)
            for i in 0..<count {
                let o = offset + i * 4
                values.append(
                    UInt32(bytes[o])
                        | (UInt32(bytes[o + 1]) << 8)
                        | (UInt32(bytes[o + 2]) << 16)
                        | (UInt32(bytes[o + 3]) << 24)
                )
            }
            return TypedArray.uint32(values)
        case 5126:
            var values = [CGFloat](repeating: 0, count: count)
            for i in 0..<count {
                let o = offset + i * 4
                let raw =
                    UInt32(bytes[o])
                    | (UInt32(bytes[o + 1]) << 8)
                    | (UInt32(bytes[o + 2]) << 16)
                    | (UInt32(bytes[o + 3]) << 24)
                values[i] = CGFloat(floatBits: raw)
            }
            return TypedArray(values, kind: .float32)
        default:
            throw GLTFError.invalidData("Accessor \(accessorIndex) has an unsupported componentType.")
        }
    }

    private func flatValues(
        of attribute: any GeometryAttribute,
        itemSize: Int,
        count: Int,
        normalized: Bool,
        componentType: Int,
    ) -> [CGFloat] {
        let scale = normalized ? Self.normalizationScale(componentType) : nil
        var values: [CGFloat] = []
        values.reserveCapacity(count * itemSize)

        if let buffer = attribute as? BufferAttribute {
            let array = buffer.array
            for i in 0..<(count * itemSize) {
                var value = array[i]
                if let scale { value *= scale }
                values.append(value)
            }
        } else if let interleaved = attribute as? InterleavedBufferAttribute {
            let array = interleaved.data.array
            let stride = interleaved.data.stride
            let offset = interleaved.offset
            for index in 0..<count {
                let base = index * stride + offset
                for component in 0..<itemSize {
                    var value = array[base + component]
                    if let scale { value *= scale }
                    values.append(value)
                }
            }
        }
        return values
    }

    private static func readUnsignedIndex(_ bytes: [UInt8], offset: Int, componentType: Int) throws -> Int {
        switch componentType {
        case 5121:
            return Int(bytes[offset])
        case 5123:
            return Int(UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8))
        case 5125:
            return Int(
                UInt32(bytes[offset])
                    | (UInt32(bytes[offset + 1]) << 8)
                    | (UInt32(bytes[offset + 2]) << 16)
                    | (UInt32(bytes[offset + 3]) << 24)
            )
        default:
            throw GLTFError.invalidData("Unsupported sparse index componentType \(componentType).")
        }
    }

    private static func readComponent(_ bytes: [UInt8], offset: Int, componentType: Int) throws -> CGFloat {
        switch componentType {
        case 5120:
            return CGFloat(Int8(bitPattern: bytes[offset]))
        case 5121:
            return CGFloat(bytes[offset])
        case 5122:
            return CGFloat(Int16(bitPattern: UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)))
        case 5123:
            return CGFloat(UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8))
        case 5125:
            let raw =
                UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            return CGFloat(raw)
        case 5126:
            let raw =
                UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
            return CGFloat(floatBits: raw)
        default:
            throw GLTFError.invalidData("Unsupported accessor componentType \(componentType).")
        }
    }

    private static func componentKind(_ componentType: Int) -> MathUtils.TypedArrayKind? {
        switch componentType {
        case 5120: return .int8
        case 5121: return .uint8
        case 5122: return .int16
        case 5123: return .uint16
        case 5125: return .uint32
        case 5126: return .float32
        default: return nil
        }
    }

    private static func componentSize(_ componentType: Int) -> Int {
        switch componentType {
        case 5120, 5121: return 1
        case 5122, 5123: return 2
        case 5125, 5126: return 4
        default: return 0
        }
    }

    private static func typeSize(_ typeName: String) -> Int? {
        switch typeName {
        case "SCALAR": return 1
        case "VEC2": return 2
        case "VEC3": return 3
        case "VEC4": return 4
        case "MAT2": return 4
        case "MAT3": return 9
        case "MAT4": return 16
        default: return nil
        }
    }

    static func normalizationScale(_ componentType: Int) -> CGFloat? {
        switch componentType {
        case 5120: return 1.0 / 127.0
        case 5121: return 1.0 / 255.0
        case 5122: return 1.0 / 32767.0
        case 5123: return 1.0 / 65535.0
        default: return nil
        }
    }

    static func attributeName(_ gltfName: String) -> String {
        switch gltfName {
        case "POSITION": return "position"
        case "NORMAL": return "normal"
        case "TANGENT": return "tangent"
        case "TEXCOORD_0": return "uv"
        case "TEXCOORD_1": return "uv1"
        case "TEXCOORD_2": return "uv2"
        case "TEXCOORD_3": return "uv3"
        case "COLOR_0": return "color"
        case "WEIGHTS_0": return "skinWeight"
        case "JOINTS_0": return "skinIndex"
        default: return gltfName.lowercased()
        }
    }

    func createUniqueName(_ originalName: String) -> String {
        let sanitized = PropertyBinding.sanitizeNodeName(originalName)
        if let used = nodeNamesUsed[sanitized] {
            let next = used + 1
            nodeNamesUsed[sanitized] = next
            return sanitized + "_\(next)"
        }
        nodeNamesUsed[sanitized] = 0
        return sanitized
    }
}

struct GLTFBufferView {
    let bytes: [UInt8]
    let byteStride: Int?
}

struct GLTFAccessor {
    let attribute: any GeometryAttribute
    let values: [CGFloat]
    let itemSize: Int
    let count: Int
    let typeName: String
    let componentType: Int
    let normalized: Bool
    let min: [CGFloat]?
    let max: [CGFloat]?
}
