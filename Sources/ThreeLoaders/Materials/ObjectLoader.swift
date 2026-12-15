import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Loads objects and scenes from the JSON Object/Scene format.
///
/// The loader reconstructs scenes, meshes, lines, points, cameras, lights,
/// materials, geometries, textures, skeletons, and animations. Files are loaded
/// through `FileLoader`.
///
/// ```js
/// const loader = new THREE.ObjectLoader();
/// const object = await loader.loadAsync( 'models/json/example.json' );
/// scene.add( object );
///
/// const parsed = loader.parse( jsonObject );
/// scene.add( parsed );
/// ```
///
/// ```swift
/// let loader = ObjectLoader()
/// let object = try await loader.loadAsync("models/json/example.json") as? Object3D
/// scene.add(object ?? Object3D())
///
/// let parsed = loader.parse(jsonObject)
/// scene.add(parsed)
/// ```
@MainActor
open class ObjectLoader: Loader {
    private static var customGeometries: [String: ([String: Any]) -> BufferGeometry] = [:]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Registers a custom geometry factory for deserialization.
    ///
    /// ```js
    /// THREE.ObjectLoader.registerGeometry( 'MyGeometry', MyGeometry );
    /// ```
    ///
    /// ```swift
    /// ObjectLoader.registerGeometry("MyGeometry") { json in
    ///     BoxGeometry(json["size"] as? CGFloat ?? 1)
    /// }
    /// ```
    public static func registerGeometry(
        _ type: String,
        _ factory: @escaping ([String: Any]) -> BufferGeometry,
    ) {
        customGeometries[type] = factory
    }

    /// Starts loading an object or scene from the given URL.
    ///
    /// ```js
    /// loader.load( 'models/json/example.json', ( object ) => scene.add( object ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("models/json/example.json") { object in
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

    /// Loads an object or scene asynchronously.
    ///
    /// ```js
    /// const object = await loader.loadAsync( 'models/json/example.json' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.loadAsync("models/json/example.json") as? Object3D
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        let path = self.path.isEmpty ? LoaderUtils.extractUrlBase(url) : self.path
        if resourcePath.isEmpty {
            resourcePath = path
        }

        let fileLoader = makeFileLoader()
        let payload = try await fileLoader.loadAsync(url, onProgress)
        guard let text = payload as? String else {
            throw LoaderError("ObjectLoader: Expected JSON text for \"\(url)\".")
        }
        let json: [String: Any]
        do {
            let object = try JSONSerialization.jsonObject(with: Data(text.utf8), options: [.fragmentsAllowed])
            guard let dictionary = object as? [String: Any] else {
                throw LoaderError("ObjectLoader: Expected a JSON object in \"\(url)\".")
            }
            json = dictionary
        } catch let error as LoaderError {
            throw error
        } catch {
            throw LoaderError("ObjectLoader: Can't parse \(url). \(error.localizedDescription)")
        }
        try validateMetadata(json, url: url)
        return try await parseAsync(json)
    }

    /// Parses a serialized object and returns the reconstructed `Object3D`.
    ///
    /// When images must be loaded from URLs, `onLoad` is invoked after they finish
    /// loading; otherwise it is invoked synchronously.
    ///
    /// ```js
    /// const object = loader.parse( json, ( loaded ) => scene.add( loaded ) );
    /// ```
    ///
    /// ```swift
    /// let object = loader.parse(json) { loaded in
    ///     scene.add(loaded)
    /// }
    /// ```
    @discardableResult
    public func parse(
        _ json: [String: Any],
        _ onLoad: ((Object3D) -> Void)? = nil,
    ) -> Object3D {
        let animations = parseAnimations(json["animations"])
        let geometries = parseGeometries(json["geometries"])
        let images = parseImagesSync(json["images"])
        let textures = parseTextures(json["textures"], images: images.sources)
        let materials = parseMaterials(json["materials"], textures: textures)
        let objectData = json["object"] as? [String: Any] ?? [:]
        let object = parseObject(
            objectData,
            geometries: geometries,
            materials: materials,
            textures: textures,
            animations: animations,
        )
        let skeletons = parseSkeletons(json["skeletons"], object: object)
        bindSkeletons(object, skeletons)
        bindLightTargets(object)

        if images.pending.isEmpty {
            onLoad?(object)
        } else {
            let pending = images.pending
            Task { @MainActor in
                await self.loadPendingImages(pending)
                onLoad?(object)
            }
        }
        return object
    }

    /// Parses a serialized object asynchronously, waiting for referenced images.
    ///
    /// ```js
    /// const object = await loader.parseAsync( json );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.parseAsync(json)
    /// ```
    public func parseAsync(_ json: [String: Any]) async throws -> Object3D {
        let animations = parseAnimations(json["animations"])
        let geometries = parseGeometries(json["geometries"])
        let sources = try await parseImagesAsync(json["images"])
        let textures = parseTextures(json["textures"], images: sources)
        let materials = parseMaterials(json["materials"], textures: textures)
        let objectData = json["object"] as? [String: Any] ?? [:]
        let object = parseObject(
            objectData,
            geometries: geometries,
            materials: materials,
            textures: textures,
            animations: animations,
        )
        let skeletons = parseSkeletons(json["skeletons"], object: object)
        bindSkeletons(object, skeletons)
        bindLightTargets(object)
        return object
    }

    /// Parses a serialized object through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let json = data as? [String: Any] else { return nil }
        return parse(json)
    }

    private func makeFileLoader() -> FileLoader {
        let loader = FileLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setPath(path)
        loader.setRequestHeader(requestHeader)
        loader.setWithCredentials(withCredentials)
        return loader
    }

    private func validateMetadata(_ json: [String: Any], url: String) throws {
        guard let metadata = json["metadata"] as? [String: Any],
            let type = metadata["type"] as? String,
            type.lowercased() != "geometry"
        else {
            throw LoaderError("ObjectLoader: Can't load \(url).")
        }
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Object3D) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let path = self.path.isEmpty ? LoaderUtils.extractUrlBase(url) : self.path
        if resourcePath.isEmpty {
            resourcePath = path
        }

        let fileLoader = makeFileLoader()
        fileLoader.load(
            url,
            { payload in
                guard let text = payload as? String else {
                    onError?(LoaderError("ObjectLoader: Expected JSON text for \"\(url)\"."))
                    return
                }
                let jsonObject: Any
                do {
                    jsonObject = try JSONSerialization.jsonObject(with: Data(text.utf8), options: [.fragmentsAllowed])
                } catch {
                    onError?(LoaderError("ObjectLoader: Can't parse \(url). \(error.localizedDescription)"))
                    return
                }
                guard let json = jsonObject as? [String: Any] else {
                    onError?(LoaderError("ObjectLoader: Can't parse \(url)."))
                    return
                }
                guard let metadata = json["metadata"] as? [String: Any],
                    let type = metadata["type"] as? String,
                    type.lowercased() != "geometry"
                else {
                    onError?(LoaderError("ObjectLoader: Can't load \(url)."))
                    return
                }
                self.parse(json, onLoad)
            },
            onProgress,
            onError,
        )
    }

    private func parseAnimations(_ value: Any?) -> [String: AnimationClip] {
        var animations: [String: AnimationClip] = [:]
        guard let array = value as? [[String: Any]] else { return animations }
        for data in array {
            guard let clip = try? AnimationClip.parse(data) else { continue }
            animations[clip.uuid] = clip
        }
        return animations
    }

    private func parseGeometries(_ value: Any?) -> [String: BufferGeometry] {
        var geometries: [String: BufferGeometry] = [:]
        guard let array = value as? [[String: Any]] else { return geometries }
        for data in array {
            guard let geometry = ObjectLoader.makeGeometry(data) else { continue }
            if let uuid = data["uuid"] as? String {
                geometry.uuid = uuid
            }
            if let name = data["name"] as? String {
                geometry.name = name
            }
            if let userData = data["userData"] as? [String: Any] {
                geometry.userData = userData
            }
            geometries[geometry.uuid] = geometry
        }
        return geometries
    }

    private static func makeGeometry(_ data: [String: Any]) -> BufferGeometry? {
        let type = data["type"] as? String ?? "BufferGeometry"
        func f(_ key: String, _ fallback: CGFloat) -> CGFloat {
            JSONSupport.float(data[key]) ?? fallback
        }
        func i(_ key: String, _ fallback: Int) -> Int {
            JSONSupport.int(data[key]) ?? fallback
        }
        switch type {
        case "BufferGeometry", "InstancedBufferGeometry":
            return BufferGeometryLoader().parse(data)
        case "BoxGeometry":
            return BoxGeometry(
                f("width", 1),
                f("height", 1),
                f("depth", 1),
                f("widthSegments", 1),
                f("heightSegments", 1),
                f("depthSegments", 1),
            )
        case "CapsuleGeometry":
            return CapsuleGeometry(
                f("radius", 1),
                f("height", 1),
                f("capSegments", 4),
                f("radialSegments", 8),
                f("heightSegments", 1),
            )
        case "CircleGeometry":
            return CircleGeometry(
                f("radius", 1),
                f("segments", 32),
                f("thetaStart", 0),
                f("thetaLength", .pi * 2),
            )
        case "ConeGeometry":
            return ConeGeometry(
                f("radius", 1),
                f("height", 1),
                f("radialSegments", 32),
                f("heightSegments", 1),
                JSONSupport.bool(data["openEnded"]) ?? false,
                f("thetaStart", 0),
                f("thetaLength", .pi * 2),
            )
        case "CylinderGeometry":
            return CylinderGeometry(
                f("radiusTop", 1),
                f("radiusBottom", 1),
                f("height", 1),
                f("radialSegments", 32),
                f("heightSegments", 1),
                JSONSupport.bool(data["openEnded"]) ?? false,
                f("thetaStart", 0),
                f("thetaLength", .pi * 2),
            )
        case "DodecahedronGeometry":
            return DodecahedronGeometry(f("radius", 1), i("detail", 0))
        case "IcosahedronGeometry":
            return IcosahedronGeometry(f("radius", 1), i("detail", 0))
        case "OctahedronGeometry":
            return OctahedronGeometry(f("radius", 1), i("detail", 0))
        case "TetrahedronGeometry":
            return TetrahedronGeometry(f("radius", 1), i("detail", 0))
        case "PlaneGeometry":
            return PlaneGeometry(
                f("width", 1),
                f("height", 1),
                f("widthSegments", 1),
                f("heightSegments", 1),
            )
        case "PolyhedronGeometry":
            return PolyhedronGeometry(
                JSONSupport.floats(data["vertices"]) ?? [],
                JSONSupport.ints(data["indices"]) ?? [],
                f("radius", 1),
                i("detail", 0),
            )
        case "RingGeometry":
            return RingGeometry(
                f("innerRadius", 0.5),
                f("outerRadius", 1),
                f("thetaSegments", 32),
                f("phiSegments", 1),
                f("thetaStart", 0),
                f("thetaLength", .pi * 2),
            )
        case "SphereGeometry":
            return SphereGeometry(
                f("radius", 1),
                f("widthSegments", 32),
                f("heightSegments", 16),
                f("phiStart", 0),
                f("phiLength", .pi * 2),
                f("thetaStart", 0),
                f("thetaLength", .pi),
            )
        case "TorusGeometry":
            return TorusGeometry(
                f("radius", 1),
                f("tube", 0.4),
                f("radialSegments", 12),
                f("tubularSegments", 48),
                f("arc", .pi * 2),
                f("thetaStart", 0),
                f("thetaLength", .pi * 2),
            )
        case "TorusKnotGeometry":
            return TorusKnotGeometry(
                f("radius", 1),
                f("tube", 0.4),
                f("tubularSegments", 64),
                f("radialSegments", 8),
                f("p", 2),
                f("q", 3),
            )
        default:
            if let factory = customGeometries[type] {
                return factory(data)
            }
            if data["data"] is [String: Any] {
                return BufferGeometryLoader().parse(data)
            }
            return nil
        }
    }

    private struct PendingImageLoad {
        let source: TextureSource
        let urls: [String]
        let isArray: Bool
    }

    private func parseImagesSync(_ value: Any?) -> (sources: [String: TextureSource], pending: [PendingImageLoad]) {
        var sources: [String: TextureSource] = [:]
        var pending: [PendingImageLoad] = []
        guard let array = value as? [[String: Any]], !array.isEmpty else {
            return (sources, pending)
        }

        for image in array {
            let uuid = image["uuid"] as? String ?? UUID().uuidString
            let urlValue = image["url"]
            if let urlArray = urlValue as? [Any] {
                if urlArray.allSatisfy({ $0 is String }) {
                    let urls = urlArray.compactMap { $0 as? String }
                    let source = TextureSource(.images([]))
                    sources[uuid] = source
                    pending.append(PendingImageLoad(source: source, urls: urls, isArray: true))
                } else {
                    let images = urlArray.compactMap { element -> ImageSource? in
                        if element is String { return nil }
                        return inlineImageSource(element)
                    }
                    sources[uuid] = TextureSource(.images(images))
                }
            } else if let urlString = urlValue as? String {
                let source = TextureSource(nil)
                sources[uuid] = source
                pending.append(PendingImageLoad(source: source, urls: [urlString], isArray: false))
            } else if let inline = inlineImageSource(urlValue) ?? inlineImageSource(image) {
                sources[uuid] = TextureSource(inline)
            } else {
                sources[uuid] = TextureSource(nil)
            }
        }
        return (sources, pending)
    }

    private func parseImagesAsync(_ value: Any?) async throws -> [String: TextureSource] {
        var sources: [String: TextureSource] = [:]
        guard let array = value as? [[String: Any]], !array.isEmpty else {
            return sources
        }

        let loader = ImageLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setCrossOrigin(crossOrigin)

        for image in array {
            let uuid = image["uuid"] as? String ?? UUID().uuidString
            let urlValue = image["url"]
            if let urlArray = urlValue as? [Any] {
                if urlArray.allSatisfy({ $0 is String }) {
                    var faces: [ImageSource] = []
                    for case let url as String in urlArray {
                        let path = resolveImagePath(url)
                        faces.append(try await loader.loadImageAsync(path))
                    }
                    sources[uuid] = TextureSource(.images(faces))
                } else {
                    let images = urlArray.compactMap { element -> ImageSource? in
                        if element is String { return nil }
                        return inlineImageSource(element)
                    }
                    sources[uuid] = TextureSource(.images(images))
                }
            } else if let urlString = urlValue as? String {
                let path = resolveImagePath(urlString)
                let image = try await loader.loadImageAsync(path)
                sources[uuid] = TextureSource(image)
            } else if let inline = inlineImageSource(urlValue) ?? inlineImageSource(image) {
                sources[uuid] = TextureSource(inline)
            } else {
                sources[uuid] = TextureSource(nil)
            }
        }
        return sources
    }

    private func loadPendingImages(_ pending: [PendingImageLoad]) async {
        let loader = ImageLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setCrossOrigin(crossOrigin)
        for item in pending {
            if item.isArray {
                var faces: [ImageSource] = []
                for url in item.urls {
                    let path = resolveImagePath(url)
                    if let image = try? await loader.loadImageAsync(path) {
                        faces.append(image)
                    }
                }
                item.source.data = .images(faces)
                item.source.needsUpdate = true
            } else if let url = item.urls.first {
                let path = resolveImagePath(url)
                if let image = try? await loader.loadImageAsync(path) {
                    item.source.data = image
                    item.source.needsUpdate = true
                }
            }
        }
    }

    private func resolveImagePath(_ url: String) -> String {
        let isAbsolute =
            url.hasPrefix("//")
            || url.range(of: #"^[a-z]+:"#, options: [.regularExpression, .caseInsensitive]) != nil
        return isAbsolute ? url : resourcePath + url
    }

    private func inlineImageSource(_ value: Any?) -> ImageSource? {
        guard let dictionary = value as? [String: Any] else { return nil }
        guard let rawData = dictionary["data"], !(rawData is NSNull) else { return nil }
        let kind = loaderTypedArrayKind(dictionary["type"] as? String) ?? .uint8
        guard let values = JSONSupport.floats(rawData) else { return nil }
        let width = JSONSupport.int(dictionary["width"]) ?? 0
        let height = JSONSupport.int(dictionary["height"]) ?? 0
        return .typedArray(TypedArray(values, kind: kind), width: width, height: height)
    }

    private func parseTextures(_ value: Any?, images: [String: TextureSource]) -> [String: Texture] {
        var textures: [String: Texture] = [:]
        guard let array = value as? [[String: Any]] else { return textures }

        for data in array {
            let source: TextureSource
            if let imageUUID = data["image"] as? String, let existing = images[imageUUID] {
                source = existing
            } else {
                source = TextureSource(nil)
            }

            let texture: Texture
            if let imageData = source.data, case .images = imageData {
                let cube = CubeTexture()
                if case .images(let faces) = imageData, faces.count == 6 {
                    cube.needsUpdate = true
                }
                texture = cube
            } else if let imageData = source.data {
                switch imageData {
                case .typedArray, .data:
                    texture = DataTexture()
                default:
                    texture = Texture()
                }
            } else {
                texture = Texture()
            }

            texture.source = source
            if let uuid = data["uuid"] as? String {
                texture.uuid = uuid
            }
            if let name = data["name"] as? String {
                texture.name = name
            }
            if let mapping = parseTextureMapping(data["mapping"]) {
                texture.mapping = mapping
            }
            if let channel = JSONSupport.int(data["channel"]) {
                texture.channel = channel
            }
            if let offset = JSONSupport.floats(data["offset"]), offset.count >= 2 {
                texture.offset.set(offset[0], offset[1])
            }
            if let repeatValues = JSONSupport.floats(data["repeat"]), repeatValues.count >= 2 {
                texture.`repeat`.set(repeatValues[0], repeatValues[1])
            }
            if let center = JSONSupport.floats(data["center"]), center.count >= 2 {
                texture.center.set(center[0], center[1])
            }
            if let rotation = JSONSupport.float(data["rotation"]) {
                texture.rotation = rotation
            }
            if let wrap = JSONSupport.floats(data["wrap"]), wrap.count >= 2 {
                texture.wrapS = TextureWrapping(rawValue: Int(wrap[0])) ?? texture.wrapS
                texture.wrapT = TextureWrapping(rawValue: Int(wrap[1])) ?? texture.wrapT
            }
            if let formatValue = JSONSupport.int(data["format"]),
                let format = TextureFormat(rawValue: formatValue)
            {
                texture.format = format
            }
            if let internalFormat = data["internalFormat"] as? String {
                texture.internalFormat = internalFormat
            }
            if let typeValue = JSONSupport.int(data["type"]),
                let type = TextureDataType(rawValue: typeValue)
            {
                texture.type = type
            }
            if let colorSpaceValue = data["colorSpace"] as? String {
                texture.colorSpace = ColorSpace(rawValue: colorSpaceValue) ?? .custom(colorSpaceValue)
            }
            if let minFilter = parseTextureFilter(data["minFilter"]) {
                texture.minFilter = minFilter
            }
            if let magFilter = parseTextureFilter(data["magFilter"]) {
                texture.magFilter = magFilter
            }
            if let anisotropy = JSONSupport.int(data["anisotropy"]) {
                texture.anisotropy = anisotropy
            }
            if let flipY = JSONSupport.bool(data["flipY"]) {
                texture.flipY = flipY
            }
            if let generateMipmaps = JSONSupport.bool(data["generateMipmaps"]) {
                texture.generateMipmaps = generateMipmaps
            }
            if let mipmapsAutoUpdate = JSONSupport.bool(data["mipmapsAutoUpdate"]) {
                texture.mipmapsAutoUpdate = mipmapsAutoUpdate
            }
            if let premultiplyAlpha = JSONSupport.bool(data["premultiplyAlpha"]) {
                texture.premultiplyAlpha = premultiplyAlpha
            }
            if let unpackAlignment = JSONSupport.int(data["unpackAlignment"]) {
                texture.unpackAlignment = unpackAlignment
            }
            if let normalized = JSONSupport.bool(data["normalized"]) {
                texture.normalized = normalized
            }
            if let userData = data["userData"] as? [String: Any] {
                texture.userData = userData
            }
            textures[texture.uuid] = texture
        }
        return textures
    }

    private func parseTextureMapping(_ value: Any?) -> TextureMapping? {
        if let number = JSONSupport.int(value) {
            return TextureMapping(rawValue: number)
        }
        if let name = value as? String {
            switch name {
            case "UVMapping": return UVMapping
            case "CubeReflectionMapping": return CubeReflectionMapping
            case "CubeRefractionMapping": return CubeRefractionMapping
            case "EquirectangularReflectionMapping": return EquirectangularReflectionMapping
            case "EquirectangularRefractionMapping": return EquirectangularRefractionMapping
            default: return nil
            }
        }
        return nil
    }

    private func parseTextureFilter(_ value: Any?) -> TextureFilter? {
        if let number = JSONSupport.int(value) {
            return TextureFilter(rawValue: number)
        }
        if let name = value as? String {
            switch name {
            case "NearestFilter": return NearestFilter
            case "NearestMipmapNearestFilter": return NearestMipmapNearestFilter
            case "NearestMipmapLinearFilter": return NearestMipmapLinearFilter
            case "LinearFilter": return LinearFilter
            case "LinearMipmapNearestFilter": return LinearMipmapNearestFilter
            case "LinearMipmapLinearFilter": return LinearMipmapLinearFilter
            default: return nil
            }
        }
        return nil
    }

    private func parseMaterials(_ value: Any?, textures: [String: Texture]) -> [String: Material] {
        var materials: [String: Material] = [:]
        var cache: [String: Material] = [:]
        guard let array = value as? [[String: Any]] else { return materials }
        let loader = MaterialLoader()
        loader.setTextures(textures)
        for data in array {
            guard let uuid = data["uuid"] as? String else { continue }
            if let existing = cache[uuid] {
                materials[uuid] = existing
                continue
            }
            let material = loader.parse(data)
            cache[uuid] = material
            materials[uuid] = material
        }
        return materials
    }

    private func parseSkeletons(_ value: Any?, object: Object3D) -> [String: Skeleton] {
        var bones: [String: Bone] = [:]
        object.traverse { child in
            if let bone = child as? Bone {
                bones[bone.uuid] = bone
            }
        }
        var skeletons: [String: Skeleton] = [:]
        guard let array = value as? [[String: Any]] else { return skeletons }
        for data in array {
            let skeleton = Skeleton()
            skeleton.fromJSON(data, bones)
            skeletons[skeleton.uuid] = skeleton
        }
        return skeletons
    }

    private func bindSkeletons(_ object: Object3D, _ skeletons: [String: Skeleton]) {
        guard !skeletons.isEmpty else { return }
        object.traverse { child in
            guard let skinned = child as? SkinnedMesh else { return }
            let reference = skinned.skeleton.uuid
            if let skeleton = skeletons[reference] {
                skinned.bind(skeleton, skinned.bindMatrix)
            }
        }
    }

    private func bindLightTargets(_ object: Object3D) {
        object.traverse { child in
            let targetOwner: Object3D
            if let light = child as? DirectionalLight {
                targetOwner = light
            } else if let light = child as? SpotLight {
                targetOwner = light
            } else {
                return
            }
            let uuid =
                (targetOwner as? DirectionalLight)?.target.uuid
                ?? (targetOwner as? SpotLight)?.target.uuid
                ?? ""
            if !uuid.isEmpty, let target = object.getObjectByProperty("uuid", uuid) {
                if let light = targetOwner as? DirectionalLight {
                    light.target = target
                } else if let light = targetOwner as? SpotLight {
                    light.target = target
                }
            } else {
                if let light = targetOwner as? DirectionalLight {
                    light.target = Object3D()
                } else if let light = targetOwner as? SpotLight {
                    light.target = Object3D()
                }
            }
        }
    }

    private func resolveMaterial(
        _ value: Any?,
        materials: [String: Material],
    ) -> (single: Material?, array: [Material]?) {
        if let name = value as? String {
            return (materials[name], nil)
        }
        if let array = value as? [Any] {
            let resolved = array.compactMap { $0 as? String }.compactMap { materials[$0] }
            return (nil, resolved)
        }
        return (nil, nil)
    }

    private func parseObject(
        _ data: [String: Any],
        geometries: [String: BufferGeometry],
        materials: [String: Material],
        textures: [String: Texture],
        animations: [String: AnimationClip],
    ) -> Object3D {
        let type = data["type"] as? String ?? "Object3D"
        let geometryName = data["geometry"] as? String
        let geometry = geometryName.flatMap { geometries[$0] } ?? BufferGeometry()
        let materialRef = resolveMaterial(data["material"], materials: materials)

        let object: Object3D

        switch type {
        case "Scene":
            let scene = Scene()
            if let background = data["background"] {
                if let hex = JSONSupport.int(background) {
                    scene.background = Color(hex)
                } else if let uuid = background as? String, let texture = textures[uuid] {
                    scene.background = texture
                }
            }
            if let environment = data["environment"] as? String, let texture = textures[environment] {
                scene.environment = texture
            }
            if let fog = data["fog"] as? [String: Any] {
                let fogType = fog["type"] as? String ?? "Fog"
                let color = parseColor(fog["color"])
                if fogType == "FogExp2" {
                    let value = FogExp2(color, JSONSupport.float(fog["density"]) ?? 0.00025)
                    if let name = fog["name"] as? String, !name.isEmpty { value.name = name }
                    scene.fog = value
                } else {
                    let value = Fog(
                        color,
                        JSONSupport.float(fog["near"]) ?? 1,
                        JSONSupport.float(fog["far"]) ?? 1000,
                    )
                    if let name = fog["name"] as? String, !name.isEmpty { value.name = name }
                    scene.fog = value
                }
            }
            if let value = JSONSupport.float(data["backgroundBlurriness"]) {
                scene.backgroundBlurriness = value
            }
            if let value = JSONSupport.float(data["backgroundIntensity"]) {
                scene.backgroundIntensity = value
            }
            if let rotation = eulerJSONArray(data["backgroundRotation"]) {
                scene.backgroundRotation.fromArray(rotation)
            }
            if let value = JSONSupport.float(data["environmentIntensity"]) {
                scene.environmentIntensity = value
            }
            if let rotation = eulerJSONArray(data["environmentRotation"]) {
                scene.environmentRotation.fromArray(rotation)
            }
            object = scene

        case "PerspectiveCamera":
            let camera = PerspectiveCamera(
                JSONSupport.float(data["fov"]) ?? 50,
                JSONSupport.float(data["aspect"]) ?? 1,
                JSONSupport.float(data["near"]) ?? 0.1,
                JSONSupport.float(data["far"]) ?? 2000,
            )
            if let value = JSONSupport.float(data["focus"]) { camera.focus = value }
            if let value = JSONSupport.float(data["zoom"]) { camera.zoom = value }
            if let value = JSONSupport.float(data["filmGauge"]) { camera.filmGauge = value }
            if let value = JSONSupport.float(data["filmOffset"]) { camera.filmOffset = value }
            if let view = data["view"] as? [String: Any] { camera.view = parseCameraView(view) }
            object = camera

        case "OrthographicCamera":
            let camera = OrthographicCamera(
                JSONSupport.float(data["left"]) ?? -1,
                JSONSupport.float(data["right"]) ?? 1,
                JSONSupport.float(data["top"]) ?? 1,
                JSONSupport.float(data["bottom"]) ?? -1,
                JSONSupport.float(data["near"]) ?? 0.1,
                JSONSupport.float(data["far"]) ?? 2000,
            )
            if let value = JSONSupport.float(data["zoom"]) { camera.zoom = value }
            if let view = data["view"] as? [String: Any] { camera.view = parseCameraView(view) }
            object = camera

        case "AmbientLight":
            object = AmbientLight(
                parseColor(data["color"]),
                JSONSupport.float(data["intensity"]) ?? 1,
            )

        case "DirectionalLight":
            let light = DirectionalLight(
                parseColor(data["color"]),
                JSONSupport.float(data["intensity"]) ?? 1,
            )
            if let target = data["target"] as? String { light.target.uuid = target }
            object = light

        case "PointLight":
            object = PointLight(
                parseColor(data["color"]),
                JSONSupport.float(data["intensity"]) ?? 1,
                JSONSupport.float(data["distance"]) ?? 0,
                JSONSupport.float(data["decay"]) ?? 2,
            )

        case "RectAreaLight":
            object = RectAreaLight(
                parseColor(data["color"]),
                JSONSupport.float(data["intensity"]) ?? 1,
                JSONSupport.float(data["width"]) ?? 10,
                JSONSupport.float(data["height"]) ?? 10,
            )

        case "SpotLight":
            let light = SpotLight(
                parseColor(data["color"]),
                JSONSupport.float(data["intensity"]) ?? 1,
                JSONSupport.float(data["distance"]) ?? 0,
                JSONSupport.float(data["angle"]) ?? .pi / 3,
                JSONSupport.float(data["penumbra"]) ?? 0,
                JSONSupport.float(data["decay"]) ?? 2,
            )
            if let target = data["target"] as? String { light.target.uuid = target }
            if let mapUUID = data["map"] as? String { light.map = textures[mapUUID] }
            object = light

        case "HemisphereLight":
            object = HemisphereLight(
                parseColor(data["color"]),
                parseColor(data["groundColor"]),
                JSONSupport.float(data["intensity"]) ?? 1,
            )

        case "LightProbe":
            var sh = SphericalHarmonics3()
            if let values = JSONSupport.floats(data["sh"]) {
                sh.fromArray(values)
            }
            object = LightProbe(sh, JSONSupport.float(data["intensity"]) ?? 1)

        case "SkinnedMesh":
            let mesh = SkinnedMesh()
            mesh.geometry = geometry
            if let array = materialRef.array, !array.isEmpty {
                mesh.materialArray = array
                mesh.material = array[0]
            } else if let material = materialRef.single {
                mesh.material = material
            }
            mesh.updateMorphTargets()
            if let bindMode = data["bindMode"] as? String, let mode = BindMode(rawValue: bindMode) {
                mesh.bindMode = mode
            }
            if let values = JSONSupport.floats(data["bindMatrix"]), values.count >= 16 {
                mesh.bindMatrix.fromArray(values)
            }
            if let skeletonUUID = data["skeleton"] as? String {
                mesh.skeleton.uuid = skeletonUUID
            }
            object = mesh

        case "Mesh":
            let mesh: Mesh
            if let array = materialRef.array, !array.isEmpty {
                mesh = Mesh(geometry, array)
            } else {
                mesh = Mesh(geometry, materialRef.single ?? MeshBasicMaterial())
            }
            object = mesh

        case "InstancedMesh":
            let count = JSONSupport.int(data["count"]) ?? 0
            let mesh: InstancedMesh
            if let array = materialRef.array, !array.isEmpty {
                mesh = InstancedMesh(geometry, array, count)
            } else {
                mesh = InstancedMesh(geometry, materialRef.single ?? MeshBasicMaterial(), count)
            }
            if let matrixJSON = data["instanceMatrix"] as? [String: Any],
                let values = JSONSupport.floats(matrixJSON["array"])
            {
                mesh.instanceMatrix = InstancedBufferAttribute(
                    TypedArray(values, kind: .float32),
                    16,
                )
            }
            if let colorJSON = data["instanceColor"] as? [String: Any],
                let values = JSONSupport.floats(colorJSON["array"])
            {
                let itemSize = JSONSupport.int(colorJSON["itemSize"]) ?? 3
                mesh.instanceColor = InstancedBufferAttribute(
                    TypedArray(values, kind: .float32),
                    itemSize,
                )
            }
            object = mesh

        case "LOD":
            object = LOD()

        case "Line":
            let line = Line()
            line.geometry = geometry
            if let array = materialRef.array, !array.isEmpty {
                line.materialArray = array
                line.material = array[0]
            } else if let material = materialRef.single {
                line.material = material
            }
            line.updateMorphTargets()
            object = line

        case "LineLoop":
            let line = LineLoop()
            line.geometry = geometry
            if let array = materialRef.array, !array.isEmpty {
                line.materialArray = array
                line.material = array[0]
            } else if let material = materialRef.single {
                line.material = material
            }
            line.updateMorphTargets()
            object = line

        case "LineSegments":
            let line = LineSegments()
            line.geometry = geometry
            if let array = materialRef.array, !array.isEmpty {
                line.materialArray = array
                line.material = array[0]
            } else if let material = materialRef.single {
                line.material = material
            }
            line.updateMorphTargets()
            object = line

        case "PointCloud", "Points":
            let points = Points()
            points.geometry = geometry
            if let array = materialRef.array, !array.isEmpty {
                points.materialArray = array
                points.material = array[0]
            } else if let material = materialRef.single {
                points.material = material
            }
            points.updateMorphTargets()
            object = points

        case "Sprite":
            let sprite = Sprite()
            if let material = materialRef.single as? SpriteMaterial {
                sprite.material = material
            }
            if let center = JSONSupport.floats(data["center"]), center.count >= 2 {
                sprite.center.set(center[0], center[1])
            }
            object = sprite

        case "Group":
            object = Group()

        case "Bone":
            object = Bone()

        default:
            object = Object3D()
        }

        if let uuid = data["uuid"] as? String {
            object.uuid = uuid
        }
        if let name = data["name"] as? String {
            object.name = name
        }
        if let pivot = JSONSupport.floats(data["pivot"]), pivot.count >= 3 {
            object.pivot = Vector3(pivot[0], pivot[1], pivot[2])
        }

        if let matrix = JSONSupport.floats(data["matrix"]), matrix.count >= 16 {
            object.matrix.fromArray(matrix)
            if let autoUpdate = JSONSupport.bool(data["matrixAutoUpdate"]) {
                object.matrixAutoUpdate = autoUpdate
            }
            if object.matrixAutoUpdate {
                var position = Vector3()
                var quaternion = Quaternion()
                var scale = Vector3()
                object.matrix.decompose(&position, &quaternion, &scale)
                object.position = position
                object.quaternion = quaternion
                object.scale = scale
                if let pivot = object.pivot {
                    var transformed = pivot
                    transformed.applyMatrix4(object.matrix)
                    transformed.sub(pivot)
                    object.position = transformed
                }
            }
        } else {
            if let position = JSONSupport.floats(data["position"]), position.count >= 3 {
                object.position.set(position[0], position[1], position[2])
            }
            if let rotation = eulerJSONArray(data["rotation"]) {
                var euler = object.rotation
                euler.fromArray(rotation)
                object.rotation = euler
            }
            if let quaternion = JSONSupport.floats(data["quaternion"]), quaternion.count >= 4 {
                var value = object.quaternion
                value.fromArray(quaternion)
                object.quaternion = value
            }
            if let scale = JSONSupport.floats(data["scale"]), scale.count >= 3 {
                object.scale.set(scale[0], scale[1], scale[2])
            }
        }

        if let up = JSONSupport.floats(data["up"]), up.count >= 3 {
            object.up.set(up[0], up[1], up[2])
        }
        if let dictionary = data["morphTargetDictionary"] as? [String: Any] {
            var result: [String: Int] = [:]
            for (key, value) in dictionary {
                if let index = JSONSupport.int(value) {
                    result[key] = index
                }
            }
            if let mesh = object as? Mesh {
                mesh.morphTargetDictionary = result
            }
        }
        if let influences = JSONSupport.floats(data["morphTargetInfluences"]) {
            if let mesh = object as? Mesh {
                mesh.morphTargetInfluences = influences
            } else if let line = object as? Line {
                line.morphTargetInfluences = influences
            } else if let points = object as? Points {
                points.morphTargetInfluences = influences
            }
        }
        if let castShadow = JSONSupport.bool(data["castShadow"]) { object.castShadow = castShadow }
        if let receiveShadow = JSONSupport.bool(data["receiveShadow"]) { object.receiveShadow = receiveShadow }
        if let visible = JSONSupport.bool(data["visible"]) { object.visible = visible }
        if let frustumCulled = JSONSupport.bool(data["frustumCulled"]) { object.frustumCulled = frustumCulled }
        if let renderOrder = JSONSupport.int(data["renderOrder"]) { object.renderOrder = renderOrder }
        if let isStatic = JSONSupport.bool(data["static"]) { object.static = isStatic }
        if let userData = data["userData"] as? [String: Any] { object.userData = userData }
        if let layers = JSONSupport.int(data["layers"]) {
            object.layers.mask = UInt32(truncatingIfNeeded: layers)
        }
        if let shadowJSON = data["shadow"] as? [String: Any] {
            applyShadow(
                shadowJSON,
                to: object,
                geometries: geometries,
                materials: materials,
                textures: textures,
                animations: animations,
            )
        }

        if let animationsJSON = data["animations"] as? [String] {
            for uuid in animationsJSON {
                if let clip = animations[uuid] {
                    object.animations.append(clip)
                }
            }
        }

        if let children = data["children"] as? [[String: Any]] {
            for childJSON in children {
                let child = parseObject(
                    childJSON,
                    geometries: geometries,
                    materials: materials,
                    textures: textures,
                    animations: animations,
                )
                object.add(child)
            }
        }

        if let lod = object as? LOD {
            if let autoUpdate = JSONSupport.bool(data["autoUpdate"]) {
                lod.autoUpdate = autoUpdate
            }
            if let levels = data["levels"] as? [[String: Any]] {
                for level in levels {
                    guard let uuid = level["object"] as? String,
                        let child = lod.getObjectByProperty("uuid", uuid)
                    else { continue }
                    let distance = JSONSupport.float(level["distance"]) ?? 0
                    let hysteresis = JSONSupport.float(level["hysteresis"]) ?? 0
                    lod.addLevel(child, distance, hysteresis)
                }
            }
        }

        return object
    }

    private func applyShadow(
        _ data: [String: Any],
        to object: Object3D,
        geometries: [String: BufferGeometry],
        materials: [String: Material],
        textures: [String: Texture],
        animations: [String: AnimationClip],
    ) {
        let shadow: LightShadow
        if let light = object as? DirectionalLight {
            shadow = light.shadow
        } else if let light = object as? PointLight {
            shadow = light.shadow
        } else if let light = object as? SpotLight {
            shadow = light.shadow
        } else {
            return
        }

        if let value = JSONSupport.float(data["intensity"]) { shadow.intensity = value }
        if let value = JSONSupport.float(data["bias"]) { shadow.bias = value }
        if let value = JSONSupport.float(data["normalBias"]) { shadow.normalBias = value }
        if let value = JSONSupport.float(data["radius"]) { shadow.radius = value }
        if let value = JSONSupport.int(data["blurSamples"]) { shadow.blurSamples = value }
        if let mapSize = JSONSupport.floats(data["mapSize"]), mapSize.count >= 2 {
            shadow.mapSize.set(mapSize[0], mapSize[1])
        }
        if let mapType = JSONSupport.int(data["mapType"]),
            let type = TextureDataType(rawValue: mapType)
        {
            shadow.mapType = type
        }
        if let spot = shadow as? SpotLightShadow {
            if let value = JSONSupport.float(data["focus"]) { spot.focus = value }
            if let value = JSONSupport.float(data["aspect"]) { spot.aspect = value }
        }
        if let cameraJSON = data["camera"] as? [String: Any] {
            let cameraObject = parseObject(
                cameraJSON,
                geometries: geometries,
                materials: materials,
                textures: textures,
                animations: animations,
            )
            if let camera = cameraObject as? Camera {
                shadow.camera = camera
            }
        }
    }

    private func parseColor(_ value: Any?) -> Color {
        if let hex = JSONSupport.int(value) {
            return Color(hex)
        }
        if let string = value as? String {
            return Color(string)
        }
        return Color(0xffffff)
    }

    private func parseCameraView(_ data: [String: Any]) -> CameraView {
        CameraView(
            enabled: JSONSupport.bool(data["enabled"]) ?? true,
            fullWidth: JSONSupport.float(data["fullWidth"]) ?? 1,
            fullHeight: JSONSupport.float(data["fullHeight"]) ?? 1,
            offsetX: JSONSupport.float(data["offsetX"]) ?? 0,
            offsetY: JSONSupport.float(data["offsetY"]) ?? 0,
            width: JSONSupport.float(data["width"]) ?? 1,
            height: JSONSupport.float(data["height"]) ?? 1,
        )
    }

    private func eulerJSONArray(_ value: Any?) -> [Any]? {
        guard let array = value as? [Any], array.count >= 3 else { return nil }
        guard let x = JSONSupport.float(array[0]),
            let y = JSONSupport.float(array[1]),
            let z = JSONSupport.float(array[2])
        else {
            return nil
        }
        var result: [Any] = [x, y, z]
        if array.count > 3, let order = array[3] as? String {
            result.append(order)
        }
        return result
    }
}
