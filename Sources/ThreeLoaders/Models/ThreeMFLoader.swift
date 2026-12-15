import CoreGraphics
import Foundation
import ThreeCodecs
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private struct ThreeMFRelationship {
    let target: String
    let id: String
    let type: String
}

private struct ThreeMFBaseMaterial {
    let name: String
    let displayColor: String
    let displayPropertiesId: String?
}

private struct ThreeMFBaseMaterials {
    let id: String
    let materials: [ThreeMFBaseMaterial]
}

private struct ThreeMFTexture2D {
    let id: String
    let path: String
    let contentType: String
    let tileStyleU: String?
    let tileStyleV: String?
    let filter: String?
}

private struct ThreeMFTextureGroup {
    let id: String
    let textureId: String
    let uvs: [CGFloat]
}

private struct ThreeMFColorGroup {
    let id: String
    let colors: [CGFloat]
}

private struct ThreeMFMetallic {
    let name: String
    let metallicness: CGFloat
    let roughness: CGFloat
}

private struct ThreeMFMetallicProperties {
    let id: String
    let data: [ThreeMFMetallic]
}

private struct ThreeMFTriangle {
    let v1: Int
    let v2: Int
    let v3: Int
    let p1: Int?
    let p2: Int?
    let p3: Int?
    let pid: String?
}

private struct ThreeMFMesh {
    let vertices: [CGFloat]
    let triangles: [Int]
    let triangleProperties: [ThreeMFTriangle]
}

private struct ThreeMFComponent {
    let objectId: String
    let transform: Matrix4?
}

private struct ThreeMFObject {
    let id: String
    let type: String?
    let pid: String?
    let pindex: Int?
    let name: String?
    let mesh: ThreeMFMesh?
    let components: [ThreeMFComponent]?
}

private struct ThreeMFBuildItem {
    let objectId: String
    let transform: Matrix4?
}

private struct ThreeMFModel {
    var unit: String = "millimeter"
    var metadata: [String: String] = [:]
    var basematerials: [String: ThreeMFBaseMaterials] = [:]
    var texture2d: [String: ThreeMFTexture2D] = [:]
    var textureGroups: [String: ThreeMFTextureGroup] = [:]
    var colorGroups: [String: ThreeMFColorGroup] = [:]
    var metallic: [String: ThreeMFMetallicProperties] = [:]
    var objects: [String: ThreeMFObject] = [:]
    var build: [ThreeMFBuildItem] = []
    var objectOrder: [String] = []
}

private struct ThreeMFDocument {
    var rels: [ThreeMFRelationship] = []
    var modelRels: [ThreeMFRelationship] = []
    var models: [String: ThreeMFModel] = [:]
    var modelOrder: [String] = []
    var textures: [String: Data] = [:]
}

/// Loads 3D Manufacturing Format (`.3mf`) archives into a `Group`.
///
/// The loader reads the ZIP container, relationship files, and model XML. It
/// supports mesh and component objects, build items and transforms, base
/// materials (including metallic display properties), color groups with vertex
/// colors, and texture 2D groups. Beam lattices, implicit functions, and
/// extensions are not supported.
///
/// ```js
/// const loader = new ThreeMFLoader();
///
/// const object = await loader.loadAsync( './models/3mf/truck.3mf' );
/// object.rotation.set( - Math.PI / 2, 0, 0 ); // z-up conversion
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = ThreeMFLoader()
/// let object = try await loader.loadAsync("models/3mf/truck.3mf") as? Group
/// object?.rotation.set(-CGFloat.pi / 2, 0, 0) // z-up conversion
/// scene.add(object ?? Group())
/// ```
@MainActor
open class ThreeMFLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a 3MF file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.3mf', ( object ) => scene.add( object ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.3mf") { object in
    ///     scene.add(object)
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
            onLoad: onLoad.map { callback in { object in callback(object) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a 3MF file asynchronously.
    ///
    /// ```js
    /// const object = await loader.loadAsync( 'model.3mf' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.loadAsync("model.3mf") as? Group
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Group?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { object in
                    result = object
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("ThreeMFLoader: No object was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses 3MF archive bytes and returns the resulting group.
    ///
    /// ```js
    /// const object = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let object = try loader.parse(data)
    /// ```
    public func parse(_ data: Data) throws -> Group {
        let document = try loadDocument(data)
        var objects: [String: Object3D] = [:]
        var building = Set<String>()

        for modelName in document.modelOrder {
            guard let model = document.models[modelName] else { continue }
            for objectId in model.objectOrder {
                _ = try buildObject(
                    objectId,
                    model: model,
                    document: document,
                    objects: &objects,
                    building: &building,
                )
            }
        }

        guard
            let relationship = document.rels.first(where: {
                $0.target.split(separator: ".").last?.lowercased() == "model"
            })
        else {
            throw LoaderError("ThreeMFLoader: Cannot find model relationship in 3MF archive.")
        }
        let rootName =
            relationship.target.hasPrefix("/")
            ? String(relationship.target.dropFirst())
            : relationship.target
        guard let rootModel = document.models[rootName] else {
            throw LoaderError("ThreeMFLoader: Cannot find root model \"\(rootName)\" in 3MF archive.")
        }

        let group = Group()
        for item in rootModel.build {
            guard let source = objects[item.objectId] else {
                throw LoaderError("ThreeMFLoader: Build item references missing object \"\(item.objectId)\".")
            }
            let object3D = source.clone()
            if let transform = item.transform {
                object3D.applyMatrix4(transform)
            }
            group.add(object3D)
        }
        return group
    }

    /// Parses 3MF data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
    }

    private func loadDocument(_ data: Data) throws -> ThreeMFDocument {
        let archive: ZipArchive
        do {
            archive = try ZipArchive(data: data)
        } catch {
            throw LoaderError("ThreeMFLoader: Unable to read 3MF archive: \(error).")
        }

        var relsName: String?
        var modelRelsName: String?
        var rootModelName: String?
        var modelPartNames: [String] = []
        var textureNames: [String] = []

        for entry in archive.entries {
            let path = entry.path
            if path.hasSuffix("_rels/.rels") {
                relsName = path
            } else if path.range(of: #"^3D/_rels/.*\.model\.rels$"#, options: .regularExpression) != nil {
                modelRelsName = path
            } else if path.range(of: #"^3D/[^/]*\.model$"#, options: .regularExpression) != nil {
                rootModelName = path
            } else if path.range(of: #"^3D/.*/[^/]*\.model$"#, options: .regularExpression) != nil {
                modelPartNames.append(path)
            } else if path.range(of: #"^3D/Textures?/.*"#, options: .regularExpression) != nil {
                textureNames.append(path)
            }
        }

        guard let relsName else {
            throw LoaderError("ThreeMFLoader: Cannot find relationship file `rels` in 3MF archive.")
        }
        guard let rootModelName else {
            throw LoaderError("ThreeMFLoader: Cannot find root model in 3MF archive.")
        }
        modelPartNames.append(rootModelName)

        var document = ThreeMFDocument()

        let relsData: Data
        do {
            relsData = try archive.data(for: relsName)
        } catch {
            throw LoaderError("ThreeMFLoader: Unable to read \(relsName): \(error).")
        }
        document.rels = parseRelationships(try parseLoaderXML(relsData, loader: "ThreeMFLoader"))

        if let modelRelsName {
            let modelRelsData: Data
            do {
                modelRelsData = try archive.data(for: modelRelsName)
            } catch {
                throw LoaderError("ThreeMFLoader: Unable to read \(modelRelsName): \(error).")
            }
            document.modelRels = parseRelationships(
                try parseLoaderXML(modelRelsData, loader: "ThreeMFLoader")
            )
        }

        for textureName in textureNames {
            do {
                document.textures[textureName] = try archive.data(for: textureName)
            } catch {
                throw LoaderError("ThreeMFLoader: Unable to read \(textureName): \(error).")
            }
        }

        for modelName in modelPartNames {
            let modelData: Data
            do {
                modelData = try archive.data(for: modelName)
            } catch {
                throw LoaderError("ThreeMFLoader: Unable to read \(modelName): \(error).")
            }
            let root = try parseLoaderXML(modelData, loader: "ThreeMFLoader")
            guard root.name.lowercased() == "model" else {
                throw LoaderError("ThreeMFLoader: Error loading 3MF - no 3MF document found: \(modelName)")
            }
            document.models[modelName] = try parseModel(root)
            document.modelOrder.append(modelName)
        }
        return document
    }

    private func parseRelationships(_ root: LoaderXMLNode) -> [ThreeMFRelationship] {
        root.descendants(named: "Relationship").map { node in
            ThreeMFRelationship(
                target: node.attribute("Target") ?? "",
                id: node.attribute("Id") ?? "",
                type: node.attribute("Type") ?? "",
            )
        }
    }

    private func parseModel(_ root: LoaderXMLNode) throws -> ThreeMFModel {
        var model = ThreeMFModel()
        model.unit = root.attribute("unit") ?? "millimeter"

        let validMetadata: Set<String> = [
            "Title", "Designer", "Description", "Copyright", "LicenseTerms",
            "Rating", "CreationDate", "ModificationDate",
        ]
        for metadata in root.childrenIgnoringCase("metadata") {
            if let name = metadata.attribute("name"), validMetadata.contains(name) {
                model.metadata[name] = metadata.trimmedText
            }
        }

        if let resources = root.childIgnoringCase("resources") {
            for node in resources.children {
                let lowered = node.name.lowercased()
                if lowered == "basematerials" {
                    let basematerials = try parseBaseMaterials(node)
                    model.basematerials[basematerials.id] = basematerials
                } else if lowered == "texture2d" {
                    let texture = parseTexture2D(node)
                    model.texture2d[texture.id] = texture
                } else if lowered == "texture2dgroup" {
                    let group = try parseTextureGroup(node)
                    model.textureGroups[group.id] = group
                } else if lowered == "colorgroup" {
                    let group = parseColorGroup(node)
                    model.colorGroups[group.id] = group
                } else if lowered == "pbmetallicdisplayproperties" {
                    let metallic = parseMetallicProperties(node)
                    model.metallic[metallic.id] = metallic
                } else if lowered == "object" {
                    let object = try parseObject(node)
                    model.objects[object.id] = object
                    model.objectOrder.append(object.id)
                }
            }
        }

        if let build = root.childIgnoringCase("build") {
            for item in build.childrenIgnoringCase("item") {
                guard let objectId = item.attribute("objectid") else {
                    throw LoaderError("ThreeMFLoader: Build item is missing objectid.")
                }
                model.build.append(
                    ThreeMFBuildItem(
                        objectId: objectId,
                        transform: item.attribute("transform").flatMap(parseTransform),
                    )
                )
            }
        }
        return model
    }

    private func parseBaseMaterials(_ node: LoaderXMLNode) throws -> ThreeMFBaseMaterials {
        guard let id = node.attribute("id") else {
            throw LoaderError("ThreeMFLoader: Basematerials resource is missing id.")
        }
        let materials = node.childrenIgnoringCase("base").map { base in
            ThreeMFBaseMaterial(
                name: base.attribute("name") ?? "",
                displayColor: base.attribute("displaycolor") ?? "#FFFFFFFF",
                displayPropertiesId: base.attribute("displaypropertiesid"),
            )
        }
        return ThreeMFBaseMaterials(id: id, materials: materials)
    }

    private func parseTexture2D(_ node: LoaderXMLNode) -> ThreeMFTexture2D {
        ThreeMFTexture2D(
            id: node.attribute("id") ?? "",
            path: node.attribute("path") ?? "",
            contentType: node.attribute("contenttype") ?? "",
            tileStyleU: node.attribute("tilestyleu"),
            tileStyleV: node.attribute("tilestylev"),
            filter: node.attribute("filter"),
        )
    }

    private func parseTextureGroup(_ node: LoaderXMLNode) throws -> ThreeMFTextureGroup {
        guard let id = node.attribute("id") else {
            throw LoaderError("ThreeMFLoader: Texture2DGroup resource is missing id.")
        }
        var uvs: [CGFloat] = []
        for coordinate in node.childrenIgnoringCase("tex2coord") {
            guard let u = coordinate.attribute("u").flatMap(cgFloatFromString),
                let v = coordinate.attribute("v").flatMap(cgFloatFromString)
            else {
                throw LoaderError("ThreeMFLoader: Invalid tex2coord value.")
            }
            uvs.append(u)
            uvs.append(v)
        }
        return ThreeMFTextureGroup(
            id: id,
            textureId: node.attribute("texid") ?? "",
            uvs: uvs,
        )
    }

    private func parseColorGroup(_ node: LoaderXMLNode) -> ThreeMFColorGroup {
        var colors: [CGFloat] = []
        for colorNode in node.childrenIgnoringCase("color") {
            let style = (colorNode.attribute("color") ?? "#000000").prefix(7)
            var color = Color()
            color.setStyle(String(style), SRGBColorSpace)
            colors.append(color.r)
            colors.append(color.g)
            colors.append(color.b)
        }
        return ThreeMFColorGroup(id: node.attribute("id") ?? "", colors: colors)
    }

    private func parseMetallicProperties(_ node: LoaderXMLNode) -> ThreeMFMetallicProperties {
        let entries = node.descendantsIgnoringCase("pbmetallic").map { metallic in
            ThreeMFMetallic(
                name: metallic.attribute("name") ?? "",
                metallicness: metallic.attribute("metallicness").flatMap(cgFloatFromString) ?? 0,
                roughness: metallic.attribute("roughness").flatMap(cgFloatFromString) ?? 1,
            )
        }
        return ThreeMFMetallicProperties(id: node.attribute("id") ?? "", data: entries)
    }

    private func parseObject(_ node: LoaderXMLNode) throws -> ThreeMFObject {
        guard let id = node.attribute("id") else {
            throw LoaderError("ThreeMFLoader: Object resource is missing id.")
        }
        var mesh: ThreeMFMesh?
        var components: [ThreeMFComponent]?

        if let meshNode = node.childIgnoringCase("mesh") {
            mesh = try parseMesh(meshNode)
        }
        if let componentsNode = node.childIgnoringCase("components") {
            components = try componentsNode.childrenIgnoringCase("component").map { component in
                guard let objectId = component.attribute("objectid") else {
                    throw LoaderError("ThreeMFLoader: Component is missing objectid.")
                }
                return ThreeMFComponent(
                    objectId: objectId,
                    transform: component.attribute("transform").flatMap(parseTransform),
                )
            }
        }
        return ThreeMFObject(
            id: id,
            type: node.attribute("type"),
            pid: node.attribute("pid"),
            pindex: node.attribute("pindex").flatMap(Int.init),
            name: node.attribute("name"),
            mesh: mesh,
            components: components,
        )
    }

    private func parseMesh(_ node: LoaderXMLNode) throws -> ThreeMFMesh {
        var vertices: [CGFloat] = []
        if let verticesNode = node.childIgnoringCase("vertices") {
            for vertex in verticesNode.childrenIgnoringCase("vertex") {
                guard let x = vertex.attribute("x").flatMap(cgFloatFromString),
                    let y = vertex.attribute("y").flatMap(cgFloatFromString),
                    let z = vertex.attribute("z").flatMap(cgFloatFromString)
                else {
                    throw LoaderError("ThreeMFLoader: Invalid vertex coordinate.")
                }
                vertices.append(x)
                vertices.append(y)
                vertices.append(z)
            }
        }
        guard vertices.count % 3 == 0 else {
            throw LoaderError("ThreeMFLoader: Vertex list is incomplete.")
        }

        var triangles: [Int] = []
        var triangleProperties: [ThreeMFTriangle] = []
        if let trianglesNode = node.childIgnoringCase("triangles") {
            for triangle in trianglesNode.childrenIgnoringCase("triangle") {
                guard let v1 = triangle.attribute("v1").flatMap(Int.init),
                    let v2 = triangle.attribute("v2").flatMap(Int.init),
                    let v3 = triangle.attribute("v3").flatMap(Int.init)
                else {
                    throw LoaderError("ThreeMFLoader: Invalid triangle vertex index.")
                }
                triangles.append(v1)
                triangles.append(v2)
                triangles.append(v3)
                let property = ThreeMFTriangle(
                    v1: v1,
                    v2: v2,
                    v3: v3,
                    p1: triangle.attribute("p1").flatMap(Int.init),
                    p2: triangle.attribute("p2").flatMap(Int.init),
                    p3: triangle.attribute("p3").flatMap(Int.init),
                    pid: triangle.attribute("pid"),
                )
                let vertexCount = vertices.count / 3
                guard v1 >= 0, v1 < vertexCount, v2 >= 0, v2 < vertexCount, v3 >= 0, v3 < vertexCount else {
                    throw LoaderError("ThreeMFLoader: Triangle vertex index out of range.")
                }
                triangleProperties.append(property)
            }
        }
        return ThreeMFMesh(
            vertices: vertices,
            triangles: triangles,
            triangleProperties: triangleProperties,
        )
    }

    private func parseTransform(_ text: String) -> Matrix4? {
        let values = text.split(whereSeparator: { $0.isWhitespace }).compactMap { CGFloat($0) }
        guard values.count >= 12 else { return nil }
        var matrix = Matrix4()
        matrix.set(
            values[0],
            values[3],
            values[6],
            values[9],
            values[1],
            values[4],
            values[7],
            values[10],
            values[2],
            values[5],
            values[8],
            values[11],
            0,
            0,
            0,
            1,
        )
        return matrix
    }

    private func buildObject(
        _ objectId: String,
        model: ThreeMFModel,
        document: ThreeMFDocument,
        objects: inout [String: Object3D],
        building: inout Set<String>,
    ) throws -> Object3D {
        if let existing = objects[objectId] {
            return existing
        }
        guard let objectData = model.objects[objectId] else {
            throw LoaderError("ThreeMFLoader: Object resource \"\(objectId)\" not found.")
        }
        guard !building.contains(objectId) else {
            throw LoaderError("ThreeMFLoader: Cyclic component reference at object \"\(objectId)\".")
        }
        building.insert(objectId)
        defer { building.remove(objectId) }

        let result: Object3D
        if let meshData = objectData.mesh {
            result = try buildGroup(
                meshData: meshData,
                objectData: objectData,
                model: model,
                document: document,
                objects: &objects,
                building: &building,
            )
        } else if let components = objectData.components {
            let composite = Group()
            for component in components {
                var target: Object3D
                if let existing = objects[component.objectId] {
                    target = existing
                } else {
                    target = try buildObject(
                        component.objectId,
                        model: model,
                        document: document,
                        objects: &objects,
                        building: &building,
                    )
                }
                let clone = target.clone()
                if let transform = component.transform {
                    clone.applyMatrix4(transform)
                }
                composite.add(clone)
            }
            result = composite
        } else {
            result = Group()
        }
        if let name = objectData.name {
            result.name = name
        }
        objects[objectId] = result
        return result
    }

    private struct ResourceBucket {
        let pid: String
        var triangles: [ThreeMFTriangle] = []
    }

    private func buildGroup(
        meshData: ThreeMFMesh,
        objectData: ThreeMFObject,
        model: ThreeMFModel,
        document: ThreeMFDocument,
        objects: inout [String: Object3D],
        building: inout Set<String>,
    ) throws -> Group {
        var buckets: [ResourceBucket] = []
        for triangle in meshData.triangleProperties {
            let pid = triangle.pid ?? objectData.pid ?? "default"
            if let index = buckets.firstIndex(where: { $0.pid == pid }) {
                buckets[index].triangles.append(triangle)
            } else {
                buckets.append(ResourceBucket(pid: pid, triangles: [triangle]))
            }
        }

        let group = Group()
        for bucket in buckets {
            if model.textureGroups[bucket.pid] != nil {
                let mesh = try buildTexturedMesh(
                    group: model.textureGroups[bucket.pid]!,
                    triangles: bucket.triangles,
                    meshData: meshData,
                    model: model,
                    document: document,
                    objectName: objectData.name,
                )
                group.add(mesh)
            } else if model.basematerials[bucket.pid] != nil {
                let meshes = try buildBaseMaterialMeshes(
                    basematerials: model.basematerials[bucket.pid]!,
                    triangles: bucket.triangles,
                    meshData: meshData,
                    model: model,
                    objectData: objectData,
                    objectName: objectData.name,
                )
                for mesh in meshes {
                    group.add(mesh)
                }
            } else if model.colorGroups[bucket.pid] != nil {
                let mesh = try buildVertexColorMesh(
                    colorGroup: model.colorGroups[bucket.pid]!,
                    triangles: bucket.triangles,
                    meshData: meshData,
                    objectData: objectData,
                    objectName: objectData.name,
                )
                group.add(mesh)
            } else if bucket.pid == "default" {
                let mesh = buildDefaultMesh(meshData: meshData, objectName: objectData.name)
                group.add(mesh)
            } else {
                throw LoaderError("ThreeMFLoader: Unsupported resource type for pid \"\(bucket.pid)\".")
            }
        }
        return group
    }

    private func buildBaseMaterialMeshes(
        basematerials: ThreeMFBaseMaterials,
        triangles: [ThreeMFTriangle],
        meshData: ThreeMFMesh,
        model: ThreeMFModel,
        objectData: ThreeMFObject,
        objectName: String?,
    ) throws -> [Mesh] {
        var order: [Int] = []
        var grouped: [Int: [ThreeMFTriangle]] = [:]
        for triangle in triangles {
            guard let pindex = triangle.p1 ?? objectData.pindex else {
                throw LoaderError("ThreeMFLoader: Missing material index for triangle.")
            }
            if grouped[pindex] == nil {
                grouped[pindex] = []
                order.append(pindex)
            }
            grouped[pindex]?.append(triangle)
        }

        var meshes: [Mesh] = []
        for index in order {
            guard index >= 0, index < basematerials.materials.count else {
                throw LoaderError("ThreeMFLoader: Base material index out of range.")
            }
            let material = try buildBaseMaterial(
                basematerials.materials[index],
                index: index,
                model: model,
            )
            var positions: [CGFloat] = []
            for triangle in grouped[index] ?? [] {
                for vertexIndex in [triangle.v1, triangle.v2, triangle.v3] {
                    positions.append(meshData.vertices[vertexIndex * 3])
                    positions.append(meshData.vertices[vertexIndex * 3 + 1])
                    positions.append(meshData.vertices[vertexIndex * 3 + 2])
                }
            }
            let geometry = BufferGeometry()
            geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
            let mesh = Mesh(geometry, material)
            if let objectName { mesh.name = objectName }
            meshes.append(mesh)
        }
        return meshes
    }

    private func buildBaseMaterial(
        _ materialData: ThreeMFBaseMaterial,
        index: Int,
        model: ThreeMFModel,
    ) throws -> Material {
        let colorStyle = String(materialData.displayColor.prefix(7))
        var color = Color()
        color.setStyle(colorStyle, SRGBColorSpace)

        var material: Material
        if let propertiesId = materialData.displayPropertiesId,
            let metallic = model.metallic[propertiesId],
            index >= 0, index < metallic.data.count
        {
            let metallicData = metallic.data[index]
            let standard = MeshStandardMaterial(
                parameters: .init(
                    roughness: metallicData.roughness,
                    metalness: metallicData.metallicness,
                    flatShading: true,
                )
            )
            standard.color = color
            standard.name = materialData.name
            material = standard
        } else {
            let phong = MeshPhongMaterial(parameters: .init(color: color, flatShading: true))
            phong.name = materialData.name
            material = phong
        }

        if materialData.displayColor.count == 9 {
            let alphaText = materialData.displayColor.dropFirst(7)
            if let alpha = UInt8(alphaText, radix: 16) {
                material.opacity = CGFloat(alpha) / 255
            }
        }
        return material
    }

    private func buildTexture(
        _ group: ThreeMFTextureGroup,
        model: ThreeMFModel,
        document: ThreeMFDocument,
    ) throws -> Texture? {
        guard let descriptor = model.texture2d[group.textureId] else {
            return nil
        }
        let normalizedPath = descriptor.path.hasPrefix("/") ? String(descriptor.path.dropFirst()) : descriptor.path
        guard let data = document.textures[normalizedPath] else {
            return nil
        }
        let texture = Texture()
        do {
            texture.image = try ImageLoader.decodeImageSource(data: data)
        } catch {
            throw LoaderError("ThreeMFLoader: Unable to decode texture \(descriptor.path): \(error).")
        }
        texture.colorSpace = SRGBColorSpace
        switch descriptor.tileStyleU {
        case "wrap": texture.wrapS = RepeatWrapping
        case "mirror": texture.wrapS = MirroredRepeatWrapping
        case "none", "clamp": texture.wrapS = ClampToEdgeWrapping
        default: texture.wrapS = RepeatWrapping
        }
        switch descriptor.tileStyleV {
        case "wrap": texture.wrapT = RepeatWrapping
        case "mirror": texture.wrapT = MirroredRepeatWrapping
        case "none", "clamp": texture.wrapT = ClampToEdgeWrapping
        default: texture.wrapT = RepeatWrapping
        }
        switch descriptor.filter {
        case "auto":
            texture.magFilter = LinearFilter
            texture.minFilter = LinearMipmapLinearFilter
        case "linear":
            texture.magFilter = LinearFilter
            texture.minFilter = LinearFilter
            texture.generateMipmaps = false
        case "nearest":
            texture.magFilter = NearestFilter
            texture.minFilter = NearestFilter
            texture.generateMipmaps = false
        default:
            texture.magFilter = LinearFilter
            texture.minFilter = LinearMipmapLinearFilter
        }
        texture.needsUpdate = true
        return texture
    }

    private func buildTexturedMesh(
        group: ThreeMFTextureGroup,
        triangles: [ThreeMFTriangle],
        meshData: ThreeMFMesh,
        model: ThreeMFModel,
        document: ThreeMFDocument,
        objectName: String?,
    ) throws -> Mesh {
        var positions: [CGFloat] = []
        var uvs: [CGFloat] = []
        let uvCount = group.uvs.count / 2
        for triangle in triangles {
            for vertexIndex in [triangle.v1, triangle.v2, triangle.v3] {
                positions.append(meshData.vertices[vertexIndex * 3])
                positions.append(meshData.vertices[vertexIndex * 3 + 1])
                positions.append(meshData.vertices[vertexIndex * 3 + 2])
            }
            guard let p1 = triangle.p1, let p2 = triangle.p2, let p3 = triangle.p3,
                p1 >= 0, p1 < uvCount, p2 >= 0, p2 < uvCount, p3 >= 0, p3 < uvCount
            else {
                throw LoaderError("ThreeMFLoader: Missing or invalid texture coordinates for triangle.")
            }
            for uvIndex in [p1, p2, p3] {
                uvs.append(group.uvs[uvIndex * 2])
                uvs.append(group.uvs[uvIndex * 2 + 1])
            }
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setAttribute("uv", Float32BufferAttribute(uvs, 2))
        let texture = try buildTexture(group, model: model, document: document)
        let material = MeshPhongMaterial(parameters: .init(map: texture, flatShading: true))
        let mesh = Mesh(geometry, material)
        if let objectName { mesh.name = objectName }
        return mesh
    }

    private func buildVertexColorMesh(
        colorGroup: ThreeMFColorGroup,
        triangles: [ThreeMFTriangle],
        meshData: ThreeMFMesh,
        objectData: ThreeMFObject,
        objectName: String?,
    ) throws -> Mesh {
        var positions: [CGFloat] = []
        var colors: [CGFloat] = []
        let colorCount = colorGroup.colors.count / 3
        for triangle in triangles {
            for vertexIndex in [triangle.v1, triangle.v2, triangle.v3] {
                positions.append(meshData.vertices[vertexIndex * 3])
                positions.append(meshData.vertices[vertexIndex * 3 + 1])
                positions.append(meshData.vertices[vertexIndex * 3 + 2])
            }
            let p1 = triangle.p1 ?? objectData.pindex
            let p2 = triangle.p2 ?? p1
            let p3 = triangle.p3 ?? p1
            guard let p1, let p2, let p3,
                p1 >= 0, p1 < colorCount, p2 >= 0, p2 < colorCount, p3 >= 0, p3 < colorCount
            else {
                throw LoaderError("ThreeMFLoader: Missing or invalid color index for triangle.")
            }
            for colorIndex in [p1, p2, p3] {
                colors.append(colorGroup.colors[colorIndex * 3])
                colors.append(colorGroup.colors[colorIndex * 3 + 1])
                colors.append(colorGroup.colors[colorIndex * 3 + 2])
            }
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
        let material = MeshPhongMaterial(parameters: .init(vertexColors: true, flatShading: true))
        let mesh = Mesh(geometry, material)
        if let objectName { mesh.name = objectName }
        return mesh
    }

    private func buildDefaultMesh(meshData: ThreeMFMesh, objectName: String?) -> Mesh {
        let geometry = BufferGeometry()
        geometry.setIndex(meshData.triangles)
        geometry.setAttribute("position", Float32BufferAttribute(meshData.vertices, 3))
        let material = MeshPhongMaterial(
            parameters: .init(
                name: Loader.DEFAULT_MATERIAL_NAME,
                color: 0xffffff,
                flatShading: true,
            )
        )
        let mesh = Mesh(geometry, material)
        if let objectName { mesh.name = objectName }
        return mesh
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Group) -> Void)?,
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
                    let error = LoaderError("ThreeMFLoader: Expected binary 3MF data for \"\(url)\".")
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
