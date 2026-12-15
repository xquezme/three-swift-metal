import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private final class OBJGeometry {
    var vertices: [CGFloat] = []
    var normals: [CGFloat] = []
    var colors: [CGFloat] = []
    var uvs: [CGFloat] = []
    var hasUVIndices = false
    var type: String?
}

private struct OBJMaterialGroup {
    var index: Int
    var name: String
    var mtllib: String
    var smooth: Bool
    var groupStart: Int
    var groupEnd: Int
    var groupCount: Int
    var inherited: Bool
}

@MainActor
private final class OBJObject {
    var name: String
    var fromDeclaration: Bool
    let geometry = OBJGeometry()
    var materials: [OBJMaterialGroup] = []
    var smooth = true

    init(name: String, fromDeclaration: Bool) {
        self.name = name
        self.fromDeclaration = fromDeclaration
    }

    func currentMaterial() -> OBJMaterialGroup? {
        materials.last
    }

    @discardableResult
    func startMaterial(_ name: String, _ libraries: [String]) -> OBJMaterialGroup {
        let previous = finalize(false)
        if let previous, previous.inherited || previous.groupCount <= 0 {
            materials.remove(at: previous.index)
        }
        let material = OBJMaterialGroup(
            index: materials.count,
            name: name,
            mtllib: libraries.last ?? "",
            smooth: previous?.smooth ?? smooth,
            groupStart: previous?.groupEnd ?? 0,
            groupEnd: -1,
            groupCount: -1,
            inherited: false,
        )
        materials.append(material)
        return material
    }

    @discardableResult
    func finalize(_ end: Bool) -> OBJMaterialGroup? {
        let last = currentMaterial()
        if var material = last, material.groupEnd == -1 {
            material.groupEnd = geometry.vertices.count / 3
            material.groupCount = material.groupEnd - material.groupStart
            material.inherited = false
            materials[materials.count - 1] = material
        }
        if end && materials.count > 1 {
            for index in stride(from: materials.count - 1, through: 0, by: -1) where materials[index].groupCount <= 0 {
                materials.remove(at: index)
            }
        }
        if end && materials.isEmpty {
            materials.append(
                OBJMaterialGroup(
                    index: 0,
                    name: "",
                    mtllib: "",
                    smooth: smooth,
                    groupStart: 0,
                    groupEnd: -1,
                    groupCount: -1,
                    inherited: false,
                )
            )
        }
        return last.map { material in
            var updated = material
            if updated.groupEnd == -1 {
                updated.groupEnd = geometry.vertices.count / 3
                updated.groupCount = updated.groupEnd - updated.groupStart
                updated.inherited = false
            }
            return updated
        }
    }

    func setCurrentMaterialSmooth(_ value: Bool) {
        guard !materials.isEmpty else { return }
        materials[materials.count - 1].smooth = value
    }
}

@MainActor
private final class OBJParserState {
    var objects: [OBJObject] = []
    var object: OBJObject
    var vertices: [CGFloat] = []
    var normals: [CGFloat] = []
    var colors: [CGFloat?] = []
    var uvs: [CGFloat] = []
    var materials: [String: Material] = [:]
    var materialLibraries: [String] = []

    init() {
        object = OBJObject(name: "", fromDeclaration: true)
        startObject("", false)
    }

    func startObject(_ name: String, _ fromDeclaration: Bool = true) {
        if !object.fromDeclaration {
            object.name = name
            object.fromDeclaration = fromDeclaration
            return
        }

        let previousMaterial = object.currentMaterial()
        object.finalize(true)
        let newObject = OBJObject(name: name, fromDeclaration: fromDeclaration)
        object = newObject
        if let previousMaterial, !previousMaterial.name.isEmpty {
            var declared = OBJMaterialGroup(
                index: 0,
                name: previousMaterial.name,
                mtllib: previousMaterial.mtllib,
                smooth: previousMaterial.smooth,
                groupStart: 0,
                groupEnd: -1,
                groupCount: -1,
                inherited: false,
            )
            declared.inherited = true
            newObject.materials.append(declared)
        }
        objects.append(newObject)
    }

    func finalize() {
        object.finalize(true)
    }

    func parseVertexIndex(_ value: String, _ length: Int) -> Int {
        let index = Int(value) ?? 0
        return (index >= 0 ? index - 1 : index + length / 3) * 3
    }

    func parseNormalIndex(_ value: String, _ length: Int) -> Int {
        let index = Int(value) ?? 0
        return (index >= 0 ? index - 1 : index + length / 3) * 3
    }

    func parseUVIndex(_ value: String, _ length: Int) -> Int {
        let index = Int(value) ?? 0
        return (index >= 0 ? index - 1 : index + length / 2) * 2
    }

    func addVertex(_ a: Int, _ b: Int, _ c: Int) {
        object.geometry.vertices.append(value(vertices, a))
        object.geometry.vertices.append(value(vertices, a + 1))
        object.geometry.vertices.append(value(vertices, a + 2))
        object.geometry.vertices.append(value(vertices, b))
        object.geometry.vertices.append(value(vertices, b + 1))
        object.geometry.vertices.append(value(vertices, b + 2))
        object.geometry.vertices.append(value(vertices, c))
        object.geometry.vertices.append(value(vertices, c + 1))
        object.geometry.vertices.append(value(vertices, c + 2))
    }

    func addVertexPoint(_ a: Int) {
        object.geometry.vertices.append(value(vertices, a))
        object.geometry.vertices.append(value(vertices, a + 1))
        object.geometry.vertices.append(value(vertices, a + 2))
    }

    func addVertexLine(_ a: Int) {
        object.geometry.vertices.append(value(vertices, a))
        object.geometry.vertices.append(value(vertices, a + 1))
        object.geometry.vertices.append(value(vertices, a + 2))
    }

    func addNormal(_ a: Int, _ b: Int, _ c: Int) {
        object.geometry.normals.append(value(normals, a))
        object.geometry.normals.append(value(normals, a + 1))
        object.geometry.normals.append(value(normals, a + 2))
        object.geometry.normals.append(value(normals, b))
        object.geometry.normals.append(value(normals, b + 1))
        object.geometry.normals.append(value(normals, b + 2))
        object.geometry.normals.append(value(normals, c))
        object.geometry.normals.append(value(normals, c + 1))
        object.geometry.normals.append(value(normals, c + 2))
    }

    private func value(_ array: [CGFloat], _ offset: Int) -> CGFloat {
        offset >= 0 && offset < array.count ? array[offset] : 0
    }

    func addFaceNormal(_ a: Int, _ b: Int, _ c: Int) {
        var vA = Vector3()
        var vB = Vector3()
        var vC = Vector3()
        vA.fromArray(vertices, a)
        vB.fromArray(vertices, b)
        vC.fromArray(vertices, c)

        var cb = Vector3()
        var ab = Vector3()
        cb.subVectors(vC, vB)
        ab.subVectors(vA, vB)
        cb.cross(ab)
        cb.normalize()

        let normalValues: [CGFloat] = [cb.x, cb.y, cb.z, cb.x, cb.y, cb.z, cb.x, cb.y, cb.z]
        object.geometry.normals.append(contentsOf: normalValues)
    }
    func addColor(_ a: Int, _ b: Int? = nil, _ c: Int? = nil) {
        for offset in [a, b, c] {
            guard let offset, offset >= 0, offset + 2 < colors.count else { continue }
            guard let red = colors[offset] else { continue }
            object.geometry.colors.append(red)
            object.geometry.colors.append(colors[offset + 1] ?? 0)
            object.geometry.colors.append(colors[offset + 2] ?? 0)
        }
    }

    func addUV(_ a: Int, _ b: Int, _ c: Int) {
        object.geometry.uvs.append(value(uvs, a))
        object.geometry.uvs.append(value(uvs, a + 1))
        object.geometry.uvs.append(value(uvs, b))
        object.geometry.uvs.append(value(uvs, b + 1))
        object.geometry.uvs.append(value(uvs, c))
        object.geometry.uvs.append(value(uvs, c + 1))
    }

    func addDefaultUV() {
        object.geometry.uvs.append(contentsOf: [0, 0, 0, 0, 0, 0])
    }

    func addUVLine(_ a: Int) {
        object.geometry.uvs.append(value(uvs, a))
        object.geometry.uvs.append(value(uvs, a + 1))
    }

    func addFace(
        _ a: String,
        _ b: String,
        _ c: String,
        _ ua: String?,
        _ ub: String?,
        _ uc: String?,
        _ na: String?,
        _ nb: String?,
        _ nc: String?,
    ) {
        let vLength = vertices.count
        var ia = parseVertexIndex(a, vLength)
        var ib = parseVertexIndex(b, vLength)
        var ic = parseVertexIndex(c, vLength)

        addVertex(ia, ib, ic)
        addColor(ia, ib, ic)

        if let na, !na.isEmpty {
            let nLength = normals.count
            ia = parseNormalIndex(na, nLength)
            ib = parseNormalIndex(nb ?? "", nLength)
            ic = parseNormalIndex(nc ?? "", nLength)
            addNormal(ia, ib, ic)
        } else {
            addFaceNormal(ia, ib, ic)
        }

        if let ua, !ua.isEmpty {
            let uvLength = uvs.count
            ia = parseUVIndex(ua, uvLength)
            ib = parseUVIndex(ub ?? "", uvLength)
            ic = parseUVIndex(uc ?? "", uvLength)
            addUV(ia, ib, ic)
            object.geometry.hasUVIndices = true
        } else {
            addDefaultUV()
        }
    }

    func addPointGeometry(_ vertices: [String]) {
        object.geometry.type = "Points"
        let vLength = self.vertices.count
        for vertex in vertices {
            let index = parseVertexIndex(vertex, vLength)
            addVertexPoint(index)
            addColor(index)
        }
    }

    func addLineGeometry(_ lineVertices: [String], _ lineUVs: [String]) {
        object.geometry.type = "Line"
        let vLength = vertices.count
        let uvLength = uvs.count

        for index in 0..<max(0, lineVertices.count - 1) {
            addVertexLine(parseVertexIndex(lineVertices[index], vLength))
            addVertexLine(parseVertexIndex(lineVertices[index + 1], vLength))
        }
        for index in 0..<max(0, lineUVs.count - 1) {
            addUVLine(parseUVIndex(lineUVs[index], uvLength))
            addUVLine(parseUVIndex(lineUVs[index + 1], uvLength))
        }
    }
}

/// Loads Wavefront OBJ geometry into a `Group` of meshes, lines, and points.
///
/// Each object or group becomes a `Mesh`, `LineSegments`, or `Points` with
/// `position`, optional `normal`, `uv`, and `color` attributes. Faces are
/// triangulated as fans, negative indices resolve from the end of the vertex,
/// normal, or texture coordinate lists, and material declarations add geometry
/// groups mapped to the materials from an attached `MaterialCreator`. Smoothing
/// group declarations only toggle `flatShading` on default materials, matching
/// Three.js.
///
/// ```js
/// const loader = new OBJLoader();
/// const object = await loader.loadAsync( 'models/monster.obj' );
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = OBJLoader()
/// let object = try await loader.loadAsync("models/monster.obj") as? Group
/// scene.add(object ?? Group())
/// ```
@MainActor
open class OBJLoader: Loader {
    /// The material creator used to create materials for parsed objects.
    public var materials: MaterialCreator?

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the material creator used when constructing parsed objects.
    ///
    /// ```js
    /// loader.setMaterials( materials );
    /// ```
    ///
    /// ```swift
    /// loader.setMaterials(materials)
    /// ```
    @discardableResult
    public func setMaterials(_ materials: MaterialCreator?) -> Self {
        self.materials = materials
        return self
    }

    /// Starts loading an OBJ file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.obj', ( object ) => console.log( object ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.obj") { object in
    ///     print(object.children.count)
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

    /// Loads an OBJ file asynchronously.
    ///
    /// ```js
    /// const object = await loader.loadAsync( 'model.obj' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.loadAsync("model.obj") as? Group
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
            throw LoaderError("OBJLoader: No object was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses OBJ text and returns a group containing the parsed primitives.
    ///
    /// ```js
    /// const object = loader.parse( text );
    /// ```
    ///
    /// ```swift
    /// let object = loader.parse(text)
    /// ```
    public func parse(_ text: String) -> Group {
        var source = text
        if source.contains("\r\n") {
            source = source.replacingOccurrences(of: "\r\n", with: "\n")
        }
        if source.contains("\\\n") {
            source = source.replacingOccurrences(of: "\\\n", with: "")
        }

        let state = OBJParserState()
        var color = Color()

        func splitWhitespace(_ value: String) -> [String] {
            value.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        }

        for rawLine in source.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = String(rawLine).trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            guard let firstCharacter = line.first else { continue }
            if firstCharacter == "#" { continue }

            if firstCharacter == "v" {
                let data = splitWhitespace(line)
                switch data[0] {
                case "v":
                    state.vertices.append(contentsOf: [
                        MTLLoader.parseFloat(data.count > 1 ? data[1] : nil),
                        MTLLoader.parseFloat(data.count > 2 ? data[2] : nil),
                        MTLLoader.parseFloat(data.count > 3 ? data[3] : nil),
                    ])
                    if data.count >= 7 {
                        color.setRGB(
                            MTLLoader.parseFloat(data[4]),
                            MTLLoader.parseFloat(data[5]),
                            MTLLoader.parseFloat(data[6]),
                            SRGBColorSpace,
                        )
                        state.colors.append(contentsOf: [color.r, color.g, color.b])
                    } else {
                        state.colors.append(contentsOf: [nil, nil, nil])
                    }
                case "vn":
                    state.normals.append(contentsOf: [
                        MTLLoader.parseFloat(data.count > 1 ? data[1] : nil),
                        MTLLoader.parseFloat(data.count > 2 ? data[2] : nil),
                        MTLLoader.parseFloat(data.count > 3 ? data[3] : nil),
                    ])
                case "vt":
                    state.uvs.append(contentsOf: [
                        MTLLoader.parseFloat(data.count > 1 ? data[1] : nil),
                        MTLLoader.parseFloat(data.count > 2 ? data[2] : nil),
                    ])
                default:
                    break
                }
            } else if firstCharacter == "f" {
                let lineData = String(line.dropFirst()).trimmingCharacters(in: .whitespaces)
                let vertexData = splitWhitespace(lineData)
                var faceVertices: [[String]] = []
                for vertex in vertexData where !vertex.isEmpty {
                    faceVertices.append(
                        vertex.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
                    )
                }
                guard !faceVertices.isEmpty else { continue }
                let v1 = faceVertices[0]
                if faceVertices.count >= 3 {
                    for index in 1..<(faceVertices.count - 1) {
                        let v2 = faceVertices[index]
                        let v3 = faceVertices[index + 1]
                        state.addFace(
                            OBJLoader.part(v1, 0) ?? "",
                            OBJLoader.part(v2, 0) ?? "",
                            OBJLoader.part(v3, 0) ?? "",
                            OBJLoader.part(v1, 1),
                            OBJLoader.part(v2, 1),
                            OBJLoader.part(v3, 1),
                            OBJLoader.part(v1, 2),
                            OBJLoader.part(v2, 2),
                            OBJLoader.part(v3, 2),
                        )
                    }
                }
            } else if firstCharacter == "l" {
                let lineParts = splitWhitespace(String(line.dropFirst()).trimmingCharacters(in: .whitespaces))
                var lineVertices: [String] = []
                var lineUVs: [String] = []
                if !line.contains("/") {
                    lineVertices = lineParts
                } else {
                    for part in lineParts {
                        let components = part.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
                        if let first = components.first, !first.isEmpty {
                            lineVertices.append(first)
                        }
                        if components.count > 1, !components[1].isEmpty {
                            lineUVs.append(components[1])
                        }
                    }
                }
                state.addLineGeometry(lineVertices, lineUVs)
            } else if firstCharacter == "p" {
                let lineData = String(line.dropFirst()).trimmingCharacters(in: .whitespaces)
                state.addPointGeometry(splitWhitespace(lineData))
            } else if firstCharacter == "o" || firstCharacter == "g" {
                let name = String(line.dropFirst()).trimmingCharacters(in: .whitespaces)
                state.startObject(name)
            } else if line.hasPrefix("usemtl ") {
                state.object.startMaterial(
                    String(line.dropFirst(7)).trimmingCharacters(in: .whitespaces),
                    state.materialLibraries,
                )
            } else if line.hasPrefix("mtllib ") {
                state.materialLibraries.append(
                    String(line.dropFirst(7)).trimmingCharacters(in: .whitespaces)
                )
            } else if line.hasPrefix("usemap ") {
                continue
            } else if firstCharacter == "s" {
                let parts = line.split(separator: " ").map(String.init)
                if parts.count > 1 {
                    let value = parts[1].trimmingCharacters(in: .whitespaces).lowercased()
                    state.object.smooth = value != "0" && value != "off"
                } else {
                    state.object.smooth = true
                }
                state.object.setCurrentMaterialSmooth(state.object.smooth)
            } else if line == "\0" {
                continue
            }
        }

        state.finalize()

        let container = Group()
        container.materialLibraries = state.materialLibraries

        let hasPrimitives = !(state.objects.count == 1 && state.objects[0].geometry.vertices.isEmpty)
        if hasPrimitives {
            for object in state.objects {
                let geometry = object.geometry
                if geometry.vertices.isEmpty { continue }
                let isLine = geometry.type == "Line"
                let isPoints = geometry.type == "Points"
                var hasVertexColors = false

                let bufferGeometry = BufferGeometry()
                bufferGeometry.setAttribute("position", Float32BufferAttribute(geometry.vertices, 3))
                if !geometry.normals.isEmpty {
                    bufferGeometry.setAttribute("normal", Float32BufferAttribute(geometry.normals, 3))
                }
                if !geometry.colors.isEmpty {
                    hasVertexColors = true
                    bufferGeometry.setAttribute("color", Float32BufferAttribute(geometry.colors, 3))
                }
                if geometry.hasUVIndices {
                    bufferGeometry.setAttribute("uv", Float32BufferAttribute(geometry.uvs, 2))
                }

                var createdMaterials: [Material] = []
                for sourceMaterial in object.materials {
                    let materialHash = "\(sourceMaterial.name)_\(sourceMaterial.smooth)_\(hasVertexColors)"
                    var material = state.materials[materialHash]

                    if let creator = self.materials {
                        var created = creator.create(sourceMaterial.name)
                        if isLine && !(created is LineBasicMaterial) {
                            let materialLine = LineBasicMaterial()
                            materialLine.copy(created)
                            materialLine.color = OBJLoader.color(of: created)
                            created = materialLine
                        } else if isPoints && !(created is PointsMaterial) {
                            let materialPoints = PointsMaterial(parameters: .init(size: 10, sizeAttenuation: false))
                            materialPoints.copy(created)
                            materialPoints.color = OBJLoader.color(of: created)
                            materialPoints.map = OBJLoader.map(of: created)
                            created = materialPoints
                        }
                        material = created
                    }

                    if material == nil {
                        let fallback: Material
                        if isLine {
                            let lineMaterial = LineBasicMaterial()
                            lineMaterial.name = sourceMaterial.name
                            lineMaterial.vertexColors = hasVertexColors
                            fallback = lineMaterial
                        } else if isPoints {
                            let pointsMaterial = PointsMaterial(parameters: .init(size: 1, sizeAttenuation: false))
                            pointsMaterial.name = sourceMaterial.name
                            pointsMaterial.vertexColors = hasVertexColors
                            fallback = pointsMaterial
                        } else {
                            let phongMaterial = MeshPhongMaterial()
                            phongMaterial.name = sourceMaterial.name
                            phongMaterial.flatShading = !sourceMaterial.smooth
                            phongMaterial.vertexColors = hasVertexColors
                            fallback = phongMaterial
                        }
                        state.materials[materialHash] = fallback
                        material = fallback
                    }

                    if let material {
                        createdMaterials.append(material)
                    }
                }

                let primitives: Object3D
                if createdMaterials.count > 1 {
                    for (materialIndex, sourceMaterial) in object.materials.enumerated() {
                        bufferGeometry.addGroup(
                            sourceMaterial.groupStart,
                            sourceMaterial.groupCount,
                            materialIndex,
                        )
                    }
                    if isLine {
                        primitives = LineSegments(bufferGeometry, createdMaterials)
                    } else if isPoints {
                        primitives = Points(bufferGeometry, createdMaterials)
                    } else {
                        primitives = Mesh(bufferGeometry, createdMaterials)
                    }
                } else {
                    let material = createdMaterials.first ?? MeshPhongMaterial()
                    if isLine {
                        primitives = LineSegments(bufferGeometry, material)
                    } else if isPoints {
                        primitives = Points(bufferGeometry, material)
                    } else {
                        primitives = Mesh(bufferGeometry, material)
                    }
                }
                primitives.name = object.name
                container.add(primitives)
            }
        } else if !state.vertices.isEmpty {
            let material = PointsMaterial(parameters: .init(size: 1, sizeAttenuation: false))
            let bufferGeometry = BufferGeometry()
            bufferGeometry.setAttribute("position", Float32BufferAttribute(state.vertices, 3))
            if state.colors.count > 0, state.colors[0] != nil {
                let flatColors = state.colors.map { $0 ?? 0 }
                bufferGeometry.setAttribute("color", Float32BufferAttribute(flatColors, 3))
                material.vertexColors = true
            }
            let points = Points(bufferGeometry, material)
            container.add(points)
        }

        return container
    }

    /// Parses OBJ data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let text = data as? String else { return nil }
        return parse(text)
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
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let text = payload as? String else {
                    let error = LoaderError("OBJLoader: Expected OBJ text for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                onLoad?(self.parse(text))
            },
            onProgress,
            onError,
        )
    }

    private static func part(_ parts: [String], _ index: Int) -> String? {
        guard index < parts.count, !parts[index].isEmpty else { return nil }
        return parts[index]
    }

    private static func color(of material: Material) -> Color {
        if let material = material as? MeshPhongMaterial { return material.color }
        if let material = material as? MeshStandardMaterial { return material.color }
        if let material = material as? MeshLambertMaterial { return material.color }
        if let material = material as? MeshBasicMaterial { return material.color }
        if let material = material as? MeshToonMaterial { return material.color }
        if let material = material as? MeshMatcapMaterial { return material.color }
        if let material = material as? PointsMaterial { return material.color }
        if let material = material as? LineBasicMaterial { return material.color }
        if let material = material as? SpriteMaterial { return material.color }
        return Color()
    }

    private static func map(of material: Material) -> Texture? {
        if let material = material as? MeshPhongMaterial { return material.map }
        if let material = material as? MeshStandardMaterial { return material.map }
        if let material = material as? MeshLambertMaterial { return material.map }
        if let material = material as? MeshBasicMaterial { return material.map }
        if let material = material as? MeshToonMaterial { return material.map }
        if let material = material as? MeshMatcapMaterial { return material.map }
        if let material = material as? PointsMaterial { return material.map }
        if let material = material as? LineBasicMaterial { return material.map }
        if let material = material as? SpriteMaterial { return material.map }
        return nil
    }
}

extension Group {
    /// The material library file names referenced by an OBJ file.
    ///
    /// ```js
    /// const libraries = object.materialLibraries;
    /// ```
    ///
    /// ```swift
    /// let libraries = object.materialLibraries
    /// ```
    public var materialLibraries: [String] {
        get { userData["materialLibraries"] as? [String] ?? [] }
        set { userData["materialLibraries"] = newValue }
    }
}
