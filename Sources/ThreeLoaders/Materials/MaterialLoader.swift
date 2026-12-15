import Foundation
import ThreeCore
import ThreeMaterials
import ThreeTextures

/// Loads materials from JSON.
///
/// The files are loaded through `FileLoader`, materials are created through the
/// `Materials` registry and custom geometry registration, and `textures` must be
/// injected with `setTextures(_:)` before parsing.
///
/// ```js
/// const loader = new THREE.MaterialLoader();
/// const material = await loader.loadAsync( 'material.json' );
/// ```
///
/// ```swift
/// let loader = MaterialLoader()
/// let material = try await loader.loadAsync("material.json") as? Material
/// ```
@MainActor
open class MaterialLoader: Loader {
    /// Textures referenced by material properties, keyed by UUID.
    public var textures: [String: Texture] = [:]

    private static var customMaterials: [String: Material.Type] = [:]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the texture dictionary used to resolve material texture UUIDs.
    ///
    /// ```js
    /// loader.setTextures( { 'texture-uuid': texture } );
    /// ```
    ///
    /// ```swift
    /// loader.setTextures(["texture-uuid": texture])
    /// ```
    @discardableResult
    public func setTextures(_ value: [String: Texture]) -> Self {
        textures = value
        return self
    }

    /// Starts loading a material from the given URL.
    ///
    /// ```js
    /// loader.load( 'material.json', ( material ) => console.log( material.type ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("material.json") { material in
    ///     print(material.type)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((Material) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { material in callback(material) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a material asynchronously.
    ///
    /// ```js
    /// const material = await loader.loadAsync( 'material.json' );
    /// ```
    ///
    /// ```swift
    /// let material = try await loader.loadAsync("material.json") as? Material
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Material?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { material in
                    result = material
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("MaterialLoader: No material was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses a serialized material JSON dictionary.
    ///
    /// ```js
    /// const material = loader.parse( json );
    /// ```
    ///
    /// ```swift
    /// let material = loader.parse(json)
    /// ```
    public func parse(_ json: [String: Any]) -> Material {
        let type = json["type"] as? String ?? "Material"
        let material = createMaterialFromType(type)
        material.fromJSON(json, textures: textures)
        return material
    }

    /// Parses a serialized material through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let json = data as? [String: Any] else { return nil }
        return parse(json)
    }

    /// Creates a material for the given Three.js type name.
    ///
    /// ```js
    /// const material = loader.createMaterialFromType( 'MeshStandardMaterial' );
    /// ```
    ///
    /// ```swift
    /// let material = loader.createMaterialFromType("MeshStandardMaterial")
    /// ```
    public func createMaterialFromType(_ type: String) -> Material {
        MaterialLoader.createMaterialFromType(type)
    }

    /// Creates a material for the given Three.js type name.
    ///
    /// ```js
    /// const material = THREE.MaterialLoader.createMaterialFromType( 'MeshBasicMaterial' );
    /// ```
    ///
    /// ```swift
    /// let material = MaterialLoader.createMaterialFromType("MeshBasicMaterial")
    /// ```
    public static func createMaterialFromType(_ type: String) -> Material {
        if let custom = customMaterials[type] {
            return custom.init()
        }
        if let material = Materials.create(type) {
            return material
        }
        return Material()
    }

    /// Registers a custom material type for deserialization.
    ///
    /// ```js
    /// THREE.MaterialLoader.registerMaterial( 'MyMaterial', MyMaterial );
    /// ```
    ///
    /// ```swift
    /// MaterialLoader.registerMaterial("MyMaterial", MyMaterial.self)
    /// ```
    public static func registerMaterial(_ type: String, _ materialClass: Material.Type) {
        customMaterials[type] = materialClass
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Material) -> Void)?,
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
                    onError?(LoaderError("MaterialLoader: Expected JSON text for \"\(url)\"."))
                    self.manager.itemError(url)
                    return
                }
                do {
                    let object = try JSONSerialization.jsonObject(with: Data(text.utf8), options: [.fragmentsAllowed])
                    guard let dictionary = object as? [String: Any] else {
                        throw LoaderError("MaterialLoader: Expected a JSON object in \"\(url)\".")
                    }
                    onLoad?(self.parse(dictionary))
                } catch let error as LoaderError {
                    onError?(error)
                    self.manager.itemError(url)
                } catch {
                    onError?(
                        LoaderError("MaterialLoader: Unable to parse JSON in \"\(url)\": \(error.localizedDescription)")
                    )
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }
}
