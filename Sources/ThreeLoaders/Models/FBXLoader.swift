import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

private struct FBXConnectionEdge {
    let id: Int
    let relationship: String?
}

private struct FBXConnections {
    var parents: [Int: [FBXConnectionEdge]] = [:]
    var children: [Int: [FBXConnectionEdge]] = [:]

    mutating func add(childID: Int, parentID: Int, relationship: String?) {
        parents[childID, default: []].append(FBXConnectionEdge(id: parentID, relationship: relationship))
        children[parentID, default: []].append(FBXConnectionEdge(id: childID, relationship: relationship))
    }
}

private struct FBXLayerData {
    let buffer: [Double]
    let indices: [Int]?
    let mapping: String
    let reference: String
    let components: Int

    func sample(
        polygonVertexIndex: Int,
        polygonIndex: Int,
        vertexIndex: Int,
    ) -> [Double] {
        var index: Int
        switch mapping {
        case "ByPolygonVertex":
            index = polygonVertexIndex
        case "ByPolygon":
            index = polygonIndex
        case "ByVertice", "ByVertex":
            index = vertexIndex
        case "AllSame":
            index = 0
        default:
            index = polygonVertexIndex
        }
        if reference == "IndexToDirect", let indices, index >= 0, index < indices.count {
            index = indices[index]
        }
        let start = index * components
        guard start >= 0, start + components <= buffer.count else {
            return [Double](repeating: 0, count: components)
        }
        return Array(buffer[start..<(start + components)])
    }
}

private struct FBXTransformData {
    var translation: [Double]?
    var rotation: [Double]?
    var scale: [Double]?
    var preRotation: [Double]?
    var postRotation: [Double]?
    var rotationOffset: [Double]?
    var rotationPivot: [Double]?
    var scalingOffset: [Double]?
    var scalingPivot: [Double]?
    var eulerOrder: EulerOrder = .zyx
}

private struct FBXCurveData {
    let times: [CGFloat]
    let values: [CGFloat]
}

/// A loader for the FBX format.
///
/// Binary FBX version 6400 and later and ASCII FBX version 7000 and later are
/// supported. The loader parses object connections, model hierarchy, mesh
/// geometry with polygon triangulation, normals, UV sets, vertex colors,
/// material indices, `MeshStandardMaterial` parameters, texture file metadata,
/// and transform animation curves. Skinning clusters, morph targets, and NURBS
/// geometry are not converted.
///
/// ```js
/// const loader = new FBXLoader();
/// const object = await loader.loadAsync( 'models/fbx/stanford-bunny.fbx' );
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = FBXLoader()
/// let object = try await loader.loadAsync("models/fbx/stanford-bunny.fbx")
/// scene.add(object)
/// ```
@MainActor
open class FBXLoader: Loader {
    /// Whether animation clips are trimmed to their animation stack range.
    public var trimAnimationClips: Bool = false

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading an FBX file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.fbx', ( group ) => scene.add( group ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.fbx") { group in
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

    /// Loads an FBX file asynchronously through the untyped loader interface.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadGroupAsync(url, onProgress: onProgress)
    }

    /// Loads an FBX file asynchronously.
    ///
    /// ```js
    /// const object = await loader.loadAsync( 'model.fbx' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.loadAsync("model.fbx")
    /// ```
    public func loadAsync(_ url: String) async throws -> Group {
        try await loadGroupAsync(url, onProgress: nil)
    }

    /// Loads an FBX file asynchronously while reporting progress.
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> Group {
        try await loadGroupAsync(url, onProgress: onProgress)
    }

    /// Parses FBX bytes and returns the resulting group.
    ///
    /// ```js
    /// const object = loader.parse( arrayBuffer, 'models/fbx/' );
    /// ```
    ///
    /// ```swift
    /// let object = try loader.parse(data, "models/fbx/")
    /// ```
    public func parse(_ data: Data, _ path: String = "") throws -> Group {
        let bytes = [UInt8](data)
        guard bytes.count >= 20 else {
            throw LoaderError("FBXLoader: Unknown format.")
        }
        let rootNodes: [FBXNode]
        if Array(bytes[0..<min(bytes.count, 21)]) == Array("Kaydara FBX Binary  \0".utf8) {
            rootNodes = try FBXBinaryParser.parse(data)
        } else {
            guard let text = String(data: data, encoding: .utf8) else {
                throw LoaderError("FBXLoader: Unknown format.")
            }
            guard let version = FBXTextParser.version(in: text) else {
                throw LoaderError("FBXLoader: Cannot find the version number for the file given.")
            }
            guard version >= 7000 else {
                throw LoaderError("FBXLoader: FBX version not supported, FileVersion: \(version).")
            }
            guard text.contains("Objects:") || text.contains("FBXHeaderExtension:") || text.contains("GlobalSettings:")
            else {
                throw LoaderError("FBXLoader: Unknown format.")
            }
            rootNodes = try FBXTextParser.parse(text)
        }
        let builder = FBXSceneBuilder(rootNodes: rootNodes, path: path, trimAnimationClips: trimAnimationClips)
        return try builder.build()
    }

    /// Parses ASCII FBX text and returns the resulting group.
    public func parse(_ text: String, _ path: String = "") throws -> Group {
        try parse(Data(text.utf8), path)
    }

    /// Parses FBX data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            return try? parse(data, "")
        }
        if let text = data as? String {
            return try? parse(text, "")
        }
        return nil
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
            throw LoaderError("FBXLoader: No group was produced for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Group) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let basePath = path.isEmpty ? LoaderUtils.extractUrlBase(url) : path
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
                    let error = LoaderError("FBXLoader: Expected binary FBX data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data, basePath))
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

@MainActor
private final class FBXSceneBuilder {
    private let rootNodes: [FBXNode]
    private let path: String
    private let trimAnimationClips: Bool
    private var connections = FBXConnections()
    private var objectsByType: [String: [Int: FBXNode]] = [:]
    private var objectOrder: [String: [Int]] = [:]
    private var materialMap: [Int: Material] = [:]
    private var textureFiles: [Int: String] = [:]
    private var defaultMaterial: MeshStandardMaterial?
    private var modelNodes: [Int: FBXNode] = [:]
    private var modelObjects: [Int: Object3D] = [:]

    init(rootNodes: [FBXNode], path: String, trimAnimationClips: Bool) {
        self.rootNodes = rootNodes
        self.path = path
        self.trimAnimationClips = trimAnimationClips
    }

    func build() throws -> Group {
        parseObjects()
        try parseConnections()
        parseTextures()
        parseMaterials()
        let scene = try buildScene()
        let animations = parseAnimations()
        var result = scene
        if scene.children.count == 1,
            let child = scene.children.first as? Group
        {
            result = child
        }
        result.animations = animations.map { $0 as Any }
        applyGlobalSettings(to: result)
        return result
    }

    private func parseObjects() {
        guard let objects = rootNodes.first(where: { $0.name == "Objects" }) else { return }
        for child in objects.children {
            guard let id = child.id else { continue }
            objectsByType[child.name, default: [:]][id] = child
            objectOrder[child.name, default: []].append(id)
        }
    }

    private func parseConnections() throws {
        guard let node = rootNodes.first(where: { $0.name == "Connections" }) else { return }
        for connection in node.children(named: "C") {
            guard connection.properties.count >= 3,
                let childID = connection.properties[1].intValue,
                let parentID = connection.properties[2].intValue
            else { continue }
            let relationship =
                connection.properties.count > 3
                ? connection.properties[3].stringValue
                : nil
            connections.add(childID: childID, parentID: parentID, relationship: relationship)
        }
    }

    private func parseTextures() {
        guard let textures = objectsByType["Texture"] else { return }
        for (id, node) in textures {
            let relative = node.childString("RelativeFilename")
            let file = node.childString("FileName")
            if let name = relative, !name.isEmpty {
                textureFiles[id] = name
            } else if let name = file, !name.isEmpty {
                textureFiles[id] = name
            }
        }
    }

    private func parseMaterials() {
        guard let materials = objectsByType["Material"] else { return }
        for id in objectOrder["Material"] ?? [] {
            guard let node = materials[id] else { continue }
            let props = node.properties70
            let material = MeshStandardMaterial()
            material.name = node.attrName ?? ""
            let shading = node.child("ShadingModel")?.properties.first?.stringValue ?? "phong"
            material.userData["fbxShadingModel"] = shading

            if let color = colorComponents(props, ["Diffuse", "DiffuseColor"]) {
                material.color = makeColor(color)
            }
            if let color = colorComponents(props, ["Emissive", "EmissiveColor"]) {
                material.emissive = makeColor(color)
            }
            if let factor = props["EmissiveFactor"]?.double {
                material.emissiveIntensity = CGFloat(factor)
            }
            if let specular = colorComponents(props, ["Specular", "SpecularColor"]) {
                material.userData["fbxSpecularColor"] = specular.map { CGFloat($0) }
            }

            var opacity: CGFloat = 1 - CGFloat(props["TransparencyFactor"]?.double ?? 0)
            if opacity == 1 || opacity == 0 {
                if let explicit = props["Opacity"]?.double {
                    opacity = CGFloat(explicit)
                } else {
                    opacity = 1
                }
            }
            material.opacity = opacity
            material.transparent = opacity < 1

            if let shininess = props["Shininess"]?.double ?? props["ShininessExponent"]?.double {
                material.roughness = max(0, min(1, 1 - CGFloat(shininess) / 100))
            }

            var maps: [String: String] = [:]
            for edge in connections.children[id] ?? [] {
                guard let fileName = textureFiles[edge.id] else { continue }
                let key = edge.relationship ?? "DiffuseColor"
                maps[key] = fileName
            }
            if !maps.isEmpty {
                material.userData["fbxTextures"] = maps
            }
            materialMap[id] = material
        }
    }

    private func colorComponents(
        _ props: [String: FBXPropertyEntry],
        _ names: [String],
    ) -> [Double]? {
        for name in names {
            if let components = props[name]?.doubles, components.count >= 3 {
                return Array(components.prefix(3))
            }
        }
        return nil
    }

    private func makeColor(_ components: [Double]) -> Color {
        var color = Color()
        color.setRGB(
            CGFloat(components[0]),
            CGFloat(components[1]),
            CGFloat(components[2]),
            SRGBColorSpace,
        )
        return color
    }

    private func buildScene() throws -> Group {
        let scene = Group()
        let models = objectsByType["Model"] ?? [:]

        for id in (objectOrder["Model"] ?? []).sorted() {
            guard let node = models[id] else { continue }
            modelNodes[id] = node
            let object: Object3D
            switch node.attrType ?? "Null" {
            case "Mesh":
                object = try createMesh(modelNode: node, id: id)
            case "LimbNode", "Root":
                object = Bone()
            case "Camera":
                object = PerspectiveCamera(45, 1, 1, 1000)
            case "Light":
                object = PointLight()
            default:
                object = Group()
            }
            if let rawName = node.attrName, !rawName.isEmpty {
                object.name = PropertyBinding.sanitizeNodeName(rawName)
                object.userData["originalName"] = rawName
            }
            object.userData["fbxID"] = id
            object.userData["fbxType"] = node.attrType ?? ""
            let local = modelTransformData(node, geometric: false)
            var matrix = makeTransformMatrix(local)
            var position = Vector3()
            var quaternion = Quaternion()
            var scale = Vector3(1, 1, 1)
            matrix.decompose(&position, &quaternion, &scale)
            object.position = position
            object.quaternion = quaternion
            object.scale = scale
            modelObjects[id] = object
        }

        for id in (objectOrder["Model"] ?? []).sorted() {
            guard let object = modelObjects[id] else { continue }
            var hasParent = false
            for edge in connections.parents[id] ?? [] {
                if let parent = modelObjects[edge.id], edge.id != id {
                    parent.add(object)
                    hasParent = true
                    break
                }
            }
            if !hasParent {
                scene.add(object)
            }
        }

        if let ambient = ambientLight() {
            scene.add(ambient)
        }
        return scene
    }

    private func ambientLight() -> AmbientLight? {
        guard let global = rootNodes.first(where: { $0.name == "GlobalSettings" }) else { return nil }
        let props = global.properties70
        guard let color = colorComponents(props, ["AmbientColor"]) else { return nil }
        if color[0] == 0, color[1] == 0, color[2] == 0 { return nil }
        let light = AmbientLight()
        light.color = makeColor(color)
        return light
    }

    private func applyGlobalSettings(to group: Group) {
        guard let global = rootNodes.first(where: { $0.name == "GlobalSettings" }) else { return }
        let props = global.properties70
        let upAxis = global.child("UpAxis")?.singleDouble ?? props["UpAxis"]?.double
        if let upAxis, Int(upAxis) == 2 {
            group.rotation = Euler(-CGFloat.pi / 2, 0, 0)
        }
        if let unit = props["UnitScaleFactor"]?.double {
            group.userData["unitScaleFactor"] = unit
        }
    }

    private func defaultStandardMaterial() -> MeshStandardMaterial {
        if let defaultMaterial {
            return defaultMaterial
        }
        let material = MeshStandardMaterial()
        material.name = Loader.DEFAULT_MATERIAL_NAME
        material.color = Color(0xcccccc)
        defaultMaterial = material
        return material
    }

    private func createMesh(modelNode: FBXNode, id: Int) throws -> Object3D {
        var geometry: BufferGeometry?
        var materials: [Material] = []

        for edge in connections.children[id] ?? [] {
            if let geometryNode = objectsByType["Geometry"]?[edge.id] {
                geometry = try buildGeometry(geometryNode, modelNode: modelNode)
            }
            if let material = materialMap[edge.id] {
                materials.append(material)
            }
        }

        let finalGeometry = geometry ?? BufferGeometry()
        let fallback = defaultStandardMaterial()
        if materials.isEmpty {
            materials.append(fallback)
        }
        if finalGeometry.getAttribute("color") != nil {
            for material in materials {
                material.vertexColors = true
            }
        }
        if !finalGeometry.groups.isEmpty {
            var needsDefault = false
            var groups = finalGeometry.groups
            for index in 0..<groups.count
            where groups[index].materialIndex < 0 || groups[index].materialIndex >= materials.count {
                groups[index].materialIndex = materials.count
                needsDefault = true
            }
            if needsDefault {
                materials.append(fallback)
                finalGeometry.groups = groups
            }
        }
        let mesh = Mesh(finalGeometry, materials[0])
        if materials.count > 1 {
            mesh.materialArray = materials
        }
        if modelNode.attrName == nil {
            mesh.name = ""
        }
        return mesh
    }

    private func parseLayer(
        _ node: FBXNode?,
        dataKey: String,
        indexKeys: [String],
        components: Int,
    ) -> FBXLayerData? {
        guard let node else { return nil }
        let buffer = node.child(dataKey)?.arrayDouble ?? []
        guard !buffer.isEmpty else { return nil }
        var indices: [Int]?
        for key in indexKeys {
            if let values = node.child(key)?.arrayInt, !values.isEmpty {
                indices = values
                break
            }
        }
        let mapping = node.child("MappingInformationType")?.properties.first?.stringValue ?? "ByPolygonVertex"
        let reference = node.child("ReferenceInformationType")?.properties.first?.stringValue ?? "Direct"
        return FBXLayerData(
            buffer: buffer,
            indices: indices,
            mapping: mapping,
            reference: reference,
            components: components,
        )
    }

    private struct FaceCorner {
        let vertexIndex: Int
        let normal: [Double]?
        let color: [Double]?
        let uvs: [[Double]?]?
    }

    private func buildGeometry(_ geometryNode: FBXNode, modelNode: FBXNode) throws -> BufferGeometry {
        let vertexPositions = geometryNode.child("Vertices")?.arrayDouble ?? []
        let polygonIndices = geometryNode.child("PolygonVertexIndex")?.arrayInt ?? []
        guard vertexPositions.count >= 3, vertexPositions.count % 3 == 0 else {
            throw LoaderError("FBXLoader: Geometry has no valid vertex positions.")
        }
        let vertexCount = vertexPositions.count / 3
        let normalLayer = parseLayer(
            geometryNode.child("LayerElementNormal"),
            dataKey: "Normals",
            indexKeys: ["NormalsIndex", "NormalIndex"],
            components: 3,
        )
        let uvLayers: [FBXLayerData] = geometryNode.children(named: "LayerElementUV").compactMap {
            parseLayer($0, dataKey: "UV", indexKeys: ["UVIndex"], components: 2)
        }
        let colorLayer = parseLayer(
            geometryNode.child("LayerElementColor"),
            dataKey: "Colors",
            indexKeys: ["ColorIndex"],
            components: 3,
        )
        let materialLayer = parseLayer(
            geometryNode.child("LayerElementMaterial"),
            dataKey: "Materials",
            indexKeys: [],
            components: 1,
        )

        var positions: [CGFloat] = []
        var normals: [CGFloat] = []
        var colors: [CGFloat] = []
        var uvs: [[CGFloat]] = Array(repeating: [], count: min(uvLayers.count, 2))
        var triangleMaterials: [Int] = []
        let materialMapping = materialLayer?.mapping ?? "AllSame"
        let collectMaterialIndices = materialLayer != nil && materialMapping != "AllSame"

        var faceCorners: [FaceCorner] = []
        var polygonIndex = 0
        var cornerIndex = 0
        var triangleCount = 0

        for rawIndex in polygonIndices {
            var vertexIndex = rawIndex
            var endOfFace = false
            if rawIndex < 0 {
                vertexIndex = rawIndex ^ -1
                endOfFace = true
            }
            guard vertexIndex >= 0, vertexIndex < vertexCount else {
                throw LoaderError("FBXLoader: PolygonVertexIndex references a missing vertex.")
            }
            let normal: [Double]? = normalLayer?.sample(
                polygonVertexIndex: cornerIndex,
                polygonIndex: polygonIndex,
                vertexIndex: vertexIndex,
            )
            let color: [Double]? = colorLayer?.sample(
                polygonVertexIndex: cornerIndex,
                polygonIndex: polygonIndex,
                vertexIndex: vertexIndex,
            )
            var cornerUVs: [[Double]?]?
            if !uvLayers.isEmpty {
                var values: [[Double]?] = []
                for layer in uvLayers.prefix(2) {
                    values.append(
                        layer.sample(
                            polygonVertexIndex: cornerIndex,
                            polygonIndex: polygonIndex,
                            vertexIndex: vertexIndex,
                        )
                    )
                }
                cornerUVs = values
            }
            faceCorners.append(
                FaceCorner(
                    vertexIndex: vertexIndex,
                    normal: normal,
                    color: color,
                    uvs: cornerUVs,
                )
            )
            cornerIndex += 1

            if endOfFace {
                let materialIndex: Int
                if collectMaterialIndices, let materialLayer {
                    let sampled = materialLayer.sample(
                        polygonVertexIndex: cornerIndex - 1,
                        polygonIndex: polygonIndex,
                        vertexIndex: vertexIndex,
                    )
                    materialIndex = max(Int(sampled.first ?? 0), 0)
                } else {
                    materialIndex = 0
                }
                if faceCorners.count >= 3 {
                    for offset in 1..<(faceCorners.count - 1) {
                        let triangle = [faceCorners[0], faceCorners[offset], faceCorners[offset + 1]]
                        for corner in triangle {
                            let base = corner.vertexIndex * 3
                            positions.append(CGFloat(vertexPositions[base]))
                            positions.append(CGFloat(vertexPositions[base + 1]))
                            positions.append(CGFloat(vertexPositions[base + 2]))
                            if let normal = corner.normal, normal.count >= 3 {
                                normals.append(CGFloat(normal[0]))
                                normals.append(CGFloat(normal[1]))
                                normals.append(CGFloat(normal[2]))
                            }
                            if let color = corner.color, color.count >= 3 {
                                colors.append(CGFloat(color[0]))
                                colors.append(CGFloat(color[1]))
                                colors.append(CGFloat(color[2]))
                            }
                            if let cornerUVs = corner.uvs {
                                for layer in 0..<uvs.count {
                                    if layer < cornerUVs.count, let uv = cornerUVs[layer], uv.count >= 2 {
                                        uvs[layer].append(CGFloat(uv[0]))
                                        uvs[layer].append(CGFloat(uv[1]))
                                    } else {
                                        uvs[layer].append(0)
                                        uvs[layer].append(0)
                                    }
                                }
                            }
                        }
                        if collectMaterialIndices {
                            triangleMaterials.append(materialIndex)
                        }
                        triangleCount += 1
                    }
                }
                faceCorners.removeAll(keepingCapacity: true)
                polygonIndex += 1
            }
        }
        guard faceCorners.isEmpty else {
            throw LoaderError("FBXLoader: Unclosed polygon face in FBX geometry.")
        }
        guard triangleCount > 0 else {
            let empty = BufferGeometry()
            empty.name = geometryNode.attrName ?? ""
            return empty
        }

        let geometry = BufferGeometry()
        geometry.name = geometryNode.attrName ?? ""
        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray(positions, kind: .float32), 3),
        )
        if normalLayer != nil, normals.count == positions.count {
            geometry.setAttribute(
                "normal",
                BufferAttribute(TypedArray(normals, kind: .float32), 3),
            )
        } else {
            geometry.computeVertexNormals()
        }
        if colorLayer != nil, colors.count == positions.count {
            geometry.setAttribute(
                "color",
                BufferAttribute(TypedArray(colors, kind: .float32), 3),
            )
        }
        for (layerIndex, layerUVs) in uvs.enumerated() where !layerUVs.isEmpty {
            let name = layerIndex == 0 ? "uv" : "uv1"
            geometry.setAttribute(
                name,
                BufferAttribute(TypedArray(layerUVs, kind: .float32), 2),
            )
        }
        if collectMaterialIndices, !triangleMaterials.isEmpty {
            var groupStart = 0
            var currentMaterial = triangleMaterials[0]
            var groupTriangles = 0
            for (index, material) in triangleMaterials.enumerated() {
                if material != currentMaterial {
                    geometry.addGroup(groupStart * 3, groupTriangles * 3, currentMaterial)
                    groupStart = index
                    currentMaterial = material
                    groupTriangles = 1
                } else {
                    groupTriangles += 1
                }
            }
            geometry.addGroup(groupStart * 3, groupTriangles * 3, currentMaterial)
        }

        if let geometric = geometricTransform(modelNode) {
            let matrix = makeTransformMatrix(geometric)
            geometry.applyMatrix4(matrix)
        }
        geometry.computeBoundingBox()
        geometry.computeBoundingSphere()
        return geometry
    }

    private func modelTransformData(_ node: FBXNode, geometric: Bool) -> FBXTransformData {
        let props = node.properties70
        var data = FBXTransformData()
        if let order = props["RotationOrder"]?.int {
            let orders: [EulerOrder] = [.zyx, .yzx, .xzy, .zxy, .yxz, .xyz]
            data.eulerOrder = orders[max(0, min(order, orders.count - 1))]
        }
        if geometric {
            data.translation = props["GeometricTranslation"]?.doubles
            data.rotation = props["GeometricRotation"]?.doubles
            data.scale = props["GeometricScaling"]?.doubles
        } else {
            data.translation = props["Lcl_Translation"]?.doubles
            data.rotation = props["Lcl_Rotation"]?.doubles
            data.scale = props["Lcl_Scaling"]?.doubles
            data.preRotation = props["PreRotation"]?.doubles
            data.postRotation = props["PostRotation"]?.doubles
            data.rotationOffset = props["RotationOffset"]?.doubles
            data.rotationPivot = props["RotationPivot"]?.doubles
            data.scalingOffset = props["ScalingOffset"]?.doubles
            data.scalingPivot = props["ScalingPivot"]?.doubles
        }
        return data
    }

    private func geometricTransform(_ node: FBXNode) -> FBXTransformData? {
        let props = node.properties70
        guard
            props["GeometricTranslation"] != nil
                || props["GeometricRotation"] != nil
                || props["GeometricScaling"] != nil
        else { return nil }
        return modelTransformData(node, geometric: true)
    }

    private func makeTransformMatrix(_ data: FBXTransformData) -> Matrix4 {
        var translation = Matrix4()
        if let values = data.translation, values.count >= 3 {
            translation.setPosition(CGFloat(values[0]), CGFloat(values[1]), CGFloat(values[2]))
        }
        var preRotation = Matrix4()
        if let values = data.preRotation, values.count >= 3 {
            preRotation.makeRotationFromEuler(
                Euler(
                    MathUtils.degToRad(CGFloat(values[0])),
                    MathUtils.degToRad(CGFloat(values[1])),
                    MathUtils.degToRad(CGFloat(values[2])),
                    .zyx,
                )
            )
        }
        var rotation = Matrix4()
        if let values = data.rotation, values.count >= 3 {
            rotation.makeRotationFromEuler(
                Euler(
                    MathUtils.degToRad(CGFloat(values[0])),
                    MathUtils.degToRad(CGFloat(values[1])),
                    MathUtils.degToRad(CGFloat(values[2])),
                    data.eulerOrder,
                )
            )
        }
        var postRotation = Matrix4()
        if let values = data.postRotation, values.count >= 3 {
            postRotation.makeRotationFromEuler(
                Euler(
                    MathUtils.degToRad(CGFloat(values[0])),
                    MathUtils.degToRad(CGFloat(values[1])),
                    MathUtils.degToRad(CGFloat(values[2])),
                    .zyx,
                )
            )
            postRotation.invert()
        }
        var scaling = Matrix4()
        if let values = data.scale, values.count >= 3 {
            scaling.makeScale(CGFloat(values[0]), CGFloat(values[1]), CGFloat(values[2]))
        }
        var rotationOffset = Matrix4()
        if let values = data.rotationOffset, values.count >= 3 {
            rotationOffset.setPosition(CGFloat(values[0]), CGFloat(values[1]), CGFloat(values[2]))
        }
        var rotationPivot = Matrix4()
        if let values = data.rotationPivot, values.count >= 3 {
            rotationPivot.setPosition(CGFloat(values[0]), CGFloat(values[1]), CGFloat(values[2]))
        }
        var scalingOffset = Matrix4()
        if let values = data.scalingOffset, values.count >= 3 {
            scalingOffset.setPosition(CGFloat(values[0]), CGFloat(values[1]), CGFloat(values[2]))
        }
        var scalingPivot = Matrix4()
        if let values = data.scalingPivot, values.count >= 3 {
            scalingPivot.setPosition(CGFloat(values[0]), CGFloat(values[1]), CGFloat(values[2]))
        }
        var rotationPivotInverse = rotationPivot
        rotationPivotInverse.invert()
        var scalingPivotInverse = scalingPivot
        scalingPivotInverse.invert()

        var result = translation
        result.multiply(rotationOffset)
        result.multiply(rotationPivot)
        result.multiply(preRotation)
        result.multiply(rotation)
        result.multiply(postRotation)
        result.multiply(rotationPivotInverse)
        result.multiply(scalingOffset)
        result.multiply(scalingPivot)
        result.multiply(scaling)
        result.multiply(scalingPivotInverse)
        return result
    }

    private func parseAnimations() -> [AnimationClip] {
        guard let stacks = objectsByType["AnimationStack"], !stacks.isEmpty else { return [] }
        guard let layers = objectsByType["AnimationLayer"] else { return [] }
        let curveNodes = objectsByType["AnimationCurveNode"] ?? [:]
        let curves = objectsByType["AnimationCurve"] ?? [:]
        var clips: [AnimationClip] = []

        for stackID in (objectOrder["AnimationStack"] ?? []).sorted() {
            guard let stackNode = stacks[stackID] else { continue }
            let stackProps = stackNode.properties70
            let startSeconds = CGFloat((stackProps["LocalStart"]?.double ?? 0) / 46_186_158_000.0)
            let stopSeconds = CGFloat((stackProps["LocalStop"]?.double ?? 0) / 46_186_158_000.0)

            var layerIDs: [Int] = []
            for edge in connections.children[stackID] ?? [] where layers[edge.id] != nil {
                layerIDs.append(edge.id)
            }
            var records: [(modelID: Int, property: String, axes: [String: FBXCurveData])] = []
            var seen = Set<String>()

            for layerID in layerIDs {
                for edge in connections.children[layerID] ?? [] where curveNodes[edge.id] != nil {
                    let curveNodeID = edge.id
                    guard
                        let target = (connections.parents[curveNodeID] ?? []).first(where: { modelNodes[$0.id] != nil }
                        ),
                        let rawRelationship = target.relationship
                    else { continue }
                    let property = rawRelationship.replacingOccurrences(of: " ", with: "_")
                    guard ["Lcl_Translation", "Lcl_Rotation", "Lcl_Scaling"].contains(property) else {
                        continue
                    }
                    let key = "\(target.id):\(property)"
                    if seen.contains(key) { continue }
                    var axes: [String: FBXCurveData] = [:]
                    for curveEdge in connections.children[curveNodeID] ?? [] {
                        guard let curveNode = curves[curveEdge.id] else { continue }
                        let relationship = curveEdge.relationship ?? ""
                        let axis: String
                        if relationship.contains("X") {
                            axis = "x"
                        } else if relationship.contains("Y") {
                            axis = "y"
                        } else if relationship.contains("Z") {
                            axis = "z"
                        } else {
                            continue
                        }
                        let rawTimes = curveNode.child("KeyTime")?.arrayDouble ?? []
                        let rawValues = curveNode.child("KeyValueFloat")?.arrayDouble ?? []
                        let count = min(rawTimes.count, rawValues.count)
                        guard count > 0 else { continue }
                        let times = (0..<count).map { CGFloat(rawTimes[$0] / 46_186_158_000.0) }
                        let values = (0..<count).map { CGFloat(rawValues[$0]) }
                        axes[axis] = FBXCurveData(times: times, values: values)
                    }
                    guard !axes.isEmpty else { continue }
                    seen.insert(key)
                    records.append((modelID: target.id, property: property, axes: axes))
                }
            }

            var tracks: [KeyframeTrack] = []
            for record in records {
                guard let model = modelObjects[record.modelID],
                    let node = modelNodes[record.modelID]
                else { continue }
                let modelName = model.name
                let timeInfo = mergedTimes(
                    record.axes,
                    trim: trimAnimationClips && stopSeconds > startSeconds,
                    start: startSeconds,
                    stop: stopSeconds,
                )
                guard !timeInfo.times.isEmpty else { continue }
                switch record.property {
                case "Lcl_Translation":
                    let initial = model.position
                    let values = vectorValues(
                        axes: record.axes,
                        initial: [initial.x, initial.y, initial.z],
                        originalTimes: timeInfo.originalTimes,
                        offset: timeInfo.offset,
                        scale: 1,
                    )
                    tracks.append(
                        VectorKeyframeTrack(modelName + ".position", timeInfo.times, values)
                    )
                case "Lcl_Scaling":
                    let initial = model.scale
                    let values = vectorValues(
                        axes: record.axes,
                        initial: [initial.x, initial.y, initial.z],
                        originalTimes: timeInfo.originalTimes,
                        offset: timeInfo.offset,
                        scale: 1,
                    )
                    tracks.append(
                        VectorKeyframeTrack(modelName + ".scale", timeInfo.times, values)
                    )
                case "Lcl_Rotation":
                    let transform = modelTransformData(node, geometric: false)
                    let initialRotation = transform.rotation ?? [0, 0, 0]
                    let values = quaternionValues(
                        axes: record.axes,
                        initial: initialRotation,
                        originalTimes: timeInfo.originalTimes,
                        offset: timeInfo.offset,
                        eulerOrder: transform.eulerOrder,
                    )
                    tracks.append(
                        QuaternionKeyframeTrack(modelName + ".quaternion", timeInfo.times, values)
                    )
                default:
                    break
                }
            }
            let clip = AnimationClip(stackNode.attrName ?? "Take 001", -1, tracks)
            clips.append(clip)
        }
        return clips
    }

    private func mergedTimes(
        _ axes: [String: FBXCurveData],
        trim: Bool,
        start: CGFloat,
        stop: CGFloat,
    ) -> (times: [CGFloat], originalTimes: [CGFloat], offset: CGFloat) {
        var set = Set<CGFloat>()
        for axis in ["x", "y", "z"] {
            if let curve = axes[axis] {
                for time in curve.times {
                    set.insert(time)
                }
            }
        }
        var times = set.sorted()
        if trim {
            times = times.filter { $0 >= start && $0 <= stop }.map { $0 - start }
            return (times, times.map { $0 + start }, start)
        }
        return (times, times, 0)
    }

    private func sampleCurve(
        _ curve: FBXCurveData?,
        at time: CGFloat,
        initial: CGFloat,
    ) -> CGFloat {
        guard let curve, !curve.times.isEmpty, !curve.values.isEmpty else { return initial }
        if time <= curve.times[0] { return curve.values[0] }
        if let lastTime = curve.times.last, time >= lastTime { return curve.values[curve.values.count - 1] }
        for index in 0..<(curve.times.count - 1) {
            let t0 = curve.times[index]
            let t1 = curve.times[index + 1]
            if time >= t0 && time <= t1 {
                if t1 == t0 { return curve.values[index] }
                let alpha = (time - t0) / (t1 - t0)
                return curve.values[index] * (1 - alpha) + curve.values[index + 1] * alpha
            }
        }
        return initial
    }

    private func vectorValues(
        axes: [String: FBXCurveData],
        initial: [CGFloat],
        originalTimes: [CGFloat],
        offset: CGFloat,
        scale: CGFloat,
    ) -> [CGFloat] {
        var values: [CGFloat] = []
        values.reserveCapacity(originalTimes.count * 3)
        for time in originalTimes {
            let x = sampleCurve(axes["x"], at: time, initial: initial[0]) * scale
            let y = sampleCurve(axes["y"], at: time, initial: initial[1]) * scale
            let z = sampleCurve(axes["z"], at: time, initial: initial[2]) * scale
            values.append(x)
            values.append(y)
            values.append(z)
        }
        return values
    }

    private func quaternionValues(
        axes: [String: FBXCurveData],
        initial: [Double],
        originalTimes: [CGFloat],
        offset: CGFloat,
        eulerOrder: EulerOrder,
    ) -> [CGFloat] {
        var values: [CGFloat] = []
        values.reserveCapacity(originalTimes.count * 4)
        var previous: Quaternion?
        let initialX = CGFloat(initial.count > 0 ? initial[0] : 0)
        let initialY = CGFloat(initial.count > 1 ? initial[1] : 0)
        let initialZ = CGFloat(initial.count > 2 ? initial[2] : 0)
        for time in originalTimes {
            let degrees = [
                sampleCurve(axes["x"], at: time, initial: initialX),
                sampleCurve(axes["y"], at: time, initial: initialY),
                sampleCurve(axes["z"], at: time, initial: initialZ),
            ]
            let euler = Euler(
                MathUtils.degToRad(CGFloat(degrees[0])),
                MathUtils.degToRad(CGFloat(degrees[1])),
                MathUtils.degToRad(CGFloat(degrees[2])),
                eulerOrder,
            )
            var quaternion = Quaternion()
            quaternion.setFromEuler(euler)
            if let previous, previous.dot(quaternion) < 0 {
                quaternion = Quaternion(-quaternion.x, -quaternion.y, -quaternion.z, -quaternion.w)
            }
            values.append(quaternion.x)
            values.append(quaternion.y)
            values.append(quaternion.z)
            values.append(quaternion.w)
            previous = quaternion
        }
        return values
    }
}
