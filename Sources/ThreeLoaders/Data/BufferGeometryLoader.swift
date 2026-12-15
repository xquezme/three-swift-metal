import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Loads `BufferGeometry` and `InstancedBufferGeometry` objects from JSON.
///
/// The files are loaded through `FileLoader` and parsed into geometries with their
/// attributes, indices, morph targets, groups, and bounding spheres.
///
/// ```js
/// const loader = new THREE.BufferGeometryLoader();
/// const geometry = await loader.loadAsync( 'models/json/pressure.json' );
/// const object = new THREE.Mesh( geometry, new THREE.MeshBasicMaterial() );
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = BufferGeometryLoader()
/// let geometry = try await loader.loadAsync("models/json/pressure.json") as? BufferGeometry
/// let object = Mesh(geometry, MeshBasicMaterial())
/// scene.add(object)
/// ```
@MainActor
open class BufferGeometryLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a geometry from the given URL.
    ///
    /// ```js
    /// loader.load( 'models/json/pressure.json', ( geometry ) => console.log( geometry ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("models/json/pressure.json") { geometry in
    ///     print(geometry.attributes.keys)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((BufferGeometry) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { geometry in callback(geometry) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a geometry asynchronously.
    ///
    /// ```js
    /// const geometry = await loader.loadAsync( 'models/json/pressure.json' );
    /// ```
    ///
    /// ```swift
    /// let geometry = try await loader.loadAsync("models/json/pressure.json") as? BufferGeometry
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: BufferGeometry?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { geometry in
                    result = geometry
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("BufferGeometryLoader: No geometry was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses a serialized geometry JSON dictionary.
    ///
    /// ```js
    /// const geometry = loader.parse( json );
    /// ```
    ///
    /// ```swift
    /// let geometry = loader.parse(json)
    /// ```
    public func parse(_ json: [String: Any]) -> BufferGeometry {
        let data = json["data"] as? [String: Any] ?? [:]
        let isInstanced =
            (json["isInstancedBufferGeometry"] as? Bool ?? false)
            || (json["type"] as? String == "InstancedBufferGeometry")
        let geometry: BufferGeometry = isInstanced ? InstancedBufferGeometry() : BufferGeometry()

        if let instanceCount = JSONSupport.float(json["instanceCount"]),
            let instanced = geometry as? InstancedBufferGeometry
        {
            instanced.instanceCount = instanceCount
        }

        if let indexJSON = data["index"] as? [String: Any],
            let typedArray = loaderTypedArrayFromJSON(indexJSON, defaultKind: .uint16)
        {
            geometry.setIndex(BufferAttribute(typedArray, 1))
        }

        var interleavedBuffers: [String: InterleavedBuffer] = [:]

        func getInterleavedBuffer(_ uuid: String) -> InterleavedBuffer? {
            if let cached = interleavedBuffers[uuid] {
                return cached
            }
            guard let buffers = data["interleavedBuffers"] as? [String: Any],
                let bufferJSON = buffers[uuid] as? [String: Any]
            else {
                return nil
            }
            guard let bufferKey = bufferJSON["buffer"] as? String,
                let isa = loaderTypedArrayKind(bufferJSON["type"] as? String),
                let stride = JSONSupport.int(bufferJSON["stride"]),
                let words = JSONSupport.ints((data["arrayBuffers"] as? [String: Any])?[bufferKey])
            else {
                return nil
            }
            let array = loaderTypedArrayFromWords(
                words.map { UInt32(truncatingIfNeeded: $0) },
                kind: isa,
            )
            let interleaved = InterleavedBuffer(array, stride)
            if let usageValue = JSONSupport.int(bufferJSON["usage"]),
                let usage = Usage(rawValue: usageValue)
            {
                interleaved.setUsage(usage)
            }
            interleavedBuffers[uuid] = interleaved
            return interleaved
        }

        func makeAttribute(_ attributeJSON: [String: Any], allowInstanced: Bool) -> (any GeometryAttribute)? {
            let itemSize = JSONSupport.int(attributeJSON["itemSize"]) ?? 1
            let normalized = JSONSupport.bool(attributeJSON["normalized"]) ?? false
            let name = attributeJSON["name"] as? String

            if JSONSupport.bool(attributeJSON["isInterleavedBufferAttribute"]) ?? false {
                guard let uuid = attributeJSON["data"] as? String,
                    let buffer = getInterleavedBuffer(uuid)
                else {
                    return nil
                }
                let offset = JSONSupport.int(attributeJSON["offset"]) ?? 0
                let attribute = InterleavedBufferAttribute(buffer, itemSize, offset, normalized)
                if let name {
                    attribute.name = name
                }
                return attribute
            }

            guard let array = loaderTypedArrayFromJSON(attributeJSON) else {
                return nil
            }
            let isInstanced = allowInstanced && (JSONSupport.bool(attributeJSON["isInstancedBufferAttribute"]) ?? false)
            let attribute: BufferAttribute =
                isInstanced
                ? InstancedBufferAttribute(array, itemSize, normalized)
                : BufferAttribute(array, itemSize, normalized)
            if let name {
                attribute.name = name
            }
            if let usageValue = JSONSupport.int(attributeJSON["usage"]),
                let usage = Usage(rawValue: usageValue)
            {
                attribute.setUsage(usage)
            }
            if let gpuValue = JSONSupport.int(attributeJSON["gpuType"]),
                let gpuType = TextureDataType(rawValue: gpuValue)
            {
                attribute.gpuType = gpuType
            }
            return attribute
        }

        if let attributesJSON = data["attributes"] as? [String: Any] {
            for (key, value) in attributesJSON {
                guard let attributeJSON = value as? [String: Any],
                    let attribute = makeAttribute(attributeJSON, allowInstanced: true)
                else {
                    continue
                }
                geometry.setAttribute(key, attribute)
            }
        }

        if let morphJSON = data["morphAttributes"] as? [String: Any] {
            for (key, value) in morphJSON {
                guard let attributeArray = value as? [[String: Any]] else { continue }
                var attributes: [any GeometryAttribute] = []
                for attributeJSON in attributeArray {
                    if let attribute = makeAttribute(attributeJSON, allowInstanced: false) {
                        attributes.append(attribute)
                    }
                }
                geometry.morphAttributes[key] = attributes
            }
        }

        if JSONSupport.bool(data["morphTargetsRelative"]) ?? false {
            geometry.morphTargetsRelative = true
        }

        if let groupsJSON = (data["groups"] as? [[String: Any]])
            ?? (data["drawcalls"] as? [[String: Any]])
            ?? (data["offsets"] as? [[String: Any]])
        {
            for group in groupsJSON {
                let start = JSONSupport.int(group["start"]) ?? 0
                let count = JSONSupport.int(group["count"]) ?? 0
                let materialIndex = JSONSupport.int(group["materialIndex"]) ?? 0
                geometry.addGroup(start, count, materialIndex)
            }
        }

        if let sphereJSON = data["boundingSphere"] as? [String: Any] {
            let centerValues = JSONSupport.floats(sphereJSON["center"]) ?? []
            let center =
                centerValues.count >= 3
                ? Vector3(centerValues[0], centerValues[1], centerValues[2])
                : Vector3()
            let radius = JSONSupport.float(sphereJSON["radius"]) ?? 0
            geometry.boundingSphere = Sphere(center, radius)
        }

        if let uuid = json["uuid"] as? String {
            geometry.uuid = uuid
        }
        if let name = json["name"] as? String {
            geometry.name = name
        }
        if let userData = json["userData"] as? [String: Any] {
            geometry.userData = userData
        }

        return geometry
    }

    /// Parses a serialized geometry through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let json = data as? [String: Any] else { return nil }
        return parse(json)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((BufferGeometry) -> Void)?,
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
                    onError?(LoaderError("BufferGeometryLoader: Expected JSON text for \"\(url)\"."))
                    self.manager.itemError(url)
                    return
                }
                do {
                    let object = try JSONSerialization.jsonObject(with: Data(text.utf8), options: [.fragmentsAllowed])
                    guard let dictionary = object as? [String: Any] else {
                        throw LoaderError("BufferGeometryLoader: Expected a JSON object in \"\(url)\".")
                    }
                    onLoad?(self.parse(dictionary))
                } catch let error as LoaderError {
                    onError?(error)
                    self.manager.itemError(url)
                } catch {
                    onError?(
                        LoaderError(
                            "BufferGeometryLoader: Unable to parse JSON in \"\(url)\": \(error.localizedDescription)"
                        )
                    )
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }
}
