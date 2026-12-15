import Foundation
import ThreeAnimation
import ThreeCore
import ThreeObjects

/// An error raised while parsing a glTF or GLB asset.
///
/// ```js
/// try {
///   const gltf = await loader.parseAsync( data, path );
/// } catch ( error ) {
///   console.error( error.message );
/// }
/// ```
///
/// ```swift
/// do {
///     let gltf = try await loader.parseAsync(data, path)
/// } catch {
///     print(error.localizedDescription)
/// }
/// ```
public enum GLTFError: Error, LocalizedError, Sendable, Equatable {
    /// The container header, version, length, or chunk layout is invalid.
    case invalidContainer(String)

    /// The asset declares an unsupported glTF or GLB version.
    case unsupportedVersion(String)

    /// The JSON payload could not be decoded or parsed.
    case malformedJSON(String)

    /// A referenced external resource could not be loaded.
    case missingResource(String)

    /// A glTF structure or numeric range is malformed or incomplete.
    case invalidData(String)

    /// An extension is required but not supported by this loader.
    case unsupportedExtension(String)

    /// A feature is present in the asset but not implemented by this loader.
    case unsupportedFeature(String)

    /// Image bytes could not be decoded into an image source.
    case imageDecodingFailed(String)

    /// A human-readable description of the error.
    public var message: String {
        switch self {
        case .invalidContainer(let detail):
            return "GLTFLoader: \(detail)"
        case .unsupportedVersion(let detail):
            return "GLTFLoader: \(detail)"
        case .malformedJSON(let detail):
            return "GLTFLoader: \(detail)"
        case .missingResource(let detail):
            return "GLTFLoader: \(detail)"
        case .invalidData(let detail):
            return "GLTFLoader: \(detail)"
        case .unsupportedExtension(let name):
            return "GLTFLoader: Unsupported extension \"\(name)\"."
        case .unsupportedFeature(let detail):
            return "GLTFLoader: \(detail)"
        case .imageDecodingFailed(let detail):
            return "GLTFLoader: \(detail)"
        }
    }

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

/// The result of loading a glTF 2.0 asset.
///
/// The `scene` property is the selected scene (or an empty group when the asset
/// has no scenes). `scenes`, `cameras`, and `animations` contain every entry
/// defined by the asset.
///
/// ```js
/// const gltf = await loader.loadAsync( 'models/gltf/duck/duck.gltf' );
/// scene.add( gltf.scene );
/// const clips = gltf.animations;
/// ```
///
/// ```swift
/// let gltf = try await loader.loadAsync("models/gltf/duck/duck.gltf")
/// scene.add(gltf.scene)
/// let clips = gltf.animations
/// ```
@MainActor
public final class GLTF {
    /// The default scene selected by the asset, or an empty group when none is defined.
    public let scene: Group

    /// All scenes defined by the asset.
    public let scenes: [Group]

    /// All cameras defined by the asset.
    public let cameras: [Camera]

    /// All animation clips defined by the asset.
    public let animations: [AnimationClip]

    /// The raw `asset` metadata object from the glTF JSON.
    public let asset: [String: Any]

    /// The parser that produced this result.
    public let parser: GLTFParser

    /// Additional data attached to the asset, including `extras` and unknown extensions.
    public var userData: [String: Any]

    init(
        scene: Group,
        scenes: [Group],
        cameras: [Camera],
        animations: [AnimationClip],
        asset: [String: Any],
        parser: GLTFParser,
        userData: [String: Any],
    ) {
        self.scene = scene
        self.scenes = scenes
        self.cameras = cameras
        self.animations = animations
        self.asset = asset
        self.parser = parser
        self.userData = userData
    }
}

/// A loader for the glTF 2.0 asset format.
///
/// `GLTFLoader` accepts JSON `.gltf` files and binary `.glb` containers. It
/// supports embedded data URIs, GLB binary chunks, and external buffers and
/// images resolved relative to the supplied path or `resourcePath`. Meshes,
/// PBR materials, textures, cameras, punctual lights, skins, and animations are
/// converted into ThreeSwift scene objects.
///
/// Supported extensions are `KHR_materials_unlit`,
/// `KHR_materials_emissive_strength`, `KHR_texture_transform`,
/// `KHR_lights_punctual`, and `KHR_mesh_quantization`.
/// `KHR_draco_mesh_compression`, `EXT_meshopt_compression`, and
/// `KHR_texture_basisu` use decoders supplied with `setDRACOLoader(_:)`,
/// `setMeshoptDecoder(_:)`, and `setKTX2Loader(_:)`; required extensions
/// without a configured decoder fail with `GLTFError.unsupportedExtension`.
///
/// ```js
/// const loader = new GLTFLoader();
/// const gltf = await loader.loadAsync( 'models/gltf/duck/duck.gltf' );
/// scene.add( gltf.scene );
/// ```
///
/// ```swift
/// let loader = GLTFLoader()
/// let gltf = try await loader.loadAsync("models/gltf/duck/duck.gltf")
/// scene.add(gltf.scene)
/// ```
@MainActor
open class GLTFLoader: Loader {
    /// The Draco loader used for `KHR_draco_mesh_compression` primitives.
    public var dracoLoader: DRACOLoader?

    /// The KTX2 loader used for `KHR_texture_basisu` textures.
    public var ktx2Loader: KTX2Loader?

    /// The meshoptimizer decoder used for `EXT_meshopt_compression` buffer views.
    public var meshoptDecoder: MeshoptDecoder?

    private var extensionFactories: [(GLTFParser) -> any GLTFLoaderExtension] = []

    /// Registers a glTF loader extension plugin.
    ///
    /// ```js
    /// loader.register( ( parser ) => new GLTFGaussianSplatLoaderExtension( parser ) );
    /// ```
    ///
    /// ```swift
    /// loader.register { parser in GLTFGaussianSplatLoaderExtension(parser: parser) }
    /// ```
    @discardableResult
    public func register(
        _ factory: @escaping (GLTFParser) -> any GLTFLoaderExtension
    ) -> Self {
        extensionFactories.append(factory)
        return self
    }

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the Draco loader used for compressed mesh primitives.
    ///
    /// ```js
    /// loader.setDRACOLoader( dracoLoader );
    /// ```
    ///
    /// ```swift
    /// loader.setDRACOLoader(dracoLoader)
    /// ```
    @discardableResult
    public func setDRACOLoader(_ dracoLoader: DRACOLoader?) -> Self {
        self.dracoLoader = dracoLoader
        return self
    }

    /// Sets the KTX2 loader used for Basis texture extensions.
    ///
    /// ```js
    /// loader.setKTX2Loader( ktx2Loader );
    /// ```
    ///
    /// ```swift
    /// loader.setKTX2Loader(ktx2Loader)
    /// ```
    @discardableResult
    public func setKTX2Loader(_ ktx2Loader: KTX2Loader?) -> Self {
        self.ktx2Loader = ktx2Loader
        return self
    }

    /// Sets the meshoptimizer decoder used for compressed buffer views.
    ///
    /// ```js
    /// loader.setMeshoptDecoder( MeshoptDecoder );
    /// ```
    ///
    /// ```swift
    /// loader.setMeshoptDecoder(MeshoptDecoder.shared)
    /// ```
    @discardableResult
    public func setMeshoptDecoder(_ meshoptDecoder: MeshoptDecoder?) -> Self {
        self.meshoptDecoder = meshoptDecoder
        return self
    }

    /// Starts loading a glTF asset from the given URL.
    ///
    /// ```js
    /// loader.load( 'models/duck.gltf', ( gltf ) => scene.add( gltf.scene ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("models/duck.gltf") { gltf in
    ///     scene.add(gltf.scene)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((GLTF) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { gltf in callback(gltf) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a glTF asset asynchronously through the untyped loader interface.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadGLTFAsync(url, onProgress: onProgress)
    }

    /// Loads a glTF asset asynchronously.
    ///
    /// ```js
    /// const gltf = await loader.loadAsync( 'models/duck.gltf' );
    /// scene.add( gltf.scene );
    /// ```
    ///
    /// ```swift
    /// let gltf = try await loader.loadAsync("models/duck.gltf")
    /// scene.add(gltf.scene)
    /// ```
    public func loadAsync(_ url: String) async throws -> GLTF {
        try await loadGLTFAsync(url, onProgress: nil)
    }

    /// Loads a glTF asset asynchronously while reporting progress.
    ///
    /// ```js
    /// const gltf = await loader.loadAsync( 'models/duck.gltf', onProgress );
    /// ```
    ///
    /// ```swift
    /// let gltf = try await loader.loadAsync("models/duck.gltf", onProgress: { progress in
    ///     print(progress.loaded, progress.total)
    /// })
    /// ```
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> GLTF {
        try await loadGLTFAsync(url, onProgress: onProgress)
    }

    /// Parses glTF or GLB data and delivers the result through callbacks.
    ///
    /// ```js
    /// loader.parse( arrayBuffer, 'models/', ( gltf ) => scene.add( gltf.scene ), onError );
    /// ```
    ///
    /// ```swift
    /// loader.parse(data, "models/", onLoad: { gltf in
    ///     scene.add(gltf.scene)
    /// }, onError: { error in
    ///     print(error.localizedDescription)
    /// })
    /// ```
    public func parse(
        _ data: Data,
        _ path: String = "",
        onLoad: @escaping (GLTF) -> Void,
        onError: @escaping (Error) -> Void,
    ) {
        let container: GLTFContainer.Result
        do {
            container = try GLTFContainer.parse(data)
        } catch {
            onError(error)
            return
        }

        let resolvedPath = path.isEmpty ? resourcePath : path
        let parser = makeParser(json: container.json, path: resolvedPath, binaryChunk: container.binaryChunk)
        Task { @MainActor in
            do {
                let gltf = try await parser.parse()
                onLoad(gltf)
            } catch {
                onError(error)
            }
        }
    }

    /// Parses glTF or GLB data and delivers the result through callbacks.
    ///
    /// ```js
    /// loader.parse( arrayBuffer, 'models/', ( gltf ) => scene.add( gltf.scene ), onError );
    /// ```
    ///
    /// ```swift
    /// loader.parse(data, path: "models/", onLoad: { gltf in
    ///     scene.add(gltf.scene)
    /// }, onError: { error in
    ///     print(error.localizedDescription)
    /// })
    /// ```
    public func parse(
        _ data: Data,
        path: String,
        onLoad: @escaping (GLTF) -> Void,
        onError: @escaping (Error) -> Void,
    ) {
        parse(data, path, onLoad: onLoad, onError: onError)
    }

    /// Parses glTF or GLB data asynchronously.
    ///
    /// ```js
    /// const gltf = await loader.parseAsync( arrayBuffer, 'models/' );
    /// ```
    ///
    /// ```swift
    /// let gltf = try await loader.parseAsync(data, "models/")
    /// ```
    public func parseAsync(_ data: Data, _ path: String = "") async throws -> GLTF {
        let container = try GLTFContainer.parse(data)
        let resolvedPath = path.isEmpty ? resourcePath : path
        let parser = makeParser(json: container.json, path: resolvedPath, binaryChunk: container.binaryChunk)
        return try await parser.parse()
    }

    /// Parses glTF or GLB data asynchronously.
    ///
    /// ```js
    /// const gltf = await loader.parseAsync( arrayBuffer, 'models/' );
    /// ```
    ///
    /// ```swift
    /// let gltf = try await loader.parseAsync(data, path: "models/")
    /// ```
    public func parseAsync(_ data: Data, path: String) async throws -> GLTF {
        try await parseAsync(data, path)
    }

    private func makeParser(
        json: [String: Any],
        path: String,
        binaryChunk: Data?,
    ) -> GLTFParser {
        let parser = GLTFParser(
            json: json,
            path: path,
            binaryChunk: binaryChunk,
            manager: manager,
            crossOrigin: crossOrigin,
            requestHeader: requestHeader,
            withCredentials: withCredentials,
            priority: priority,
            cache: cache,
            dracoLoader: dracoLoader,
            ktx2Loader: ktx2Loader,
            meshoptDecoder: meshoptDecoder,
        )
        for factory in extensionFactories {
            parser.loaderExtensions.append(factory(parser))
        }
        return parser
    }

    private func resourcePath(for url: String) -> String {
        if !resourcePath.isEmpty {
            return resourcePath
        }
        if !path.isEmpty {
            let relativeUrl = LoaderUtils.extractUrlBase(url)
            return LoaderUtils.resolveURL(relativeUrl, path)
        }
        return LoaderUtils.extractUrlBase(url)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((GLTF) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let targetResourcePath = resourcePath(for: url)
        manager.itemStart(url)

        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)

        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = GLTFError.invalidData("Expected glTF binary data for \"\(url)\".")
                    self.failLoad(url, onError, error)
                    return
                }
                self.parse(
                    data,
                    targetResourcePath,
                    onLoad: { gltf in
                        onLoad?(gltf)
                        self.manager.itemEnd(url)
                    },
                    onError: { error in
                        self.failLoad(url, onError, error)
                    },
                )
            },
            onProgress,
            { error in
                self.failLoad(url, onError, error)
            },
        )
    }

    private func failLoad(_ url: String, _ onError: ((Error) -> Void)?, _ error: Error) {
        onError?(error)
        manager.itemError(url)
        manager.itemEnd(url)
    }

    private func loadGLTFAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> GLTF {
        var result: GLTF?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { gltf in
                    result = gltf
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw GLTFError.invalidData("No glTF result was produced for \"\(url)\".")
        }
        return result
    }
}
