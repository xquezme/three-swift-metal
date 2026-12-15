import CoreGraphics
import Foundation
import ThreeCodecs
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

private struct AMFColor {
    var r: CGFloat = 1
    var g: CGFloat = 1
    var b: CGFloat = 1
    var a: CGFloat = 1
}

private struct AMFMesh {
    var vertices: [CGFloat] = []
    var normals: [CGFloat] = []
    var volumes: [AMFVolume] = []
    var color: AMFColor?
}

private struct AMFVolume {
    var name: String = ""
    var triangles: [Int] = []
    var materialId: String?
}

private struct AMFObject {
    var name: String = "amfobject"
    var meshes: [AMFMesh] = []
}

/// Loads AMF (Additive Manufacturing File) models from XML or ZIP-compressed XML.
///
/// Materials, colors, alpha transparency, object names, meshes with multiple
/// volumes, and unit scaling (`millimeter`, `inch`, `feet`, `meter`, `micron`)
/// are supported. Constellation layout is not supported, matching Three.js.
///
/// ```js
/// const loader = new AMFLoader();
///
/// const object = await loader.loadAsync( './models/amf/rook.amf' );
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = AMFLoader()
/// let object = try await loader.loadAsync("models/amf/rook.amf") as? Group
/// scene.add(object ?? Group())
/// ```
@MainActor
open class AMFLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading an AMF file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.amf', ( object ) => scene.add( object ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.amf") { object in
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

    /// Loads an AMF file asynchronously.
    ///
    /// ```js
    /// const object = await loader.loadAsync( 'model.amf' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.loadAsync("model.amf") as? Group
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
            throw LoaderError("AMFLoader: No object was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses AMF XML or ZIP-compressed AMF bytes and returns the resulting group.
    ///
    /// ```js
    /// const object = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let object = try loader.parse(data)
    /// ```
    public func parse(_ data: Data) throws -> Group {
        let xmlData = try loadDocument(data)
        let root = try parseLoaderXML(xmlData, loader: "AMFLoader")
        guard root.name.lowercased() == "amf" else {
            throw LoaderError("AMFLoader: Error loading AMF - no AMF document found.")
        }

        let scale = documentScale(root)
        var amfName = ""
        var amfAuthor = ""
        var materials: [String: MeshPhongMaterial] = [:]
        var objects: [(id: String, object: AMFObject)] = []

        for child in root.children {
            if child.name == "metadata", child.attribute("type") == "name" {
                amfName = child.trimmedText
            } else if child.name == "metadata", child.attribute("type") == "author" {
                amfAuthor = child.trimmedText
            } else if child.name == "material" {
                let loaded = try loadMaterial(child)
                materials[loaded.id] = loaded.material
            } else if child.name == "object" {
                let loaded = try loadObject(child)
                objects.append(loaded)
            }
        }

        let sceneObject = Group()
        let defaultMaterial = MeshPhongMaterial(
            parameters: .init(
                name: Loader.DEFAULT_MATERIAL_NAME,
                color: Color(0xaaaaff),
                flatShading: true,
            )
        )
        sceneObject.name = amfName
        sceneObject.userData["author"] = amfAuthor
        sceneObject.userData["loader"] = "AMF"

        for entry in objects {
            let part = entry.object
            let newObject = Group()
            newObject.name = part.name
            for mesh in part.meshes {
                var objectDefaultMaterial: MeshPhongMaterial = defaultMaterial
                if let meshColor = mesh.color {
                    let cloned = defaultMaterial.clone()
                    cloned.color = Color(meshColor.r, meshColor.g, meshColor.b)
                    if meshColor.a != 1 {
                        cloned.transparent = true
                        cloned.opacity = meshColor.a
                    }
                    objectDefaultMaterial = cloned
                }
                guard mesh.vertices.count % 3 == 0 else {
                    throw LoaderError("AMFLoader: Vertex coordinate list is incomplete.")
                }
                let vertexCount = mesh.vertices.count / 3
                let vertices = Float32BufferAttribute(mesh.vertices, 3)
                let normals = mesh.normals.isEmpty ? nil : Float32BufferAttribute(mesh.normals, 3)

                for volume in mesh.volumes {
                    let geometry = BufferGeometry()
                    for index in volume.triangles {
                        guard index >= 0, index < vertexCount else {
                            throw LoaderError("AMFLoader: Triangle vertex index out of range.")
                        }
                    }
                    geometry.setIndex(volume.triangles)
                    geometry.setAttribute("position", vertices.clone())
                    if let normals {
                        geometry.setAttribute("normal", normals.clone())
                    }
                    let selected: MeshPhongMaterial
                    if let materialId = volume.materialId, let material = materials[materialId] {
                        selected = material
                    } else {
                        selected = objectDefaultMaterial
                    }
                    geometry.scale(scale, scale, scale)
                    newObject.add(Mesh(geometry, selected.clone()))
                }
            }
            sceneObject.add(newObject)
        }
        return sceneObject
    }

    /// Parses AMF data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
    }

    private func loadDocument(_ data: Data) throws -> Data {
        let bytes = [UInt8](data)
        if bytes.count >= 2, bytes[0] == 0x50, bytes[1] == 0x4B {
            let archive: ZipArchive
            do {
                archive = try ZipArchive(data: data)
            } catch {
                throw LoaderError("AMFLoader: Unable to read ZIP archive: \(error).")
            }
            guard let entry = archive.entries.first(where: { $0.path.lowercased().hasSuffix(".amf") }) else {
                throw LoaderError("AMFLoader: ZIP archive does not contain an .amf file.")
            }
            do {
                return try archive.data(for: entry.path)
            } catch {
                throw LoaderError("AMFLoader: Unable to extract \(entry.path): \(error).")
            }
        }
        return data
    }

    private func documentScale(_ root: LoaderXMLNode) -> CGFloat {
        var scale: CGFloat = 1
        var unit = "millimeter"
        if let value = root.attribute("unit") {
            unit = value.lowercased()
        }
        switch unit {
        case "millimeter":
            scale = 1
        case "inch":
            scale = 25.4
        case "feet":
            scale = 304.8
        case "meter":
            scale = 1000
        case "micron":
            scale = 0.001
        default:
            break
        }
        return scale
    }

    private func loadColor(_ node: LoaderXMLNode) throws -> AMFColor {
        var color = AMFColor()
        for child in node.children {
            switch child.name {
            case "r":
                color.r = try amfFloat(child.trimmedText)
            case "g":
                color.g = try amfFloat(child.trimmedText)
            case "b":
                color.b = try amfFloat(child.trimmedText)
            case "a":
                color.a = try amfFloat(child.trimmedText)
            default:
                break
            }
        }
        return color
    }

    private func loadMaterial(_ node: LoaderXMLNode) throws -> (id: String, material: MeshPhongMaterial) {
        let id = node.attribute("id") ?? ""
        var name = "AMF Material"
        var color = AMFColor()
        for child in node.children {
            if child.name == "metadata", child.attribute("type") == "name" {
                name = child.trimmedText
            } else if child.name == "color" {
                color = try loadColor(child)
            }
        }
        let material = MeshPhongMaterial(
            parameters: .init(
                color: Color(color.r, color.g, color.b),
                flatShading: true,
            )
        )
        material.name = name
        if color.a != 1 {
            material.transparent = true
            material.opacity = color.a
        }
        return (id, material)
    }

    private func loadMeshVertices(_ node: LoaderXMLNode) throws -> (vertices: [CGFloat], normals: [CGFloat]) {
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        for vertex in node.children where vertex.name == "vertex" {
            for child in vertex.children {
                if child.name == "coordinates" {
                    let x = try amfFloat(requiredText(child, "x"))
                    let y = try amfFloat(requiredText(child, "y"))
                    let z = try amfFloat(requiredText(child, "z"))
                    vertices.append(x)
                    vertices.append(y)
                    vertices.append(z)
                } else if child.name == "normal" {
                    let nx = try amfFloat(requiredText(child, "nx"))
                    let ny = try amfFloat(requiredText(child, "ny"))
                    let nz = try amfFloat(requiredText(child, "nz"))
                    normals.append(nx)
                    normals.append(ny)
                    normals.append(nz)
                }
            }
        }
        return (vertices, normals)
    }

    private func loadMeshVolume(_ node: LoaderXMLNode) throws -> AMFVolume {
        var volume = AMFVolume()
        volume.materialId = node.attribute("materialid")
        for child in node.children {
            if child.name == "metadata", child.attribute("type") == "name" {
                volume.name = child.trimmedText
            } else if child.name == "triangle" {
                let v1 = try amfInt(requiredText(child, "v1"))
                let v2 = try amfInt(requiredText(child, "v2"))
                let v3 = try amfInt(requiredText(child, "v3"))
                volume.triangles.append(v1)
                volume.triangles.append(v2)
                volume.triangles.append(v3)
            }
        }
        return volume
    }

    private func loadObject(_ node: LoaderXMLNode) throws -> (id: String, object: AMFObject) {
        let id = node.attribute("id") ?? ""
        var object = AMFObject()
        var currentColor: AMFColor?
        for child in node.children {
            if child.name == "metadata", child.attribute("type") == "name" {
                object.name = child.trimmedText
            } else if child.name == "color" {
                currentColor = try loadColor(child)
            } else if child.name == "mesh" {
                var mesh = AMFMesh()
                mesh.color = currentColor
                for meshChild in child.children {
                    if meshChild.name == "vertices" {
                        let loaded = try loadMeshVertices(meshChild)
                        mesh.vertices.append(contentsOf: loaded.vertices)
                        mesh.normals.append(contentsOf: loaded.normals)
                    } else if meshChild.name == "volume" {
                        mesh.volumes.append(try loadMeshVolume(meshChild))
                    }
                }
                object.meshes.append(mesh)
            }
        }
        return (id, object)
    }

    private func requiredText(_ node: LoaderXMLNode, _ name: String) throws -> String {
        guard let child = node.child(name) else {
            throw LoaderError("AMFLoader: Missing <\(name)> element.")
        }
        return child.trimmedText
    }

    private func amfFloat(_ text: String) throws -> CGFloat {
        guard let value = Double(text) else {
            throw LoaderError("AMFLoader: Invalid number \"\(text)\".")
        }
        return CGFloat(value)
    }

    private func amfInt(_ text: String) throws -> Int {
        guard let value = Int(text) else {
            throw LoaderError("AMFLoader: Invalid integer \"\(text)\".")
        }
        return value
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
                    let error = LoaderError("AMFLoader: Expected binary AMF data for \"\(url)\".")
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
