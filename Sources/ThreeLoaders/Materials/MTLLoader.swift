import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// Loads materials from the Material Template Library (`.mtl`) format.
///
/// `MTLLoader.parse(_:_:)` produces a `MaterialCreator` that maps MTL material
/// descriptions to `MeshPhongMaterial` instances, including diffuse, specular,
/// and emissive colors, opacity, shininess, and texture maps with their
/// `-bm`, `-mm`, `-s`, and `-o` parameters. Texture paths resolve against
/// `resourcePath` when set, otherwise against the path passed to `parse`.
///
/// ```js
/// const loader = new MTLLoader();
/// const materials = await loader.loadAsync( 'models/obj/male02/male02.mtl' );
///
/// const objLoader = new OBJLoader();
/// objLoader.setMaterials( materials );
/// ```
///
/// ```swift
/// let loader = MTLLoader()
/// let materials = try await loader.loadAsync("models/obj/male02/male02.mtl") as? MaterialCreator
///
/// let objLoader = OBJLoader()
/// objLoader.setMaterials(materials)
/// ```
@MainActor
open class MTLLoader: Loader {
    /// Options controlling how parsed material properties are interpreted.
    @ThreeMemberwiseInit
    public struct MaterialOptions: Sendable {
        /// The side applied to created materials. Defaults to `FrontSide`.
        @ThreeInit(default: FrontSide)
        public var side: Side

        /// The wrapping mode applied to created textures. Defaults to `RepeatWrapping`.
        @ThreeInit(default: RepeatWrapping)
        public var wrap: TextureWrapping

        /// Whether `Ka`, `Kd`, and `Ks` values in the `0...255` range are scaled to `0...1`.
        @ThreeInit(default: false)
        public var normalizeRGB: Bool

        /// Whether all-zero `Ka`, `Kd`, and `Ks` values are discarded.
        @ThreeInit(default: false)
        public var ignoreZeroRGBs: Bool

        /// Whether `Tr` values are inverted before computing opacity.
        @ThreeInit(default: false)
        public var invertTrProperty: Bool
    }

    /// The options used when creating materials from parsed MTL data.
    public var materialOptions: MaterialOptions = MaterialOptions()

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the material options used when creating materials.
    ///
    /// ```js
    /// loader.setMaterialOptions( { side: THREE.DoubleSide, normalizeRGB: true } );
    /// ```
    ///
    /// ```swift
    /// loader.setMaterialOptions(.init(side: DoubleSide, normalizeRGB: true))
    /// ```
    @discardableResult
    public func setMaterialOptions(_ value: MaterialOptions) -> Self {
        materialOptions = value
        return self
    }

    /// Starts loading an MTL file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.mtl', ( materials ) => console.log( materials ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.mtl") { materials in
    ///     print(materials.materialsInfo.keys)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((MaterialCreator) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { materials in callback(materials) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads an MTL file asynchronously.
    ///
    /// ```js
    /// const materials = await loader.loadAsync( 'model.mtl' );
    /// ```
    ///
    /// ```swift
    /// let materials = try await loader.loadAsync("model.mtl") as? MaterialCreator
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: MaterialCreator?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { materials in
                    result = materials
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("MTLLoader: No materials were loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses MTL text and returns a material creator.
    ///
    /// ```js
    /// const materials = loader.parse( mtlText, 'models/' );
    /// ```
    ///
    /// ```swift
    /// let materials = loader.parse(mtlText, "models/")
    /// ```
    public func parse(_ text: String, _ path: String = "") -> MaterialCreator {
        var info: [String: Any] = [:]
        var materialsInfo: [String: [String: Any]] = [:]
        var materialOrder: [String] = []
        var currentName: String?

        for rawLine in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = String(rawLine).trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") {
                continue
            }
            let separator = line.firstIndex(of: " ")
            let rawKey = separator.map { String(line[..<$0]) } ?? line
            let key = rawKey.lowercased()
            let value: String
            if let separator {
                value = String(line[line.index(after: separator)...]).trimmingCharacters(in: .whitespaces)
            } else {
                value = ""
            }

            if key == "newmtl" {
                info = ["name": value]
                currentName = value
                materialsInfo[value] = info
                if !materialOrder.contains(value) {
                    materialOrder.append(value)
                }
            } else {
                if key == "ka" || key == "kd" || key == "ks" || key == "ke" {
                    let components = value.split(whereSeparator: { $0.isWhitespace }).prefix(3).map(String.init)
                    var color: [CGFloat] = []
                    for index in 0..<3 {
                        color.append(MTLLoader.parseFloat(components.count > index ? components[index] : nil))
                    }
                    info[key] = color
                } else {
                    info[key] = value
                }
                if let currentName {
                    materialsInfo[currentName] = info
                }
            }
        }

        let baseUrl = resourcePath.isEmpty ? path : resourcePath
        let materialCreator = MaterialCreator(baseUrl: baseUrl, options: materialOptions)
        materialCreator.setCrossOrigin(crossOrigin)
        materialCreator.setManager(manager)
        materialCreator.priority = priority
        materialCreator.cache = cache
        materialCreator.setMaterials(materialsInfo, orderedNames: materialOrder)
        return materialCreator
    }

    /// Parses MTL text through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let text = data as? String else { return nil }
        return parse(text)
    }

    static func parseFloat(_ value: String?) -> CGFloat {
        guard let value, let parsed = Double(value) else { return .nan }
        return CGFloat(parsed)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((MaterialCreator) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let basePath = path.isEmpty ? LoaderUtils.extractUrlBase(url) : path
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
                    let error = LoaderError("MTLLoader: Expected MTL text for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                onLoad?(self.parse(text, basePath))
            },
            onProgress,
            onError,
        )
    }
}

/// Creates `MeshPhongMaterial` instances from parsed MTL material descriptions.
///
/// The creator is produced by `MTLLoader.parse(_:_:)` and is also usable
/// directly with `setMaterials(_:)`. Texture maps are loaded through
/// `loadTexture(_:mapping:onLoad:onProgress:onError:)`, which consults the
/// loading manager's registered handlers before falling back to `TextureLoader`.
///
/// ```js
/// const material = materials.create( 'material_0' );
/// ```
///
/// ```swift
/// let material = materials.create("material_0")
/// ```
@MainActor
open class MaterialCreator {
    /// Resolved texture path plus texture transform parameters.
    @ThreeMemberwiseInit
    public struct TextureParams: Sendable {
        /// The texture path after option parsing.
        @ThreeInit(default: "")
        public var url: String

        /// The texture repeat scale.
        @ThreeInit(default: Vector2(1, 1))
        public var scale: Vector2

        /// The texture offset.
        @ThreeInit(default: Vector2(0, 0))
        public var offset: Vector2
    }

    /// The base URL prepended to relative texture paths.
    public var baseUrl: String

    /// The options applied when converting and creating materials.
    public var options: MTLLoader.MaterialOptions

    /// Parsed material descriptions keyed by material name.
    public var materialsInfo: [String: [String: Any]] = [:]

    /// Created materials keyed by material name.
    public var materials: [String: Material] = [:]

    /// Created materials in insertion order.
    public var materialsArray: [Material] = []

    /// Maps material names to their indices in `materialsArray`.
    public var nameLookup: [String: Int] = [:]

    /// The cross-origin setting applied to texture loaders.
    public var crossOrigin: String = "anonymous"

    /// The priority hint applied to newly created texture loaders.
    public var priority: String = "auto"

    /// The cache mode applied to newly created texture loaders.
    public var cache: String = "default"

    /// The default side applied to created materials.
    public var side: Side

    /// The default wrapping mode applied to created textures.
    public var wrap: TextureWrapping

    /// The loading manager used to resolve texture handlers.
    public var manager: LoadingManager?

    private var materialOrder: [String] = []

    public init(baseUrl: String = "", options: MTLLoader.MaterialOptions = MTLLoader.MaterialOptions()) {
        self.baseUrl = baseUrl
        self.options = options
        side = options.side
        wrap = options.wrap
    }

    /// Sets the cross-origin setting used for textures.
    @discardableResult
    public func setCrossOrigin(_ value: String) -> Self {
        crossOrigin = value
        return self
    }

    /// Sets the loading manager used to resolve texture handlers.
    public func setManager(_ value: LoadingManager?) {
        manager = value
    }

    /// Replaces the parsed material descriptions and clears caches.
    public func setMaterials(_ materialsInfo: [String: [String: Any]]) {
        let converted = convert(materialsInfo)
        setConvertedMaterials(converted, order: converted.keys.sorted())
    }

    func setMaterials(_ materialsInfo: [String: [String: Any]], orderedNames: [String]) {
        let converted = convert(materialsInfo)
        var order = orderedNames.filter { converted[$0] != nil }
        for key in converted.keys.sorted() where !order.contains(key) {
            order.append(key)
        }
        setConvertedMaterials(converted, order: order)
    }

    private func setConvertedMaterials(_ converted: [String: [String: Any]], order: [String]) {
        materialsInfo = converted
        materials = [:]
        materialsArray = []
        nameLookup = [:]
        materialOrder = order
    }

    /// Normalizes material property keys and applies color options.
    ///
    /// ```js
    /// const converted = creator.convert( materialsInfo );
    /// ```
    ///
    /// ```swift
    /// let converted = creator.convert(materialsInfo)
    /// ```
    public func convert(_ materialsInfo: [String: [String: Any]]) -> [String: [String: Any]] {
        var converted: [String: [String: Any]] = [:]
        for (name, material) in materialsInfo {
            var convertedMaterial: [String: Any] = [:]
            for (property, rawValue) in material {
                var save = true
                var value = rawValue
                let lowercased = property.lowercased()
                if lowercased == "kd" || lowercased == "ka" || lowercased == "ks" {
                    if let color = MaterialCreator.colorValues(rawValue) {
                        if options.normalizeRGB {
                            value = color.map { $0 / 255 }
                        } else {
                            value = color
                        }
                        if options.ignoreZeroRGBs,
                            let values = value as? [CGFloat],
                            values.allSatisfy({ $0 == 0 })
                        {
                            save = false
                        }
                    }
                }
                if save {
                    convertedMaterial[lowercased] = value
                }
            }
            converted[name] = convertedMaterial
        }
        return converted
    }

    /// Creates all materials ahead of first use.
    ///
    /// ```js
    /// creator.preload();
    /// ```
    ///
    /// ```swift
    /// creator.preload()
    /// ```
    public func preload() {
        for name in orderedNames {
            _ = create(name)
        }
    }

    /// Returns the index of a material in `materialsArray`.
    ///
    /// ```js
    /// const index = creator.getIndex( 'material_0' );
    /// ```
    ///
    /// ```swift
    /// let index = creator.getIndex("material_0")
    /// ```
    public func getIndex(_ materialName: String) -> Int? {
        nameLookup[materialName]
    }

    /// Creates and returns every material in order.
    ///
    /// ```js
    /// const array = creator.getAsArray();
    /// ```
    ///
    /// ```swift
    /// let array = creator.getAsArray()
    /// ```
    @discardableResult
    public func getAsArray() -> [Material] {
        materialsArray = []
        nameLookup = [:]
        var index = 0
        for name in orderedNames {
            materialsArray.append(create(name))
            nameLookup[name] = index
            index += 1
        }
        return materialsArray
    }

    /// Returns the material with the given name, creating it if needed.
    ///
    /// ```js
    /// const material = creator.create( 'material_0' );
    /// ```
    ///
    /// ```swift
    /// let material = creator.create("material_0")
    /// ```
    open func create(_ materialName: String) -> Material {
        if let existing = materials[materialName] {
            return existing
        }
        let material = createMaterial(materialName)
        materials[materialName] = material
        return material
    }

    /// Builds a `MeshPhongMaterial` from the parsed description without caching it.
    open func createMaterial(_ materialName: String) -> Material {
        let material = materialsInfo[materialName] ?? [:]
        var parameters = MeshPhongMaterial.Parameters(name: materialName, side: side)

        func resolveURL(_ baseUrl: String, _ url: String) -> String {
            if url.isEmpty { return "" }
            if url.range(of: "^https?://", options: [.regularExpression, .caseInsensitive]) != nil {
                return url
            }
            return baseUrl + url
        }

        func existingMap(_ mapType: String) -> Texture? {
            switch mapType {
            case "map": return parameters.map
            case "specularMap": return parameters.specularMap
            case "emissiveMap": return parameters.emissiveMap
            case "normalMap": return parameters.normalMap
            case "bumpMap": return parameters.bumpMap
            case "displacementMap": return parameters.displacementMap
            case "alphaMap": return parameters.alphaMap
            default: return nil
            }
        }

        func assignMap(_ mapType: String, _ map: Texture) {
            switch mapType {
            case "map": parameters.map = map
            case "specularMap": parameters.specularMap = map
            case "emissiveMap": parameters.emissiveMap = map
            case "normalMap": parameters.normalMap = map
            case "bumpMap": parameters.bumpMap = map
            case "displacementMap": parameters.displacementMap = map
            case "alphaMap": parameters.alphaMap = map
            default: break
            }
        }

        func setMapForType(_ mapType: String, _ value: String) {
            if existingMap(mapType) != nil { return }
            let textureParams = getTextureParams(value, &parameters)
            let map = loadTexture(resolveURL(baseUrl, textureParams.url))
            map.repeat = textureParams.scale
            map.offset = textureParams.offset
            map.wrapS = wrap
            map.wrapT = wrap
            if mapType == "map" || mapType == "emissiveMap" {
                map.colorSpace = SRGBColorSpace
            }
            assignMap(mapType, map)
        }

        for (property, rawValue) in material {
            if let string = rawValue as? String, string.isEmpty {
                continue
            }
            switch property.lowercased() {
            case "kd":
                if let color = MaterialCreator.colorValues(rawValue) {
                    parameters.color = MaterialCreator.color(color)
                }
            case "ks":
                if let color = MaterialCreator.colorValues(rawValue) {
                    parameters.specular = MaterialCreator.color(color)
                }
            case "ke":
                if let color = MaterialCreator.colorValues(rawValue) {
                    parameters.emissive = MaterialCreator.color(color)
                }
            case "map_kd":
                setMapForType("map", rawValue as? String ?? "")
            case "map_ks":
                setMapForType("specularMap", rawValue as? String ?? "")
            case "map_ke":
                setMapForType("emissiveMap", rawValue as? String ?? "")
            case "norm":
                setMapForType("normalMap", rawValue as? String ?? "")
            case "map_bump", "bump":
                setMapForType("bumpMap", rawValue as? String ?? "")
            case "disp":
                setMapForType("displacementMap", rawValue as? String ?? "")
            case "map_d":
                setMapForType("alphaMap", rawValue as? String ?? "")
                parameters.transparent = true
            case "ns":
                parameters.shininess = MTLLoader.parseFloat(rawValue as? String)
            case "d":
                let value = MTLLoader.parseFloat(rawValue as? String)
                if value < 1 {
                    parameters.opacity = value
                    parameters.transparent = true
                }
            case "tr":
                var value = MTLLoader.parseFloat(rawValue as? String)
                if options.invertTrProperty {
                    value = 1 - value
                }
                if value > 0 {
                    parameters.opacity = 1 - value
                    parameters.transparent = true
                }
            default:
                break
            }
        }

        return MeshPhongMaterial(parameters: parameters)
    }

    /// Parses texture transform and bump/displacement options from a map value.
    ///
    /// ```js
    /// const params = creator.getTextureParams( '-s 2 2 1 -o 0.5 0.5 0 map.png', materialParams );
    /// ```
    ///
    /// ```swift
    /// var materialParams = MeshPhongMaterial.Parameters()
    /// let params = creator.getTextureParams("-s 2 2 1 -o 0.5 0.5 0 map.png", &materialParams)
    /// ```
    public func getTextureParams(
        _ value: String,
        _ materialParameters: inout MeshPhongMaterial.Parameters,
    ) -> TextureParams {
        var scale = Vector2(1, 1)
        var offset = Vector2(0, 0)
        var items = value.split(whereSeparator: { $0.isWhitespace }).map(String.init)

        if let position = items.firstIndex(of: "-bm"), position + 1 < items.count {
            materialParameters.bumpScale = MTLLoader.parseFloat(items[position + 1])
            items.removeSubrange(position..<(position + 2))
        }
        if let position = items.firstIndex(of: "-mm"), position + 2 < items.count {
            materialParameters.displacementBias = MTLLoader.parseFloat(items[position + 1])
            materialParameters.displacementScale = MTLLoader.parseFloat(items[position + 2])
            items.removeSubrange(position..<(position + 3))
        }
        if let position = items.firstIndex(of: "-s"), position + 2 < items.count {
            scale = Vector2(
                MTLLoader.parseFloat(items[position + 1]),
                MTLLoader.parseFloat(items[position + 2]),
            )
            items.removeSubrange(position..<min(position + 4, items.count))
        }
        if let position = items.firstIndex(of: "-o"), position + 2 < items.count {
            offset = Vector2(
                MTLLoader.parseFloat(items[position + 1]),
                MTLLoader.parseFloat(items[position + 2]),
            )
            items.removeSubrange(position..<min(position + 4, items.count))
        }

        return TextureParams(
            url: items.joined(separator: " ").trimmingCharacters(in: .whitespaces),
            scale: scale,
            offset: offset,
        )
    }

    /// Loads a texture through the loading manager's handler or a `TextureLoader`.
    ///
    /// ```js
    /// const texture = creator.loadTexture( 'textures/diffuse.png' );
    /// ```
    ///
    /// ```swift
    /// let texture = creator.loadTexture("textures/diffuse.png")
    /// ```
    open func loadTexture(
        _ url: String,
        mapping: TextureMapping? = nil,
        onLoad: ((Texture) -> Void)? = nil,
        onProgress: ((Loader.Progress) -> Void)? = nil,
        onError: ((Error) -> Void)? = nil,
    ) -> Texture {
        let activeManager = manager ?? DefaultLoadingManager
        let texture: Texture
        if let handler = activeManager.getHandler(url) as? TextureLoader {
            handler.setCrossOrigin(crossOrigin)
            texture = handler.load(url, onLoad, onProgress, onError)
        } else {
            let loader = TextureLoader(activeManager)
            loader.setPriority(priority)
            loader.setCache(cache)
            loader.setCrossOrigin(crossOrigin)
            texture = loader.load(url, onLoad, onProgress, onError)
        }
        if let mapping {
            texture.mapping = mapping
        }
        return texture
    }

    private var orderedNames: [String] {
        materialOrder.isEmpty ? materialsInfo.keys.sorted() : materialOrder
    }

    private static func colorValues(_ value: Any) -> [CGFloat]? {
        if let values = value as? [CGFloat] {
            return values
        }
        if let values = value as? [Double] {
            return values.map { CGFloat($0) }
        }
        if let values = value as? [Int] {
            return values.map { CGFloat($0) }
        }
        if let values = value as? [NSNumber] {
            return values.map { CGFloat($0.doubleValue) }
        }
        if let values = value as? [Any] {
            var result: [CGFloat] = []
            for item in values {
                if let number = item as? CGFloat {
                    result.append(number)
                } else if let number = item as? Double {
                    result.append(CGFloat(number))
                } else if let number = item as? Int {
                    result.append(CGFloat(number))
                } else if let number = item as? NSNumber {
                    result.append(number.doubleValue)
                } else {
                    return nil
                }
            }
            return result
        }
        return nil
    }

    private static func color(_ values: [CGFloat]) -> Color {
        guard values.count >= 3 else { return Color() }
        var color = Color()
        color.setRGB(values[0], values[1], values[2], SRGBColorSpace)
        return color
    }
}
