import CoreGraphics
import Foundation
import ImageIO
import ThreeCodecs
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A loader for Rhinoceros 3D files and objects.
///
/// The loader reads OpenNURBS 3DM archives natively. It converts meshes, point
/// clouds, points, curves, text dots, lights, materials, layers, and instance
/// definitions into ThreeSwift objects. It does not use JavaScript or
/// WebAssembly.
///
/// The returned root object is rotated from the Z-up 3DM frame to the Y-up
/// Three.swift frame. The root scale converts the model units to meters. You
/// can read the unit scale from `userData["settings"]`.
///
/// ```js
/// const loader = new Rhino3dmLoader();
/// loader.setLibraryPath( 'https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/' );
///
/// const object = await loader.loadAsync( 'models/3dm/Rhino_Logo.3dm' );
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = Rhino3dmLoader()
/// loader.setLibraryPath("https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/")
///
/// let object = try await loader.loadAsync("models/3dm/Rhino_Logo.3dm") as? Object3D
/// if let object {
///     scene.add(object)
/// }
/// ```
@MainActor
open class Rhino3dmLoader: Loader {
    /// The path to a folder with library files.
    ///
    /// The native reader does not load JavaScript or WebAssembly files. The
    /// loader keeps this value for API compatibility.
    public var libraryPath: String = ""

    /// The URL of the last loaded asset.
    public var url: String = ""

    /// The maximum number of workers used to decode objects.
    ///
    /// The native reader decodes on the main actor. The loader keeps this
    /// value for API compatibility.
    public var workerLimit: Int = 4

    /// The number of global subdivisions applied to SubD objects.
    ///
    /// The native reader does not convert SubD objects. The loader keeps this
    /// value for API compatibility.
    public var subdivisionLevel: Int = 3

    /// The materials created by the loader.
    public var materials: [Material] = []

    /// The warnings collected while decoding.
    ///
    /// Each warning is a dictionary with a `message`, a `type`, and an
    /// optional `guid` value.
    public var warnings: [[String: Any]] = []

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Creates a loader with the given loading manager.
    ///
    /// ```js
    /// const loader = new Rhino3dmLoader( manager );
    /// ```
    ///
    /// ```swift
    /// let loader = Rhino3dmLoader(manager: manager)
    /// ```
    public convenience init(manager: LoadingManager?) {
        self.init(manager as LoadingManager?)
    }

    /// Sets the path to a folder with library files.
    ///
    /// ```js
    /// loader.setLibraryPath( 'https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/' );
    /// ```
    ///
    /// ```swift
    /// loader.setLibraryPath("https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/")
    /// ```
    @discardableResult
    public func setLibraryPath(_ path: String) -> Self {
        libraryPath = path
        return self
    }

    /// Sets the maximum number of workers used to decode objects.
    ///
    /// ```js
    /// loader.setWorkerLimit( 2 );
    /// ```
    ///
    /// ```swift
    /// loader.setWorkerLimit(2)
    /// ```
    @discardableResult
    public func setWorkerLimit(_ workerLimit: Int) -> Self {
        self.workerLimit = workerLimit
        return self
    }

    /// Sets the number of global subdivisions applied to SubD objects.
    ///
    /// ```js
    /// loader.setSubdivisionLevel( 2 );
    /// ```
    ///
    /// ```swift
    /// loader.setSubdivisionLevel(2)
    /// ```
    @discardableResult
    public func setSubdivisionLevel(_ level: Int) -> Self {
        subdivisionLevel = level
        return self
    }

    /// Starts loading a 3DM file from the given URL.
    ///
    /// ```js
    /// loader.load( 'models/3dm/Rhino_Logo.3dm', ( object ) => scene.add( object ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("models/3dm/Rhino_Logo.3dm") { object in
    ///     scene.add(object)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((Object3D) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    /// Starts loading a 3DM file from the given URL with labeled callbacks.
    public func load(
        _ url: String,
        onLoad: ((Object3D) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)? = nil,
        onError: ((Error) -> Void)? = nil,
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

    /// Loads a 3DM file asynchronously.
    ///
    /// ```js
    /// const object = await loader.loadAsync( 'models/3dm/Rhino_Logo.3dm' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.loadAsync("models/3dm/Rhino_Logo.3dm") as? Object3D
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadObjectAsync(url, onProgress: onProgress)
    }

    /// Loads a 3DM file asynchronously and returns the root object.
    public func loadAsync(_ url: String) async throws -> Object3D {
        try await loadObjectAsync(url, onProgress: nil)
    }

    /// Loads a 3DM file asynchronously and reports progress.
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> Object3D {
        try await loadObjectAsync(url, onProgress: onProgress)
    }

    /// Parses 3DM data and returns the root object.
    ///
    /// ```js
    /// const object = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let object = try loader.parse(data)
    /// ```
    public func parse(_ data: Data) throws -> Object3D {
        try parseData(data)
    }

    private func parseData(_ data: Data) throws -> Object3D {
        let object = try decode(data)
        object.userData["warnings"] = warnings
        return object
    }

    /// Parses 3DM data and delivers the result through callbacks.
    ///
    /// ```js
    /// loader.parse( arrayBuffer, onLoad, onError );
    /// ```
    ///
    /// ```swift
    /// loader.parse(data, onLoad: { object in
    ///     scene.add(object)
    /// }, onError: { error in
    ///     print(error.localizedDescription)
    /// })
    /// ```
    public func parse(
        _ data: Data,
        onLoad: @escaping (Object3D) -> Void,
        onError: @escaping (Error) -> Void,
    ) {
        do {
            onLoad(try parse(data))
        } catch {
            onError(error)
        }
    }

    /// Parses 3DM data asynchronously and returns the root object.
    ///
    /// ```js
    /// const object = await loader.parseAsync( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.parseAsync(data)
    /// ```
    public func parseAsync(_ data: Data) async throws -> Object3D {
        try parse(data)
    }

    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            return try? parseData(data)
        }
        if let bytes = data as? [UInt8] {
            return try? parseData(Data(bytes))
        }
        return nil
    }

    /// Decodes 3DM data and returns the root object.
    ///
    /// ```js
    /// const object = await loader.decodeObjects( buffer, 'models/3dm/Rhino_Logo.3dm' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.decodeObjects(data, "models/3dm/Rhino_Logo.3dm")
    /// ```
    public func decodeObjects(_ buffer: Data, _ url: String) async throws -> Object3D {
        try decode(buffer)
    }

    /// Prints debug information about the loader.
    public func debug() {
        print("Task load: []")
    }

    /// Frees the cached materials and warnings.
    public func dispose() {
        materials.removeAll()
        warnings.removeAll()
    }

    private func decode(_ data: Data) throws -> Object3D {
        let parser = try Rhino3dmParser(bytes: [UInt8](data))
        let document = try parser.parse()
        warnings.append(contentsOf: document.warnings)
        return makeScene(document)
    }

    private func loadObjectAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> Object3D {
        var result: Object3D?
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
            throw LoaderError("Rhino3dmLoader: No object was produced for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Object3D) -> Void)?,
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
        self.url = url
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("Rhino3dmLoader: Expected binary 3DM data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                Task { @MainActor in
                    do {
                        let object = try await self.decodeObjects(data, url)
                        object.userData["warnings"] = self.warnings
                        onLoad?(object)
                    } catch {
                        onError?(error)
                        self.manager.itemError(url)
                    }
                }
            },
            onProgress,
            onError,
        )
    }
}

private struct R3DMColor: Equatable {
    var r: UInt8
    var g: UInt8
    var b: UInt8
    var a: UInt8

    static let black = R3DMColor(r: 0, g: 0, b: 0, a: 255)
    static let white = R3DMColor(r: 255, g: 255, b: 255, a: 255)

    var color: Color {
        Color(CGFloat(r) / 255.0, CGFloat(g) / 255.0, CGFloat(b) / 255.0)
    }

    var dictionary: [String: Any] {
        ["r": Int(r), "g": Int(g), "b": Int(b), "a": Int(a)]
    }
}

private struct R3DMFloatColor {
    var r: Double
    var g: Double
    var b: Double
    var a: Double
}

private struct R3DMPBR {
    var baseColor: R3DMFloatColor
    var metallic: Double
    var specular: Double
    var roughness: Double
    var anisotropic: Double
    var anisotropicRotation: Double
    var sheen: Double
    var clearcoat: Double
    var clearcoatRoughness: Double
    var opacity: Double
    var subsurface: Double
    var emission: R3DMFloatColor
}

private struct R3DMTexture {
    var type: Int = 0
    var fileName: String = ""
    var fullPath: String = ""
    var wrapU: Int = 0
    var wrapV: Int = 0
    var repeatU: CGFloat = 1
    var repeatV: CGFloat = 1
    var embeddedFileId: String = ""
}

private struct R3DMMaterial {
    var id: String = ""
    var name: String = ""
    var ambient: R3DMColor = .black
    var diffuse: R3DMColor = .white
    var emission: R3DMColor = .black
    var specular: R3DMColor = .white
    var reflection: R3DMColor = .black
    var transparent: R3DMColor = .white
    var transparency: Double = 0
    var shine: Double = 0
    var reflectivity: Double = 0
    var indexOfRefraction: Double = 1.0
    var disableLighting: Bool = false
    var pbr: R3DMPBR?
    var textures: [R3DMTexture] = []
}

private struct R3DMLayer {
    var index: Int = 0
    var name: String = ""
    var color: R3DMColor = .black
    var visible: Bool = true
    var locked: Bool = false
    var renderMaterialIndex: Int = -1
    var id: String = ""
}

private struct R3DMAttributes {
    var id: String = ""
    var name: String = ""
    var url: String = ""
    var layerIndex: Int = 0
    var materialIndex: Int = -1
    var linetypeIndex: Int = -1
    var color: R3DMColor = .black
    var colorSource: Int = 0
    var materialSource: Int = 0
    var visible: Bool = true
    var mode: Int = 0
    var castsShadows: Bool = true
    var receivesShadows: Bool = true
    var groups: [Int] = []
    var objectDecoration: Int = 0
    var isInstanceDefinitionObject: Bool = false
    var drawColor: R3DMColor = .black
}

private struct R3DMPoint3 {
    var x: Double = 0
    var y: Double = 0
    var z: Double = 0

    static let zero = R3DMPoint3()

    func distance(to other: R3DMPoint3) -> Double {
        let dx = x - other.x
        let dy = y - other.y
        let dz = z - other.z
        return (dx * dx + dy * dy + dz * dz).squareRoot()
    }
}

private struct R3DMMesh {
    var vertices: [CGFloat] = []
    var normals: [CGFloat] = []
    var uvs: [CGFloat] = []
    var colors: [CGFloat] = []
    var indices: [Int] = []
}

private struct R3DMPointCloud {
    var positions: [CGFloat] = []
    var normals: [CGFloat] = []
    var colors: [CGFloat] = []
}

private struct R3DMNurbsCurveData {
    var dimension: Int = 3
    var isRational: Bool = false
    var order: Int = 0
    var cvCount: Int = 0
    var knots: [Double] = []
    var cvs: [Double] = []
}

private indirect enum R3DMCurve {
    case line(R3DMPoint3, R3DMPoint3)
    case polyline([R3DMPoint3])
    case arc(
        center: R3DMPoint3,
        xaxis: R3DMPoint3,
        yaxis: R3DMPoint3,
        radius: Double,
        angle0: Double,
        angle1: Double,
    )
    case nurbs(R3DMNurbsCurveData)
    case polyCurve([R3DMCurve])
    case unsupported(String)
}

private struct R3DMLight {
    var style: Int = 0
    var intensity: Double = 1
    var diffuse: R3DMColor = .white
    var direction: R3DMPoint3 = .zero
    var location: R3DMPoint3 = .zero
    var spotAngle: Double = 0
    var length: R3DMPoint3 = .zero
    var width: R3DMPoint3 = .zero
    var name: String = ""
}

private struct R3DMTextDot {
    var point: R3DMPoint3 = .zero
    var fontHeight: Int = 0
    var text: String = ""
    var fontFace: String = ""
}

private struct R3DMInstanceRef {
    var parentIdefId: String = ""
    var xform: [CGFloat] = []
}

private enum R3DMGeometry {
    case mesh(R3DMMesh)
    case point(R3DMPoint3)
    case pointCloud(R3DMPointCloud)
    case curve(R3DMCurve)
    case light(R3DMLight)
    case textDot(R3DMTextDot)
    case instanceReference(R3DMInstanceRef)
    case unsupported(String)
}

private struct R3DMObject {
    var objectType: String
    var className: String
    var geometry: R3DMGeometry
    var attributes: R3DMAttributes
}

private struct R3DMIdef {
    var id: String = ""
    var name: String = ""
    var objectIds: [String] = []
}

private struct R3DMDocument {
    var layers: [R3DMLayer] = []
    var materials: [R3DMMaterial] = []
    var objects: [R3DMObject] = []
    var instanceDefinitions: [R3DMIdef] = []
    var embeddedFiles: [String: Data] = [:]
    var unitName: String = "none"
    var unitSystemCode: Int = 0
    var metersPerUnit: Double = 1
    var currentLayerIndex: Int = 0
    var renderSettings: [String: Any] = [:]
    var warnings: [[String: Any]] = []
}

extension Rhino3dmLoader {
    fileprivate func makeScene(_ document: R3DMDocument) -> Object3D {
        let root = Object3D()
        var settings: [String: Any] = [
            "units": document.unitName,
            "unitSystem": document.unitSystemCode,
            "metersPerUnit": document.metersPerUnit,
            "currentLayerIndex": document.currentLayerIndex,
        ]
        settings["renderSettings"] = document.renderSettings
        root.userData["layers"] = document.layers.map { layerDictionary($0) }
        root.userData["views"] = [] as [[String: Any]]
        root.userData["namedViews"] = [] as [[String: Any]]
        root.userData["groups"] = [] as [[String: Any]]
        root.userData["strings"] = [] as [[String: Any]]
        root.userData["settings"] = settings
        root.userData["objectType"] = "File3dm"

        let idefObjectIds = Set(document.instanceDefinitions.flatMap { $0.objectIds })
        var instanceDefinitionObjects: [Object3D] = []
        var instanceReferences: [R3DMObject] = []

        for object in document.objects {
            if case .instanceReference = object.geometry {
                instanceReferences.append(object)
                continue
            }
            var attributes = object.attributes
            if idefObjectIds.contains(attributes.id) {
                attributes.isInstanceDefinitionObject = true
            }
            guard let node = createObject(object, attributes: attributes, document: document) else {
                continue
            }
            if attributes.layerIndex >= 0 && attributes.layerIndex < document.layers.count {
                node.visible = document.layers[attributes.layerIndex].visible
            }
            node.userData["objectType"] = object.objectType
            node.userData["attributes"] = attributesDictionary(attributes)
            if !attributes.name.isEmpty {
                node.name = attributes.name
            }
            if attributes.isInstanceDefinitionObject {
                instanceDefinitionObjects.append(node)
            } else {
                root.add(node)
            }
        }

        for idef in document.instanceDefinitions {
            var definitionObjects: [Object3D] = []
            for objectId in idef.objectIds {
                for candidate in instanceDefinitionObjects {
                    let attributes = candidate.userData["attributes"] as? [String: Any]
                    if attributes?["id"] as? String == objectId {
                        definitionObjects.append(candidate)
                    }
                }
            }
            for reference in instanceReferences {
                guard case .instanceReference(let data) = reference.geometry,
                    data.parentIdefId == idef.id
                else {
                    continue
                }
                let referenceObject = Object3D()
                var matrix = Matrix4()
                let xf = data.xform
                if xf.count == 16 {
                    matrix.set(
                        xf[0],
                        xf[1],
                        xf[2],
                        xf[3],
                        xf[4],
                        xf[5],
                        xf[6],
                        xf[7],
                        xf[8],
                        xf[9],
                        xf[10],
                        xf[11],
                        xf[12],
                        xf[13],
                        xf[14],
                        xf[15],
                    )
                    referenceObject.applyMatrix4(matrix)
                }
                for definitionObject in definitionObjects {
                    referenceObject.add(definitionObject.clone(true))
                }
                root.add(referenceObject)
            }
        }

        root.name = ""
        let scale = CGFloat(document.metersPerUnit)
        root.rotation = Euler(-CGFloat.pi / 2, 0, 0)
        root.scale = Vector3(scale, scale, scale)
        return root
    }

    fileprivate func layerDictionary(_ layer: R3DMLayer) -> [String: Any] {
        [
            "name": layer.name,
            "color": layer.color.dictionary,
            "visible": layer.visible,
            "locked": layer.locked,
            "renderMaterialIndex": layer.renderMaterialIndex,
            "index": layer.index,
            "id": layer.id,
        ]
    }

    fileprivate func attributesDictionary(_ attributes: R3DMAttributes) -> [String: Any] {
        var result: [String: Any] = [
            "id": attributes.id,
            "name": attributes.name,
            "url": attributes.url,
            "layerIndex": attributes.layerIndex,
            "materialIndex": attributes.materialIndex,
            "linetypeIndex": attributes.linetypeIndex,
            "color": attributes.color.dictionary,
            "colorSource": attributes.colorSource,
            "colorSourceName": colorSourceName(attributes.colorSource),
            "materialSource": attributes.materialSource,
            "materialSourceName": materialSourceName(attributes.materialSource),
            "visible": attributes.visible,
            "mode": attributes.mode,
            "castsShadows": attributes.castsShadows,
            "receivesShadows": attributes.receivesShadows,
            "isInstanceDefinitionObject": attributes.isInstanceDefinitionObject,
            "objectDecoration": attributes.objectDecoration,
            "drawColor": attributes.drawColor.dictionary,
        ]
        if !attributes.groups.isEmpty {
            result["groups"] = attributes.groups
            result["groupIds"] = attributes.groups
        }
        return result
    }

    fileprivate func materialSourceName(_ value: Int) -> String {
        switch value {
        case 1:
            return "ObjectMaterialSource_MaterialFromObject"
        case 3:
            return "ObjectMaterialSource_MaterialFromParent"
        default:
            return "ObjectMaterialSource_MaterialFromLayer"
        }
    }

    fileprivate func colorSourceName(_ value: Int) -> String {
        switch value {
        case 1:
            return "ObjectColorSource_ColorFromObject"
        case 2:
            return "ObjectColorSource_ColorFromMaterial"
        case 3:
            return "ObjectColorSource_ColorFromParent"
        default:
            return "ObjectColorSource_ColorFromLayer"
        }
    }

    fileprivate func createObject(
        _ object: R3DMObject,
        attributes: R3DMAttributes,
        document: R3DMDocument,
    ) -> Object3D? {
        switch object.geometry {
        case .mesh(let mesh):
            let geometry = meshGeometry(mesh)
            var material = meshMaterial(attributes: attributes, document: document)
            if geometry.hasAttribute("color") {
                material.vertexColors = true
            }
            material = compareMaterials(material)
            let node = Mesh(geometry, material)
            node.castShadow = attributes.castsShadows
            node.receiveShadow = attributes.receivesShadows
            return node
        case .point(let point):
            let geometry = pointGeometry(point, color: attributes.drawColor)
            let material = compareMaterials(
                PointsMaterial(
                    parameters: .init(
                        vertexColors: true,
                        size: 2,
                        sizeAttenuation: false,
                    )
                )
            )
            return Points(geometry, material)
        case .pointCloud(let cloud):
            let geometry = pointCloudGeometry(cloud)
            let material: PointsMaterial
            if geometry.hasAttribute("color") {
                material = PointsMaterial(
                    parameters: .init(
                        vertexColors: true,
                        size: 2,
                        sizeAttenuation: false,
                    )
                )
            } else {
                material = PointsMaterial(
                    parameters: .init(
                        color: attributes.drawColor.color,
                        size: 2,
                        sizeAttenuation: false,
                    )
                )
            }
            return Points(geometry, compareMaterials(material))
        case .curve(let curve):
            let points = curvePoints(curve, limit: 100)
            guard points.count >= 2 else { return nil }
            let geometry = curveGeometry(points)
            let material = compareMaterials(
                LineBasicMaterial(
                    parameters: .init(
                        color: attributes.drawColor.color
                    )
                )
            )
            return Line(geometry, material)
        case .textDot(let dot):
            return textDotNode(dot, attributes: attributes)
        case .light(let light):
            return lightNode(light, attributes: attributes)
        case .instanceReference, .unsupported:
            return nil
        }
    }

    fileprivate func meshGeometry(_ mesh: R3DMMesh) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(mesh.vertices, 3))
        if !mesh.normals.isEmpty && mesh.normals.count == mesh.vertices.count {
            geometry.setAttribute("normal", Float32BufferAttribute(mesh.normals, 3))
        }
        if !mesh.uvs.isEmpty && mesh.uvs.count == mesh.vertices.count / 3 * 2 {
            geometry.setAttribute("uv", Float32BufferAttribute(mesh.uvs, 2))
        }
        if !mesh.colors.isEmpty && mesh.colors.count == mesh.vertices.count {
            geometry.setAttribute("color", Float32BufferAttribute(mesh.colors, 3))
        }
        if !mesh.indices.isEmpty {
            geometry.setIndex(mesh.indices)
        }
        return geometry
    }

    fileprivate func pointGeometry(_ point: R3DMPoint3, color: R3DMColor) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute(
                [
                    CGFloat(point.x), CGFloat(point.y), CGFloat(point.z),
                ],
                3,
            ),
        )
        geometry.setAttribute(
            "color",
            Float32BufferAttribute(
                [
                    CGFloat(color.r) / 255.0, CGFloat(color.g) / 255.0, CGFloat(color.b) / 255.0,
                ],
                3,
            ),
        )
        return geometry
    }

    fileprivate func pointCloudGeometry(_ cloud: R3DMPointCloud) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(cloud.positions, 3))
        if !cloud.normals.isEmpty && cloud.normals.count == cloud.positions.count {
            geometry.setAttribute("normal", Float32BufferAttribute(cloud.normals, 3))
        }
        if !cloud.colors.isEmpty && cloud.colors.count == cloud.positions.count {
            geometry.setAttribute("color", Float32BufferAttribute(cloud.colors, 3))
        }
        return geometry
    }

    fileprivate func curveGeometry(_ points: [R3DMPoint3]) -> BufferGeometry {
        var positions: [CGFloat] = []
        positions.reserveCapacity(points.count * 3)
        for point in points {
            positions.append(CGFloat(point.x))
            positions.append(CGFloat(point.y))
            positions.append(CGFloat(point.z))
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        return geometry
    }

    fileprivate func textDotNode(_ dot: R3DMTextDot, attributes: R3DMAttributes) -> Object3D {
        let material = SpriteMaterial(
            parameters: .init(
                depthTest: false,
                color: attributes.drawColor.color,
            )
        )
        let sprite = Sprite(material)
        sprite.position = Vector3(CGFloat(dot.point.x), CGFloat(dot.point.y), CGFloat(dot.point.z))
        let fontHeight = CGFloat(max(1, dot.fontHeight))
        let width = CGFloat(max(1, dot.text.count)) * fontHeight * 0.6 + 10
        let height = fontHeight + 10
        sprite.scale = Vector3(width / 10, height / 10, 1)
        sprite.userData["text"] = dot.text
        sprite.userData["fontHeight"] = dot.fontHeight
        sprite.userData["fontFace"] = dot.fontFace
        sprite.userData["point"] = [dot.point.x, dot.point.y, dot.point.z]
        return sprite
    }

    fileprivate func lightNode(_ light: R3DMLight, attributes: R3DMAttributes) -> Object3D? {
        let color = light.diffuse.color
        let intensity = CGFloat(light.intensity)
        let node: Object3D
        switch light.style {
        case 8:
            let pointLight = PointLight(color, intensity)
            pointLight.castShadow = attributes.castsShadows
            pointLight.position = Vector3(
                CGFloat(light.location.x),
                CGFloat(light.location.y),
                CGFloat(light.location.z),
            )
            pointLight.shadow.normalBias = 0.1
            node = pointLight
        case 9:
            let spotLight = SpotLight(color, intensity)
            spotLight.castShadow = attributes.castsShadows
            spotLight.position = Vector3(
                CGFloat(light.location.x),
                CGFloat(light.location.y),
                CGFloat(light.location.z),
            )
            spotLight.target.position = Vector3(
                CGFloat(light.direction.x),
                CGFloat(light.direction.y),
                CGFloat(light.direction.z),
            )
            spotLight.angle = CGFloat(light.spotAngle * Double.pi / 180.0)
            spotLight.shadow.normalBias = 0.1
            node = spotLight
        case 12:
            let width = abs(CGFloat(light.width.z))
            let height = abs(CGFloat(light.length.x))
            let areaLight = RectAreaLight(color, intensity, width, height)
            areaLight.position = Vector3(
                CGFloat(light.location.x) - height / 2,
                CGFloat(light.location.y),
                CGFloat(light.location.z) - width / 2,
            )
            areaLight.lookAt(
                CGFloat(light.direction.x),
                CGFloat(light.direction.y),
                CGFloat(light.direction.z),
            )
            node = areaLight
        case 7:
            let directionalLight = DirectionalLight()
            directionalLight.castShadow = attributes.castsShadows
            directionalLight.color = color
            directionalLight.intensity = intensity
            directionalLight.position = Vector3(
                CGFloat(light.location.x),
                CGFloat(light.location.y),
                CGFloat(light.location.z),
            )
            directionalLight.target.position = Vector3(
                CGFloat(light.direction.x),
                CGFloat(light.direction.y),
                CGFloat(light.direction.z),
            )
            directionalLight.shadow.normalBias = 0.1
            node = directionalLight
        default:
            return nil
        }
        node.userData["objectType"] = "Light"
        node.userData["attributes"] = attributesDictionary(attributes)
        return node
    }

    fileprivate func meshMaterial(attributes: R3DMAttributes, document: R3DMDocument) -> Material {
        if let index = materialIndex(attributes, layers: document.layers),
            index >= 0 && index < document.materials.count
        {
            return createMaterial(document.materials[index], document: document)
        }
        return createMaterial(nil, document: document)
    }

    fileprivate func materialIndex(_ attributes: R3DMAttributes, layers: [R3DMLayer]) -> Int? {
        switch attributes.materialSource {
        case 0:
            guard attributes.layerIndex >= 0, attributes.layerIndex < layers.count else {
                return nil
            }
            let index = layers[attributes.layerIndex].renderMaterialIndex
            return index >= 0 ? index : nil
        case 1:
            return attributes.materialIndex >= 0 ? attributes.materialIndex : nil
        default:
            return nil
        }
    }

    fileprivate func createMaterial(_ material: R3DMMaterial?, document: R3DMDocument) -> Material {
        guard let material else {
            return MeshStandardMaterial(
                parameters: .init(
                    name: Loader.DEFAULT_MATERIAL_NAME,
                    side: DoubleSide,
                    color: Color(1, 1, 1),
                    metalness: 0.8,
                )
            )
        }
        let mat = MeshPhysicalMaterial(
            parameters: .init(
                name: material.name,
                side: DoubleSide,
                opacity: 1.0 - CGFloat(material.transparency),
                transparent: material.transparency > 0,
                color: material.diffuse.color,
                emissive: material.emission.color,
                flatShading: material.disableLighting,
                ior: CGFloat(material.indexOfRefraction),
                reflectivity: CGFloat(material.reflectivity),
                specularColor: material.specular.color,
            )
        )
        mat.userData["id"] = material.id
        if let pbr = material.pbr {
            mat.anisotropy = CGFloat(pbr.anisotropic)
            mat.anisotropyRotation = CGFloat(pbr.anisotropicRotation)
            mat.color = Color(CGFloat(pbr.baseColor.r), CGFloat(pbr.baseColor.g), CGFloat(pbr.baseColor.b))
            mat.clearcoat = CGFloat(pbr.clearcoat)
            mat.clearcoatRoughness = CGFloat(pbr.clearcoatRoughness)
            mat.metalness = CGFloat(pbr.metallic)
            mat.roughness = CGFloat(pbr.roughness)
            mat.sheen = CGFloat(pbr.sheen)
            mat.specularIntensity = CGFloat(pbr.specular)
            mat.thickness = CGFloat(pbr.subsurface)
            mat.opacity = CGFloat(pbr.opacity)
            mat.transparent = pbr.opacity < 1.0
        }
        var textureDictionary: [[String: Any]] = []
        for texture in material.textures {
            let typeName = textureTypeName(texture.type)
            var entry: [String: Any] = [
                "type": typeName,
                "fileName": texture.fileName,
                "wrapU": texture.wrapU,
                "wrapV": texture.wrapV,
                "repeat": [texture.repeatU, texture.repeatV],
            ]
            if let imageData = embeddedImageData(for: texture, document: document),
                let decoded = decodeImage(imageData)
            {
                let map = DataTexture(
                    data: decoded.data,
                    width: decoded.width,
                    height: decoded.height,
                )
                map.wrapS = texture.wrapU == 0 ? RepeatWrapping : ClampToEdgeWrapping
                map.wrapT = texture.wrapV == 0 ? RepeatWrapping : ClampToEdgeWrapping
                map.repeat = Vector2(texture.repeatU, texture.repeatV)
                map.needsUpdate = true
                entry["embedded"] = true
                textureDictionary.append(entry)
                assignTexture(map, type: texture.type, to: mat)
            } else {
                warnings.append([
                    "message": "THREE.3DMLoader: Image for \(typeName) texture not embedded in file.",
                    "type": "missing resource",
                ])
                textureDictionary.append(entry)
            }
        }
        mat.userData["textures"] = textureDictionary
        return mat
    }

    fileprivate func embeddedImageData(for texture: R3DMTexture, document: R3DMDocument) -> Data? {
        let names = [texture.fileName, texture.fullPath].map {
            ($0 as NSString).lastPathComponent.lowercased()
        }
        for name in names where !name.isEmpty {
            if let data = document.embeddedFiles[name] {
                return data
            }
        }
        if !texture.embeddedFileId.isEmpty,
            let data = document.embeddedFiles[texture.embeddedFileId.lowercased()]
        {
            return data
        }
        return nil
    }

    fileprivate func decodeImage(_ data: Data) -> (width: Int, height: Int, data: Data)? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            return nil
        }
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else { return nil }
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo =
            CGImageAlphaInfo.premultipliedLast.rawValue
            | CGBitmapInfo.byteOrder32Big.rawValue
        guard
            let context = CGContext(
                data: &pixels,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: bitmapInfo,
            )
        else {
            return nil
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return (width, height, Data(pixels))
    }

    fileprivate func textureTypeName(_ type: Int) -> String {
        switch type {
        case 1: return "Diffuse"
        case 2: return "Bump"
        case 3: return "Transparency"
        case 10: return "PBR_Subsurface"
        case 11: return "PBR_SubsurfaceScattering"
        case 12: return "PBR_SubsurfaceScatteringRadius"
        case 13: return "PBR_Metallic"
        case 14: return "PBR_Specular"
        case 15: return "PBR_SpecularTint"
        case 16: return "PBR_Roughness"
        case 17: return "PBR_Anisotropic"
        case 18: return "PBR_Anisotropic_Rotation"
        case 19: return "PBR_Sheen"
        case 20: return "PBR_SheenTint"
        case 21: return "PBR_Clearcoat"
        case 22: return "PBR_ClearcoatRoughness"
        case 23: return "PBR_OpacityIor"
        case 24: return "PBR_OpacityRoughness"
        case 25: return "PBR_Emission"
        case 26: return "PBR_AmbientOcclusion"
        case 28: return "PBR_Displacement"
        case 29: return "PBR_ClearcoatBump"
        case 30: return "PBR_Alpha"
        case 86: return "Emap"
        default: return "Texture_\(type)"
        }
    }

    fileprivate func assignTexture(_ texture: Texture, type: Int, to material: MeshPhysicalMaterial) {
        switch type {
        case 1:
            material.map = texture
        case 2:
            material.bumpMap = texture
        case 3:
            material.alphaMap = texture
            material.transparent = true
        case 86:
            material.envMap = texture
        case 10:
            material.thicknessMap = texture
        case 13:
            material.metalnessMap = texture
        case 14:
            material.specularColorMap = texture
        case 16:
            material.roughnessMap = texture
        case 17:
            material.anisotropyMap = texture
        case 19:
            material.sheenColorMap = texture
        case 21:
            material.clearcoatMap = texture
        case 22:
            material.clearcoatRoughnessMap = texture
        case 25:
            material.emissiveMap = texture
        case 26:
            material.aoMap = texture
        case 28:
            material.displacementMap = texture
        case 29:
            material.clearcoatNormalMap = texture
        case 30:
            material.alphaMap = texture
            material.transparent = true
        default:
            warnings.append([
                "message": "THREE.3DMLoader: No conversion exists for 3dm \(textureTypeName(type)).",
                "type": "no conversion",
            ])
        }
    }

    fileprivate func materialSignature(_ material: Material) -> String {
        var color = Color(1, 1, 1)
        if let standard = material as? MeshStandardMaterial {
            color = standard.color
        } else if let points = material as? PointsMaterial {
            color = points.color
        } else if let line = material as? LineBasicMaterial {
            color = line.color
        }
        return [
            material.name,
            String(color.r.floatBitPattern),
            String(color.g.floatBitPattern),
            String(color.b.floatBitPattern),
            material.type,
            String(material.vertexColors),
        ].joined(separator: "|")
    }

    fileprivate func compareMaterials(_ material: Material) -> Material {
        let signature = materialSignature(material)
        for existing in materials where materialSignature(existing) == signature {
            return existing
        }
        materials.append(material)
        return material
    }

    fileprivate func curvePoints(_ curve: R3DMCurve, limit: Int) -> [R3DMPoint3] {
        switch curve {
        case .line(let start, let end):
            return [start, end]
        case .polyline(let points):
            return points
        case .arc(let center, let xaxis, let yaxis, let radius, let angle0, let angle1):
            let degrees = abs(angle1 - angle0) * 180.0 / Double.pi
            let count = max(2, Int(floor(degrees / 5.0)))
            var result: [R3DMPoint3] = []
            result.reserveCapacity(count)
            for index in 0..<count {
                let fraction = count == 1 ? 0 : Double(index) / Double(count - 1)
                let angle = angle0 + (angle1 - angle0) * fraction
                let c = cos(angle)
                let s = sin(angle)
                result.append(
                    R3DMPoint3(
                        x: center.x + radius * (c * xaxis.x + s * yaxis.x),
                        y: center.y + radius * (c * xaxis.y + s * yaxis.y),
                        z: center.z + radius * (c * xaxis.z + s * yaxis.z),
                    )
                )
            }
            return result
        case .nurbs(let nurbs):
            return nurbsPoints(nurbs, limit: limit)
        case .polyCurve(let segments):
            var result: [R3DMPoint3] = []
            for segment in segments {
                result.append(contentsOf: curvePoints(segment, limit: limit))
            }
            return result
        case .unsupported:
            return []
        }
    }

    fileprivate func nurbsPoints(_ nurbs: R3DMNurbsCurveData, limit: Int) -> [R3DMPoint3] {
        let stride = nurbs.dimension + (nurbs.isRational ? 1 : 0)
        guard stride > 0, nurbs.cvCount > 0, nurbs.cvs.count >= nurbs.cvCount * stride else {
            return []
        }
        if nurbs.order == 2 {
            var result: [R3DMPoint3] = []
            result.reserveCapacity(nurbs.cvCount)
            for index in 0..<nurbs.cvCount {
                let base = index * stride
                let weight = nurbs.isRational ? nurbs.cvs[base + nurbs.dimension] : 1
                let divisor = weight != 0 ? weight : 1
                result.append(
                    R3DMPoint3(
                        x: nurbs.cvs[base] / divisor,
                        y: nurbs.cvs[base + 1] / divisor,
                        z: nurbs.cvs[base + 2] / divisor,
                    )
                )
            }
            return result
        }
        guard nurbs.order >= 2,
            nurbs.cvCount >= nurbs.order,
            nurbs.knots.count >= nurbs.cvCount + nurbs.order - 2
        else {
            return []
        }
        let start = nurbs.knots[nurbs.order - 2]
        let end = nurbs.knots[nurbs.cvCount - 1]
        guard end > start else {
            return [nurbsEvaluate(nurbs, start)]
        }
        let pointCount = max(2, limit)
        var parameters: [Double] = []
        parameters.reserveCapacity(pointCount)
        for index in 0..<pointCount {
            let t = start + Double(index) / Double(pointCount - 1) * (end - start)
            if index == 0 || index == pointCount - 1 {
                parameters.append(t)
                continue
            }
            guard let previous = parameters.last else {
                parameters.append(t)
                continue
            }
            let tangent = nurbsTangent(nurbs, t, start: start, end: end)
            let previousTangent = nurbsTangent(nurbs, previous, start: start, end: end)
            let tSquared = tangent.x * tangent.x + tangent.y * tangent.y + tangent.z * tangent.z
            let pSquared =
                previousTangent.x * previousTangent.x
                + previousTangent.y * previousTangent.y
                + previousTangent.z * previousTangent.z
            let denominator = (tSquared * pSquared).squareRoot()
            var angle = Double.pi / 2
            if denominator != 0 {
                let theta =
                    (tangent.x * previousTangent.x
                        + tangent.y * previousTangent.y
                        + tangent.z * previousTangent.z) / denominator
                angle = acos(max(-1, min(1, theta)))
            }
            if angle < 0.1 {
                continue
            }
            parameters.append(t)
        }
        return parameters.map { nurbsEvaluate(nurbs, $0) }
    }

    fileprivate func nurbsTangent(
        _ nurbs: R3DMNurbsCurveData,
        _ t: Double,
        start: Double,
        end: Double,
    ) -> R3DMPoint3 {
        let h = max((end - start) * 1e-5, 1e-9)
        let t1 = min(end, t + h)
        let t0 = t1 == t ? max(start, t - h) : t
        let a = nurbsEvaluate(nurbs, t0)
        let b = nurbsEvaluate(nurbs, t1)
        return R3DMPoint3(x: b.x - a.x, y: b.y - a.y, z: b.z - a.z)
    }

    fileprivate func nurbsEvaluate(_ nurbs: R3DMNurbsCurveData, _ parameter: Double) -> R3DMPoint3 {
        let order = nurbs.order
        let cvCount = nurbs.cvCount
        guard order >= 2,
            cvCount >= order,
            nurbs.knots.count >= cvCount + order - 2
        else {
            return .zero
        }
        let knotBase = order - 2
        let spanCount = cvCount - order + 2
        let domainStart = nurbs.knots[knotBase]
        let domainEnd = nurbs.knots[cvCount - 1]
        let t = min(max(parameter, domainStart), domainEnd)
        var low = 0
        var high = spanCount - 1
        while low < high {
            let middle = (low + high + 1) / 2
            if nurbs.knots[knotBase + middle] <= t {
                low = middle
            } else {
                high = middle - 1
            }
        }
        let span = min(max(low, 0), spanCount - 2)
        let degree = order - 1
        var leftDifferences = [Double](repeating: 0, count: degree)
        var rightDifferences = [Double](repeating: 0, count: degree)
        for j in 0..<degree {
            leftDifferences[j] = t - nurbs.knots[span + degree - 1 - j]
            rightDifferences[j] = nurbs.knots[span + degree + j] - t
        }
        var basis = [Double](repeating: 0, count: order)
        basis[0] = 1
        for j in 0..<degree {
            var next = [Double](repeating: 0, count: order)
            var accumulator = 0.0
            for r in 0...j {
                let a0 = leftDifferences[j - r]
                let a1 = rightDifferences[r]
                let denominator = a0 + a1
                let y = denominator != 0 ? basis[r] / denominator : 0
                next[r] = accumulator + a1 * y
                accumulator = a0 * y
            }
            next[j + 1] = accumulator
            basis = next
        }
        let stride = nurbs.dimension + (nurbs.isRational ? 1 : 0)
        var sumX = 0.0
        var sumY = 0.0
        var sumZ = 0.0
        var sumW = 0.0
        for index in 0..<order {
            let base = (span + index) * stride
            guard base + 2 < nurbs.cvs.count else { break }
            let weight = nurbs.isRational ? nurbs.cvs[base + nurbs.dimension] : 1
            let value = basis[index]
            sumX += value * nurbs.cvs[base]
            sumY += value * nurbs.cvs[base + 1]
            sumZ += value * nurbs.cvs[base + 2]
            sumW += value * weight
        }
        if nurbs.isRational {
            guard sumW != 0 else { return .zero }
            return R3DMPoint3(x: sumX / sumW, y: sumY / sumW, z: sumZ / sumW)
        }
        return R3DMPoint3(x: sumX, y: sumY, z: sumZ)
    }
}

private enum R3DMTcode {
    static let short: UInt32 = 0x8000_0000
    static let crc: UInt32 = 0x0000_8000
    static let commentBlock: UInt32 = 0x0000_0001
    static let endOfFile: UInt32 = 0x0000_7FFF
    static let endOfTable: UInt32 = 0xFFFF_FFFF
    static let propertiesTable: UInt32 = 0x1000_0014
    static let settingsTable: UInt32 = 0x1000_0015
    static let bitmapTable: UInt32 = 0x1000_0016
    static let userTable: UInt32 = 0x1000_0017
    static let groupTable: UInt32 = 0x1000_0018
    static let materialTable: UInt32 = 0x1000_0010
    static let layerTable: UInt32 = 0x1000_0011
    static let lightTable: UInt32 = 0x1000_0012
    static let objectTable: UInt32 = 0x1000_0013
    static let fontTable: UInt32 = 0x1000_0019
    static let dimStyleTable: UInt32 = 0x1000_0020
    static let instanceDefinitionTable: UInt32 = 0x1000_0021
    static let hatchPatternTable: UInt32 = 0x1000_0022
    static let linetypeTable: UInt32 = 0x1000_0023
    static let textureMappingTable: UInt32 = 0x1000_0025
    static let historyRecordTable: UInt32 = 0x1000_0026
    static let materialRecord: UInt32 = 0x2000_8040
    static let layerRecord: UInt32 = 0x2000_8050
    static let lightRecord: UInt32 = 0x2000_8060
    static let objectRecord: UInt32 = 0x2000_8070
    static let groupRecord: UInt32 = 0x2000_8073
    static let instanceDefinitionRecord: UInt32 = 0x2000_8076
    static let linetypeRecord: UInt32 = 0x2000_8078
    static let textureMappingRecord: UInt32 = 0x2000_807A
    static let bitmapRecord: UInt32 = 0x2000_8090
    static let openNurbsClass: UInt32 = 0x0002_7FFA
    static let classUUID: UInt32 = 0x0002_FFFB
    static let classData: UInt32 = 0x0002_FFFC
    static let classUserData: UInt32 = 0x0002_7FFD
    static let classUserDataHeader: UInt32 = 0x0002_FFF9
    static let classEnd: UInt32 = 0x8200_7FFF
    static let objectRecordType: UInt32 = 0x8200_0071
    static let objectRecordAttributes: UInt32 = 0x0200_8072
    static let objectRecordAttributesUserData: UInt32 = 0x0200_0073
    static let objectRecordEnd: UInt32 = 0x8200_007F
    static let lightRecordAttributes: UInt32 = 0x0200_8061
    static let lightRecordEnd: UInt32 = 0x8200_006F
    static let propertiesOpenNURBSVersion: UInt32 = 0xA000_0026
    static let settingsUnitsAndTols: UInt32 = 0x2000_8031
    static let settingsCurrentLayerIndex: UInt32 = 0xA000_0038
    static let anonymousChunk: UInt32 = 0x4000_8000
    static let modelAttributesChunk: UInt32 = 0x4000_8002
}

private struct R3DMChunk {
    let typecode: UInt32
    let value: Int64
    let bodyStart: Int
    let dataEnd: Int
    let end: Int
    let isShort: Bool
}

@ThreeMemberwiseInit
private struct R3DMReader {
    let bytes: [UInt8]
    var offset: Int
    let limit: Int
    let lengthSize: Int

    var remaining: Int {
        limit - offset
    }

    func require(_ count: Int) throws {
        guard count >= 0, offset + count <= limit else {
            throw LoaderError("Rhino3dmLoader: Unexpected end of 3DM data.")
        }
    }

    mutating func skip(_ count: Int) throws {
        try require(count)
        offset += count
    }

    mutating func readUInt8() throws -> UInt8 {
        try require(1)
        let value = bytes[offset]
        offset += 1
        return value
    }

    mutating func readUInt16() throws -> UInt16 {
        try require(2)
        let value = UInt16(bytes[offset]) | (UInt16(bytes[offset + 1]) << 8)
        offset += 2
        return value
    }

    mutating func readUInt32() throws -> UInt32 {
        try require(4)
        let value =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        offset += 4
        return value
    }

    mutating func readUInt64() throws -> UInt64 {
        let low = UInt64(try readUInt32())
        let high = UInt64(try readUInt32())
        return low | (high << 32)
    }

    mutating func readInt32() throws -> Int32 {
        Int32(bitPattern: try readUInt32())
    }

    mutating func readInt64() throws -> Int64 {
        Int64(bitPattern: try readUInt64())
    }

    mutating func readDouble() throws -> Double {
        Double(bitPattern: try readUInt64())
    }

    mutating func readFloat() throws -> CGFloat {
        CGFloat(floatBits: try readUInt32())
    }

    mutating func readBool() throws -> Bool {
        try readUInt8() != 0
    }

    mutating func readBytes(_ count: Int) throws -> [UInt8] {
        try require(count)
        let result = Array(bytes[offset..<(offset + count)])
        offset += count
        return result
    }

    mutating func readString() throws -> String {
        let count = Int(try readInt32())
        if count <= 0 {
            if count < 0 {
                throw LoaderError("Rhino3dmLoader: Invalid string length in 3DM data.")
            }
            return ""
        }
        guard count <= 4_000_000 else {
            throw LoaderError("Rhino3dmLoader: String length is too large in 3DM data.")
        }
        let byteCount = count * 2
        try require(byteCount)
        let slice = bytes[offset..<(offset + byteCount)]
        offset += byteCount
        var text = String(data: Data(slice), encoding: .utf16LittleEndian) ?? ""
        while text.hasSuffix("\0") {
            text.removeLast()
        }
        return text
    }

    mutating func readColor() throws -> R3DMColor {
        let value = try readUInt32()
        return R3DMColor(
            r: UInt8(value & 0xFF),
            g: UInt8((value >> 8) & 0xFF),
            b: UInt8((value >> 16) & 0xFF),
            a: UInt8((value >> 24) & 0xFF),
        )
    }

    mutating func readFloatColor() throws -> R3DMFloatColor {
        let r = Double(try readFloat())
        let g = Double(try readFloat())
        let b = Double(try readFloat())
        let a = Double(try readFloat())
        return R3DMFloatColor(r: r, g: g, b: b, a: a)
    }

    mutating func readUUID() throws -> String {
        let raw = try readBytes(16)
        let d1 =
            UInt32(raw[0])
            | (UInt32(raw[1]) << 8)
            | (UInt32(raw[2]) << 16)
            | (UInt32(raw[3]) << 24)
        let d2 = UInt16(raw[4]) | (UInt16(raw[5]) << 8)
        let d3 = UInt16(raw[6]) | (UInt16(raw[7]) << 8)
        return String(
            format: "%08X-%04X-%04X-%02X%02X-%02X%02X%02X%02X%02X%02X",
            d1,
            d2,
            d3,
            raw[8],
            raw[9],
            raw[10],
            raw[11],
            raw[12],
            raw[13],
            raw[14],
            raw[15],
        )
    }

    mutating func readChunk() throws -> R3DMChunk {
        let start = offset
        let typecode = try readUInt32()
        let value: Int64
        if lengthSize == 8 {
            value = try readInt64()
        } else {
            let raw = try readUInt32()
            if R3DMReader.isUnsignedChunkTypecode(typecode) {
                value = Int64(raw)
            } else {
                value = Int64(Int32(bitPattern: raw))
            }
        }
        let bodyStart = offset
        if typecode & R3DMTcode.short != 0 {
            return R3DMChunk(
                typecode: typecode,
                value: value,
                bodyStart: bodyStart,
                dataEnd: bodyStart,
                end: bodyStart,
                isShort: true,
            )
        }
        guard value >= 0 else {
            throw LoaderError("Rhino3dmLoader: Invalid 3DM chunk length at offset \(start).")
        }
        let length = Int(value)
        guard length <= limit - bodyStart else {
            throw LoaderError("Rhino3dmLoader: 3DM chunk exceeds its parent at offset \(start).")
        }
        let end = bodyStart + length
        let dataEnd: Int
        if typecode & R3DMTcode.crc != 0 && length >= 4 {
            dataEnd = end - 4
        } else {
            dataEnd = end
        }
        return R3DMChunk(
            typecode: typecode,
            value: value,
            bodyStart: bodyStart,
            dataEnd: dataEnd,
            end: end,
            isShort: false,
        )
    }

    static func isUnsignedChunkTypecode(_ typecode: UInt32) -> Bool {
        if typecode & R3DMTcode.short == 0 {
            return true
        }
        switch typecode {
        case 0x8040_0001, 0x8040_0006, 0xA000_0026, 0x8200_0071:
            return true
        default:
            return false
        }
    }
}

private enum R3DMInflate {
    static func failure() -> LoaderError {
        LoaderError("Rhino3dmLoader: Invalid compressed 3DM buffer.")
    }

    static func inflate(_ input: [UInt8]) throws -> [UInt8] {
        let zlibHeader =
            input.count >= 2
            && input[0] & 0x0F == 8
            && ((Int(input[0]) << 8) + Int(input[1])) % 31 == 0
        let format: CompressionFormat = zlibHeader ? .zlib : .deflate
        let output: Data
        do {
            output = try Inflate.decompress(Data(input), format: format)
        } catch {
            throw failure()
        }
        guard output.count <= 512 * 1024 * 1024 else {
            throw failure()
        }
        return [UInt8](output)
    }
}

private let r3dmMeshUUID = "4ED7D4E4-E947-11D3-BFE5-0010830122F0"
private let r3dmPointUUID = "C3101A1D-F157-11D3-BFE7-0010830122F0"
private let r3dmPointCloudUUID = "2488F347-F8FA-11D3-BFEC-0010830122F0"
private let r3dmLineCurveUUID = "4ED7D4DB-E947-11D3-BFE5-0010830122F0"
private let r3dmPolylineCurveUUID = "4ED7D4E6-E947-11D3-BFE5-0010830122F0"
private let r3dmNurbsCurveUUID = "4ED7D4DD-E947-11D3-BFE5-0010830122F0"
private let r3dmLegacyNurbsCurveUUID0 = "5EAF1119-0B51-11D4-BFFE-0010830122F0"
private let r3dmLegacyNurbsCurveUUID1 = "76A709D5-1550-11D4-8000-0010830122F0"
private let r3dmArcCurveUUID = "CF33BE2A-09B4-11D4-BFFB-0010830122F0"
private let r3dmPolyCurveUUID = "4ED7D4E0-E947-11D3-BFE5-0010830122F0"
private let r3dmLegacyPolyCurveUUID = "EF638317-154B-11D4-8000-0010830122F0"
private let r3dmNurbsSurfaceUUID = "4ED7D4DE-E947-11D3-BFE5-0010830122F0"
private let r3dmLightUUID = "85A08513-F383-11D3-BFE7-0010830122F0"
private let r3dmLayerUUID = "95809813-E985-11D3-BFE5-0010830122F0"
private let r3dmMaterialUUID = "60B5DBBC-E660-11D3-BFE4-0010830122F0"
private let r3dmInstanceRefUUID = "F9CFB638-B9D4-4340-87E3-C56E7865D96A"
private let r3dmInstanceDefUUID = "26F8BFF6-2618-417F-A158-153D64A94989"
private let r3dmTextDotUUID = "74198302-CDF4-4F95-9609-6D684F22AB37"
private let r3dmBrepUUID = "60B5DBC5-E660-11D3-BFE4-0010830122F0"
private let r3dmLegacyBrepUUID0 = "F06FC243-A32A-4608-9DD8-A7D2C4CE2A36"
private let r3dmLegacyBrepUUID1 = "0705FDEF-3E2A-11D4-800E-0010830122F0"
private let r3dmLegacyBrepUUID2 = "2D4CFEDB-3E2A-11D4-800E-0010830122F0"
private let r3dmSubDUUID = "F09BA4D9-455B-42C3-BA3B-E6CCACEF853B"
private let r3dmExtrusionUUID = "36F53175-72B8-4D47-BF1F-B4E6FC24F4B9"
private let r3dmTextureUUID = "D6FF106D-329B-4F29-97E2-FD282A618020"
private let r3dmEmbeddedFileUUID = "E3BBE02E-F3D5-490D-9719-E21D8BF982EF"
private let r3dmPBRUUID = "5694E1AC-40E6-44F4-9CA9-3B6D0E8C4440"

private let r3dmCurveUUIDs: Set<String> = [
    r3dmLineCurveUUID,
    r3dmPolylineCurveUUID,
    r3dmNurbsCurveUUID,
    r3dmLegacyNurbsCurveUUID0,
    r3dmLegacyNurbsCurveUUID1,
    r3dmArcCurveUUID,
    r3dmPolyCurveUUID,
    r3dmLegacyPolyCurveUUID,
]

private let r3dmBrepUUIDs: Set<String> = [
    r3dmBrepUUID,
    r3dmLegacyBrepUUID0,
    r3dmLegacyBrepUUID1,
    r3dmLegacyBrepUUID2,
]

private struct R3DMClassRecord {
    let uuid: String
    let data: R3DMChunk?
    let userDatas: [R3DMUserData]
}

private struct R3DMUserData {
    let uuid: String
    let payload: R3DMChunk
}

private struct R3DMParsedGeometry {
    let objectType: String
    let className: String
    let geometry: R3DMGeometry
    let warning: [String: Any]?
}

@MainActor
private final class Rhino3dmParser {
    let bytes: [UInt8]
    let version: Int
    let lengthSize: Int

    var opennurbsVersion: UInt32 = 0
    var metersPerUnit: Double = 1
    var unitSystemCode: Int = 0
    var unitName: String = "none"
    var currentLayerIndex: Int = 0
    var layers: [R3DMLayer] = []
    var materials: [R3DMMaterial] = []
    var objects: [R3DMObject] = []
    var instanceDefinitions: [R3DMIdef] = []
    var embeddedFiles: [String: Data] = [:]
    var warnings: [[String: Any]] = []
    var renderSettings: [String: Any] = [
        "ambientLight": [0, 0, 0],
        "backgroundColorTop": [0, 0, 0],
        "backgroundColorBottom": [0, 0, 0],
        "renderCurves": true,
        "renderPoints": true,
        "renderMeshEdges": false,
    ]

    init(bytes: [UInt8]) throws {
        guard bytes.count >= 32 else {
            throw LoaderError("Rhino3dmLoader: File is too small to be a 3DM archive.")
        }
        let magic = Array("3D Geometry File Format ".utf8)
        guard Array(bytes[0..<24]) == magic else {
            throw LoaderError("Rhino3dmLoader: Invalid 3DM file header.")
        }
        var parsedVersion = 0
        var sawDigit = false
        for index in 24..<32 {
            let byte = bytes[index]
            if byte == 0x20 {
                if sawDigit {
                    break
                }
                continue
            }
            if byte >= 0x30 && byte <= 0x39 {
                parsedVersion = parsedVersion * 10 + Int(byte - 0x30)
                sawDigit = true
            } else if index == 31 && byte == 0x58 && sawDigit {
                parsedVersion = parsedVersion * 10 + 2
            } else {
                throw LoaderError("Rhino3dmLoader: Invalid 3DM version in the file header.")
            }
        }
        guard parsedVersion > 0 else {
            throw LoaderError("Rhino3dmLoader: Invalid 3DM version in the file header.")
        }
        self.bytes = bytes
        self.version = parsedVersion
        self.lengthSize = parsedVersion < 50 ? 4 : 8
        if parsedVersion > 80 {
            warnings.append([
                "message": "THREE.3DMLoader: 3DM version \(parsedVersion) is newer than version 80.",
                "type": "unsupported version",
            ])
        }
    }

    func parse() throws -> R3DMDocument {
        let first = try chunk(at: 32, limit: bytes.count)
        guard first.typecode == R3DMTcode.commentBlock else {
            throw LoaderError("Rhino3dmLoader: Invalid 3DM start section.")
        }
        var position = first.end
        while position + 4 <= bytes.count {
            let chunk = try chunk(at: position, limit: bytes.count)
            switch chunk.typecode {
            case R3DMTcode.propertiesTable:
                parseProperties(chunk)
            case R3DMTcode.settingsTable:
                parseSettings(chunk)
            case R3DMTcode.bitmapTable:
                parseBitmapTable(chunk)
            case R3DMTcode.materialTable:
                parseMaterialTable(chunk)
            case R3DMTcode.layerTable:
                parseLayerTable(chunk)
            case R3DMTcode.lightTable:
                parseLightTable(chunk)
            case R3DMTcode.instanceDefinitionTable:
                parseInstanceDefinitionTable(chunk)
            case R3DMTcode.objectTable:
                parseObjectTable(chunk)
            case R3DMTcode.endOfFile:
                position = bytes.count
                continue
            case R3DMTcode.linetypeTable,
                R3DMTcode.textureMappingTable,
                R3DMTcode.groupTable,
                R3DMTcode.fontTable,
                R3DMTcode.dimStyleTable,
                R3DMTcode.hatchPatternTable,
                R3DMTcode.historyRecordTable,
                R3DMTcode.userTable:
                break
            default:
                warnings.append([
                    "message": "THREE.3DMLoader: Unsupported 3DM chunk type \(chunk.typecode).",
                    "type": "unsupported chunk",
                ])
            }
            if chunk.end <= position {
                break
            }
            position = chunk.end
        }
        finalizeDocument()
        var document = R3DMDocument()
        document.layers = layers
        document.materials = materials
        document.objects = objects
        document.instanceDefinitions = instanceDefinitions
        document.embeddedFiles = embeddedFiles
        document.unitName = unitName
        document.unitSystemCode = unitSystemCode
        document.metersPerUnit = metersPerUnit
        document.currentLayerIndex = currentLayerIndex
        document.renderSettings = renderSettings
        document.warnings = warnings
        return document
    }

    private func chunk(at offset: Int, limit: Int) throws -> R3DMChunk {
        var reader = R3DMReader(
            bytes: bytes,
            offset: offset,
            limit: limit,
            lengthSize: lengthSize,
        )
        return try reader.readChunk()
    }

    private func reader(for chunk: R3DMChunk) -> R3DMReader {
        R3DMReader(
            bytes: bytes,
            offset: chunk.bodyStart,
            limit: chunk.dataEnd,
            lengthSize: lengthSize,
        )
    }

    private func parseProperties(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let sub = try? r.readChunk() else { break }
            if sub.typecode == R3DMTcode.endOfTable {
                break
            }
            if sub.typecode == R3DMTcode.propertiesOpenNURBSVersion {
                let raw = UInt32(truncatingIfNeeded: sub.value)
                if raw > 0 {
                    opennurbsVersion = raw
                }
            }
            r.offset = sub.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseSettings(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let sub = try? r.readChunk() else { break }
            if sub.typecode == R3DMTcode.endOfTable {
                break
            }
            switch sub.typecode {
            case R3DMTcode.settingsUnitsAndTols:
                parseUnits(sub)
            case R3DMTcode.settingsCurrentLayerIndex:
                currentLayerIndex = Int(sub.value)
            case 0x2000_803D:
                parseRenderSettings(sub)
            default:
                break
            }
            r.offset = sub.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseUnits(_ chunk: R3DMChunk) {
        var r = reader(for: chunk)
        guard let unitsVersion = try? r.readInt32(), unitsVersion >= 100, unitsVersion < 200 else {
            return
        }
        guard let system = try? r.readInt32() else { return }
        guard (try? r.readDouble()) != nil,
            (try? r.readDouble()) != nil,
            (try? r.readDouble()) != nil
        else {
            return
        }
        var customMeters = 1.0
        var customName = ""
        if unitsVersion >= 101 {
            _ = try? r.readInt32()
            _ = try? r.readInt32()
            if unitsVersion >= 102 {
                customMeters = (try? r.readDouble()) ?? 1.0
                customName = (try? r.readString()) ?? ""
            }
        }
        unitSystemCode = Int(system)
        if system == 11 {
            metersPerUnit = customMeters > 0 ? customMeters : 1.0
            unitName = customName.isEmpty ? "custom units" : customName
        } else {
            let info = Rhino3dmParser.unitInfo(Int(system))
            metersPerUnit = info.scale
            unitName = info.name
        }
    }

    private func parseRenderSettings(_ chunk: R3DMChunk) {
        guard version >= 60 else { return }
        var r = reader(for: chunk)
        guard let inner = try? r.readChunk(), inner.typecode == R3DMTcode.anonymousChunk else {
            return
        }
        var sr = reader(for: inner)
        guard let major = try? sr.readInt32(), major == 1 else { return }
        _ = try? sr.readInt32()
        guard let customImageSize = try? sr.readBool(),
            let imageWidth = try? sr.readInt32(),
            let imageHeight = try? sr.readInt32(),
            let imageDpi = try? sr.readDouble(),
            let imageUnits = try? sr.readInt32(),
            let ambient = try? sr.readColor(),
            let backgroundStyle = try? sr.readInt32(),
            let backgroundTop = try? sr.readColor(),
            let backgroundBottom = try? sr.readColor(),
            let backgroundBitmap = try? sr.readString(),
            let useHiddenLights = try? sr.readBool(),
            let depthCue = try? sr.readBool(),
            let flatShade = try? sr.readBool(),
            let renderBackFaces = try? sr.readBool(),
            let renderPoints = try? sr.readBool(),
            let renderCurves = try? sr.readBool(),
            let renderIsoParams = try? sr.readBool(),
            let renderMeshEdges = try? sr.readBool(),
            let renderAnnotations = try? sr.readBool(),
            let scaleBackgroundToFit = try? sr.readBool(),
            let transparentBackground = try? sr.readBool(),
            let antialiasStyle = try? sr.readInt32(),
            let shadowMapStyle = try? sr.readInt32(),
            let shadowMapWidth = try? sr.readInt32(),
            let shadowMapHeight = try? sr.readInt32(),
            let shadowMapOffset = try? sr.readDouble()
        else {
            return
        }
        renderSettings = [
            "customImageSize": customImageSize,
            "imageWidth": Int(imageWidth),
            "imageHeight": Int(imageHeight),
            "imageDpi": imageDpi,
            "imageUnits": Int(imageUnits),
            "ambientLight": [Int(ambient.r), Int(ambient.g), Int(ambient.b)],
            "backgroundStyle": Int(backgroundStyle),
            "backgroundColorTop": [Int(backgroundTop.r), Int(backgroundTop.g), Int(backgroundTop.b)],
            "backgroundColorBottom": [Int(backgroundBottom.r), Int(backgroundBottom.g), Int(backgroundBottom.b)],
            "backgroundBitmapFileName": backgroundBitmap,
            "useHiddenLights": useHiddenLights,
            "depthCue": depthCue,
            "flatShade": flatShade,
            "renderBackFaces": renderBackFaces,
            "renderPoints": renderPoints,
            "renderCurves": renderCurves,
            "renderIsoParams": renderIsoParams,
            "renderMeshEdges": renderMeshEdges,
            "renderAnnotations": renderAnnotations,
            "scaleBackgroundToFit": scaleBackgroundToFit,
            "transparentBackground": transparentBackground,
            "antialiasStyle": Int(antialiasStyle),
            "shadowMapStyle": Int(Int32(shadowMapStyle)),
            "shadowMapWidth": Int(Int32(shadowMapWidth)),
            "shadowMapHeight": Int(Int32(shadowMapHeight)),
            "shadowMapOffset": shadowMapOffset,
        ]
    }

    private static func unitInfo(_ system: Int) -> (name: String, scale: Double) {
        switch system {
        case 0: return ("none", 1.0)
        case 1: return ("microns", 1e-6)
        case 2: return ("millimeters", 0.001)
        case 3: return ("centimeters", 0.01)
        case 4: return ("meters", 1.0)
        case 5: return ("kilometers", 1000.0)
        case 6: return ("microinches", 2.54e-8)
        case 7: return ("mils", 2.54e-5)
        case 8: return ("inches", 0.0254)
        case 9: return ("feet", 0.3048)
        case 10: return ("miles", 1609.344)
        case 11: return ("custom units", 1.0)
        case 12: return ("angstroms", 1e-10)
        case 13: return ("nanometers", 1e-9)
        case 14: return ("decimeters", 0.1)
        case 15: return ("dekameters", 10.0)
        case 16: return ("hectometers", 100.0)
        case 17: return ("megameters", 1e6)
        case 18: return ("gigameters", 1e9)
        case 19: return ("yards", 0.9144)
        case 20: return ("printer points", 0.0254 / 72.0)
        case 21: return ("printer picas", 0.0254 / 6.0)
        case 22: return ("nautical miles", 1852.0)
        case 23: return ("astronomical units", 1.495978707e11)
        case 24: return ("light years", 9.4607304725808e15)
        case 25: return ("parsecs", 3.0856775814913673e16)
        default: return ("none", 1.0)
        }
    }

    private func parseBitmapTable(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let rec = try? r.readChunk() else { break }
            if rec.typecode == R3DMTcode.endOfTable {
                break
            }
            if rec.typecode == R3DMTcode.bitmapRecord,
                let cls = classFromRecord(rec),
                cls.uuid == r3dmEmbeddedFileUUID,
                let data = cls.data,
                let embedded = try? parseEmbeddedFile(data)
            {
                embeddedFiles[embedded.name.lowercased()] = embedded.data
            }
            r.offset = rec.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseEmbeddedFile(_ data: R3DMChunk) throws -> (name: String, data: Data) {
        var r = reader(for: data)
        let fileName = try r.readString()
        let size = Int(try r.readUInt32())
        guard size > 0, size <= 512 * 1024 * 1024 else {
            throw LoaderError("Rhino3dmLoader: Invalid embedded file size.")
        }
        let payload = try readCompressedBuffer(&r, expectedSize: size)
        return ((fileName as NSString).lastPathComponent, Data(payload))
    }

    private func parseMaterialTable(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let rec = try? r.readChunk() else { break }
            if rec.typecode == R3DMTcode.endOfTable {
                break
            }
            if rec.typecode == R3DMTcode.materialRecord,
                let cls = classFromRecord(rec),
                cls.uuid == r3dmMaterialUUID
            {
                if let material = try? parseMaterial(cls) {
                    materials.append(material)
                } else {
                    warnings.append([
                        "message": "THREE.3DMLoader: Material record is damaged.",
                        "type": "missing mesh",
                    ])
                }
            }
            r.offset = rec.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseMaterial(_ cls: R3DMClassRecord) throws -> R3DMMaterial {
        guard let data = cls.data else {
            throw LoaderError("Rhino3dmLoader: Material has no data chunk.")
        }
        if version >= 60 && opennurbsVersion >= 2_348_833_910 {
            return try parseMaterialV6(cls, data: data)
        }
        return try parseMaterialV5(cls, data: data)
    }

    private func parseMaterialV6(_ cls: R3DMClassRecord, data: R3DMChunk) throws -> R3DMMaterial {
        var r = reader(for: data)
        let top = try r.readChunk()
        guard top.typecode == R3DMTcode.anonymousChunk else {
            throw LoaderError("Rhino3dmLoader: Invalid material chunk.")
        }
        var tr = reader(for: top)
        guard try tr.readInt32() == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported material version.")
        }
        _ = try tr.readInt32()
        let component = try readModelComponentAttributes(&tr)
        var material = R3DMMaterial()
        material.id = component.id ?? ""
        material.name = component.name ?? ""
        _ = try tr.readUUID()
        material.ambient = try tr.readColor()
        material.diffuse = try tr.readColor()
        material.emission = try tr.readColor()
        material.specular = try tr.readColor()
        material.reflection = try tr.readColor()
        material.transparent = try tr.readColor()
        material.indexOfRefraction = try tr.readDouble()
        material.reflectivity = try tr.readDouble()
        material.shine = try tr.readDouble()
        material.transparency = try tr.readDouble()
        let texturesChunk = try tr.readChunk()
        tr.offset = texturesChunk.end
        if texturesChunk.typecode == R3DMTcode.anonymousChunk {
            var txr = reader(for: texturesChunk)
            guard try txr.readInt32() == 1 else {
                throw LoaderError("Rhino3dmLoader: Unsupported texture list version.")
            }
            _ = try txr.readInt32()
            let count = Int(try txr.readInt32())
            if count > 0 {
                for _ in 0..<count {
                    guard let textureClass = readNextClass(&txr) else { break }
                    guard textureClass.uuid == r3dmTextureUUID,
                        let textureData = textureClass.data,
                        let texture = try? parseTexture(textureData)
                    else {
                        continue
                    }
                    material.textures.append(texture)
                }
            }
        }
        if let channelCount = try? tr.readInt32(), channelCount > 0 {
            for _ in 0..<Int(channelCount) {
                guard let channel = try? tr.readChunk() else { break }
                tr.offset = channel.end
            }
        }
        if tr.remaining >= 2, (try? tr.readBool()) != nil, let disableLighting = try? tr.readBool() {
            material.disableLighting = disableLighting
        }
        if let userData = cls.userDatas.first(where: { $0.uuid == r3dmPBRUUID }) {
            material.pbr = try? parsePBRUserData(userData.payload)
        }
        return material
    }

    private func parseMaterialV5(_ cls: R3DMClassRecord, data: R3DMChunk) throws -> R3DMMaterial {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        let major = Int(versionByte >> 4)
        let minor = Int(versionByte & 0x0F)
        if major == 1 {
            var material = try parseMaterialV3(&r, minor: minor)
            if let userData = cls.userDatas.first(where: { $0.uuid == r3dmPBRUUID }) {
                material.pbr = try? parsePBRUserData(userData.payload)
            }
            return material
        }
        guard major == 2 else {
            throw LoaderError("Rhino3dmLoader: Unsupported material version.")
        }
        let chunk = try r.readChunk()
        guard chunk.typecode == R3DMTcode.anonymousChunk else {
            throw LoaderError("Rhino3dmLoader: Invalid material chunk.")
        }
        var cr = reader(for: chunk)
        guard try cr.readInt32() == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported material chunk version.")
        }
        let materialMinor = Int(try cr.readInt32())
        var material = R3DMMaterial()
        material.id = try cr.readUUID()
        _ = try cr.readInt32()
        material.name = try cr.readString()
        _ = try cr.readUUID()
        material.ambient = try cr.readColor()
        material.diffuse = try cr.readColor()
        material.emission = try cr.readColor()
        material.specular = try cr.readColor()
        material.reflection = try cr.readColor()
        material.transparent = try cr.readColor()
        if opennurbsVersion < 200_912_010,
            material.transparent.r == 128,
            material.transparent.g == 128,
            material.transparent.b == 128
        {
            material.transparent = material.diffuse
        }
        material.indexOfRefraction = try cr.readDouble()
        material.reflectivity = try cr.readDouble()
        material.shine = try cr.readDouble()
        material.transparency = try cr.readDouble()
        if let texturesChunk = try? cr.readChunk() {
            cr.offset = texturesChunk.end
            if texturesChunk.typecode == R3DMTcode.anonymousChunk {
                var txr = reader(for: texturesChunk)
                if let texMajor = try? txr.readInt32(), texMajor == 1 {
                    _ = try? txr.readInt32()
                    if let count = try? txr.readInt32() {
                        for _ in 0..<max(0, Int(count)) {
                            guard let textureClass = readNextClass(&txr) else { break }
                            guard textureClass.uuid == r3dmTextureUUID,
                                let textureData = textureClass.data,
                                let texture = try? parseTexture(textureData)
                            else {
                                continue
                            }
                            material.textures.append(texture)
                        }
                    }
                }
            }
        }
        if materialMinor >= 1 {
            _ = try? cr.readString()
        }
        if materialMinor >= 2 {
            if let channels = try? cr.readInt32(), channels > 0 {
                for _ in 0..<Int(channels) {
                    guard let channel = try? cr.readChunk() else { break }
                    cr.offset = channel.end
                }
            }
        }
        if materialMinor >= 3 {
            _ = try? cr.readBool()
            if let disable = try? cr.readBool() {
                material.disableLighting = disable
            }
        }
        if let userData = cls.userDatas.first(where: { $0.uuid == r3dmPBRUUID }) {
            material.pbr = try? parsePBRUserData(userData.payload)
        }
        return material
    }

    private func parseMaterialV3(_ r: inout R3DMReader, minor: Int) throws -> R3DMMaterial {
        var material = R3DMMaterial()
        material.ambient = try r.readColor()
        material.diffuse = try r.readColor()
        material.emission = try r.readColor()
        material.specular = try r.readColor()
        material.shine = try r.readDouble()
        material.transparency = try r.readDouble()
        try r.skip(4)
        _ = try r.readColor()
        try r.skip(20)
        for textureType in [1, 2, 86] {
            let fileName = try r.readString()
            _ = try r.readInt32()
            _ = try r.readInt32()
            if textureType == 2 {
                _ = try r.readDouble()
            }
            if !fileName.isEmpty {
                material.textures.append(R3DMTexture(type: textureType, fileName: fileName))
            }
        }
        _ = try r.readInt32()
        _ = try r.readUUID()
        _ = try r.readString()
        material.name = try r.readString()
        if minor >= 1 {
            material.id = try r.readUUID()
            material.reflection = try r.readColor()
            material.transparent = try r.readColor()
            material.indexOfRefraction = try r.readDouble()
        }
        return material
    }

    private func parsePBRUserData(_ payload: R3DMChunk) throws -> R3DMPBR {
        var r = reader(for: payload)
        guard try r.readInt32() == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported PBR user data.")
        }
        let dataVersion = Int(try r.readInt32())
        guard dataVersion == 1 || dataVersion == 2 else {
            throw LoaderError("Rhino3dmLoader: Unsupported PBR user data version.")
        }
        let baseColor = try r.readFloatColor()
        _ = try r.readInt32()
        let subsurface = try r.readDouble()
        _ = try r.readFloatColor()
        _ = try r.readDouble()
        let metallic = try r.readDouble()
        let specular = try r.readDouble()
        _ = try r.readDouble()
        let roughness = try r.readDouble()
        let anisotropic = try r.readDouble()
        let anisotropicRotation = try r.readDouble()
        let sheen = try r.readDouble()
        _ = try r.readDouble()
        let clearcoat = try r.readDouble()
        let clearcoatRoughness = try r.readDouble()
        _ = try r.readDouble()
        let opacity = try r.readDouble()
        _ = try r.readDouble()
        let emission = try r.readFloatColor()
        if dataVersion >= 2 {
            _ = try r.readDouble()
        }
        return R3DMPBR(
            baseColor: baseColor,
            metallic: metallic,
            specular: specular,
            roughness: roughness,
            anisotropic: anisotropic,
            anisotropicRotation: anisotropicRotation,
            sheen: sheen,
            clearcoat: clearcoat,
            clearcoatRoughness: clearcoatRoughness,
            opacity: opacity,
            subsurface: subsurface,
            emission: emission,
        )
    }

    private func parseTexture(_ data: R3DMChunk) throws -> R3DMTexture {
        var r = reader(for: data)
        let top = try r.readChunk()
        guard top.typecode == R3DMTcode.anonymousChunk else {
            throw LoaderError("Rhino3dmLoader: Invalid texture chunk.")
        }
        var tr = reader(for: top)
        guard try tr.readInt32() == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported texture version.")
        }
        let minor = Int(try tr.readInt32())
        _ = try tr.readUUID()
        _ = try tr.readInt32()
        var texture = R3DMTexture()
        texture.fileName = try tr.readString()
        _ = try tr.readBool()
        texture.type = Int(try tr.readInt32())
        _ = try tr.readInt32()
        _ = try tr.readInt32()
        _ = try tr.readInt32()
        texture.wrapU = Int(try tr.readInt32())
        texture.wrapV = Int(try tr.readInt32())
        _ = try tr.readInt32()
        let transform = try readDoubles(&tr, count: 16)
        texture.repeatU = CGFloat(transform[0])
        texture.repeatV = CGFloat(transform[5])
        _ = try tr.readColor()
        _ = try tr.readColor()
        _ = try tr.readUUID()
        _ = try readDoubles(&tr, count: 2)
        _ = try readDoubles(&tr, count: 5)
        _ = try tr.readColor()
        _ = try readDoubles(&tr, count: 4)
        _ = try tr.readInt32()
        if minor >= 1, let reference = try? tr.readChunk(),
            reference.typecode == R3DMTcode.anonymousChunk
        {
            var rr = reader(for: reference)
            _ = try? rr.readInt32()
            _ = try? rr.readInt32()
            let fullPath = (try? rr.readString()) ?? ""
            let relativePath = (try? rr.readString()) ?? ""
            if !fullPath.isEmpty {
                texture.fullPath = fullPath
            } else if !relativePath.isEmpty {
                texture.fullPath = relativePath
            }
            if let embeddedId = try? rr.readUUID() {
                texture.embeddedFileId = embeddedId
            }
        }
        if texture.fullPath.isEmpty {
            texture.fullPath = texture.fileName
        }
        if texture.fileName.isEmpty {
            texture.fileName = texture.fullPath
        }
        return texture
    }

    private func parseLayerTable(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let rec = try? r.readChunk() else { break }
            if rec.typecode == R3DMTcode.endOfTable {
                break
            }
            if rec.typecode == R3DMTcode.layerRecord,
                let cls = classFromRecord(rec),
                cls.uuid == r3dmLayerUUID,
                let data = cls.data,
                let layer = try? parseLayer(data)
            {
                layers.append(layer)
            }
            r.offset = rec.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseLayer(_ data: R3DMChunk) throws -> R3DMLayer {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported layer version.")
        }
        let minor = Int(versionByte & 0x0F)
        let mode = Int(try r.readInt32())
        var layer = R3DMLayer()
        layer.index = Int(try r.readInt32())
        _ = try r.readInt32()
        layer.renderMaterialIndex = Int(try r.readInt32())
        _ = try r.readInt32()
        layer.color = try r.readColor()
        try r.skip(20)
        layer.name = try r.readString()
        var visible = mode != 1
        var locked = mode == 2
        if minor >= 1 {
            if let value = try? r.readBool(), !value {
                visible = false
            }
        }
        if minor >= 2 {
            _ = try? r.readInt32()
        }
        if minor >= 3 {
            _ = try? r.readColor()
            _ = try? r.readDouble()
        }
        if minor >= 4 {
            if let value = try? r.readBool(), value {
                locked = true
            }
        }
        if minor >= 5 {
            layer.id = (try? r.readUUID()) ?? ""
        }
        if minor >= 6 && opennurbsVersion > 200_505_110 {
            _ = try? r.readUUID()
            _ = try? r.readBool()
        }
        layer.visible = visible
        layer.locked = locked
        return layer
    }

    private func parseLightTable(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let rec = try? r.readChunk() else { break }
            if rec.typecode == R3DMTcode.endOfTable {
                break
            }
            if rec.typecode == R3DMTcode.lightRecord {
                parseLightRecord(rec)
            }
            r.offset = rec.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseLightRecord(_ record: R3DMChunk) {
        var r = reader(for: record)
        var cls: R3DMClassRecord?
        var attributes = R3DMAttributes()
        var attributesChunk: R3DMChunk?
        while r.remaining >= 4 {
            let before = r.offset
            guard let sub = try? r.readChunk() else { break }
            switch sub.typecode {
            case R3DMTcode.openNurbsClass:
                cls = parseClass(sub)
            case R3DMTcode.lightRecordAttributes:
                attributesChunk = sub
            default:
                break
            }
            r.offset = sub.end
            if r.offset <= before {
                break
            }
        }
        if let attributesChunk {
            var ar = reader(for: attributesChunk)
            if let parsed = parseObjectAttributes(&ar) {
                attributes = parsed
            }
        }
        guard let cls,
            cls.uuid == r3dmLightUUID,
            let data = cls.data,
            let light = try? parseLight(data)
        else {
            warnings.append([
                "message": "THREE.3DMLoader: Light has no associated geometry.",
                "type": "missing mesh",
                "guid": attributes.id,
            ])
            return
        }
        var warning: [String: Any]?
        if light.style == 11 {
            warning = [
                "message": "THREE.3DMLoader: No conversion exists for LightStyle_WorldLinear",
                "type": "no conversion",
                "guid": attributes.id,
            ]
        }
        let object = R3DMObject(
            objectType: "Light",
            className: "Light",
            geometry: .light(light),
            attributes: attributes,
        )
        objects.append(object)
        if let warning {
            warnings.append(warning)
        }
    }

    private func parseLight(_ data: R3DMChunk) throws -> R3DMLight {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported light version.")
        }
        let minor = Int(versionByte & 0x0F)
        _ = try r.readInt32()
        var light = R3DMLight()
        light.style = Int(try r.readInt32())
        light.intensity = try r.readDouble()
        _ = try r.readDouble()
        _ = try r.readColor()
        light.diffuse = try r.readColor()
        _ = try r.readColor()
        light.direction = try readPoint(&r)
        light.location = try readPoint(&r)
        light.spotAngle = try r.readDouble()
        _ = try r.readDouble()
        _ = try readPoint(&r)
        _ = try r.readDouble()
        _ = try r.readInt32()
        _ = try r.readUUID()
        light.name = try r.readString()
        if minor >= 1 {
            light.length = try readPoint(&r)
            light.width = try readPoint(&r)
            if minor >= 2 {
                _ = try r.readDouble()
            }
        }
        return light
    }

    private func parseInstanceDefinitionTable(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let rec = try? r.readChunk() else { break }
            if rec.typecode == R3DMTcode.endOfTable {
                break
            }
            if rec.typecode == R3DMTcode.instanceDefinitionRecord,
                let cls = classFromRecord(rec),
                cls.uuid == r3dmInstanceDefUUID,
                let data = cls.data,
                let idef = try? parseInstanceDefinition(data)
            {
                instanceDefinitions.append(idef)
            }
            r.offset = rec.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseInstanceDefinition(_ data: R3DMChunk) throws -> R3DMIdef {
        var r = reader(for: data)
        if version >= 60 && opennurbsVersion > 2_348_834_153 {
            let top = try r.readChunk()
            guard top.typecode == R3DMTcode.anonymousChunk else {
                throw LoaderError("Rhino3dmLoader: Invalid instance definition chunk.")
            }
            var tr = reader(for: top)
            guard try tr.readInt32() == 1 else {
                throw LoaderError("Rhino3dmLoader: Unsupported instance definition version.")
            }
            _ = try tr.readInt32()
            let component = try readArchiveModelComponentAttributes(&tr)
            var idef = R3DMIdef()
            idef.id = component.id ?? ""
            idef.name = component.name ?? ""
            _ = try tr.readInt32()
            if let unitChunk = try? tr.readChunk(), unitChunk.typecode == R3DMTcode.anonymousChunk {
                var ur = reader(for: unitChunk)
                _ = try? ur.readInt32()
                _ = try? ur.readInt32()
                _ = try? ur.readInt32()
                _ = try? ur.readDouble()
                _ = try? ur.readString()
            }
            _ = try? tr.readString()
            _ = try? tr.readString()
            _ = try? tr.readString()
            try? tr.skip(48)
            if let hasIds = try? tr.readBool(), hasIds {
                if let count = try? tr.readInt32(), count > 0 {
                    for _ in 0..<Int(count) {
                        if let id = try? tr.readUUID() {
                            idef.objectIds.append(id)
                        } else {
                            break
                        }
                    }
                }
            }
            return idef
        }
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported instance definition version.")
        }
        var idef = R3DMIdef()
        idef.id = try r.readUUID()
        if let count = try? r.readInt32(), count > 0 {
            for _ in 0..<Int(count) {
                if let id = try? r.readUUID() {
                    idef.objectIds.append(id)
                } else {
                    break
                }
            }
        }
        idef.name = try r.readString()
        _ = try? r.readString()
        _ = try? r.readString()
        _ = try? r.readString()
        try? r.skip(48)
        _ = try? r.readInt32()
        _ = try? r.readString()
        return idef
    }

    private func parseObjectTable(_ table: R3DMChunk) {
        var r = reader(for: table)
        while r.remaining >= 4 {
            let before = r.offset
            guard let rec = try? r.readChunk() else { break }
            if rec.typecode == R3DMTcode.endOfTable {
                break
            }
            if rec.typecode == R3DMTcode.objectRecord {
                parseObjectRecord(rec)
            }
            r.offset = rec.end
            if r.offset <= before {
                break
            }
        }
    }

    private func parseObjectRecord(_ record: R3DMChunk) {
        var r = reader(for: record)
        var objectTypeCode = 0
        var cls: R3DMClassRecord?
        var attributes = R3DMAttributes()
        var attributesChunk: R3DMChunk?
        while r.remaining >= 4 {
            let before = r.offset
            guard let sub = try? r.readChunk() else { break }
            switch sub.typecode {
            case R3DMTcode.objectRecordType:
                objectTypeCode = Int(sub.value)
            case R3DMTcode.openNurbsClass:
                cls = parseClass(sub)
            case R3DMTcode.objectRecordAttributes:
                attributesChunk = sub
            default:
                break
            }
            r.offset = sub.end
            if r.offset <= before {
                break
            }
        }
        if let attributesChunk {
            var ar = reader(for: attributesChunk)
            if let parsed = parseObjectAttributes(&ar) {
                attributes = parsed
            }
        }
        guard let cls else {
            warnings.append([
                "message": "THREE.3DMLoader: Object record has no geometry.",
                "type": "missing mesh",
                "guid": attributes.id,
            ])
            return
        }
        do {
            let parsed = try parseObjectGeometry(cls, objectTypeCode: objectTypeCode, attributes: attributes)
            if let warning = parsed.warning {
                warnings.append(warning)
            }
            objects.append(
                R3DMObject(
                    objectType: parsed.objectType,
                    className: parsed.className,
                    geometry: parsed.geometry,
                    attributes: attributes,
                )
            )
        } catch {
            warnings.append([
                "message":
                    "THREE.3DMLoader: \(Rhino3dmParser.className(for: cls.uuid)) has no associated mesh geometry.",
                "type": "missing mesh",
                "guid": attributes.id,
            ])
        }
    }

    private func parseObjectGeometry(
        _ cls: R3DMClassRecord,
        objectTypeCode: Int,
        attributes: R3DMAttributes,
    ) throws -> R3DMParsedGeometry {
        let uuid = cls.uuid
        guard let data = cls.data else {
            throw LoaderError("Rhino3dmLoader: Geometry class has no data chunk.")
        }
        if uuid == r3dmMeshUUID {
            return R3DMParsedGeometry(
                objectType: "Mesh",
                className: "Mesh",
                geometry: .mesh(try parseMesh(data)),
                warning: nil,
            )
        }
        if uuid == r3dmPointUUID {
            return R3DMParsedGeometry(
                objectType: "Point",
                className: "Point",
                geometry: .point(try parsePoint(data)),
                warning: nil,
            )
        }
        if uuid == r3dmPointCloudUUID {
            return R3DMParsedGeometry(
                objectType: "PointSet",
                className: "PointCloud",
                geometry: .pointCloud(try parsePointCloud(data)),
                warning: nil,
            )
        }
        if r3dmCurveUUIDs.contains(uuid) {
            let curve = try parseCurveClass(cls, depth: 0)
            return R3DMParsedGeometry(
                objectType: "Curve",
                className: Rhino3dmParser.className(for: uuid),
                geometry: .curve(curve),
                warning: nil,
            )
        }
        if uuid == r3dmLightUUID {
            let light = try parseLight(data)
            var warning: [String: Any]?
            if light.style == 11 {
                warning = [
                    "message": "THREE.3DMLoader: No conversion exists for LightStyle_WorldLinear",
                    "type": "no conversion",
                    "guid": attributes.id,
                ]
            }
            return R3DMParsedGeometry(
                objectType: "Light",
                className: "Light",
                geometry: .light(light),
                warning: warning,
            )
        }
        if uuid == r3dmTextDotUUID {
            return R3DMParsedGeometry(
                objectType: "TextDot",
                className: "TextDot",
                geometry: .textDot(try parseTextDot(data)),
                warning: nil,
            )
        }
        if uuid == r3dmInstanceRefUUID {
            return R3DMParsedGeometry(
                objectType: "InstanceReference",
                className: "InstanceReference",
                geometry: .instanceReference(try parseInstanceReference(data)),
                warning: nil,
            )
        }
        if r3dmBrepUUIDs.contains(uuid) || objectTypeCode == 0x10 {
            return R3DMParsedGeometry(
                objectType: "Brep",
                className: "Brep",
                geometry: .unsupported("Brep"),
                warning: [
                    "message": "THREE.3DMLoader: Conversion not implemented for Brep.",
                    "type": "not implemented",
                    "guid": attributes.id,
                ],
            )
        }
        if uuid == r3dmSubDUUID || objectTypeCode == 0x40000 {
            return R3DMParsedGeometry(
                objectType: "SubD",
                className: "SubD",
                geometry: .unsupported("SubD"),
                warning: [
                    "message": "THREE.3DMLoader: Conversion not implemented for SubD.",
                    "type": "not implemented",
                    "guid": attributes.id,
                ],
            )
        }
        if uuid == r3dmExtrusionUUID || objectTypeCode == 0x4000_0000 {
            return R3DMParsedGeometry(
                objectType: "Extrusion",
                className: "Extrusion",
                geometry: .unsupported("Extrusion"),
                warning: [
                    "message": "THREE.3DMLoader: Conversion not implemented for Extrusion.",
                    "type": "not implemented",
                    "guid": attributes.id,
                ],
            )
        }
        if uuid == r3dmNurbsSurfaceUUID || objectTypeCode == 0x8 {
            return R3DMParsedGeometry(
                objectType: "Surface",
                className: "NurbsSurface",
                geometry: .unsupported("Surface"),
                warning: [
                    "message": "THREE.3DMLoader: Conversion not implemented for NurbsSurface.",
                    "type": "not implemented",
                    "guid": attributes.id,
                ],
            )
        }
        let name = Rhino3dmParser.className(for: uuid)
        return R3DMParsedGeometry(
            objectType: "Unknown",
            className: name,
            geometry: .unsupported(name),
            warning: [
                "message": "THREE.3DMLoader: Conversion not implemented for \(name).",
                "type": "not implemented",
                "guid": attributes.id,
            ],
        )
    }

    private func parseMesh(_ data: R3DMChunk) throws -> R3DMMesh {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        let major = Int(versionByte >> 4)
        let minor = Int(versionByte & 0x0F)
        guard major == 1 || major == 3 else {
            throw LoaderError("Rhino3dmLoader: Unsupported mesh version.")
        }
        let vcount = Int(try r.readInt32())
        let fcount = Int(try r.readInt32())
        guard vcount >= 0 && fcount >= 0 else {
            throw LoaderError("Rhino3dmLoader: Invalid mesh counts.")
        }
        try r.skip(8 * 8)
        try r.skip(2 * 8)
        try r.skip(6 * 4)
        try r.skip(6 * 4)
        try r.skip(4 * 4)
        _ = try r.readInt32()
        if let flag = try? r.readUInt8(), flag != 0 {
            let skipped = try r.readChunk()
            r.offset = skipped.end
        }
        for _ in 0..<4 {
            if let flag = try? r.readUInt8(), flag != 0 {
                let skipped = try r.readChunk()
                r.offset = skipped.end
            }
        }
        var mesh = R3DMMesh()
        let indexSize = Int(try r.readInt32())
        if fcount > 0 {
            mesh.indices.reserveCapacity(fcount * 6)
            for _ in 0..<fcount {
                var face = [Int](repeating: 0, count: 4)
                for k in 0..<4 {
                    switch indexSize {
                    case 1:
                        face[k] = Int(try r.readUInt8())
                    case 2:
                        face[k] = Int(try r.readUInt16())
                    case 4:
                        face[k] = Int(try r.readUInt32())
                    default:
                        throw LoaderError("Rhino3dmLoader: Invalid mesh face index size.")
                    }
                }
                let a = face[0]
                let b = face[1]
                let c = face[2]
                let d = face[3]
                if a < vcount && b < vcount && c < vcount {
                    mesh.indices.append(a)
                    mesh.indices.append(b)
                    mesh.indices.append(c)
                    if d != c && d < vcount {
                        mesh.indices.append(a)
                        mesh.indices.append(c)
                        mesh.indices.append(d)
                    }
                }
            }
        }
        if major == 1 {
            mesh.vertices = try readFloatArray(&r, count: vcount * 3)
            mesh.normals = try readFloatArray(&r, count: vcount * 3)
            mesh.uvs = try readFloatArray(&r, count: vcount * 2)
            let curvatureCount = Int(try r.readInt32())
            if curvatureCount > 0 {
                try r.skip(curvatureCount * 16)
            }
            let colorCount = Int(try r.readInt32())
            if colorCount > 0 {
                mesh.colors = try readMeshColors(&r, count: colorCount)
            }
        } else {
            if vcount > 0 {
                mesh.vertices = try readMeshFloatBuffer(
                    &r,
                    expectedByteCount: vcount * 12,
                    componentCount: vcount * 3,
                )
                mesh.normals = try readMeshFloatBuffer(
                    &r,
                    expectedByteCount: vcount * 12,
                    componentCount: vcount * 3,
                )
                mesh.uvs = try readMeshFloatBuffer(
                    &r,
                    expectedByteCount: vcount * 8,
                    componentCount: vcount * 2,
                )
                let curvatureSize = Int(try r.readUInt32())
                if curvatureSize > 0 {
                    _ = try readCompressedBuffer(&r, expectedSize: curvatureSize)
                }
                let colorSize = Int(try r.readUInt32())
                if colorSize > 0 {
                    let raw = try readCompressedBuffer(&r, expectedSize: colorSize)
                    mesh.colors = Rhino3dmParser.meshColors(from: raw)
                }
            }
            if minor >= 2 {
                _ = try? r.readInt32()
            }
        }
        return mesh
    }

    private func readMeshFloatBuffer(
        _ r: inout R3DMReader,
        expectedByteCount: Int,
        componentCount: Int,
    ) throws -> [CGFloat] {
        let size = Int(try r.readUInt32())
        guard size > 0 else { return [] }
        guard size == expectedByteCount else {
            throw LoaderError("Rhino3dmLoader: Invalid mesh buffer size.")
        }
        let raw = try readCompressedBuffer(&r, expectedSize: size)
        return Rhino3dmParser.floats(from: raw, count: componentCount)
    }

    private func readMeshColors(_ r: inout R3DMReader, count: Int) throws -> [CGFloat] {
        var colors: [CGFloat] = []
        colors.reserveCapacity(count * 3)
        for _ in 0..<count {
            let color = try r.readColor()
            colors.append(CGFloat(color.r) / 255.0)
            colors.append(CGFloat(color.g) / 255.0)
            colors.append(CGFloat(color.b) / 255.0)
        }
        return colors
    }

    private func readCompressedBuffer(_ r: inout R3DMReader, expectedSize: Int) throws -> [UInt8] {
        guard expectedSize > 0 else { return [] }
        _ = try r.readUInt32()
        let method = try r.readUInt8()
        if method == 0 {
            return try r.readBytes(expectedSize)
        }
        guard method == 1 else {
            throw LoaderError("Rhino3dmLoader: Unknown 3DM compression method.")
        }
        let chunk = try r.readChunk()
        guard chunk.typecode == R3DMTcode.anonymousChunk else {
            throw LoaderError("Rhino3dmLoader: Invalid compressed buffer chunk.")
        }
        let compressed = Array(bytes[chunk.bodyStart..<chunk.dataEnd])
        r.offset = chunk.end
        let inflated = try R3DMInflate.inflate(compressed)
        guard inflated.count == expectedSize else {
            throw LoaderError("Rhino3dmLoader: Decompressed buffer size does not match.")
        }
        return inflated
    }

    private func parsePoint(_ data: R3DMChunk) throws -> R3DMPoint3 {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported point version.")
        }
        return try readPoint(&r)
    }

    private func parsePointCloud(_ data: R3DMChunk) throws -> R3DMPointCloud {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported point cloud version.")
        }
        let minor = Int(versionByte & 0x0F)
        var cloud = R3DMPointCloud()
        let count = Int(try r.readInt32())
        guard count >= 0 else {
            throw LoaderError("Rhino3dmLoader: Invalid point cloud count.")
        }
        if count > 0 {
            var positions: [CGFloat] = []
            positions.reserveCapacity(count * 3)
            for _ in 0..<(count * 3) {
                positions.append(CGFloat(try r.readDouble()))
            }
            cloud.positions = positions
        }
        try? r.skip(16 * 8)
        try? r.skip(6 * 8)
        _ = try? r.readInt32()
        if minor >= 1 {
            if let normalCount = try? r.readInt32(), normalCount > 0 {
                var normals: [CGFloat] = []
                normals.reserveCapacity(Int(normalCount) * 3)
                for _ in 0..<(Int(normalCount) * 3) {
                    normals.append(CGFloat(try r.readDouble()))
                }
                cloud.normals = normals
            }
            if let colorCount = try? r.readInt32(), colorCount > 0 {
                cloud.colors = try readMeshColors(&r, count: Int(colorCount))
            }
        }
        return cloud
    }

    private func parseCurveClass(_ cls: R3DMClassRecord, depth: Int) throws -> R3DMCurve {
        guard depth < 32 else {
            return .unsupported("Curve")
        }
        guard let data = cls.data else {
            throw LoaderError("Rhino3dmLoader: Curve has no data chunk.")
        }
        switch cls.uuid {
        case r3dmLineCurveUUID:
            return try parseLineCurve(data)
        case r3dmPolylineCurveUUID:
            return try parsePolylineCurve(data)
        case r3dmNurbsCurveUUID, r3dmLegacyNurbsCurveUUID0, r3dmLegacyNurbsCurveUUID1:
            return .nurbs(try parseNurbsCurve(data))
        case r3dmArcCurveUUID:
            return try parseArcCurve(data)
        case r3dmPolyCurveUUID, r3dmLegacyPolyCurveUUID:
            return try parsePolyCurve(data, depth: depth)
        default:
            return .unsupported(Rhino3dmParser.className(for: cls.uuid))
        }
    }

    private func parseLineCurve(_ data: R3DMChunk) throws -> R3DMCurve {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported line curve version.")
        }
        let from = try readPoint(&r)
        let to = try readPoint(&r)
        return .line(from, to)
    }

    private func parsePolylineCurve(_ data: R3DMChunk) throws -> R3DMCurve {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported polyline curve version.")
        }
        let count = Int(try r.readInt32())
        guard count >= 0, count <= 4_000_000 else {
            throw LoaderError("Rhino3dmLoader: Invalid polyline point count.")
        }
        var points: [R3DMPoint3] = []
        points.reserveCapacity(count)
        for _ in 0..<count {
            points.append(
                R3DMPoint3(
                    x: try r.readDouble(),
                    y: try r.readDouble(),
                    z: try r.readDouble(),
                )
            )
        }
        return .polyline(points)
    }

    private func parseArcCurve(_ data: R3DMChunk) throws -> R3DMCurve {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported arc curve version.")
        }
        let plane = try readDoubles(&r, count: 16)
        let radius = try r.readDouble()
        try r.skip(9 * 8)
        let angles = try readDoubles(&r, count: 2)
        let origin = R3DMPoint3(x: plane[0], y: plane[1], z: plane[2])
        let xaxis = R3DMPoint3(x: plane[3], y: plane[4], z: plane[5])
        let yaxis = R3DMPoint3(x: plane[6], y: plane[7], z: plane[8])
        return .arc(
            center: origin,
            xaxis: xaxis,
            yaxis: yaxis,
            radius: radius,
            angle0: angles[0],
            angle1: angles[1],
        )
    }

    private func parseNurbsCurve(_ data: R3DMChunk) throws -> R3DMNurbsCurveData {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported NURBS curve version.")
        }
        let minor = Int(versionByte & 0x0F)
        let dimension = Int(try r.readInt32())
        let isRational = try r.readInt32() != 0
        let order = Int(try r.readInt32())
        let cvCount = Int(try r.readInt32())
        _ = try r.readInt32()
        _ = try r.readInt32()
        guard dimension >= 1, dimension <= 4,
            order >= 2,
            cvCount >= order,
            cvCount <= 4_000_000
        else {
            throw LoaderError("Rhino3dmLoader: Invalid NURBS curve header.")
        }
        try r.skip(6 * 8)
        let knotCount = Int(try r.readInt32())
        guard knotCount >= 0, knotCount <= 10_000_000 else {
            throw LoaderError("Rhino3dmLoader: Invalid NURBS knot count.")
        }
        let knots = try readDoubles(&r, count: knotCount)
        let cvFieldCount = Int(try r.readInt32())
        let stride = dimension + (isRational ? 1 : 0)
        guard cvFieldCount >= 0, cvFieldCount <= 4_000_000 else {
            throw LoaderError("Rhino3dmLoader: Invalid NURBS control vertex count.")
        }
        let cvs = try readDoubles(&r, count: cvFieldCount * stride)
        if minor >= 1 {
            _ = try? r.readBool()
        }
        var nurbs = R3DMNurbsCurveData()
        nurbs.dimension = dimension
        nurbs.isRational = isRational
        nurbs.order = order
        nurbs.cvCount = cvCount
        nurbs.knots = knots
        nurbs.cvs = cvs
        if stride <= 0 {
            throw LoaderError("Rhino3dmLoader: Invalid NURBS stride.")
        }
        return nurbs
    }

    private func parsePolyCurve(_ data: R3DMChunk, depth: Int) throws -> R3DMCurve {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported poly curve version.")
        }
        let segmentCount = Int(try r.readInt32())
        guard segmentCount >= 0, segmentCount <= 100_000 else {
            throw LoaderError("Rhino3dmLoader: Invalid poly curve segment count.")
        }
        _ = try r.readInt32()
        _ = try r.readInt32()
        try? r.skip(6 * 8)
        let parameterCount = Int(try r.readInt32())
        if parameterCount > 0 {
            try? r.skip(parameterCount * 8)
        }
        var segments: [R3DMCurve] = []
        segments.reserveCapacity(segmentCount)
        for _ in 0..<segmentCount {
            guard let cls = readNextClass(&r) else { break }
            if let segment = try? parseCurveClass(cls, depth: depth + 1) {
                segments.append(segment)
            }
        }
        return .polyCurve(segments)
    }

    private func parseTextDot(_ data: R3DMChunk) throws -> R3DMTextDot {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported text dot version.")
        }
        let minor = Int(versionByte & 0x0F)
        var dot = R3DMTextDot()
        dot.point = try readPoint(&r)
        dot.fontHeight = Int(try r.readInt32())
        dot.text = try r.readString()
        dot.fontFace = try r.readString()
        if minor >= 1 {
            _ = try? r.readString()
        }
        return dot
    }

    private func parseInstanceReference(_ data: R3DMChunk) throws -> R3DMInstanceRef {
        var r = reader(for: data)
        let versionByte = try r.readUInt8()
        guard Int(versionByte >> 4) == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported instance reference version.")
        }
        var reference = R3DMInstanceRef()
        reference.parentIdefId = try r.readUUID()
        let transform = try readDoubles(&r, count: 16)
        reference.xform = transform.map { CGFloat($0) }
        try? r.skip(6 * 8)
        return reference
    }

    private func parseObjectAttributes(_ r: inout R3DMReader) -> R3DMAttributes? {
        guard r.remaining >= 1, let versionByte = try? r.readUInt8() else {
            return nil
        }
        let major = Int(versionByte >> 4)
        let minor = Int(versionByte & 0x0F)
        if major == 2 {
            return parseAttributesV5(&r)
        }
        if major == 1 {
            return parseAttributesV1(&r, minor: minor)
        }
        return nil
    }

    private func parseAttributesV5(_ r: inout R3DMReader) -> R3DMAttributes {
        var attributes = R3DMAttributes()
        attributes.id = (try? r.readUUID()) ?? ""
        attributes.layerIndex = Int((try? r.readInt32()) ?? 0)
        guard var tag = try? r.readUInt8() else { return attributes }
        while tag != 0 {
            do {
                switch tag {
                case 1:
                    attributes.name = try r.readString()
                case 2:
                    attributes.url = try r.readString()
                case 3:
                    attributes.linetypeIndex = Int(try r.readInt32())
                case 4:
                    attributes.materialIndex = Int(try r.readInt32())
                case 5:
                    let rendering = try readRenderingAttributes(&r)
                    attributes.castsShadows = rendering.casts
                    attributes.receivesShadows = rendering.receives
                case 6:
                    attributes.color = try r.readColor()
                case 7:
                    _ = try r.readColor()
                case 8:
                    _ = try r.readDouble()
                case 9:
                    attributes.objectDecoration = Int(try r.readUInt8())
                case 10:
                    _ = try r.readInt32()
                case 11:
                    attributes.visible = try r.readBool()
                case 12:
                    attributes.mode = Int(try r.readUInt8())
                case 13:
                    attributes.colorSource = Int(try r.readUInt8())
                case 14:
                    _ = try r.readUInt8()
                case 15:
                    _ = try r.readUInt8()
                case 16:
                    attributes.materialSource = Int(try r.readUInt8())
                case 17:
                    _ = try r.readUInt8()
                case 18:
                    let count = Int(try r.readInt32())
                    if count > 0 {
                        for _ in 0..<count {
                            attributes.groups.append(Int(try r.readInt32()))
                        }
                    }
                case 19:
                    _ = try r.readUInt8()
                case 20:
                    _ = try r.readUUID()
                case 21:
                    let count = Int(try r.readInt32())
                    if count > 0 {
                        try r.skip(count * 32)
                    }
                case 22:
                    _ = try r.readInt32()
                default:
                    return attributes
                }
            } catch {
                return attributes
            }
            guard let next = try? r.readUInt8() else { break }
            tag = next
        }
        return attributes
    }

    private func parseAttributesV1(_ r: inout R3DMReader, minor: Int) -> R3DMAttributes {
        var attributes = R3DMAttributes()
        do {
            attributes.id = try r.readUUID()
            attributes.layerIndex = Int(try r.readInt32())
            attributes.materialIndex = Int(try r.readInt32())
            attributes.color = try r.readColor()
            try r.skip(20)
            _ = try r.readInt32()
            attributes.mode = Int(try r.readUInt8())
            attributes.colorSource = Int(try r.readUInt8())
            _ = try r.readUInt8()
            attributes.materialSource = Int(try r.readUInt8())
            attributes.name = try r.readString()
            attributes.url = try r.readString()
            attributes.visible = attributes.mode != 1
            if minor >= 1 {
                if let count = try? r.readInt32(), count > 0 {
                    for _ in 0..<Int(count) {
                        attributes.groups.append(Int(try r.readInt32()))
                    }
                }
            }
            if minor >= 2 {
                attributes.visible = (try? r.readBool()) ?? attributes.visible
            }
            if minor >= 3 {
                if let count = try? r.readInt32(), count > 0 {
                    try r.skip(Int(count) * 32)
                }
            }
            if minor >= 4 {
                _ = try? r.readInt32()
                _ = try? r.readUInt8()
                _ = try? r.readColor()
                _ = try? r.readUInt8()
                _ = try? r.readDouble()
            }
            if minor >= 5 {
                _ = try? r.readInt32()
            }
            if minor >= 6 {
                _ = try? r.readUInt8()
                if let count = try? r.readInt32(), count > 0 {
                    try r.skip(Int(count) * 32)
                }
            }
            if minor >= 7 {
                _ = try? readRenderingAttributes(&r)
            }
        } catch {
            return attributes
        }
        return attributes
    }

    private func readRenderingAttributes(_ r: inout R3DMReader) throws -> (casts: Bool, receives: Bool) {
        var casts = true
        var receives = true
        let chunk = try r.readChunk()
        guard chunk.typecode == R3DMTcode.anonymousChunk else {
            return (casts, receives)
        }
        var sr = reader(for: chunk)
        guard try sr.readInt32() == 1 else {
            return (casts, receives)
        }
        let minor = Int(try sr.readInt32())
        if let count = try? sr.readInt32(), count > 0 {
            for _ in 0..<Int(count) {
                guard let item = try? sr.readChunk() else { break }
                sr.offset = item.end
            }
        }
        if let count = try? sr.readInt32(), count > 0 {
            for _ in 0..<Int(count) {
                guard let item = try? sr.readChunk() else { break }
                sr.offset = item.end
            }
        }
        if minor >= 2 {
            if let value = try? sr.readBool() {
                casts = value
            }
            if let value = try? sr.readBool() {
                receives = value
            }
        }
        r.offset = chunk.end
        return (casts, receives)
    }

    private func readModelComponentAttributes(
        _ r: inout R3DMReader
    ) throws -> (id: String?, name: String?, index: Int?) {
        let chunk = try r.readChunk()
        guard chunk.typecode == R3DMTcode.anonymousChunk else {
            throw LoaderError("Rhino3dmLoader: Missing component attributes chunk.")
        }
        var sr = reader(for: chunk)
        guard try sr.readInt32() == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported component attributes version.")
        }
        _ = try sr.readInt32()
        let bits = UInt32(bitPattern: try sr.readInt32())
        var id: String?
        var name: String?
        var index: Int?
        if bits & 0x01 != 0 {
            id = try sr.readUUID()
        }
        if bits & 0x02 != 0 {
            _ = try sr.readUUID()
        }
        if bits & 0x04 != 0 {
            index = Int(try sr.readInt32())
        }
        if bits & 0x08 != 0 {
            name = try sr.readString()
        }
        if bits & 0x10 != 0 {
            _ = try sr.readInt32()
            _ = try sr.readInt32()
        }
        r.offset = chunk.end
        return (id, name, index)
    }

    private func readArchiveModelComponentAttributes(
        _ r: inout R3DMReader
    ) throws -> (id: String?, name: String?, index: Int?) {
        let chunk = try r.readChunk()
        guard chunk.typecode == R3DMTcode.modelAttributesChunk else {
            throw LoaderError("Rhino3dmLoader: Missing model attributes chunk.")
        }
        var sr = reader(for: chunk)
        guard try sr.readInt32() == 1 else {
            throw LoaderError("Rhino3dmLoader: Unsupported model attributes version.")
        }
        _ = try sr.readInt32()
        var id: String?
        var name: String?
        var index: Int?
        let idStatus = try sr.readUInt8()
        if idStatus == 1 {
            id = try sr.readUUID()
        }
        let typeStatus = try sr.readUInt8()
        if typeStatus == 1 {
            _ = try sr.readInt32()
        }
        let indexStatus = try sr.readUInt8()
        if indexStatus == 1 {
            index = Int(try sr.readInt32())
        }
        let nameStatus = try sr.readUInt8()
        if nameStatus == 1 {
            name = try sr.readString()
        }
        r.offset = chunk.end
        return (id, name, index)
    }

    private func readNextClass(_ r: inout R3DMReader) -> R3DMClassRecord? {
        while r.remaining >= 4 {
            let before = r.offset
            guard let sub = try? r.readChunk() else { return nil }
            r.offset = sub.end
            if sub.typecode == R3DMTcode.openNurbsClass {
                return parseClass(sub)
            }
            if sub.typecode == R3DMTcode.classEnd || r.offset <= before {
                return nil
            }
        }
        return nil
    }

    private func parseClass(_ chunk: R3DMChunk) -> R3DMClassRecord? {
        guard chunk.typecode == R3DMTcode.openNurbsClass else { return nil }
        var r = reader(for: chunk)
        var uuid = ""
        var data: R3DMChunk?
        var userDatas: [R3DMUserData] = []
        while r.remaining >= 4 {
            let before = r.offset
            guard let sub = try? r.readChunk() else { break }
            if sub.typecode == R3DMTcode.classUUID {
                var ur = reader(for: sub)
                if let parsed = try? ur.readUUID() {
                    uuid = parsed.uppercased()
                }
            } else if sub.typecode == R3DMTcode.classData {
                data = sub
            } else if sub.typecode == R3DMTcode.classUserData {
                if let userData = parseUserData(sub) {
                    userDatas.append(userData)
                }
            } else if sub.typecode == R3DMTcode.classEnd {
                r.offset = sub.end
                break
            }
            r.offset = sub.end
            if r.offset <= before {
                break
            }
        }
        return R3DMClassRecord(uuid: uuid, data: data, userDatas: userDatas)
    }

    private func parseUserData(_ chunk: R3DMChunk) -> R3DMUserData? {
        var r = reader(for: chunk)
        guard let versionByte = try? r.readUInt8() else { return nil }
        let major = Int(versionByte >> 4)
        var classId = ""
        if major == 2 {
            guard let header = try? r.readChunk(),
                header.typecode == R3DMTcode.classUserDataHeader
            else {
                return nil
            }
            var hr = reader(for: header)
            guard let id = try? hr.readUUID() else { return nil }
            _ = try? hr.readUUID()
            _ = try? hr.readInt32()
            try? hr.skip(128)
            _ = try? hr.readUUID()
            _ = try? hr.readUInt8()
            _ = try? hr.readInt32()
            _ = try? hr.readInt32()
            r.offset = header.end
            classId = id.uppercased()
        } else if major == 1 {
            guard let id = try? r.readUUID() else { return nil }
            _ = try? r.readUUID()
            _ = try? r.readInt32()
            try? r.skip(128)
            classId = id.uppercased()
        } else {
            return nil
        }
        guard let payload = try? r.readChunk(),
            payload.typecode == R3DMTcode.anonymousChunk
        else {
            return nil
        }
        return R3DMUserData(uuid: classId, payload: payload)
    }

    private func classFromRecord(_ record: R3DMChunk) -> R3DMClassRecord? {
        var r = reader(for: record)
        while r.remaining >= 4 {
            let before = r.offset
            guard let sub = try? r.readChunk() else { break }
            if sub.typecode == R3DMTcode.openNurbsClass {
                return parseClass(sub)
            }
            r.offset = sub.end
            if r.offset <= before {
                break
            }
        }
        return nil
    }

    private func readPoint(_ r: inout R3DMReader) throws -> R3DMPoint3 {
        R3DMPoint3(
            x: try r.readDouble(),
            y: try r.readDouble(),
            z: try r.readDouble(),
        )
    }

    private func readDoubles(_ r: inout R3DMReader, count: Int) throws -> [Double] {
        var result: [Double] = []
        result.reserveCapacity(max(0, count))
        for _ in 0..<max(0, count) {
            result.append(try r.readDouble())
        }
        return result
    }

    private func readFloatArray(_ r: inout R3DMReader, count: Int) throws -> [CGFloat] {
        let actualCount = Int(try r.readInt32())
        guard actualCount >= 0 else {
            throw LoaderError("Rhino3dmLoader: Invalid mesh array count.")
        }
        guard actualCount == count || count == 0 else {
            if actualCount == 0 { return [] }
            throw LoaderError("Rhino3dmLoader: Invalid mesh array size.")
        }
        var result: [CGFloat] = []
        result.reserveCapacity(actualCount)
        for _ in 0..<actualCount {
            result.append(try r.readFloat())
        }
        return result
    }

    private static func floats(from bytes: [UInt8], count: Int) -> [CGFloat] {
        var result: [CGFloat] = []
        result.reserveCapacity(count)
        var index = 0
        for _ in 0..<count {
            guard index + 4 <= bytes.count else { break }
            let bits =
                UInt32(bytes[index])
                | (UInt32(bytes[index + 1]) << 8)
                | (UInt32(bytes[index + 2]) << 16)
                | (UInt32(bytes[index + 3]) << 24)
            result.append(CGFloat(floatBits: bits))
            index += 4
        }
        return result
    }

    private static func meshColors(from bytes: [UInt8]) -> [CGFloat] {
        var result: [CGFloat] = []
        let count = bytes.count / 4
        result.reserveCapacity(count * 3)
        var index = 0
        for _ in 0..<count {
            guard index + 4 <= bytes.count else { break }
            let r = CGFloat(bytes[index]) / 255.0
            let g = CGFloat(bytes[index + 1]) / 255.0
            let b = CGFloat(bytes[index + 2]) / 255.0
            result.append(r)
            result.append(g)
            result.append(b)
            index += 4
        }
        return result
    }

    private func finalizeDocument() {
        let idefObjectIds = Set(instanceDefinitions.flatMap { $0.objectIds })
        for index in objects.indices {
            var attributes = objects[index].attributes
            attributes.isInstanceDefinitionObject = idefObjectIds.contains(attributes.id)
            if attributes.mode == 1 {
                attributes.visible = false
            }
            attributes.drawColor = drawColor(for: attributes)
            objects[index].attributes = attributes
        }
    }

    private func drawColor(for attributes: R3DMAttributes) -> R3DMColor {
        guard attributes.layerIndex >= 0, attributes.layerIndex < layers.count else {
            return attributes.color
        }
        let layerColor = layers[attributes.layerIndex].color
        switch attributes.colorSource {
        case 1:
            return attributes.color
        case 2:
            var materialIndex = attributes.materialIndex
            if materialIndex < 0 {
                materialIndex = layers[attributes.layerIndex].renderMaterialIndex
            }
            if materialIndex >= 0 && materialIndex < materials.count {
                return materials[materialIndex].diffuse
            }
            return layerColor
        default:
            return layerColor
        }
    }

    private static func className(for uuid: String) -> String {
        switch uuid {
        case r3dmMeshUUID: return "Mesh"
        case r3dmPointUUID: return "Point"
        case r3dmPointCloudUUID: return "PointCloud"
        case r3dmLineCurveUUID: return "LineCurve"
        case r3dmPolylineCurveUUID: return "PolylineCurve"
        case r3dmNurbsCurveUUID, r3dmLegacyNurbsCurveUUID0, r3dmLegacyNurbsCurveUUID1: return "NurbsCurve"
        case r3dmArcCurveUUID: return "ArcCurve"
        case r3dmPolyCurveUUID, r3dmLegacyPolyCurveUUID: return "PolyCurve"
        case r3dmNurbsSurfaceUUID: return "NurbsSurface"
        case r3dmLightUUID: return "Light"
        case r3dmLayerUUID: return "Layer"
        case r3dmMaterialUUID: return "Material"
        case r3dmInstanceRefUUID: return "InstanceRef"
        case r3dmInstanceDefUUID: return "InstanceDefinition"
        case r3dmTextDotUUID: return "TextDot"
        case r3dmSubDUUID: return "SubD"
        case r3dmExtrusionUUID: return "Extrusion"
        case r3dmTextureUUID: return "Texture"
        case r3dmEmbeddedFileUUID: return "EmbeddedFile"
        default:
            if r3dmBrepUUIDs.contains(uuid) {
                return "Brep"
            }
            return "Object \(uuid)"
        }
    }
}
