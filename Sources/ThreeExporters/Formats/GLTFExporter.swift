import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// An exporter for glTF 2.0.
///
/// The exporter writes glTF JSON with an embedded base64 buffer or a binary GLB
/// container for scenes and object hierarchies, including meshes, lines, points,
/// materials, textures, skins, morph targets, cameras, punctual lights, and
/// animation clips. Materials support `KHR_materials_unlit`,
/// `KHR_materials_emissive_strength`, `KHR_materials_clearcoat`, and
/// `KHR_materials_transmission`; textures embed PNG, JPEG, or WebP images
/// through ImageIO when the format is available.
///
/// ```js
/// const exporter = new GLTFExporter();
/// const data = await exporter.parseAsync( scene, options );
/// ```
///
/// ```swift
/// let exporter = GLTFExporter()
/// let data = try await exporter.parseAsync(scene, GLTFExporter.Options(binary: true))
/// ```
@MainActor
public final class GLTFExporter {
    /// Export options of `GLTFExporter`.
    ///
    /// ```js
    /// const options = { binary: true, onlyVisible: false };
    /// ```
    ///
    /// ```swift
    /// var options = GLTFExporter.Options(binary: true)
    /// options.onlyVisible = false
    /// ```
    @ThreeMemberwiseInit
    public struct Options {
        /// Export position, rotation, and scale instead of a matrix per node.
        @ThreeInit(default: false)
        public var trs: Bool

        /// Export only visible 3D objects.
        @ThreeInit(default: true)
        public var onlyVisible: Bool

        /// Export in binary (.glb) format instead of JSON (.gltf).
        @ThreeInit(default: false)
        public var binary: Bool

        /// Restricts image width and height to this value.
        @ThreeInit(default: CGFloat.infinity)
        public var maxTextureSize: CGFloat

        /// Animation clips included in the export.
        @ThreeInit(default: [])
        public var animations: [AnimationClip]

        /// Export custom glTF extensions defined on `userData["gltfExtensions"]`.
        @ThreeInit(default: false)
        public var includeCustomExtensions: Bool

        /// Optional copyright notice embedded in the asset metadata.
        @ThreeInit(default: nil)
        public var copyright: String?
    }

    /// Creates a new glTF exporter.
    public init() {}

    /// Parses the given scenes and generates the glTF output.
    ///
    /// When `options.binary` is `false` the callback receives the glTF JSON
    /// dictionary with a base64-embedded buffer URI. When it is `true` the callback
    /// receives GLB `Data`.
    ///
    /// ```js
    /// const exporter = new GLTFExporter();
    /// exporter.parse( scene, ( result ) => console.log( result ), console.error, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = GLTFExporter()
    /// exporter.parse(
    ///     input: scene,
    ///     options: GLTFExporter.Options(binary: true),
    ///     onDone: { result in print(result) },
    ///     onError: { error in print(error) }
    /// )
    /// ```
    public func parse(
        input: Any,
        options: Options = Options(),
        onDone: @escaping (Any) -> Void,
        onError: ((Error) -> Void)? = nil,
    ) {
        do {
            let result = try write(input, options)
            onDone(result)
        } catch {
            onError?(error)
        }
    }

    /// Parses the given scenes and generates the glTF output.
    ///
    /// ```js
    /// const exporter = new GLTFExporter();
    /// exporter.parse( scene, onDone, onError, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = GLTFExporter()
    /// exporter.parse(scene, { result in print(result) }, { error in print(error) })
    /// ```
    public func parse(
        _ input: Any,
        _ onDone: @escaping (Any) -> Void,
        _ onError: @escaping (Error) -> Void,
        _ options: Options = Options(),
    ) {
        parse(input: input, options: options, onDone: onDone, onError: onError)
    }

    /// Asynchronously parses the given scenes and returns the glTF output.
    ///
    /// Resolves to a glTF JSON dictionary when `options.binary` is `false`, or to
    /// GLB `Data` when it is `true`.
    ///
    /// ```js
    /// const exporter = new GLTFExporter();
    /// const data = await exporter.parseAsync( scene, { binary: true } );
    /// ```
    ///
    /// ```swift
    /// let exporter = GLTFExporter()
    /// let data = try await exporter.parseAsync(scene, GLTFExporter.Options(binary: true))
    /// ```
    public func parseAsync(_ input: Any, _ options: Options = Options()) async throws -> Any {
        try write(input, options)
    }

    /// Asynchronously parses the given scenes and returns the glTF output.
    ///
    /// ```js
    /// const exporter = new GLTFExporter();
    /// const data = await exporter.parseAsync( scene, { binary: true } );
    /// ```
    ///
    /// ```swift
    /// let exporter = GLTFExporter()
    /// let data = try await exporter.parseAsync(input: scene, options: GLTFExporter.Options(binary: true))
    /// ```
    public func parseAsync(input: Any, options: Options = Options()) async throws -> Any {
        try write(input, options)
    }

    private func write(_ input: Any, _ options: Options) throws -> Any {
        let writer = GLTFWriter(options: options)
        return try writer.write(input)
    }
}

private let gltfArrayBuffer = 34962
private let gltfElementArrayBuffer = 34963

private let gltfComponentByte = 5120
private let gltfComponentUnsignedByte = 5121
private let gltfComponentShort = 5122
private let gltfComponentUnsignedShort = 5123
private let gltfComponentInt = 5124
private let gltfComponentUnsignedInt = 5125
private let gltfComponentFloat = 5126
private let gltfComponentDouble = 5130

private let gltfModePoints = 0
private let gltfModeLines = 1
private let gltfModeLineLoop = 2
private let gltfModeLineStrip = 3
private let gltfModeTriangles = 4

private let gltfComponentSizes: [Int: Int] = [
    gltfComponentByte: 1,
    gltfComponentUnsignedByte: 1,
    gltfComponentShort: 2,
    gltfComponentUnsignedShort: 2,
    gltfComponentInt: 4,
    gltfComponentUnsignedInt: 4,
    gltfComponentFloat: 4,
    gltfComponentDouble: 8,
]

private let gltfAccessorTypes: [Int: String] = [
    1: "SCALAR",
    2: "VEC2",
    3: "VEC3",
    4: "VEC4",
    9: "MAT3",
    16: "MAT4",
]

private struct IndexCacheKey: Hashable {
    let id: ObjectIdentifier
    let start: Int?
    let count: Int?
}

private struct ImageCacheKey: Hashable {
    let id: ObjectIdentifier
    let mimeType: String
    let flipY: Bool
}

private struct ExportGroup {
    let start: Int?
    let count: Int?
    let materialIndex: Int
}

@MainActor
private final class GLTFWriter {
    var options: GLTFExporter.Options
    var json: [String: Any] = [
        "asset": [
            "version": "2.0",
            "generator": "THREE.GLTFExporter ",
        ]
    ]
    var binary: [UInt8] = []
    var nodeMap: [ObjectIdentifier: Int] = [:]
    var meshCache: [String: Int] = [:]
    var attributeCache: [ObjectIdentifier: Int] = [:]
    var indexCache: [IndexCacheKey: Int] = [:]
    var materialCache: [String: Int] = [:]
    var textureCache: [ObjectIdentifier: Int] = [:]
    var imageCache: [ImageCacheKey: Int] = [:]
    var skinnedMeshes: [SkinnedMesh] = []
    var normalizedNormals: [ObjectIdentifier: BufferAttribute] = [:]
    var extensionsUsed: Set<String> = []
    var extensionsRequired: Set<String> = []

    init(options: GLTFExporter.Options) {
        self.options = options
        if !options.animations.isEmpty {
            self.options.trs = true
        }
    }

    func write(_ input: Any) throws -> Any {
        let objects: [Object3D]
        if let object = input as? Object3D {
            objects = [object]
        } else if let list = input as? [Object3D] {
            objects = list
        } else if let list = input as? [Any] {
            objects = list.compactMap { $0 as? Object3D }
            if objects.count != list.count {
                throw ExportError("GLTFExporter: Invalid input, expected Object3D or an array of Object3D.")
            }
        } else {
            throw ExportError("GLTFExporter: Invalid input, expected Object3D or an array of Object3D.")
        }

        try processInput(objects)

        let extensionsUsedList = Array(extensionsUsed).sorted()
        if !extensionsUsedList.isEmpty {
            json["extensionsUsed"] = extensionsUsedList
        }
        let extensionsRequiredList = Array(extensionsRequired).sorted()
        if !extensionsRequiredList.isEmpty {
            json["extensionsRequired"] = extensionsRequiredList
        }

        if var buffers = json["buffers"] as? [[String: Any]], !buffers.isEmpty {
            buffers[0]["byteLength"] = binary.count
            json["buffers"] = buffers
        }

        if let copyright = options.copyright {
            var asset = json["asset"] as? [String: Any] ?? [:]
            asset["copyright"] = copyright
            json["asset"] = asset
        }

        if options.binary {
            return try makeGLB()
        }

        if var buffers = json["buffers"] as? [[String: Any]], !buffers.isEmpty {
            buffers[0]["uri"] = "data:application/octet-stream;base64,\(Data(binary).base64EncodedString())"
            json["buffers"] = buffers
        }
        return json
    }

    private func makeGLB() throws -> Data {
        var binaryChunk = binary
        while binaryChunk.count % 4 != 0 {
            binaryChunk.append(0)
        }
        let jsonData = try JSONSerialization.data(withJSONObject: json, options: [.sortedKeys])
        var jsonBytes = [UInt8](jsonData)
        while jsonBytes.count % 4 != 0 {
            jsonBytes.append(0x20)
        }

        let totalLength = 12 + 8 + jsonBytes.count + 8 + binaryChunk.count
        var output = LittleEndianBuffer(capacity: totalLength)
        output.append(UInt32(0x4654_6C67))
        output.append(UInt32(2))
        output.append(UInt32(totalLength))
        output.append(UInt32(jsonBytes.count))
        output.append(UInt32(0x4E4F_534A))
        output.append(jsonBytes)
        output.append(UInt32(binaryChunk.count))
        output.append(UInt32(0x004E_4942))
        output.append(binaryChunk)
        return Data(output.bytes)
    }

    private func processInput(_ input: [Object3D]) throws {
        var objectsWithoutScene: [Object3D] = []
        for object in input {
            if let scene = object as? Scene {
                try processScene(scene)
            } else {
                objectsWithoutScene.append(object)
            }
        }
        if !objectsWithoutScene.isEmpty {
            try processObjects(objectsWithoutScene)
        }
        for skinned in skinnedMeshes {
            try processSkin(skinned)
        }
        if input.count == 1 {
            for clip in options.animations {
                try processAnimation(clip, root: input[0])
            }
        }
    }

    private func processObjects(_ objects: [Object3D]) throws {
        let scene = Scene()
        scene.name = "AuxScene"
        scene.children = objects
        try processScene(scene)
    }

    private func processScene(_ scene: Scene) throws {
        if json["scenes"] == nil {
            json["scenes"] = [[String: Any]]()
            json["scene"] = 0
        }
        var sceneDef: [String: Any] = [:]
        if !scene.name.isEmpty {
            sceneDef["name"] = scene.name
        }
        let sceneIndex = appendJSON("scenes", sceneDef)

        var nodes: [Int] = []
        for child in scene.children where child.visible || !options.onlyVisible {
            if let nodeIndex = try processNode(child) {
                nodes.append(nodeIndex)
            }
        }
        if !nodes.isEmpty {
            sceneDef["nodes"] = nodes
        }
        serializeUserData(scene.userData, into: &sceneDef, name: scene.name)
        updateJSON("scenes", at: sceneIndex, with: sceneDef)
    }

    private func processNode(_ object: Object3D) throws -> Int? {
        if let pivot = object.pivot {
            return try processNodeWithPivot(object, pivot: pivot)
        }

        var nodeDef: [String: Any] = [:]
        if options.trs {
            let rotation = object.quaternion.toArray()
            let position = object.position.toArray()
            let scale = object.scale.toArray()
            if rotation != [0, 0, 0, 1] {
                nodeDef["rotation"] = rotation
            }
            if position != [0, 0, 0] {
                nodeDef["translation"] = position
            }
            if scale != [1, 1, 1] {
                nodeDef["scale"] = scale
            }
        } else {
            if object.matrixAutoUpdate {
                object.updateMatrix()
            }
            if !isIdentityMatrix(object.matrix) {
                nodeDef["matrix"] = object.matrix.elements
            }
        }

        if !object.name.isEmpty {
            nodeDef["name"] = object.name
        }
        serializeUserData(object.userData, into: &nodeDef, name: object.name)

        if let meshIndex = try processRenderable(object) {
            nodeDef["mesh"] = meshIndex
        } else if let camera = object as? Camera {
            nodeDef["camera"] = try processCamera(camera)
        }
        writeLightNode(object, into: &nodeDef)
        if let skinned = object as? SkinnedMesh {
            skinnedMeshes.append(skinned)
        }

        let nodeIndex = appendJSON("nodes", nodeDef)
        nodeMap[ObjectIdentifier(object)] = nodeIndex

        var childrenIndices: [Int] = []
        for child in object.children where child.visible || !options.onlyVisible {
            if let childIndex = try processNode(child) {
                childrenIndices.append(childIndex)
            }
        }
        if !childrenIndices.isEmpty {
            nodeDef["children"] = childrenIndices
            updateJSON("nodes", at: nodeIndex, with: nodeDef)
        }
        return nodeIndex
    }

    private func processNodeWithPivot(_ object: Object3D, pivot: Vector3) throws -> Int {
        var containerDef: [String: Any] = [:]
        let rotation = object.quaternion.toArray()
        let position = [
            object.position.x + pivot.x,
            object.position.y + pivot.y,
            object.position.z + pivot.z,
        ]
        let scale = object.scale.toArray()
        if rotation != [0, 0, 0, 1] {
            containerDef["rotation"] = rotation
        }
        if position != [0, 0, 0] {
            containerDef["translation"] = position
        }
        if scale != [1, 1, 1] {
            containerDef["scale"] = scale
        }
        containerDef["extras"] = ["pivot": pivot.toArray()]
        if !object.name.isEmpty {
            containerDef["name"] = object.name
        }
        serializeUserData(object.userData, into: &containerDef, name: object.name)
        let containerIndex = appendJSON("nodes", containerDef)
        nodeMap[ObjectIdentifier(object)] = containerIndex

        var childDef: [String: Any] = [:]
        let childPosition = [-pivot.x, -pivot.y, -pivot.z]
        if childPosition != [0, 0, 0] {
            childDef["translation"] = childPosition
        }
        if let meshIndex = try processRenderable(object) {
            childDef["mesh"] = meshIndex
        } else if let camera = object as? Camera {
            childDef["camera"] = try processCamera(camera)
        }
        writeLightNode(object, into: &childDef)
        if let skinned = object as? SkinnedMesh {
            skinnedMeshes.append(skinned)
        }
        let childIndex = appendJSON("nodes", childDef)

        var grandchildren: [Int] = []
        for child in object.children where child.visible || !options.onlyVisible {
            if let childIndex = try processNode(child) {
                grandchildren.append(childIndex)
            }
        }
        if !grandchildren.isEmpty {
            childDef["children"] = grandchildren
            updateJSON("nodes", at: childIndex, with: childDef)
        }

        containerDef["children"] = [childIndex]
        updateJSON("nodes", at: containerIndex, with: containerDef)
        return containerIndex
    }

    private func processRenderable(_ object: Object3D) throws -> Int? {
        if let mesh = object as? Mesh {
            return try processMesh(
                object,
                geometry: mesh.geometry,
                material: mesh.material,
                materialArray: mesh.materialArray,
            )
        }
        if let line = object as? Line {
            return try processMesh(
                object,
                geometry: line.geometry,
                material: line.material,
                materialArray: line.materialArray,
            )
        }
        if let points = object as? Points {
            return try processMesh(
                object,
                geometry: points.geometry,
                material: points.material,
                materialArray: points.materialArray,
            )
        }
        return nil
    }

    private func processMesh(
        _ object: Object3D,
        geometry: BufferGeometry,
        material: Material,
        materialArray: [Material]?,
    ) throws -> Int? {
        let materials = (materialArray?.isEmpty == false ? materialArray! : [material])
        let cacheKey = ([geometry.uuid] + materials.map(\.uuid)).joined(separator: ":")
        if let cached = meshCache[cacheKey] {
            return cached
        }

        let mode: Int
        if object is LineSegments {
            mode = gltfModeLines
        } else if object is LineLoop {
            mode = gltfModeLineLoop
        } else if object is Line {
            mode = gltfModeLineStrip
        } else if object is Points {
            mode = gltfModePoints
        } else {
            mode = materialWireframe(material) ? gltfModeLines : gltfModeTriangles
        }

        var attributes: [String: Int] = [:]
        var normalOverride: BufferAttribute?
        if let originalNormal = geometry.getAttribute("normal"),
            !isNormalizedNormalAttribute(originalNormal)
        {
            normalOverride = normalizedNormalAttribute(originalNormal)
        }

        for rawName in sortedAttributeNames(geometry.attributes.keys) {
            if rawName.hasPrefix("morph") { continue }
            guard let attribute = geometry.attributes[rawName] else { continue }
            let attributeName = gltfAttributeName(rawName)

            if rawName == "normal", let normalOverride {
                if let cached = attributeCache[ObjectIdentifier(normalOverride)] {
                    attributes[attributeName] = cached
                    continue
                }
                if let accessor = try processAccessor(normalOverride, geometry: geometry) {
                    attributes[attributeName] = accessor
                    attributeCache[ObjectIdentifier(normalOverride)] = accessor
                }
                continue
            }

            if let cached = attributeCache[ObjectIdentifier(attribute)] {
                attributes[attributeName] = cached
                continue
            }

            var exportAttribute: any GeometryAttribute = attribute
            if attributeName == "JOINTS_0",
                attribute.array.kind != .uint16,
                attribute.array.kind != .uint8
            {
                exportAttribute = convertAttribute(attribute, kind: .uint16)
            } else if attribute.array.kind == .uint32 || attribute.array.kind == .int32,
                !attributeName.hasPrefix("_")
            {
                exportAttribute = convertAttribute(attribute, kind: .float32)
            }

            if let accessor = try processAccessor(exportAttribute, geometry: geometry) {
                if !attributeName.hasPrefix("_") {
                    detectMeshQuantization(attributeName: attributeName, attribute: attribute)
                }
                attributes[attributeName] = accessor
                attributeCache[ObjectIdentifier(attribute)] = accessor
            }
        }

        guard !attributes.isEmpty else { return nil }

        var morphTargets: [[String: Any]] = []
        var morphWeights: [CGFloat] = []
        var morphTargetNames: [String] = []
        if let influences = morphInfluences(for: object), !influences.isEmpty {
            let dictionary = morphDictionary(for: object)
            var reverse: [Int: String] = [:]
            if let dictionary {
                for (name, index) in dictionary {
                    reverse[index] = name
                }
            }
            for (targetIndex, influence) in influences.enumerated() {
                var target: [String: Any] = [:]
                for attributeName in ["position", "normal"] {
                    guard let morphArray = geometry.morphAttributes[attributeName],
                        targetIndex < morphArray.count
                    else { continue }
                    let attribute = morphArray[targetIndex]
                    let relative = attribute.clone()
                    if !geometry.morphTargetsRelative, let base = geometry.attributes[attributeName] {
                        let componentCount = min(attribute.itemSize, 4)
                        for vertex in 0..<relative.count {
                            for component in 0..<componentCount {
                                let value =
                                    attributeComponent(attribute, vertex, component)
                                    - attributeComponent(base, vertex, component)
                                switch component {
                                case 0: _ = relative.setX(vertex, value)
                                case 1: _ = relative.setY(vertex, value)
                                case 2: _ = relative.setZ(vertex, value)
                                default: _ = relative.setW(vertex, value)
                                }
                            }
                        }
                    }
                    if let accessor = try processAccessor(relative, geometry: geometry) {
                        target[attributeName.uppercased()] = accessor
                    }
                }
                morphTargets.append(target)
                morphWeights.append(influence)
                if dictionary != nil {
                    morphTargetNames.append(reverse[targetIndex] ?? "")
                }
            }
        }

        let isMultiMaterial = materialArray != nil
        if isMultiMaterial, geometry.groups.isEmpty {
            return nil
        }

        let groups: [ExportGroup]
        if isMultiMaterial {
            groups = geometry.groups.map {
                ExportGroup(start: $0.start, count: $0.count, materialIndex: $0.materialIndex)
            }
        } else {
            groups = [ExportGroup(start: nil, count: nil, materialIndex: 0)]
        }

        var forcedIndex: BufferAttribute?
        if isMultiMaterial, geometry.getIndex() == nil {
            let count = geometry.getAttribute("position")?.count ?? 0
            forcedIndex = Uint32BufferAttribute((0..<count).map { UInt32($0) }, 1)
        }
        let indexAttribute = geometry.getIndex() ?? forcedIndex

        var primitives: [[String: Any]] = []
        for group in groups {
            var primitive: [String: Any] = [
                "mode": mode,
                "attributes": attributes,
            ]
            serializeUserData(geometry.userData, into: &primitive, name: geometry.name)
            if !morphTargets.isEmpty {
                primitive["targets"] = morphTargets
            }

            if let indexAttribute {
                let key = IndexCacheKey(
                    id: ObjectIdentifier(indexAttribute),
                    start: group.start,
                    count: group.count,
                )
                let indexAccessor: Int?
                if let cached = indexCache[key] {
                    indexAccessor = cached
                } else {
                    indexAccessor = try processAccessor(
                        indexAttribute,
                        geometry: geometry,
                        start: group.start ?? 0,
                        count: group.count,
                        elementArray: true,
                    )
                    if let indexAccessor {
                        indexCache[key] = indexAccessor
                    }
                }
                if let indexAccessor {
                    primitive["indices"] = indexAccessor
                }
            }

            let materialIndex = group.materialIndex < materials.count ? group.materialIndex : 0
            if let materialAccessor = try processMaterial(materials[materialIndex], geometry: geometry) {
                primitive["material"] = materialAccessor
            }
            primitives.append(primitive)
        }

        var meshDef: [String: Any] = ["primitives": primitives]
        if !morphWeights.isEmpty {
            meshDef["weights"] = morphWeights
        }
        if !morphTargetNames.isEmpty {
            meshDef["extras"] = ["targetNames": morphTargetNames]
        }
        let meshIndex = appendJSON("meshes", meshDef)
        meshCache[cacheKey] = meshIndex
        return meshIndex
    }

    private func sortedAttributeNames(_ names: Dictionary<String, any GeometryAttribute>.Keys) -> [String] {
        let priority: [String: Int] = [
            "position": 0,
            "normal": 1,
            "tangent": 2,
            "uv": 3,
            "uv1": 4,
            "uv2": 5,
            "uv3": 6,
            "color": 7,
            "skinWeight": 8,
            "skinIndex": 9,
        ]
        return names.sorted { lhs, rhs in
            let left = priority[lhs] ?? 100
            let right = priority[rhs] ?? 100
            if left != right { return left < right }
            return lhs < rhs
        }
    }

    private func gltfAttributeName(_ name: String) -> String {
        switch name {
        case "uv": return "TEXCOORD_0"
        case "uv1": return "TEXCOORD_1"
        case "uv2": return "TEXCOORD_2"
        case "uv3": return "TEXCOORD_3"
        case "color": return "COLOR_0"
        case "skinWeight": return "WEIGHTS_0"
        case "skinIndex": return "JOINTS_0"
        default: break
        }
        var converted = name.uppercased()
        if !isValidVertexAttributeName(converted), !converted.hasPrefix("_") {
            converted = "_" + converted
        }
        return converted
    }

    private func isValidVertexAttributeName(_ name: String) -> Bool {
        if ["POSITION", "NORMAL", "TANGENT"].contains(name) {
            return true
        }
        for prefix in ["TEXCOORD_", "COLOR_", "JOINTS_", "WEIGHTS_"] where name.hasPrefix(prefix) {
            let suffix = name.dropFirst(prefix.count)
            return !suffix.isEmpty && suffix.allSatisfy(\.isNumber)
        }
        return false
    }

    private func convertAttribute(
        _ attribute: any GeometryAttribute,
        kind: MathUtils.TypedArrayKind,
    ) -> BufferAttribute {
        let count = attribute.count
        let itemSize = attribute.itemSize
        let total = count * itemSize
        var values = [CGFloat](repeating: 0, count: total)
        for index in 0..<count {
            for component in 0..<itemSize {
                values[index * itemSize + component] = attributeComponent(attribute, index, component)
            }
        }
        switch kind {
        case .uint16:
            return Uint16BufferAttribute(
                values.map { UInt16(truncatingIfNeeded: Int64($0.rounded(.towardZero))) },
                itemSize,
                false,
            )
        default:
            return Float32BufferAttribute(values, itemSize, false)
        }
    }

    private func isNormalizedNormalAttribute(_ normal: any GeometryAttribute) -> Bool {
        for index in 0..<normal.count {
            let x = normal.getX(index)
            let y = normal.getY(index)
            let z = normal.getZ(index)
            let length = (x * x + y * y + z * z).squareRoot()
            if abs(length - 1) > 0.0005 {
                return false
            }
        }
        return true
    }

    private func normalizedNormalAttribute(_ normal: any GeometryAttribute) -> BufferAttribute {
        let key = ObjectIdentifier(normal)
        if let cached = normalizedNormals[key] {
            return cached
        }
        let attribute = normal.clone()
        var vector = Vector3()
        for index in 0..<attribute.count {
            vector.set(attribute.getX(index), attribute.getY(index), attribute.getZ(index))
            if vector.x == 0 && vector.y == 0 && vector.z == 0 {
                vector.x = 1
            } else {
                vector.normalize()
            }
            attribute.setXYZ(index, vector.x, vector.y, vector.z)
        }
        normalizedNormals[key] = attribute
        return attribute
    }

    private func detectMeshQuantization(attributeName: String, attribute: any GeometryAttribute) {
        guard !extensionsUsed.contains("KHR_mesh_quantization") else { return }
        let kind = attribute.array.kind
        let quantized: Bool
        switch kind {
        case .int8, .uint8, .uint8Clamped, .int16, .uint16:
            quantized = true
        default:
            quantized = false
        }
        guard quantized else { return }
        let prefix = attributeName.split(separator: "_", maxSplits: 1).first.map(String.init) ?? attributeName
        switch prefix {
        case "POSITION", "NORMAL", "TANGENT", "TEXCOORD":
            extensionsUsed.insert("KHR_mesh_quantization")
            extensionsRequired.insert("KHR_mesh_quantization")
        default:
            break
        }
    }

    private func componentType(for kind: MathUtils.TypedArrayKind) throws -> Int {
        switch kind {
        case .int8: return gltfComponentByte
        case .uint8, .uint8Clamped: return gltfComponentUnsignedByte
        case .int16: return gltfComponentShort
        case .uint16: return gltfComponentUnsignedShort
        case .int32: return gltfComponentInt
        case .uint32: return gltfComponentUnsignedInt
        case .float32: return gltfComponentFloat
        case .float64: return gltfComponentDouble
        }
    }

    private func processAccessor(
        _ attribute: any GeometryAttribute,
        geometry: BufferGeometry? = nil,
        start: Int = 0,
        count: Int? = nil,
        elementArray: Bool = false,
    ) throws -> Int? {
        let componentType = try componentType(for: attribute.array.kind)
        guard let typeName = gltfAccessorTypes[attribute.itemSize] else {
            throw ExportError("GLTFExporter: Unsupported bufferAttribute itemSize: \(attribute.itemSize).")
        }
        let actualCount = count ?? attribute.count
        if actualCount == 0 {
            return nil
        }

        let minMax = computeMinMax(attribute, start: start, count: actualCount)
        var target: Int?
        if let geometry {
            if elementArray,
                let index = geometry.getIndex(),
                ObjectIdentifier(index) == ObjectIdentifier(attribute)
            {
                target = gltfElementArrayBuffer
            } else if elementArray {
                target = gltfElementArrayBuffer
            } else {
                target = gltfArrayBuffer
            }
        }
        let bufferViewIndex = try processBufferView(
            attribute,
            componentType: componentType,
            start: start,
            count: actualCount,
            target: target,
        )

        var accessorDef: [String: Any] = [
            "bufferView": bufferViewIndex,
            "componentType": componentType,
            "count": actualCount,
            "max": minMax.max,
            "min": minMax.min,
            "type": typeName,
        ]
        if attribute.normalized {
            accessorDef["normalized"] = true
        }
        return appendJSON("accessors", accessorDef)
    }

    private func computeMinMax(
        _ attribute: any GeometryAttribute,
        start: Int,
        count: Int,
    ) -> (min: [CGFloat], max: [CGFloat]) {
        let itemSize = attribute.itemSize
        var minimum = [CGFloat](repeating: .infinity, count: itemSize)
        var maximum = [CGFloat](repeating: -.infinity, count: itemSize)
        for index in start..<(start + count) {
            for component in 0..<itemSize {
                var value: CGFloat
                if itemSize > 4 {
                    value = attribute.array[index * itemSize + component]
                } else {
                    value = attributeComponent(attribute, index, component)
                    if attribute.normalized {
                        value = MathUtils.normalize(value, attribute.array.kind)
                    }
                }
                minimum[component] = min(minimum[component], value)
                maximum[component] = max(maximum[component], value)
            }
        }
        return (minimum, maximum)
    }

    private func processBufferView(
        _ attribute: any GeometryAttribute,
        componentType: Int,
        start: Int,
        count: Int,
        target: Int?,
    ) throws -> Int {
        let componentSize = gltfComponentSizes[componentType] ?? 4
        let itemSize = attribute.itemSize
        var byteStride = itemSize * componentSize
        if target == gltfArrayBuffer {
            byteStride = ((byteStride + 3) / 4) * 4
        }
        let byteLength = ((count * byteStride + 3) / 4) * 4
        var data = [UInt8](repeating: 0, count: byteLength)
        var offset = 0

        for index in start..<(start + count) {
            for component in 0..<itemSize {
                var value: CGFloat
                if itemSize > 4 {
                    value = attribute.array[index * itemSize + component]
                } else {
                    value = attributeComponent(attribute, index, component)
                    if attribute.normalized {
                        value = MathUtils.normalize(value, attribute.array.kind)
                    }
                }
                writeComponent(&data, offset: offset, value: value, componentType: componentType)
                offset += componentSize
            }
            if offset % byteStride != 0 {
                offset += byteStride - (offset % byteStride)
            }
        }

        let viewOffset = binary.count
        processBuffer(data)
        var bufferViewDef: [String: Any] = [
            "buffer": 0,
            "byteOffset": viewOffset,
            "byteLength": byteLength,
        ]
        if let target {
            bufferViewDef["target"] = target
            if target == gltfArrayBuffer {
                bufferViewDef["byteStride"] = byteStride
            }
        }
        return appendJSON("bufferViews", bufferViewDef)
    }

    private func writeComponent(
        _ buffer: inout [UInt8],
        offset: Int,
        value: CGFloat,
        componentType: Int,
    ) {
        func store(_ raw: UInt64, bytes: Int) {
            for index in 0..<bytes {
                buffer[offset + index] = UInt8(truncatingIfNeeded: raw >> UInt64(index * 8))
            }
        }
        switch componentType {
        case gltfComponentFloat:
            store(UInt64(value.floatBitPattern), bytes: 4)
        case gltfComponentInt:
            let raw = Int32(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
            store(UInt64(UInt32(bitPattern: raw)), bytes: 4)
        case gltfComponentUnsignedInt:
            store(UInt64(UInt32(truncatingIfNeeded: Int64(value.rounded(.towardZero)))), bytes: 4)
        case gltfComponentShort:
            let raw = Int16(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
            store(UInt64(UInt16(bitPattern: raw)), bytes: 2)
        case gltfComponentUnsignedShort:
            store(UInt64(UInt16(truncatingIfNeeded: Int64(value.rounded(.towardZero)))), bytes: 2)
        case gltfComponentByte:
            let raw = Int8(truncatingIfNeeded: Int64(value.rounded(.towardZero)))
            store(UInt64(UInt8(bitPattern: raw)), bytes: 1)
        case gltfComponentUnsignedByte:
            store(UInt64(UInt8(truncatingIfNeeded: Int64(value.rounded(.towardZero)))), bytes: 1)
        default:
            break
        }
    }

    private func processBuffer(_ data: [UInt8]) {
        if json["buffers"] == nil {
            json["buffers"] = [["byteLength": 0] as [String: Any]]
        }
        binary.append(contentsOf: data)
    }

    private func processImage(_ texture: Texture) throws -> Int {
        let mimeType = gltfImageMimeType(texture)
        let key = ImageCacheKey(id: ObjectIdentifier(texture), mimeType: mimeType, flipY: texture.flipY)
        if let cached = imageCache[key] {
            return cached
        }
        guard let source = texture.image else {
            throw ExportError("GLTFExporter: No valid image data found. Unable to process texture.")
        }
        let imageData = try gltfEncodedImageData(
            from: source,
            flipY: texture.flipY,
            maxTextureSize: options.maxTextureSize,
            mimeType: mimeType,
        )
        var imageDef: [String: Any] = ["mimeType": mimeType]
        if options.binary {
            var padded = [UInt8](imageData)
            while padded.count % 4 != 0 {
                padded.append(0)
            }
            let viewOffset = binary.count
            processBuffer(padded)
            let bufferViewDef: [String: Any] = [
                "buffer": 0,
                "byteOffset": viewOffset,
                "byteLength": padded.count,
            ]
            imageDef["bufferView"] = appendJSON("bufferViews", bufferViewDef)
        } else {
            imageDef["uri"] = "data:\(mimeType);base64,\(imageData.base64EncodedString())"
        }
        let index = appendJSON("images", imageDef)
        imageCache[key] = index
        return index
    }

    private func gltfImageMimeType(_ texture: Texture) -> String {
        switch texture.userData["mimeType"] as? String {
        case "image/jpeg": "image/jpeg"
        case "image/webp": "image/webp"
        default: "image/png"
        }
    }

    private func processSampler(_ map: Texture) -> Int {
        let samplerDef: [String: Any] = [
            "magFilter": samplerFilter(map.magFilter),
            "minFilter": samplerFilter(map.minFilter),
            "wrapS": samplerWrapping(map.wrapS),
            "wrapT": samplerWrapping(map.wrapT),
        ]
        return appendJSON("samplers", samplerDef)
    }

    private func processTexture(_ map: Texture) throws -> Int {
        let key = ObjectIdentifier(map)
        if let cached = textureCache[key] {
            return cached
        }
        let mimeType = gltfImageMimeType(map)
        let imageIndex = try processImage(map)
        let samplerIndex = processSampler(map)
        var textureDef: [String: Any] = ["sampler": samplerIndex]
        if mimeType == "image/webp" {
            textureDef["extensions"] = ["EXT_texture_webp": ["source": imageIndex]]
            extensionsUsed.insert("EXT_texture_webp")
            extensionsRequired.insert("EXT_texture_webp")
        } else {
            textureDef["source"] = imageIndex
        }
        if !map.name.isEmpty {
            textureDef["name"] = map.name
        }
        let index = appendJSON("textures", textureDef)
        textureCache[key] = index
        return index
    }

    private func textureInfo(_ map: Texture) throws -> [String: Any] {
        var info: [String: Any] = [
            "index": try processTexture(map),
            "texCoord": map.channel,
        ]
        applyTextureTransform(&info, map)
        return info
    }

    private func applyTextureTransform(_ mapDef: inout [String: Any], _ texture: Texture) {
        var transformDef: [String: Any] = [:]
        var didTransform = false
        if texture.offset.x != 0 || texture.offset.y != 0 {
            transformDef["offset"] = texture.offset.toArray()
            didTransform = true
        }
        if texture.rotation != 0 {
            transformDef["rotation"] = texture.rotation
            didTransform = true
        }
        if texture.repeat.x != 1 || texture.repeat.y != 1 {
            transformDef["scale"] = texture.repeat.toArray()
            didTransform = true
        }
        if didTransform {
            var extensions = mapDef["extensions"] as? [String: Any] ?? [:]
            extensions["KHR_texture_transform"] = transformDef
            mapDef["extensions"] = extensions
            extensionsUsed.insert("KHR_texture_transform")
        }
    }

    private func processMaterial(_ material: Material, geometry: BufferGeometry?) throws -> Int? {
        if material is ShaderMaterial {
            return nil
        }
        let hasTangent = geometry?.hasAttribute("tangent") ?? false
        let hasNormalMap = (material as? MeshStandardMaterial)?.normalMap != nil
        let cacheKey = hasNormalMap ? "\(material.uuid):\(hasTangent)" : material.uuid
        if let cached = materialCache[cacheKey] {
            return cached
        }

        var materialDef: [String: Any] = [:]
        var pbr: [String: Any] = [:]

        let color = materialColor(material)
        let baseColor = [color.r, color.g, color.b, material.opacity]
        if baseColor != [1, 1, 1, 1] {
            pbr["baseColorFactor"] = baseColor
        }

        if let standard = material as? MeshStandardMaterial {
            pbr["metallicFactor"] = standard.metalness
            pbr["roughnessFactor"] = standard.roughness
        } else {
            pbr["metallicFactor"] = CGFloat(0)
            pbr["roughnessFactor"] = CGFloat(1)
        }

        if let standard = material as? MeshStandardMaterial,
            standard.metalnessMap != nil || standard.roughnessMap != nil
        {
            if let composite = try gltfMetalRoughTexture(
                metalnessMap: standard.metalnessMap,
                roughnessMap: standard.roughnessMap,
            ) {
                let compositeAccessor = try processTexture(composite)
                var info: [String: Any] = [
                    "index": compositeAccessor,
                    "texCoord": composite.channel,
                ]
                applyTextureTransform(&info, composite)
                pbr["metallicRoughnessTexture"] = info
            }
        }

        if let map = materialBaseColorMap(material) {
            pbr["baseColorTexture"] = try textureInfo(map)
        }

        if let emissive = materialEmissiveInfo(material) {
            let maxComponent = max(emissive.color.r, max(emissive.color.g, emissive.color.b))
            if maxComponent > 0 {
                materialDef["emissiveFactor"] = emissive.color.toArray()
            }
            if let emissiveMap = emissive.map {
                materialDef["emissiveTexture"] = try textureInfo(emissiveMap)
            }
            if material is MeshStandardMaterial, emissive.intensity != 1 {
                addMaterialExtension(
                    "KHR_materials_emissive_strength",
                    ["emissiveStrength": emissive.intensity],
                    to: &materialDef,
                )
            }
        }

        if let standard = material as? MeshStandardMaterial, let normalMap = standard.normalMap {
            var info: [String: Any] = [
                "index": try processTexture(normalMap),
                "texCoord": normalMap.channel,
            ]
            if abs(standard.normalScale.x) != 1 {
                info["scale"] = abs(standard.normalScale.x)
            }
            applyTextureTransform(&info, normalMap)
            materialDef["normalTexture"] = info
        }

        if let aoMap = materialOcclusionMap(material) {
            var info = try textureInfo(aoMap.map)
            if aoMap.intensity != 1 {
                info["strength"] = aoMap.intensity
            }
            materialDef["occlusionTexture"] = info
        }

        if let physical = material as? MeshPhysicalMaterial {
            if physical.clearcoat != 0 {
                var clearcoatDef: [String: Any] = ["clearcoatFactor": physical.clearcoat]
                if let map = physical.clearcoatMap {
                    clearcoatDef["clearcoatTexture"] = try textureInfo(map)
                }
                clearcoatDef["clearcoatRoughnessFactor"] = physical.clearcoatRoughness
                if let map = physical.clearcoatRoughnessMap {
                    clearcoatDef["clearcoatRoughnessTexture"] = try textureInfo(map)
                }
                if let map = physical.clearcoatNormalMap {
                    var info = try textureInfo(map)
                    if physical.clearcoatNormalScale.x != 1 {
                        info["scale"] = physical.clearcoatNormalScale.x
                    }
                    clearcoatDef["clearcoatNormalTexture"] = info
                }
                addMaterialExtension("KHR_materials_clearcoat", clearcoatDef, to: &materialDef)
            }
            if physical.transmission != 0 {
                var transmissionDef: [String: Any] = ["transmissionFactor": physical.transmission]
                if let map = physical.transmissionMap {
                    transmissionDef["transmissionTexture"] = try textureInfo(map)
                }
                addMaterialExtension("KHR_materials_transmission", transmissionDef, to: &materialDef)
            }
        }

        if material.transparent {
            materialDef["alphaMode"] = "BLEND"
        } else if material.alphaTest > 0 {
            materialDef["alphaMode"] = "MASK"
            materialDef["alphaCutoff"] = material.alphaTest
        }

        if material.side == DoubleSide {
            materialDef["doubleSided"] = true
        }
        if !material.name.isEmpty {
            materialDef["name"] = material.name
        }
        serializeUserData(material.userData, into: &materialDef, name: material.name)

        if material is MeshBasicMaterial {
            addMaterialExtension("KHR_materials_unlit", [:], to: &materialDef)
            pbr["metallicFactor"] = CGFloat(0)
            pbr["roughnessFactor"] = CGFloat(0.9)
        }

        materialDef["pbrMetallicRoughness"] = pbr
        let index = appendJSON("materials", materialDef)
        materialCache[cacheKey] = index
        return index
    }

    private func addMaterialExtension(_ name: String, _ value: [String: Any], to materialDef: inout [String: Any]) {
        var extensions = materialDef["extensions"] as? [String: Any] ?? [:]
        extensions[name] = value
        materialDef["extensions"] = extensions
        extensionsUsed.insert(name)
    }

    private func processCamera(_ camera: Camera) throws -> Int {
        var cameraDef: [String: Any] = [:]
        if let orthographic = camera as? OrthographicCamera {
            cameraDef["type"] = "orthographic"
            cameraDef["orthographic"] = [
                "xmag": orthographic.right,
                "ymag": orthographic.top,
                "zfar": orthographic.far <= 0 ? CGFloat(0.001) : orthographic.far,
                "znear": orthographic.near < 0 ? CGFloat(0) : orthographic.near,
            ]
        } else if let perspective = camera as? PerspectiveCamera {
            cameraDef["type"] = "perspective"
            cameraDef["perspective"] = [
                "aspectRatio": perspective.aspect,
                "yfov": MathUtils.DEG2RAD * perspective.fov,
                "zfar": perspective.far <= 0 ? CGFloat(0.001) : perspective.far,
                "znear": perspective.near < 0 ? CGFloat(0) : perspective.near,
            ]
        } else {
            cameraDef["type"] = "perspective"
            cameraDef["perspective"] = [
                "aspectRatio": CGFloat(1),
                "yfov": MathUtils.DEG2RAD * 50,
                "zfar": CGFloat(2000),
                "znear": CGFloat(0.1),
            ]
        }
        if !camera.name.isEmpty {
            cameraDef["name"] = camera.type
        }
        return appendJSON("cameras", cameraDef)
    }

    private func writeLightNode(_ object: Object3D, into nodeDef: inout [String: Any]) {
        let lightDef: [String: Any]?
        if let light = object as? DirectionalLight {
            lightDef = makeLightDef(light, type: "directional", distance: nil, spot: nil)
        } else if let light = object as? PointLight {
            lightDef = makeLightDef(light, type: "point", distance: light.distance, spot: nil)
        } else if let light = object as? SpotLight {
            lightDef = makeLightDef(
                light,
                type: "spot",
                distance: light.distance,
                spot: [
                    "innerConeAngle": (1 - light.penumbra) * light.angle,
                    "outerConeAngle": light.angle,
                ],
            )
        } else {
            return
        }
        guard let lightDef else { return }
        var extensions = json["extensions"] as? [String: Any] ?? [:]
        var lightExtension = extensions["KHR_lights_punctual"] as? [String: Any] ?? [:]
        var lights = lightExtension["lights"] as? [[String: Any]] ?? []
        lights.append(lightDef)
        let lightIndex = lights.count - 1
        lightExtension["lights"] = lights
        extensions["KHR_lights_punctual"] = lightExtension
        json["extensions"] = extensions

        var nodeExtensions = nodeDef["extensions"] as? [String: Any] ?? [:]
        nodeExtensions["KHR_lights_punctual"] = ["light": lightIndex]
        nodeDef["extensions"] = nodeExtensions
        extensionsUsed.insert("KHR_lights_punctual")
    }

    private func makeLightDef(
        _ light: Light,
        type: String,
        distance: CGFloat?,
        spot: [String: Any]?,
    ) -> [String: Any] {
        var lightDef: [String: Any] = [
            "type": type,
            "color": light.color.toArray(),
            "intensity": light.intensity,
        ]
        if !light.name.isEmpty {
            lightDef["name"] = light.name
        }
        if let distance, distance > 0 {
            lightDef["range"] = distance
        }
        if let spot {
            lightDef["spot"] = spot
        }
        return lightDef
    }

    private func processAnimation(_ clip: AnimationClip, root: Object3D) throws {
        var animations = json["animations"] as? [[String: Any]] ?? []
        var samplers: [[String: Any]] = []
        var channels: [[String: Any]] = []

        for track in mergedMorphTargetTracks(clip, root: root) {
            guard let binding = try? PropertyBinding.parseTrackName(track.name) else { continue }
            var trackNode = PropertyBinding.findNode(root, binding.nodeName)
            if binding.objectName == "bones" {
                if let skinned = trackNode as? SkinnedMesh, let boneName = binding.objectIndex {
                    trackNode = skinned.skeleton.getBoneByName(boneName)
                } else {
                    trackNode = nil
                }
            }
            guard let trackNode else { continue }

            let path: String
            switch binding.propertyName {
            case "position": path = "translation"
            case "scale": path = "scale"
            case "quaternion": path = "rotation"
            case "morphTargetInfluences": path = "weights"
            default: continue
            }
            guard let nodeIndex = nodeMap[ObjectIdentifier(trackNode)] else { continue }
            guard !track.times.isEmpty, let values = animationTrackValues(track) else { continue }
            let times = track.times
            let outputItemSize = values.count / times.count
            guard outputItemSize > 0 else { continue }
            var effectiveItemSize = outputItemSize
            if path == "weights", let targetCount = morphInfluences(for: trackNode)?.count, targetCount > 0 {
                guard outputItemSize % targetCount == 0 else { continue }
                effectiveItemSize = outputItemSize / targetCount
            }

            let inputAccessor = try processAccessor(Float32BufferAttribute(times, 1))
            guard let inputAccessor else { continue }
            let outputBuffer = Float32BufferAttribute(values, effectiveItemSize)
            guard let outputAccessor = try processAccessor(outputBuffer) else { continue }

            let interpolation: String
            if track.getInterpolation() == InterpolateDiscrete {
                interpolation = "STEP"
            } else {
                interpolation = "LINEAR"
            }
            samplers.append([
                "input": inputAccessor,
                "output": outputAccessor,
                "interpolation": interpolation,
            ])
            channels.append([
                "sampler": samplers.count - 1,
                "target": [
                    "node": nodeIndex,
                    "path": path,
                ],
            ])
        }

        var animationDef: [String: Any] = [
            "name": clip.name.isEmpty ? "clip_\(animations.count)" : clip.name,
            "samplers": samplers,
            "channels": channels,
        ]
        serializeUserData(clip.userData, into: &animationDef, name: clip.name)
        animations.append(animationDef)
        json["animations"] = animations
    }

    private func animationTrackValues(_ track: KeyframeTrack) -> [CGFloat]? {
        if let track = track as? VectorKeyframeTrack { return track.values }
        if let track = track as? QuaternionKeyframeTrack { return track.values }
        if let track = track as? NumberKeyframeTrack { return track.values }
        if let track = track as? ColorKeyframeTrack { return track.values }
        if let track = track as? BooleanKeyframeTrack { return track.values.map { $0 ? 1 : 0 } }
        return nil
    }

    private func morphInfluences(for object: Object3D) -> [CGFloat]? {
        if let mesh = object as? Mesh { return mesh.morphTargetInfluences }
        if let points = object as? Points { return points.morphTargetInfluences }
        return nil
    }

    private func morphDictionary(for object: Object3D) -> [String: Int]? {
        if let mesh = object as? Mesh { return mesh.morphTargetDictionary }
        if let points = object as? Points { return points.morphTargetDictionary }
        return nil
    }

    private func mergedMorphTargetTracks(_ clip: AnimationClip, root: Object3D) -> [KeyframeTrack] {
        var result: [KeyframeTrack] = []
        var groups: [ObjectIdentifier: (node: Object3D, tracks: [(targetIndex: Int, track: KeyframeTrack)])] = [:]
        var order: [ObjectIdentifier] = []
        for track in clip.tracks {
            guard let binding = try? PropertyBinding.parseTrackName(track.name),
                binding.propertyName == "morphTargetInfluences",
                let targetName = binding.propertyIndex
            else {
                result.append(track)
                continue
            }
            guard let node = PropertyBinding.findNode(root, binding.nodeName),
                let influences = morphInfluences(for: node), !influences.isEmpty,
                let dictionary = morphDictionary(for: node),
                let targetIndex = dictionary[targetName], targetIndex < influences.count,
                let values = animationTrackValues(track), values.count == track.times.count
            else {
                continue
            }
            let key = ObjectIdentifier(node)
            if groups[key] == nil {
                groups[key] = (node, [])
                order.append(key)
            }
            groups[key]?.tracks.append((targetIndex, track))
        }

        for key in order {
            guard let group = groups[key], let first = group.tracks.first?.track,
                let targetCount = morphInfluences(for: group.node)?.count, targetCount > 0
            else { continue }
            let times = first.times
            guard !times.isEmpty else { continue }
            let compatible = group.tracks.allSatisfy { entry in
                entry.track.times == times && animationTrackValues(entry.track)?.count == times.count
            }
            guard compatible else { continue }
            var merged = [CGFloat](repeating: 0, count: times.count * targetCount)
            for entry in group.tracks {
                guard let values = animationTrackValues(entry.track) else { continue }
                for (index, value) in values.enumerated() {
                    merged[index * targetCount + entry.targetIndex] = value
                }
            }
            let nodeName = group.node.name.isEmpty ? group.node.uuid : group.node.name
            result.append(NumberKeyframeTrack("\(nodeName).morphTargetInfluences", times, merged))
        }
        return result
    }

    private func processSkin(_ object: SkinnedMesh) throws {
        guard let nodeIndex = nodeMap[ObjectIdentifier(object)] else { return }
        let skeleton = object.skeleton
        guard let rootJoint = skeleton.bones.first else { return }
        var joints: [Int] = []
        var inverseValues: [CGFloat] = []
        for (index, bone) in skeleton.bones.enumerated() {
            guard let boneNode = nodeMap[ObjectIdentifier(bone)] else { continue }
            joints.append(boneNode)
            var inverse = index < skeleton.boneInverses.count ? skeleton.boneInverses[index] : Matrix4()
            inverse.multiply(object.bindMatrix)
            var values = [CGFloat](repeating: 0, count: 16)
            inverse.toArray(&values, 0)
            inverseValues.append(contentsOf: values)
        }
        guard !joints.isEmpty else { return }
        guard let matricesAccessor = try processAccessor(Float32BufferAttribute(inverseValues, 16)) else {
            return
        }
        var skinDef: [String: Any] = [
            "inverseBindMatrices": matricesAccessor,
            "joints": joints,
        ]
        if let rootIndex = nodeMap[ObjectIdentifier(rootJoint)] {
            skinDef["skeleton"] = rootIndex
        }
        let skinIndex = appendJSON("skins", skinDef)
        guard var nodeDef = (json["nodes"] as? [[String: Any]])?[nodeIndex] else { return }
        nodeDef["skin"] = skinIndex
        updateJSON("nodes", at: nodeIndex, with: nodeDef)
    }

    private func serializeUserData(_ userData: [String: Any], into objectDef: inout [String: Any], name: String) {
        guard !userData.isEmpty else { return }
        guard let data = try? JSONSerialization.data(withJSONObject: userData),
            var jsonObject = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        else {
            return
        }
        if options.includeCustomExtensions,
            let gltfExtensions = jsonObject["gltfExtensions"] as? [String: Any]
        {
            var extensions = objectDef["extensions"] as? [String: Any] ?? [:]
            for (key, value) in gltfExtensions {
                extensions[key] = value
                extensionsUsed.insert(key)
            }
            objectDef["extensions"] = extensions
            jsonObject.removeValue(forKey: "gltfExtensions")
        }
        if !jsonObject.isEmpty {
            objectDef["extras"] = jsonObject
        }
    }

    private func appendJSON(_ key: String, _ value: [String: Any]) -> Int {
        var array = json[key] as? [[String: Any]] ?? []
        array.append(value)
        json[key] = array
        return array.count - 1
    }

    private func updateJSON(_ key: String, at index: Int, with value: [String: Any]) {
        guard var array = json[key] as? [[String: Any]], index < array.count else { return }
        array[index] = value
        json[key] = array
    }

    private func isIdentityMatrix(_ matrix: Matrix4) -> Bool {
        let elements = matrix.elements
        return elements == [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
    }

    private func materialColor(_ material: Material) -> Color {
        if let material = material as? MeshStandardMaterial { return material.color }
        if let material = material as? MeshBasicMaterial { return material.color }
        if let material = material as? MeshLambertMaterial { return material.color }
        if let material = material as? MeshPhongMaterial { return material.color }
        if let material = material as? MeshToonMaterial { return material.color }
        if let material = material as? MeshMatcapMaterial { return material.color }
        if let material = material as? PointsMaterial { return material.color }
        if let material = material as? LineBasicMaterial { return material.color }
        if let material = material as? SpriteMaterial { return material.color }
        if let material = material as? ShadowMaterial { return material.color }
        return Color(1, 1, 1)
    }

    private func materialBaseColorMap(_ material: Material) -> Texture? {
        if let material = material as? MeshStandardMaterial { return material.map }
        if let material = material as? MeshBasicMaterial { return material.map }
        if let material = material as? MeshLambertMaterial { return material.map }
        if let material = material as? MeshPhongMaterial { return material.map }
        if let material = material as? MeshToonMaterial { return material.map }
        if let material = material as? MeshMatcapMaterial { return material.map }
        if let material = material as? PointsMaterial { return material.map }
        if material is LineBasicMaterial { return nil }
        if let material = material as? SpriteMaterial { return material.map }
        return nil
    }

    private func materialEmissiveInfo(_ material: Material) -> (color: Color, map: Texture?, intensity: CGFloat)? {
        if let material = material as? MeshStandardMaterial {
            return (material.emissive, material.emissiveMap, material.emissiveIntensity)
        }
        if let material = material as? MeshPhongMaterial {
            return (material.emissive, material.emissiveMap, material.emissiveIntensity)
        }
        if let material = material as? MeshLambertMaterial {
            return (material.emissive, material.emissiveMap, material.emissiveIntensity)
        }
        return nil
    }

    private func materialOcclusionMap(_ material: Material) -> (map: Texture, intensity: CGFloat)? {
        if let material = material as? MeshStandardMaterial, let map = material.aoMap {
            return (map, material.aoMapIntensity)
        }
        if let material = material as? MeshBasicMaterial, let map = material.aoMap {
            return (map, material.aoMapIntensity)
        }
        return nil
    }

    private func materialWireframe(_ material: Material) -> Bool {
        if let material = material as? MeshBasicMaterial { return material.wireframe }
        if let material = material as? MeshStandardMaterial { return material.wireframe }
        if let material = material as? MeshLambertMaterial { return material.wireframe }
        if let material = material as? MeshPhongMaterial { return material.wireframe }
        if let material = material as? MeshToonMaterial { return material.wireframe }
        if let material = material as? MeshMatcapMaterial { return material.wireframe }
        return false
    }

    private func samplerFilter(_ filter: TextureFilter) -> Int {
        switch filter {
        case .nearest: 9728
        case .linear: 9729
        case .nearestMipmapNearest: 9984
        case .linearMipmapNearest: 9985
        case .nearestMipmapLinear: 9986
        case .linearMipmapLinear: 9987
        }
    }

    private func samplerWrapping(_ wrapping: TextureWrapping) -> Int {
        switch wrapping {
        case .repeatMode: 10497
        case .clampToEdge: 33071
        case .mirroredRepeat: 33648
        }
    }
}
