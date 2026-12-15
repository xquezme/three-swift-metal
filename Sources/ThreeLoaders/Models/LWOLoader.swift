import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// The meshes and materials produced by ``LWOLoader``.
@ThreeMemberwiseInit
public struct LWOLoadResult: Sendable {
    /// The top-level meshes of the parsed model.
    public var meshes: [Object3D]
    /// The parsed materials.
    public var materials: [Material]
}

private func lwoString(_ value: Any?) -> String? { value as? String }
private func lwoInt(_ value: Any?) -> Int? {
    if let value = value as? Int { return value }
    if let value = value as? UInt32 { return Int(value) }
    if let value = value as? UInt64 { return Int(value) }
    if let value = value as? NSNumber { return value.intValue }
    return nil
}
private func lwoFloat(_ value: Any?) -> CGFloat? {
    if let value = value as? CGFloat { return value }
    if let value = value as? Double { return CGFloat(value) }
    if let value = value as? Int { return CGFloat(value) }
    if let value = value as? NSNumber { return value.doubleValue }
    return nil
}
private func lwoFloats(_ value: Any?) -> [CGFloat]? {
    if let value = value as? [CGFloat] { return value }
    if let value = value as? [Double] { return value.map { CGFloat($0) } }
    if let value = value as? [Any] { return value.map { lwoFloat($0) ?? 0 } }
    return nil
}
private func lwoInts(_ value: Any?) -> [Int]? {
    if let value = value as? [Int] { return value }
    if let value = value as? [Any] { return value.map { lwoInt($0) ?? 0 } }
    return nil
}
private func lwoForm(_ value: Any?) -> [String: Any]? { value as? [String: Any] }

/// Loads LightWave Object files in LWO2 and LWO3 formats.
///
/// ```js
/// const loader = new LWOLoader();
/// const { meshes, materials } = await loader.loadAsync( 'model.lwo' );
/// ```
///
/// ```swift
/// let loader = LWOLoader()
/// let result = try await loader.loadAsync("model.lwo") as? LWOLoadResult
/// ```
@MainActor
open class LWOLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading an LWO file from the given URL.
    public func load(
        _ url: String,
        _ onLoad: ((LWOLoadResult) -> Void)? = nil,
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

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: LWOLoadResult?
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
            throw LoaderError("LWOLoader: No object was loaded for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((LWOLoadResult) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let loadPath = path.isEmpty ? extractParentURL(url, "Objects") : path
        let modelName = url.components(separatedBy: loadPath).last?.split(separator: ".").first.map(String.init) ?? url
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
                let data: Data
                if let payloadData = payload as? Data {
                    data = payloadData
                } else if let payloadBytes = payload as? [UInt8] {
                    data = Data(payloadBytes)
                } else {
                    onError?(LoaderError("LWOLoader: Expected binary data for \"\(url)\"."))
                    self.manager.itemError(url)
                    return
                }
                onLoad?(self.parse(data, path: loadPath, modelName: modelName))
            },
            onProgress,
            onError,
        )
    }

    /// Parses raw LWO bytes into meshes and materials.
    public func parse(_ iffBuffer: Data, path: String, modelName: String) -> LWOLoadResult {
        let tree = IFFParser().parse(iffBuffer)
        let textureLoader = TextureLoader(manager)
        textureLoader.setPath(resourcePath.isEmpty ? path : resourcePath)
        textureLoader.setCrossOrigin(crossOrigin)
        textureLoader.setPriority(priority)
        textureLoader.setCache(cache)
        return LWOTreeParser(tree: tree, textureLoader: textureLoader).parse(modelName: modelName)
    }

    /// Parses raw LWO bytes with an empty path and model name.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return parse(data, path: "", modelName: "lwo")
    }
}

private func extractParentURL(_ url: String, _ dir: String) -> String {
    guard let range = url.range(of: dir) else { return "./" }
    return String(url[..<range.lowerBound])
}

@MainActor
private final class LWOTreeParser {
    let tree: [String: Any]
    let textureLoader: TextureLoader

    init(tree: [String: Any], textureLoader: TextureLoader) {
        self.tree = tree
        self.textureLoader = textureLoader
    }

    func parse(modelName: String) -> LWOLoadResult {
        let materialParser = MaterialParser(tree: tree, textureLoader: textureLoader)
        let materials = materialParser.parse()
        let meshes = parseLayers(modelName: modelName, materialParser: materialParser)
        return LWOLoadResult(meshes: meshes, materials: materials)
    }

    private func parseLayers(modelName: String, materialParser: MaterialParser) -> [Object3D] {
        var meshes: [Int: Object3D] = [:]
        var finalMeshes: [Object3D] = []
        let geometryParser = GeometryParser(tree: tree)
        let layers = tree["layers"] as? [[String: Any]] ?? []
        for layer in layers {
            guard let rawGeometry = layer["geometry"] as? [String: Any] else { continue }
            let geometry = geometryParser.parse(rawGeometry, layer: layer)
            let mesh = parseMesh(
                geometry: geometry,
                layer: layer,
                modelName: modelName,
                materialParser: materialParser,
            )
            let number = lwoInt(layer["number"]) ?? 0
            meshes[number] = mesh
            let parent = lwoInt(layer["parent"]) ?? -1
            if parent == -1 {
                finalMeshes.append(mesh)
            } else if let parentMesh = meshes[parent] {
                parentMesh.add(mesh)
            }
        }
        return finalMeshes
    }

    private func parseMesh(
        geometry: BufferGeometry,
        layer: [String: Any],
        modelName: String,
        materialParser: MaterialParser,
    ) -> Object3D {
        let names = geometry.userData["matNames"] as? [String] ?? []
        let layerGeometry = layer["geometry"] as? [String: Any] ?? [:]
        let type = lwoString(layerGeometry["type"]) ?? "FACE"
        let resolved = materialParser.getMaterials(names, type: type)
        let object: Object3D
        if type == "points" {
            let points = Points(geometry, resolved.single ?? PointsMaterial())
            if let array = resolved.array { points.materialArray = array }
            object = points
        } else if type == "lines" {
            let lines = LineSegments(geometry, resolved.single ?? LineBasicMaterial())
            if let array = resolved.array { lines.materialArray = array }
            object = lines
        } else {
            let mesh = Mesh(geometry, resolved.single ?? MeshPhongMaterial())
            if let array = resolved.array { mesh.materialArray = array }
            object = mesh
        }
        if let name = lwoString(layer["name"]), !name.isEmpty {
            object.name = name
        } else {
            object.name = "\(modelName)_layer_\(lwoInt(layer["number"]) ?? 0)"
        }
        if let pivot = lwoFloats(layer["pivot"]), pivot.count == 3, pivot[0] != 0 || pivot[1] != 0 || pivot[2] != 0 {
            object.pivot = Vector3(pivot[0], pivot[1], pivot[2])
        }
        return object
    }
}

@MainActor
private final class MaterialParser {
    let tree: [String: Any]
    let textureLoader: TextureLoader
    var textureCache: [String: Texture] = [:]

    struct ResolvedMaterials {
        var single: Material?
        var array: [Material]?
    }

    init(tree: [String: Any], textureLoader: TextureLoader) {
        self.tree = tree
        self.textureLoader = textureLoader
    }

    func parse() -> [Material] {
        var materials: [Material] = []
        guard let materialMap = tree["materials"] as? [String: Any] else { return materials }
        let format = lwoString(tree["format"]) ?? "LWO2"
        for (name, value) in materialMap {
            guard let materialData = value as? [String: Any] else { continue }
            if format == "LWO3" {
                let material = parseMaterial(materialData, name: name, textures: tree["textures"])
                materials.append(material)
                parseMaterialCache[material.name] = material
            } else if format == "LWO2" {
                let material = parseMaterialLwo2(materialData, name: name)
                materials.append(material)
                parseMaterialCache[material.name] = material
            }
        }
        return materials
    }

    private func parseMaterial(_ materialData: [String: Any], name: String, textures: Any?) -> Material {
        var params: [String: Any] = [
            "name": name,
            "side": getSide(materialData["attributes"] as? [String: Any] ?? [:]),
            "flatShading": getSmooth(materialData["attributes"] as? [String: Any] ?? [:]),
        ]
        let connections = parseConnections(
            materialData["connections"] as? [String: Any] ?? [:],
            nodes: materialData["nodes"] as? [String: Any] ?? [:],
        )
        var maps = parseTextureNodes(connections["maps"] as? [String: Any] ?? [:])
        parseAttributeImageMaps(connections["attributes"] as? [String: Any] ?? [:], textures: textures, maps: &maps)
        var attributes = parseAttributes(connections["attributes"] as? [String: Any] ?? [:], maps: maps)
        parseEnvMap(connections, maps: &maps, attributes: &attributes)
        for (key, value) in maps { params[key] = value }
        for (key, value) in attributes { params[key] = value }
        let kind = getMaterialType(connections["attributes"] as? [String: Any] ?? [:])
        if kind != .phong { params.removeValue(forKey: "refractionRatio") }
        return makeMaterial(kind, params)
    }

    private func parseMaterialLwo2(_ materialData: [String: Any], name: String) -> Material {
        var params: [String: Any] = [
            "name": name,
            "side": getSide(materialData["attributes"] as? [String: Any] ?? [:]),
            "flatShading": getSmooth(materialData["attributes"] as? [String: Any] ?? [:]),
        ]
        let attributes = parseAttributes(materialData["attributes"] as? [String: Any] ?? [:], maps: [:])
        for (key, value) in attributes { params[key] = value }
        return makeMaterial(.phong, params)
    }

    private enum MaterialKind { case phong, standard, physical }

    private func getSide(_ attributes: [String: Any]) -> Side {
        let side = lwoInt(attributes["side"]) ?? 0
        switch side {
        case 1: return BackSide
        case 2: return FrontSide
        case 3: return DoubleSide
        default: return BackSide
        }
    }

    private func getSmooth(_ attributes: [String: Any]) -> Bool {
        if let smooth = attributes["smooth"] as? Bool {
            return !smooth
        }
        return true
    }

    private func parseConnections(_ connections: [String: Any], nodes: [String: Any]) -> [String: Any] {
        var materialConnections: [String: Any] = ["maps": [String: Any]()]
        let inputName = connections["inputName"] as? [String] ?? []
        let inputNodeName = connections["inputNodeName"] as? [String] ?? []
        let nodeName = connections["nodeName"] as? [String] ?? []
        for (index, name) in inputName.enumerated() where name == "Material" {
            guard index < inputNodeName.count,
                let matNode = getNodeByRefName(inputNodeName[index], nodes: nodes)
            else { continue }
            materialConnections["attributes"] = matNode["attributes"] ?? [:]
            materialConnections["envMap"] = matNode["fileName"]
            materialConnections["name"] = inputNodeName[index]
        }
        var maps: [String: Any] = [:]
        if let materialName = materialConnections["name"] as? String {
            for (index, name) in nodeName.enumerated() where name == materialName {
                guard index < inputName.count, index < inputNodeName.count,
                    let node = getNodeByRefName(inputNodeName[index], nodes: nodes)
                else { continue }
                maps[inputName[index]] = node
            }
        }
        materialConnections["maps"] = maps
        return materialConnections
    }

    private func getNodeByRefName(_ refName: String, nodes: [String: Any]) -> [String: Any]? {
        for value in nodes.values {
            if let node = value as? [String: Any], (node["refName"] as? String) == refName {
                return node
            }
        }
        return nil
    }

    private func parseTextureNodes(_ textureNodes: [String: Any]) -> [String: Any] {
        var maps: [String: Any] = [:]
        for (name, value) in textureNodes {
            guard let node = value as? [String: Any] else { continue }
            guard let path = lwoString(node["fileName"]), !path.isEmpty else { continue }
            let texture = loadTexture(path)
            if let mode = lwoInt(node["widthWrappingMode"]) { texture.wrapS = getWrappingType(mode) }
            if let mode = lwoInt(node["heightWrappingMode"]) { texture.wrapT = getWrappingType(mode) }
            switch name {
            case "Color":
                maps["map"] = texture
                texture.colorSpace = SRGBColorSpace
            case "Roughness":
                maps["roughnessMap"] = texture
                maps["roughness"] = CGFloat(1)
            case "Specular":
                maps["specularMap"] = texture
                texture.colorSpace = SRGBColorSpace
                maps["specular"] = 0xffffff
            case "Luminous":
                maps["emissiveMap"] = texture
                texture.colorSpace = SRGBColorSpace
                maps["emissive"] = 0x808080
            case "Luminous Color":
                maps["emissive"] = 0x808080
            case "Metallic":
                maps["metalnessMap"] = texture
                maps["metalness"] = CGFloat(1)
            case "Transparency", "Alpha":
                maps["alphaMap"] = texture
                maps["transparent"] = true
            case "Normal":
                maps["normalMap"] = texture
                if let amplitude = lwoFloat(node["amplitude"]) {
                    maps["normalScale"] = Vector2(amplitude, amplitude)
                }
            case "Bump":
                maps["bumpMap"] = texture
            default:
                break
            }
        }
        if maps["roughnessMap"] != nil && maps["specularMap"] != nil {
            maps.removeValue(forKey: "specularMap")
        }
        return maps
    }

    private func parseAttributeImageMaps(_ attributes: [String: Any], textures: Any?, maps: inout [String: Any]) {
        for (name, value) in attributes {
            guard let attribute = value as? [String: Any],
                let mapList = attribute["maps"] as? [[String: Any]],
                let mapData = mapList.first
            else { continue }
            let index = lwoInt(mapData["imageIndex"]) ?? 0
            let path = getTexturePathByIndex(index)
            if path.isEmpty { return }
            let texture = loadTexture(path)
            if let wrap = mapData["wrap"] as? [String: Any] {
                if let w = lwoInt(wrap["w"]) { texture.wrapS = getWrappingType(w) }
                if let h = lwoInt(wrap["h"]) { texture.wrapT = getWrappingType(h) }
            }
            switch name {
            case "Color":
                maps["map"] = texture
                texture.colorSpace = SRGBColorSpace
            case "Diffuse":
                maps["aoMap"] = texture
            case "Roughness":
                maps["roughnessMap"] = texture
                maps["roughness"] = CGFloat(1)
            case "Specular":
                maps["specularMap"] = texture
                texture.colorSpace = SRGBColorSpace
                maps["specular"] = 0xffffff
            case "Luminosity":
                maps["emissiveMap"] = texture
                texture.colorSpace = SRGBColorSpace
                maps["emissive"] = 0x808080
            case "Metallic":
                maps["metalnessMap"] = texture
                maps["metalness"] = CGFloat(1)
            case "Transparency", "Alpha":
                maps["alphaMap"] = texture
                maps["transparent"] = true
            case "Normal":
                maps["normalMap"] = texture
            case "Bump":
                maps["bumpMap"] = texture
            default:
                break
            }
        }
    }

    private func parseAttributes(_ attributes: [String: Any], maps: [String: Any]) -> [String: Any] {
        var params: [String: Any] = [:]
        if let colorDict = attributes["Color"] as? [String: Any], maps["map"] == nil,
            let values = lwoFloats(colorDict["value"]), values.count >= 3
        {
            var color = Color()
            color.fromArray(values)
            params["color"] = color
        } else {
            params["color"] = Color()
        }
        if let transparency = attributes["Transparency"] as? [String: Any],
            let value = lwoFloat(transparency["value"]), value != 0
        {
            params["opacity"] = 1 - value
            params["transparent"] = true
        }
        if let bump = attributes["Bump Height"] as? [String: Any], let value = lwoFloat(bump["value"]) {
            params["bumpScale"] = value * 0.1
        }
        parsePhysicalAttributes(&params, attributes)
        parseStandardAttributes(&params, attributes, maps: maps)
        parsePhongAttributes(&params, attributes, maps: maps)
        return params
    }

    private func parsePhysicalAttributes(_ params: inout [String: Any], _ attributes: [String: Any]) {
        if let clearcoat = attributes["Clearcoat"] as? [String: Any],
            let value = lwoFloat(clearcoat["value"]), value > 0
        {
            params["clearcoat"] = value
            if let gloss = attributes["Clearcoat Gloss"] as? [String: Any], let glossValue = lwoFloat(gloss["value"]) {
                params["clearcoatRoughness"] = 0.5 * (1 - glossValue)
            }
        }
    }

    private func parseStandardAttributes(
        _ params: inout [String: Any],
        _ attributes: [String: Any],
        maps: [String: Any],
    ) {
        if let luminous = attributes["Luminous"] as? [String: Any], let value = lwoFloat(luminous["value"]) {
            params["emissiveIntensity"] = value
            if let colorDict = attributes["Luminous Color"] as? [String: Any],
                let values = lwoFloats(colorDict["value"]), maps["emissive"] == nil
            {
                var color = Color()
                color.fromArray(values)
                params["emissive"] = color
            } else {
                params["emissive"] = Color(0x808080)
            }
        }
        if maps["roughnessMap"] == nil,
            let roughness = attributes["Roughness"] as? [String: Any],
            let value = lwoFloat(roughness["value"])
        {
            params["roughness"] = value
        }
        if maps["metalnessMap"] == nil,
            let metallic = attributes["Metallic"] as? [String: Any],
            let value = lwoFloat(metallic["value"])
        {
            params["metalness"] = value
        }
    }

    private func parsePhongAttributes(_ params: inout [String: Any], _ attributes: [String: Any], maps: [String: Any]) {
        if let index = attributes["Refraction Index"] as? [String: Any], let value = lwoFloat(index["value"]) {
            params["refractionRatio"] = 0.98 / value
        }
        if let diffuse = attributes["Diffuse"] as? [String: Any], let value = lwoFloat(diffuse["value"]) {
            if var color = params["color"] as? Color {
                color.multiplyScalar(value)
                params["color"] = color
            }
        }
        if let reflection = attributes["Reflection"] as? [String: Any], let value = lwoFloat(reflection["value"]) {
            params["reflectivity"] = value
            params["combine"] = AddOperation
        }
        if let luminosity = attributes["Luminosity"] as? [String: Any], let value = lwoFloat(luminosity["value"]) {
            params["emissiveIntensity"] = value
            if maps["emissiveMap"] == nil && maps["map"] == nil, let color = params["color"] as? Color {
                params["emissive"] = color
            } else {
                params["emissive"] = Color(0x808080)
            }
        }
        if maps["roughnessMap"] == nil,
            let specular = attributes["Specular"] as? [String: Any],
            let value = lwoFloat(specular["value"]),
            maps["specularMap"] == nil
        {
            var specColor = Color()
            specColor.setScalar(value)
            if let highlight = attributes["Color Highlight"] as? [String: Any],
                let highlightValue = lwoFloat(highlight["value"])
            {
                let base = params["color"] as? Color ?? Color()
                var scaled = base
                scaled.multiplyScalar(value)
                specColor.lerp(scaled, highlightValue)
            }
            params["specular"] = specColor
        }
        if (params["specular"] as? Color) != nil,
            let gloss = attributes["Glossiness"] as? [String: Any],
            let value = lwoFloat(gloss["value"])
        {
            params["shininess"] = 7 + CGFloat(pow(2.0, Double(value * 12 + 2)))
        }
    }

    private func parseEnvMap(_ connections: [String: Any], maps: inout [String: Any], attributes: inout [String: Any]) {
        guard let envMapPath = lwoString(connections["envMap"]), !envMapPath.isEmpty else { return }
        let envMap = loadTexture(envMapPath)
        if (attributes["transparent"] as? Bool) == true,
            let opacity = lwoFloat(attributes["opacity"]), opacity < 0.999
        {
            envMap.mapping = EquirectangularRefractionMapping
            if attributes["reflectivity"] != nil {
                attributes.removeValue(forKey: "reflectivity")
                attributes.removeValue(forKey: "combine")
            }
            if attributes["metalness"] != nil {
                attributes["metalness"] = CGFloat(1)
            }
            attributes["opacity"] = CGFloat(1)
        } else {
            envMap.mapping = EquirectangularReflectionMapping
        }
        maps["envMap"] = envMap
    }

    private func getTexturePathByIndex(_ index: Int) -> String {
        guard let textures = tree["textures"] as? [[String: Any]] else { return "" }
        for texture in textures where lwoInt(texture["index"]) == index {
            return lwoString(texture["fileName"]) ?? ""
        }
        return ""
    }

    private func loadTexture(_ path: String) -> Texture {
        if let cached = textureCache[path] { return cached }
        let texture = textureLoader.load(path)
        textureCache[path] = texture
        return texture
    }

    private func getWrappingType(_ num: Int) -> TextureWrapping {
        switch num {
        case 0: return ClampToEdgeWrapping
        case 1: return RepeatWrapping
        case 2: return MirroredRepeatWrapping
        case 3: return ClampToEdgeWrapping
        default: return ClampToEdgeWrapping
        }
    }

    private func getMaterialType(_ nodeData: [String: Any]) -> MaterialKind {
        if let clearcoat = nodeData["Clearcoat"] as? [String: Any], let value = lwoFloat(clearcoat["value"]), value > 0
        {
            return .physical
        }
        if nodeData["Roughness"] != nil { return .standard }
        return .phong
    }

    private func materialColor(_ material: Material) -> Color {
        switch material {
        case let m as MeshPhongMaterial: return m.color
        case let m as MeshStandardMaterial: return m.color
        case let m as LineBasicMaterial: return m.color
        case let m as PointsMaterial: return m.color
        default: return Color()
        }
    }

    private func materialMap(_ material: Material) -> Texture? {
        switch material {
        case let m as MeshPhongMaterial: return m.map
        case let m as MeshStandardMaterial: return m.map
        case let m as LineBasicMaterial: return m.map
        case let m as PointsMaterial: return m.map
        default: return nil
        }
    }

    private func resolveColor(_ value: Any?, in params: [String: Any]) -> Color? {
        if let color = value as? Color { return color }
        if let integer = value as? Int { return Color(integer) }
        if let array = value as? [CGFloat], array.count >= 3 {
            var color = Color()
            color.fromArray(array)
            return color
        }
        if let integer = value as? UInt32 { return Color(Int(integer)) }
        _ = params
        return nil
    }

    private func makeMaterial(_ kind: MaterialKind, _ params: [String: Any]) -> Material {
        let side = params["side"] as? Side ?? BackSide
        let flatShading = params["flatShading"] as? Bool ?? false
        let name = params["name"] as? String ?? ""
        let color = params["color"] as? Color ?? Color()
        let maps: (String) -> Texture? = { params[$0] as? Texture }
        switch kind {
        case .phong:
            let material = MeshPhongMaterial()
            material.name = name
            material.side = side
            material.flatShading = flatShading
            material.color = color
            if let value = params["opacity"] as? CGFloat { material.opacity = value }
            if let value = params["transparent"] as? Bool { material.transparent = value }
            if let value = params["emissive"] as? Color { material.emissive = value }
            if let value = params["emissiveIntensity"] as? CGFloat { material.emissiveIntensity = value }
            if let value = params["bumpScale"] as? CGFloat { material.bumpScale = value }
            if let value = params["normalScale"] as? Vector2 { material.normalScale = value }
            if let value = params["refractionRatio"] as? CGFloat { material.refractionRatio = value }
            if let value = params["reflectivity"] as? CGFloat { material.reflectivity = value }
            if let value = params["combine"] as? CombineOperation { material.combine = value }
            if let value = params["specular"] as? Color { material.specular = value }
            if let value = params["shininess"] as? CGFloat { material.shininess = value }
            material.map = maps("map")
            material.aoMap = maps("aoMap")
            material.emissiveMap = maps("emissiveMap")
            material.bumpMap = maps("bumpMap")
            material.normalMap = maps("normalMap")
            material.specularMap = maps("specularMap")
            material.alphaMap = maps("alphaMap")
            material.envMap = maps("envMap")
            return material
        case .standard:
            let material = MeshStandardMaterial()
            material.name = name
            material.side = side
            material.flatShading = flatShading
            material.color = color
            if let value = params["opacity"] as? CGFloat { material.opacity = value }
            if let value = params["transparent"] as? Bool { material.transparent = value }
            if let value = params["emissive"] as? Color { material.emissive = value }
            if let value = params["emissiveIntensity"] as? CGFloat { material.emissiveIntensity = value }
            if let value = params["bumpScale"] as? CGFloat { material.bumpScale = value }
            if let value = params["normalScale"] as? Vector2 { material.normalScale = value }
            if let value = params["roughness"] as? CGFloat { material.roughness = value }
            if let value = params["metalness"] as? CGFloat { material.metalness = value }
            material.map = maps("map")
            material.aoMap = maps("aoMap")
            material.emissiveMap = maps("emissiveMap")
            material.bumpMap = maps("bumpMap")
            material.normalMap = maps("normalMap")
            material.roughnessMap = maps("roughnessMap")
            material.metalnessMap = maps("metalnessMap")
            material.alphaMap = maps("alphaMap")
            material.envMap = maps("envMap")
            return material
        case .physical:
            let material = MeshPhysicalMaterial()
            material.name = name
            material.side = side
            material.flatShading = flatShading
            material.color = color
            if let value = params["opacity"] as? CGFloat { material.opacity = value }
            if let value = params["transparent"] as? Bool { material.transparent = value }
            if let value = params["emissive"] as? Color { material.emissive = value }
            if let value = params["emissiveIntensity"] as? CGFloat { material.emissiveIntensity = value }
            if let value = params["bumpScale"] as? CGFloat { material.bumpScale = value }
            if let value = params["normalScale"] as? Vector2 { material.normalScale = value }
            if let value = params["roughness"] as? CGFloat { material.roughness = value }
            if let value = params["metalness"] as? CGFloat { material.metalness = value }
            if let value = params["clearcoat"] as? CGFloat { material.clearcoat = value }
            if let value = params["clearcoatRoughness"] as? CGFloat { material.clearcoatRoughness = value }
            material.map = maps("map")
            material.aoMap = maps("aoMap")
            material.emissiveMap = maps("emissiveMap")
            material.bumpMap = maps("bumpMap")
            material.normalMap = maps("normalMap")
            material.roughnessMap = maps("roughnessMap")
            material.metalnessMap = maps("metalnessMap")
            material.alphaMap = maps("alphaMap")
            material.envMap = maps("envMap")
            return material
        }
    }

    func getMaterials(_ names: [String], type: String) -> ResolvedMaterials {
        var materials: [Material] = []
        for name in names {
            if let material = getMaterialByName(name) { materials.append(material) }
        }
        if type == "points" || type == "lines" {
            for (index, material) in materials.enumerated() {
                let color = materialColor(material)
                if type == "points" {
                    let points = PointsMaterial()
                    points.color = color
                    points.size = 0.1
                    points.map = materialMap(material)
                    materials[index] = points
                } else {
                    let line = LineBasicMaterial()
                    line.color = color
                    materials[index] = line
                }
            }
        }
        if materials.count == 1 {
            return ResolvedMaterials(single: materials[0], array: nil)
        }
        return ResolvedMaterials(single: materials.first, array: materials.isEmpty ? nil : materials)
    }

    private func getMaterialByName(_ name: String) -> Material? {
        parseMaterialCache[name]
    }

    private var parseMaterialCache: [String: Material] = [:]

    private func registerMaterials(_ materials: [Material]) {
        for material in materials { parseMaterialCache[material.name] = material }
    }
}

@MainActor
private final class GeometryParser {
    let tree: [String: Any]

    init(tree: [String: Any]) {
        self.tree = tree
    }

    func parse(_ geoData: [String: Any], layer: [String: Any]) -> BufferGeometry {
        let geometry = BufferGeometry()
        let points = lwoFloats(geoData["points"]) ?? []
        geometry.setAttribute("position", Float32BufferAttribute(points, 3))
        let indices = splitIndices(
            lwoInts(geoData["vertexIndices"]) ?? [],
            lwoInts(geoData["polygonDimensions"]) ?? [],
        )
        geometry.setIndex(indices)
        parseGroups(geometry, geoData)
        geometry.computeVertexNormals()
        parseUVs(geometry, layer)
        parseMorphTargets(geometry, layer)
        return geometry
    }

    func splitIndices(_ indices: [Int], _ polygonDimensions: [Int]) -> [Int] {
        var remapped: [Int] = []
        var i = 0
        for dim in polygonDimensions {
            if dim < 4 {
                for k in 0..<dim where i + k < indices.count {
                    remapped.append(indices[i + k])
                }
            } else if dim == 4 {
                if i + 3 < indices.count {
                    remapped.append(contentsOf: [
                        indices[i], indices[i + 1], indices[i + 2], indices[i], indices[i + 2], indices[i + 3],
                    ])
                }
            } else if dim > 4 {
                for k in 1..<(dim - 1) where i + k + 1 < indices.count {
                    remapped.append(contentsOf: [indices[i], indices[i + k], indices[i + k + 1]])
                }
            }
            i += dim
        }
        return remapped
    }

    func parseGroups(_ geometry: BufferGeometry, _ geoData: [String: Any]) {
        let tags = tree["tags"] as? [String] ?? []
        var matNames: [String] = []
        var elemSize = 3
        let type = lwoString(geoData["type"]) ?? "FACE"
        if type == "lines" { elemSize = 2 }
        if type == "points" { elemSize = 1 }
        let dims = lwoInts(geoData["polygonDimensions"]) ?? []
        let materialIndices = lwoInts(geoData["materialIndices"]) ?? []
        let remappedIndices = splitMaterialIndices(dims, materialIndices)
        var indexNum = 0
        var indexPairs: [String: Int] = [:]
        var prevMaterialIndex: Int?
        var materialIndex = 0
        var prevStart = 0
        var currentCount = 0
        var i = 0
        while i < remappedIndices.count {
            materialIndex = remappedIndices[i + 1]
            if i == 0 {
                if materialIndex < tags.count { matNames = [tags[materialIndex]] } else { matNames = [""] }
            }
            if prevMaterialIndex == nil { prevMaterialIndex = materialIndex }
            if materialIndex != prevMaterialIndex {
                let prev = prevMaterialIndex ?? materialIndex
                let prevTag = prev < tags.count ? tags[prev] : ""
                let currentIndex: Int
                if let existing = indexPairs[prevTag] {
                    currentIndex = existing
                } else {
                    currentIndex = indexNum
                    indexPairs[prevTag] = indexNum
                    if indexNum < matNames.count { matNames[indexNum] = prevTag } else { matNames.append(prevTag) }
                    indexNum += 1
                }
                geometry.addGroup(prevStart, currentCount, currentIndex)
                prevStart += currentCount
                prevMaterialIndex = materialIndex
                currentCount = 0
            }
            currentCount += elemSize
            i += 2
        }
        if !geometry.groups.isEmpty {
            let tag = materialIndex < tags.count ? tags[materialIndex] : ""
            let currentIndex: Int
            if let existing = indexPairs[tag] {
                currentIndex = existing
            } else {
                currentIndex = indexNum
                indexPairs[tag] = indexNum
                if indexNum < matNames.count { matNames[indexNum] = tag } else { matNames.append(tag) }
            }
            geometry.addGroup(prevStart, currentCount, currentIndex)
        }
        geometry.userData["matNames"] = matNames
    }

    func splitMaterialIndices(_ polygonDimensions: [Int], _ indices: [Int]) -> [Int] {
        var remapped: [Int] = []
        for (i, dim) in polygonDimensions.enumerated() {
            let a = i * 2 < indices.count ? indices[i * 2] : 0
            let b = i * 2 + 1 < indices.count ? indices[i * 2 + 1] : 0
            if dim <= 3 {
                remapped.append(contentsOf: [a, b])
            } else if dim == 4 {
                remapped.append(contentsOf: [a, b, a, b])
            } else {
                for _ in 0..<(dim - 2) { remapped.append(contentsOf: [a, b]) }
            }
        }
        return remapped
    }

    func parseUVs(_ geometry: BufferGeometry, _ layer: [String: Any]) {
        let positionCount = geometry.attributes["position"]?.count ?? 0
        var remappedUVs = [CGFloat](repeating: 0, count: positionCount * 2)
        if let uvsDict = layer["uvs"] as? [String: Any] {
            for (_, value) in uvsDict {
                guard let map = value as? [String: Any],
                    let uvIndices = lwoInts(map["uvIndices"]),
                    let uvs = lwoFloats(map["uvs"])
                else { continue }
                for (j, index) in uvIndices.enumerated()
                where index * 2 + 1 < remappedUVs.count && j * 2 + 1 < uvs.count {
                    remappedUVs[index * 2] = uvs[j * 2]
                    remappedUVs[index * 2 + 1] = uvs[j * 2 + 1]
                }
            }
        }
        geometry.setAttribute("uv", Float32BufferAttribute(remappedUVs, 2))
    }

    func parseMorphTargets(_ geometry: BufferGeometry, _ layer: [String: Any]) {
        guard let morphDict = layer["morphTargets"] as? [String: Any] else { return }
        var morphs: [any GeometryAttribute] = []
        var num = 0
        let basePosition = geometry.attributes["position"]
        for (name, value) in morphDict {
            guard let morph = value as? [String: Any],
                let morphPoints = lwoFloats(morph["points"]),
                let morphIndices = lwoInts(morph["indices"]),
                let type = lwoString(morph["type"])
            else { continue }
            var remappedPoints: [CGFloat]
            if let typed = (basePosition as? BufferAttribute)?.array {
                remappedPoints = typed.toArray()
            } else {
                remappedPoints = []
            }
            for (j, index) in morphIndices.enumerated()
            where index * 3 + 2 < remappedPoints.count && j * 3 + 2 < morphPoints.count {
                if type == "relative" {
                    remappedPoints[index * 3] += morphPoints[j * 3]
                    remappedPoints[index * 3 + 1] += morphPoints[j * 3 + 1]
                    remappedPoints[index * 3 + 2] += morphPoints[j * 3 + 2]
                } else {
                    remappedPoints[index * 3] = morphPoints[j * 3]
                    remappedPoints[index * 3 + 1] = morphPoints[j * 3 + 1]
                    remappedPoints[index * 3 + 2] = morphPoints[j * 3 + 2]
                }
            }
            let attribute = Float32BufferAttribute(remappedPoints, 3)
            attribute.name = name
            morphs.insert(attribute, at: min(num, morphs.count))
            num += 1
        }
        if !morphs.isEmpty {
            geometry.morphAttributes["position"] = morphs
        }
        geometry.morphTargetsRelative = false
    }
}
