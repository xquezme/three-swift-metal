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

private final class ColladaNode {
    let name: String
    let attributes: [String: String]
    var children: [ColladaNode] = []
    var text: String = ""

    init(name: String, attributes: [String: String]) {
        self.name = name
        self.attributes = attributes
    }

    func attribute(_ name: String) -> String? {
        attributes[name]
    }

    func child(_ name: String) -> ColladaNode? {
        children.first { $0.name == name }
    }

    func children(named name: String) -> [ColladaNode] {
        children.filter { $0.name == name }
    }

    var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func firstDescendant(named name: String) -> ColladaNode? {
        for child in children {
            if child.name == name { return child }
            if let found = child.firstDescendant(named: name) { return found }
        }
        return nil
    }

    func descendants(named name: String) -> [ColladaNode] {
        var result: [ColladaNode] = []
        for child in children {
            if child.name == name { result.append(child) }
            result.append(contentsOf: child.descendants(named: name))
        }
        return result
    }
}

private final class ColladaXMLBuilder: NSObject, XMLParserDelegate {
    var root: ColladaNode?
    private var stack: [ColladaNode] = []

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:],
    ) {
        let node = ColladaNode(name: elementName, attributes: attributeDict)
        if let parent = stack.last {
            parent.children.append(node)
        } else if root == nil {
            root = node
        }
        stack.append(node)
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        stack.last?.text.append(string)
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
    ) {
        if !stack.isEmpty {
            stack.removeLast()
        }
    }
}

private struct ColladaSource {
    let id: String
    let values: [CGFloat]
    let stride: Int
}

private struct ColladaPrimitiveRaw {
    let type: String
    let materialSymbol: String?
    let count: Int
    let inputs: [(semantic: String, sourceID: String, offset: Int)]
    let vcount: [Int]
    let indices: [Int]
    let polygonIndexLists: [[Int]]
}

private struct ColladaPrimitiveGeometry {
    let symbol: String?
    let geometry: BufferGeometry
}

private struct ColladaGeometryData {
    let name: String
    let primitives: [ColladaPrimitiveGeometry]
}

private struct ColladaTextureReference {
    let sampler: String?
    let texcoord: String?
}

private struct ColladaEffectParameter {
    var color: [CGFloat]?
    var doubleValue: CGFloat?
    var texture: ColladaTextureReference?
    var opaque: String?
}

private struct ColladaEffectData {
    var shading: String
    var parameters: [String: ColladaEffectParameter]
    var surfaces: [String: String]
    var samplers: [String: String]
    var doubleSided: Bool?
}

private struct ColladaMaterialData {
    let id: String
    let name: String
    let effectID: String
}

private struct ColladaCorner {
    let position: [CGFloat]
    let normal: [CGFloat]?
    let uv: [CGFloat]?
    let uv1: [CGFloat]?
    let color: [CGFloat]?
}
@ThreeMemberwiseInit(access: "internal")

/// The result of loading a Collada document.
///
/// ```js
/// const loader = new ColladaLoader();
/// const result = await loader.loadAsync( 'models/collada/elf/elf.dae' );
/// scene.add( result.scene );
/// ```
///
/// ```swift
/// let loader = ColladaLoader()
/// let result = try await loader.loadAsync("models/collada/elf/elf.dae")
/// scene.add(result.scene)
/// ```
@MainActor
public struct ColladaResult {
    /// The composed scene group.
    public let scene: Group

    /// Animation clips defined by the document.
    public let animations: [AnimationClip]

    /// Kinematics metadata defined by the document.
    public let kinematics: [String: Any]

    /// Identifiers of the parsed library entries.
    public let library: [String: Any]
}

/// Loads Collada `.dae` documents.
///
/// The loader parses XML with `XMLParser`, builds triangle and polylist mesh
/// geometry with positions, normals, UV sets, and vertex colors, resolves
/// material and effect colors from `profile_COMMON`, and composes the visual
/// scene hierarchy with node transforms. `up_axis` and `unit` metadata are
/// applied to the returned scene group. Animation clips, controllers/skinning,
/// cameras, lights, and texture image decoding are not composed; texture image
/// paths are recorded on material `userData`.
///
/// ```js
/// const loader = new ColladaLoader();
/// const result = await loader.loadAsync( 'models/collada/elf/elf.dae' );
/// scene.add( result.scene );
/// ```
///
/// ```swift
/// let loader = ColladaLoader()
/// let result = try await loader.loadAsync("models/collada/elf/elf.dae")
/// scene.add(result.scene)
/// ```
@MainActor
open class ColladaLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a Collada document from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.dae', ( result ) => scene.add( result.scene ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.dae") { result in
    ///     scene.add(result.scene)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((ColladaResult) -> Void)? = nil,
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

    /// Loads a Collada document asynchronously through the untyped loader interface.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadResultAsync(url, onProgress: onProgress)
    }

    /// Loads a Collada document asynchronously.
    ///
    /// ```js
    /// const result = await loader.loadAsync( 'model.dae' );
    /// ```
    ///
    /// ```swift
    /// let result = try await loader.loadAsync("model.dae")
    /// ```
    public func loadAsync(_ url: String) async throws -> ColladaResult {
        try await loadResultAsync(url, onProgress: nil)
    }

    /// Loads a Collada document asynchronously while reporting progress.
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> ColladaResult {
        try await loadResultAsync(url, onProgress: onProgress)
    }

    /// Parses a Collada XML string and returns the composed result.
    ///
    /// ```js
    /// const result = loader.parse( text, 'models/collada/' );
    /// ```
    ///
    /// ```swift
    /// let result = try loader.parse(text, "models/collada/")
    /// ```
    public func parse(_ text: String, _ path: String = "") throws -> ColladaResult {
        if text.isEmpty {
            return ColladaResult(scene: Group(), animations: [], kinematics: [:], library: [:])
        }
        guard let data = text.data(using: .utf8) else {
            throw LoaderError("ColladaLoader: Document is not valid UTF-8.")
        }
        return try parseXML(data, path)
    }

    /// Parses Collada XML bytes and returns the composed result.
    public func parse(_ data: Data, _ path: String = "") throws -> ColladaResult {
        try parseXML(data, path)
    }

    /// Parses Collada data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let text = data as? String {
            return try? parse(text, "")
        }
        if let data = data as? Data {
            return try? parse(data, "")
        }
        return nil
    }

    private func loadResultAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> ColladaResult {
        var result: ColladaResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { value in
                    result = value
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("ColladaLoader: No result was produced for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((ColladaResult) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let basePath = path.isEmpty ? LoaderUtils.extractUrlBase(url) : path
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("text")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let text = payload as? String else {
                    let error = LoaderError("ColladaLoader: Expected text data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(text, basePath))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }

    private func parseXML(_ data: Data, _ path: String) throws -> ColladaResult {
        let builder = ColladaXMLBuilder()
        let parser = XMLParser(data: data)
        parser.shouldResolveExternalEntities = false
        parser.delegate = builder
        guard parser.parse(), let root = builder.root else {
            let detail = parser.parserError?.localizedDescription ?? "malformed XML"
            throw LoaderError("ColladaLoader: Failed to parse Collada XML: \(detail)")
        }
        guard root.name == "COLLADA" else {
            throw LoaderError("ColladaLoader: Root element must be COLLADA.")
        }
        let sceneBuilder = ColladaSceneBuilder(root: root, path: path)
        return try sceneBuilder.build()
    }
}

@MainActor
private final class ColladaSceneBuilder {
    private let root: ColladaNode
    private let path: String
    private var images: [String: String] = [:]
    private var effects: [String: ColladaEffectData] = [:]
    private var materials: [String: ColladaMaterialData] = [:]
    private var materialCache: [String: Material] = [:]
    private var geometries: [String: ColladaGeometryData] = [:]
    private var libraryNodes: [String: ColladaNode] = [:]
    private var controllers: [String: String] = [:]
    private var visualScenes: [String: ColladaNode] = [:]
    private var visualSceneOrder: [String] = []
    private var unit: CGFloat = 1
    private var upAxis: String = "Y_UP"
    private var defaultMaterial: Material?

    init(root: ColladaNode, path: String) {
        self.root = root
        self.path = path
    }

    func build() throws -> ColladaResult {
        parseAsset()
        parseImages()
        parseEffects()
        parseMaterials()
        parseControllers()
        try parseGeometries()
        parseNodesAndScenes()

        let sceneNode = selectVisualScene()
        let scene = Group()
        if let sceneNode {
            scene.name = sceneNode.attribute("name") ?? sceneNode.attribute("id") ?? ""
            for node in sceneNode.children(named: "node") {
                scene.add(try buildNode(node))
            }
        }

        if upAxis == "Z_UP" {
            scene.rotation = Euler(-CGFloat.pi / 2, 0, 0)
        }
        if unit != 1 {
            var scale = scene.scale
            scale.multiplyScalar(unit)
            scene.scale = scale
        }

        let library: [String: Any] = [
            "animations": [],
            "controllers": Array(controllers.keys).sorted(),
            "effects": Array(effects.keys).sorted(),
            "geometries": Array(geometries.keys).sorted(),
            "images": Array(images.keys).sorted(),
            "materials": Array(materials.keys).sorted(),
            "visualScenes": visualSceneOrder,
        ]
        return ColladaResult(scene: scene, animations: [], kinematics: [:], library: library)
    }

    private func parseAsset() {
        guard let asset = root.child("asset") else { return }
        if let unitNode = asset.child("unit"), let meter = unitNode.attribute("meter"), let value = CGFloat(meter) {
            unit = value
        }
        if let axisNode = asset.child("up_axis") {
            upAxis = axisNode.trimmedText
        }
    }

    private func parseImages() {
        guard let library = root.child("library_images") else { return }
        for image in library.children(named: "image") {
            guard let id = image.attribute("id") else { continue }
            var source = image.firstDescendant(named: "init_from")?.trimmedText ?? ""
            if source.isEmpty {
                source = image.trimmedText
            }
            images[id] = source
        }
    }

    private func parseEffects() {
        guard let library = root.child("library_effects") else { return }
        for effectNode in library.children(named: "effect") {
            guard let id = effectNode.attribute("id") else { continue }
            guard let profile = effectNode.child("profile_COMMON") else { continue }
            var surfaces: [String: String] = [:]
            var samplers: [String: String] = [:]
            for newparam in profile.children(named: "newparam") {
                guard let sid = newparam.attribute("sid") else { continue }
                if let surface = newparam.child("surface") {
                    if let initFrom = surface.child("init_from")?.trimmedText {
                        surfaces[sid] = initFrom
                    }
                } else if let sampler = newparam.child("sampler2D") {
                    if let source = sampler.child("source")?.trimmedText {
                        samplers[sid] = source
                    }
                }
            }
            var effect = ColladaEffectData(
                shading: "lambert",
                parameters: [:],
                surfaces: surfaces,
                samplers: samplers,
                doubleSided: nil,
            )
            if let technique = profile.child("technique") {
                let shadingNames = ["phong", "blinn", "lambert", "constant"]
                if let shadingNode = technique.children.first(where: { shadingNames.contains($0.name) }) {
                    effect.shading = shadingNode.name
                    for parameterNode in shadingNode.children {
                        effect.parameters[parameterNode.name] = parseEffectParameter(parameterNode)
                    }
                }
            }
            if let doubleSided = effectNode.firstDescendant(named: "double_sided") {
                let value = doubleSided.trimmedText.lowercased()
                effect.doubleSided = value == "1" || value == "true"
            }
            effects[id] = effect
        }
    }

    private func parseEffectParameter(_ node: ColladaNode) -> ColladaEffectParameter {
        var parameter = ColladaEffectParameter(opaque: node.attribute("opaque"))
        for child in node.children {
            switch child.name {
            case "color":
                parameter.color = parseFloats(child.trimmedText)
            case "float":
                parameter.doubleValue = CGFloat(child.trimmedText)
            case "texture":
                parameter.texture = ColladaTextureReference(
                    sampler: child.attribute("texture"),
                    texcoord: child.attribute("texcoord"),
                )
            default:
                break
            }
        }
        return parameter
    }

    private func parseMaterials() {
        guard let library = root.child("library_materials") else { return }
        for materialNode in library.children(named: "material") {
            guard let id = materialNode.attribute("id") else { continue }
            let instance = materialNode.child("instance_effect")
            let effectID = stripReference(instance?.attribute("url") ?? "")
            materials[id] = ColladaMaterialData(
                id: id,
                name: materialNode.attribute("name") ?? "",
                effectID: effectID,
            )
        }
    }

    private func parseControllers() {
        guard let library = root.child("library_controllers") else { return }
        for controller in library.children(named: "controller") {
            guard let id = controller.attribute("id") else { continue }
            if let skin = controller.child("skin"), let source = skin.attribute("source") {
                controllers[id] = stripReference(source)
            }
        }
    }

    private func parseNodesAndScenes() {
        if let library = root.child("library_nodes") {
            for node in library.children(named: "node") {
                if let id = node.attribute("id") {
                    libraryNodes[id] = node
                }
            }
        }
        if let library = root.child("library_visual_scenes") {
            for scene in library.children(named: "visual_scene") {
                let id = scene.attribute("id") ?? "visual_scene_\(visualSceneOrder.count)"
                visualScenes[id] = scene
                visualSceneOrder.append(id)
            }
        }
    }

    private func selectVisualScene() -> ColladaNode? {
        if let scene = root.child("scene") {
            if let instance = scene.firstDescendant(named: "instance_visual_scene"),
                let url = instance.attribute("url")
            {
                let id = stripReference(url)
                if let visualScene = visualScenes[id] {
                    return visualScene
                }
            }
        }
        if let first = visualSceneOrder.first {
            return visualScenes[first]
        }
        return nil
    }

    private func parseGeometries() throws {
        guard let library = root.child("library_geometries") else { return }
        for geometryNode in library.children(named: "geometry") {
            guard let id = geometryNode.attribute("id") else { continue }
            guard let mesh = geometryNode.child("mesh") else { continue }
            var sources: [String: ColladaSource] = [:]
            var verticesByID: [String: [String: String]] = [:]
            var primitiveNodes: [ColladaNode] = []
            for child in mesh.children {
                switch child.name {
                case "source":
                    if let sourceID = child.attribute("id") {
                        sources[sourceID] = parseSource(child, id: sourceID)
                    }
                case "vertices":
                    var mapping: [String: String] = [:]
                    for input in child.children(named: "input") {
                        if let semantic = input.attribute("semantic"), let source = input.attribute("source") {
                            mapping[semantic] = stripReference(source)
                        }
                    }
                    if let verticesID = child.attribute("id") {
                        verticesByID[verticesID] = mapping
                    }
                case "triangles", "polylist", "polygons":
                    primitiveNodes.append(child)
                default:
                    break
                }
            }

            var primitives: [ColladaPrimitiveGeometry] = []
            for primitiveNode in primitiveNodes {
                let raw = parsePrimitive(primitiveNode)
                if let geometry = try buildPrimitiveGeometry(
                    raw,
                    sources: sources,
                    verticesByID: verticesByID,
                ) {
                    primitives.append(ColladaPrimitiveGeometry(symbol: raw.materialSymbol, geometry: geometry))
                }
            }
            let name = geometryNode.attribute("name") ?? id
            geometries[id] = ColladaGeometryData(name: name, primitives: primitives)
        }
    }

    private func parseSource(_ node: ColladaNode, id: String) -> ColladaSource {
        var values: [CGFloat] = []
        var stride = 3
        for child in node.children {
            if child.name == "float_array" {
                values = parseFloats(child.trimmedText)
            } else if child.name == "technique_common" {
                if let accessor = child.child("accessor"),
                    let strideText = accessor.attribute("stride"),
                    let parsed = Int(strideText)
                {
                    stride = max(parsed, 1)
                }
            }
        }
        return ColladaSource(id: id, values: values, stride: stride)
    }

    private func parsePrimitive(_ node: ColladaNode) -> ColladaPrimitiveRaw {
        var inputs: [(semantic: String, sourceID: String, offset: Int)] = []
        var vcount: [Int] = []
        var indices: [Int] = []
        var polygons: [[Int]] = []
        for child in node.children {
            switch child.name {
            case "input":
                let semantic = child.attribute("semantic") ?? ""
                let sourceID = stripReference(child.attribute("source") ?? "")
                let offset = Int(child.attribute("offset") ?? "0") ?? 0
                let set = Int(child.attribute("set") ?? "0") ?? 0
                let name = set > 0 ? "\(semantic)\(set)" : semantic
                inputs.append((semantic: name, sourceID: sourceID, offset: offset))
            case "vcount":
                vcount = parseInts(child.trimmedText)
            case "p":
                let parsed = parseInts(child.trimmedText)
                if node.name == "polygons" {
                    polygons.append(parsed)
                } else if indices.isEmpty {
                    indices = parsed
                }
            default:
                break
            }
        }
        let count = Int(node.attribute("count") ?? "") ?? 0
        return ColladaPrimitiveRaw(
            type: node.name,
            materialSymbol: node.attribute("material"),
            count: count,
            inputs: inputs,
            vcount: vcount,
            indices: indices,
            polygonIndexLists: polygons,
        )
    }

    private func buildPrimitiveGeometry(
        _ primitive: ColladaPrimitiveRaw,
        sources: [String: ColladaSource],
        verticesByID: [String: [String: String]],
    ) throws -> BufferGeometry? {
        let stride = (primitive.inputs.map(\.offset).max() ?? 0) + 1
        guard stride > 0 else { return nil }

        struct InputRole {
            let source: ColladaSource
            let offset: Int
        }

        var positionRole: InputRole?
        var normalRole: InputRole?
        var uvRole: InputRole?
        var uv1Role: InputRole?
        var colorRole: InputRole?

        for input in primitive.inputs {
            var sourceID = input.sourceID
            var role: String = input.semantic
            if input.semantic == "VERTEX" || input.semantic == "POSITION" {
                if let mapping = verticesByID[sourceID] {
                    if let position = mapping["POSITION"] {
                        sourceID = position
                    }
                }
                role = "POSITION"
            }
            guard let source = sources[sourceID] else {
                throw LoaderError("ColladaLoader: Primitive references missing source \"\(sourceID)\".")
            }
            let info = InputRole(source: source, offset: input.offset)
            switch role {
            case "POSITION": positionRole = info
            case "NORMAL": normalRole = info
            case "TEXCOORD": uvRole = info
            case "TEXCOORD1": uv1Role = info
            case "COLOR": colorRole = info
            default: break
            }
        }
        guard let positionRole else { return nil }

        func sample(_ role: InputRole, _ cornerIndex: Int, components: Int, _ raw: [Int]) throws -> [CGFloat] {
            let base = cornerIndex * stride + role.offset
            guard base < raw.count else {
                throw LoaderError("ColladaLoader: Primitive index tuple is incomplete.")
            }
            let sourceIndex = raw[base]
            guard sourceIndex >= 0 else {
                throw LoaderError("ColladaLoader: Negative Collada source index.")
            }
            let start = sourceIndex * role.source.stride
            guard start >= 0, start + components <= role.source.values.count else {
                throw LoaderError("ColladaLoader: Source index \(sourceIndex) is out of range.")
            }
            return Array(role.source.values[start..<(start + components)])
        }

        func readCorner(_ raw: [Int], _ cornerIndex: Int) throws -> ColladaCorner {
            let position = try sample(positionRole, cornerIndex, components: 3, raw)
            let normal = try normalRole.map { try sample($0, cornerIndex, components: 3, raw) }
            let uv = try uvRole.map { try sample($0, cornerIndex, components: 2, raw) }
            let uv1 = try uv1Role.map { try sample($0, cornerIndex, components: 2, raw) }
            let color = try colorRole.map { try sample($0, cornerIndex, components: 3, raw) }
            return ColladaCorner(position: position, normal: normal, uv: uv, uv1: uv1, color: color)
        }

        var corners: [ColladaCorner] = []
        var triangles: [(Int, Int, Int)] = []

        switch primitive.type {
        case "triangles":
            let cornerCount = primitive.count * 3
            let needed = cornerCount * stride
            guard primitive.indices.count >= needed else {
                throw LoaderError("ColladaLoader: Triangle index data is truncated.")
            }
            for index in 0..<cornerCount {
                corners.append(try readCorner(primitive.indices, index))
            }
            for triangle in 0..<primitive.count {
                triangles.append((triangle * 3, triangle * 3 + 1, triangle * 3 + 2))
            }
        case "polylist":
            let totalCorners = primitive.vcount.reduce(0, +)
            let needed = totalCorners * stride
            guard primitive.indices.count >= needed else {
                throw LoaderError("ColladaLoader: Polylist index data is truncated.")
            }
            for index in 0..<totalCorners {
                corners.append(try readCorner(primitive.indices, index))
            }
            var start = 0
            for count in primitive.vcount {
                if count >= 3 {
                    for offset in 1..<(count - 1) {
                        triangles.append((start, start + offset, start + offset + 1))
                    }
                }
                start += count
            }
        case "polygons":
            for list in primitive.polygonIndexLists {
                let cornerCount = list.count / stride
                guard cornerCount >= 3 else { continue }
                let base = corners.count
                for index in 0..<cornerCount {
                    corners.append(try readCorner(list, index))
                }
                for offset in 1..<(cornerCount - 1) {
                    triangles.append((base, base + offset, base + offset + 1))
                }
            }
        default:
            return nil
        }

        guard !triangles.isEmpty else { return nil }

        var positions: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []
        var uv1s: [CGFloat] = []
        var colors: [CGFloat] = []
        positions.reserveCapacity(triangles.count * 9)
        let hasNormals = corners.allSatisfy { $0.normal != nil }
        let hasUVs = corners.allSatisfy { $0.uv != nil }
        let hasUV1s = corners.allSatisfy { $0.uv1 != nil }
        let hasColors = corners.allSatisfy { $0.color != nil }

        for triangle in triangles {
            for cornerIndex in [triangle.0, triangle.1, triangle.2] {
                let corner = corners[cornerIndex]
                positions.append(contentsOf: corner.position)
                if hasNormals, let normal = corner.normal { normals.append(contentsOf: normal) }
                if hasUVs, let uv = corner.uv { uvs.append(contentsOf: uv) }
                if hasUV1s, let uv1 = corner.uv1 { uv1s.append(contentsOf: uv1) }
                if hasColors, let color = corner.color { colors.append(contentsOf: color) }
            }
        }

        let geometry = BufferGeometry()
        geometry.setAttribute("position", BufferAttribute(TypedArray(positions, kind: .float32), 3))
        if hasNormals {
            geometry.setAttribute("normal", BufferAttribute(TypedArray(normals, kind: .float32), 3))
        }
        if hasUVs {
            geometry.setAttribute("uv", BufferAttribute(TypedArray(uvs, kind: .float32), 2))
        }
        if hasUV1s {
            geometry.setAttribute("uv1", BufferAttribute(TypedArray(uv1s, kind: .float32), 2))
        }
        if hasColors {
            geometry.setAttribute("color", BufferAttribute(TypedArray(colors, kind: .float32), 3))
        }
        if !hasNormals {
            geometry.computeVertexNormals()
        }
        geometry.computeBoundingBox()
        geometry.computeBoundingSphere()
        return geometry
    }

    private func buildNode(_ node: ColladaNode) throws -> Object3D {
        var matrix = Matrix4()
        var childNodes: [ColladaNode] = []
        var objects: [Object3D] = []

        for child in node.children {
            switch child.name {
            case "matrix":
                let values = parseFloats(child.trimmedText)
                if values.count >= 16 {
                    var temp = Matrix4()
                    temp.fromArray(Array(values[0..<16]))
                    temp.transpose()
                    matrix.multiply(temp)
                }
            case "translate":
                let values = parseFloats(child.trimmedText)
                if values.count >= 3 {
                    var temp = Matrix4()
                    temp.makeTranslation(values[0], values[1], values[2])
                    matrix.multiply(temp)
                }
            case "rotate":
                let values = parseFloats(child.trimmedText)
                if values.count >= 4 {
                    let axis = Vector3(values[0], values[1], values[2])
                    let normalized = axis.lengthSq() > 0 ? normalizeAxis(axis) : Vector3(0, 0, 1)
                    var temp = Matrix4()
                    temp.makeRotationAxis(normalized, MathUtils.degToRad(values[3]))
                    matrix.multiply(temp)
                }
            case "scale":
                let values = parseFloats(child.trimmedText)
                if values.count >= 3 {
                    var temp = Matrix4()
                    temp.makeScale(values[0], values[1], values[2])
                    matrix.multiply(temp)
                }
            case "node":
                childNodes.append(child)
            case "instance_node":
                let id = stripReference(child.attribute("url") ?? "")
                if let referenced = libraryNodes[id] {
                    childNodes.append(referenced)
                }
            case "instance_geometry":
                try appendGeometryInstances(child, geometryKey: "url", objects: &objects)
            case "instance_controller":
                try appendGeometryInstances(child, geometryKey: "url", controller: true, objects: &objects)
            default:
                break
            }
        }

        let object: Object3D
        if childNodes.isEmpty && objects.count == 1 {
            object = objects[0]
        } else {
            let group = Group()
            for object in objects {
                group.add(object)
            }
            for childNode in childNodes {
                group.add(try buildNode(childNode))
            }
            object = group
        }

        let nodeName = node.attribute("name") ?? node.attribute("id") ?? ""
        object.name = nodeName

        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3(1, 1, 1)
        matrix.decompose(&position, &quaternion, &scale)
        object.position = position
        object.quaternion = quaternion
        object.scale = scale
        return object
    }

    private func normalizeAxis(_ axis: Vector3) -> Vector3 {
        var result = axis
        let length = result.length()
        if length > 0 {
            result.multiplyScalar(1 / length)
        }
        return result
    }

    private func appendGeometryInstances(
        _ instanceNode: ColladaNode,
        geometryKey: String,
        controller: Bool = false,
        objects: inout [Object3D],
    ) throws {
        let referenced = stripReference(instanceNode.attribute(geometryKey) ?? "")
        var geometryID = referenced
        if controller, let source = controllers[referenced] {
            geometryID = source
        }
        guard let geometryData = geometries[geometryID] else { return }

        var bindings: [String: String] = [:]
        if let bindMaterial = instanceNode.child("bind_material") {
            for instanceMaterial in bindMaterial.descendants(named: "instance_material") {
                guard let symbol = instanceMaterial.attribute("symbol"),
                    let target = instanceMaterial.attribute("target")
                else { continue }
                bindings[symbol] = stripReference(target)
            }
        }
        let firstMaterialID = materials.keys.sorted().first

        for primitive in geometryData.primitives {
            var materialID: String?
            if let symbol = primitive.symbol {
                materialID = bindings[symbol] ?? (materials[symbol] != nil ? symbol : nil)
            }
            if materialID == nil {
                materialID = bindings.values.sorted().first ?? firstMaterialID
            }
            let material = materialID.flatMap { buildMaterial($0) } ?? fallbackMaterial()
            let mesh = Mesh(primitive.geometry, material)
            mesh.name = primitive.symbol ?? geometryData.name
            objects.append(mesh)
        }
    }

    private func fallbackMaterial() -> Material {
        if let defaultMaterial {
            return defaultMaterial
        }
        let material = MeshPhongMaterial()
        defaultMaterial = material
        return material
    }

    private func buildMaterial(_ id: String) -> Material? {
        if let cached = materialCache[id] {
            return cached
        }
        guard let data = materials[id] else { return nil }
        guard let effect = effects[data.effectID] else { return nil }
        let parameters = effect.parameters
        let material: Material

        switch effect.shading {
        case "phong", "blinn":
            let phong = MeshPhongMaterial()
            if let color = parameters["diffuse"]?.color, color.count >= 3 {
                phong.color = makeColor(color)
            }
            if let color = parameters["specular"]?.color, color.count >= 3 {
                phong.specular = makeColor(color)
            }
            if let color = parameters["emission"]?.color, color.count >= 3 {
                phong.emissive = makeColor(color)
            }
            if let shininess = parameters["shininess"]?.doubleValue {
                phong.shininess = shininess
            }
            material = phong
        case "lambert":
            let lambert = MeshLambertMaterial()
            if let color = parameters["diffuse"]?.color, color.count >= 3 {
                lambert.color = makeColor(color)
            }
            if let color = parameters["emission"]?.color, color.count >= 3 {
                lambert.emissive = makeColor(color)
            }
            material = lambert
        default:
            let basic = MeshBasicMaterial()
            if let color = parameters["diffuse"]?.color, color.count >= 3 {
                basic.color = makeColor(color)
            }
            material = basic
        }

        applyTexturesAndTransparency(effect: effect, material: material)
        material.name = data.name
        material.userData["colladaMaterialId"] = id
        material.userData["colladaEffectId"] = data.effectID
        if effect.doubleSided == true {
            material.side = DoubleSide
        } else if effect.doubleSided == false {
            material.side = FrontSide
        }
        materialCache[id] = material
        return material
    }

    private func applyTexturesAndTransparency(effect: ColladaEffectData, material: Material) {
        let parameters = effect.parameters
        if let texture = parameters["diffuse"]?.texture,
            let path = resolveTexture(texture, effect: effect)
        {
            material.userData["diffuseTexture"] = path
        }
        if let texture = parameters["specular"]?.texture,
            let path = resolveTexture(texture, effect: effect)
        {
            material.userData["specularTexture"] = path
        }
        if let texture = parameters["emission"]?.texture,
            let path = resolveTexture(texture, effect: effect)
        {
            material.userData["emissiveTexture"] = path
        }
        if let texture = parameters["bump"]?.texture,
            let path = resolveTexture(texture, effect: effect)
        {
            material.userData["bumpTexture"] = path
        }
        if let transparency = parameters["transparency"] {
            let factor = transparency.doubleValue ?? 1
            if let transparent = parameters["transparent"] {
                if transparent.texture != nil {
                    material.transparent = true
                } else {
                    let color = transparent.color ?? [1, 1, 1, 1]
                    let alpha = color.count >= 4 ? color[3] : 1
                    switch transparent.opaque ?? "A_ONE" {
                    case "A_ONE":
                        material.opacity = alpha * factor
                    case "RGB_ZERO":
                        material.opacity = 1 - color[0] * factor
                    case "A_ZERO":
                        material.opacity = 1 - alpha * factor
                    case "RGB_ONE":
                        material.opacity = color[0] * factor
                    default:
                        material.opacity = alpha * factor
                    }
                }
            } else {
                material.opacity = factor
            }
            if material.opacity < 1 {
                material.transparent = true
            }
        } else if let transparent = parameters["transparent"] {
            if transparent.texture != nil {
                material.transparent = true
            } else if let color = transparent.color {
                let alpha = color.count >= 4 ? color[3] : 1
                switch transparent.opaque ?? "A_ONE" {
                case "A_ONE":
                    material.opacity = alpha
                case "RGB_ZERO":
                    material.opacity = 1 - color[0]
                case "A_ZERO":
                    material.opacity = 1 - alpha
                case "RGB_ONE":
                    material.opacity = color[0]
                default:
                    material.opacity = alpha
                }
                if material.opacity < 1 {
                    material.transparent = true
                }
            }
        }
    }

    private func makeColor(_ values: [CGFloat]) -> Color {
        var color = Color()
        color.setRGB(values[0], values[1], values[2], SRGBColorSpace)
        return color
    }

    private func resolveTexture(_ reference: ColladaTextureReference, effect: ColladaEffectData) -> String? {
        if let samplerName = reference.sampler,
            let surfaceName = effect.samplers[samplerName],
            let initFrom = effect.surfaces[surfaceName]
        {
            return images[initFrom] ?? initFrom
        }
        if let referenceID = reference.sampler {
            if let mapped = images[referenceID] {
                return mapped
            }
            return referenceID
        }
        return nil
    }

    private func stripReference(_ value: String) -> String {
        if value.hasPrefix("#") {
            return String(value.dropFirst())
        }
        if value.hasPrefix("./") {
            return String(value.dropFirst(2))
        }
        return value
    }

    private func parseFloats(_ text: String) -> [CGFloat] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [] }
        return
            trimmed
            .split(whereSeparator: { $0.isWhitespace || $0 == "," })
            .compactMap { CGFloat($0) }
    }

    private func parseInts(_ text: String) -> [Int] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return [] }
        return
            trimmed
            .split(whereSeparator: { $0.isWhitespace || $0 == "," })
            .compactMap { Int($0) }
    }
}
