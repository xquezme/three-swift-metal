import Foundation
import ThreeCore
import ThreeMacros

/// Options passed to ``MaterialXLoader`` parsing methods.
@ThreeMemberwiseInit
public struct MaterialXLoaderOptions {
    /// Base path used for resource resolution.
    @ThreeInit(default: nil)
    public var path: String?
    /// Restricts translation to one material name.
    @ThreeInit(default: nil)
    public var materialName: String?
    /// Texture UV space, `"bottom-left"` or `"top-left"`.
    @ThreeInit(default: nil)
    public var uvSpace: String?
    /// Validates node interfaces before translation.
    @ThreeInit(default: nil)
    public var interfaceValidator: MaterialXInterfaceValidator?
    /// Resolves TSL nodes before the built-in library.
    @ThreeInit(default: nil)
    public var nodeResolver: MaterialXNodeResolver?
    /// Throws translation errors instead of only reporting them.
    @ThreeInit(default: true)
    public var throwOnErrors: Bool = true
    /// Optional archive resolver for `.mtlx.zip` resources.
    @ThreeInit(default: nil)
    public var archiveResolver: MaterialXArchiveURIResolver?
}

/// A loader for MaterialX documents and `.mtlx.zip` archives.
///
/// ```js
/// const loader = new MaterialXLoader().setPath( SAMPLE_PATH );
/// const { materials } = await loader.loadAsync( 'standard_surface_brass_tiled.mtlx' );
/// ```
///
/// ```swift
/// let loader = MaterialXLoader()
/// loader.setPath("materials/")
/// let result = try await loader.loadAsync("standard_surface_brass_tiled.mtlx")
/// ```
@MainActor
open class MaterialXLoader: Loader {
    private var archiveDisposer: (() -> Void)?

    /// Creates a MaterialX loader.
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Releases resources owned by the last loaded archive.
    ///
    /// ```js
    /// loader.dispose();
    /// ```
    ///
    /// ```swift
    /// loader.dispose()
    /// ```
    @discardableResult
    public func dispose() -> MaterialXLoader {
        archiveDisposer?()
        archiveDisposer = nil
        return self
    }

    /// Starts loading a MaterialX document from a URL.
    ///
    /// ```js
    /// loader.load( 'brass.mtlx', ( result ) => { console.log( result.materials ); } );
    /// ```
    ///
    /// ```swift
    /// loader.load("brass.mtlx") { result in print(result.materials) }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((MaterialXParseResult) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
        options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError, options: options)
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
            options: MaterialXLoaderOptions(),
        )
    }

    /// Loads a MaterialX document asynchronously.
    ///
    /// ```js
    /// const result = await loader.loadAsync( 'brass.mtlx' );
    /// ```
    ///
    /// ```swift
    /// let result = try await loader.loadAsync("brass.mtlx")
    /// ```
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)? = nil,
        options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
    ) async throws -> MaterialXParseResult {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<MaterialXParseResult, Error>) in
            startLoad(
                url,
                onLoad: { result in continuation.resume(returning: result) },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
                options: options,
            )
        }
    }

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadAsync(url, onProgress: onProgress, options: MaterialXLoaderOptions())
    }

    /// Parses raw MaterialX bytes or a `.mtlx.zip` archive.
    ///
    /// ```js
    /// const result = loader.parseBuffer( data, 'materials/brass.mtlx' );
    /// ```
    ///
    /// ```swift
    /// let result = try loader.parseBuffer(data, "materials/brass.mtlx")
    /// ```
    public func parseBuffer(
        _ data: Data,
        _ url: String = "",
        options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
    ) throws -> MaterialXParseResult {
        let parsed = try parseBufferInternal(data, url, options: options)
        try throwOnErrors(parsed.result, options: options)
        return parsed.result
    }

    /// Parses MaterialX text into materials and diagnostics.
    ///
    /// ```js
    /// const { materials, errors } = loader.parse( text );
    /// ```
    ///
    /// ```swift
    /// let result = try loader.parse(text)
    /// ```
    public func parse(
        _ text: String,
        options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
    ) throws -> MaterialXParseResult {
        let parsed = try parseTextInternal(text, options: options)
        try throwOnErrors(parsed.result, options: options)
        return parsed.result
    }

    open override func parse(_ data: Any) -> Any? {
        if let text = data as? String {
            return try? parse(text, options: MaterialXLoaderOptions())
        }
        if let data = data as? Data {
            return try? parseBuffer(data, "", options: MaterialXLoaderOptions())
        }
        return nil
    }

    private func resourcePath(_ url: String) -> String {
        if !path.isEmpty { return path }
        let index = url.lastIndex(of: "/")
        guard let index else { return "" }
        return String(url[...index])
    }

    private func parseBufferInternal(
        _ data: Data,
        _ url: String,
        options: MaterialXLoaderOptions,
    ) throws -> (document: MaterialXDocument, result: MaterialXParseResult) {
        dispose()
        var text: String
        var resolver: MaterialXArchiveURIResolver?
        if isZipBuffer(data) || url.lowercased().hasSuffix(".mtlx.zip") {
            let archive = try readMtlxArchive(data)
            text = archive.text
            let archiveResolver = createArchiveResolver(files: archive.files)
            resolver = { uri in
                guard let bytes = archiveResolver.resolve(uri) else { return nil }
                return "data:application/octet-stream;base64," + bytes.base64EncodedString()
            }
            archiveDisposer = { archiveResolver.dispose() }
        } else {
            guard let decoded = String(data: data, encoding: .utf8) else {
                throw LoaderError("MaterialXLoader: Document is not valid UTF-8.")
            }
            text = decoded
        }
        var resolvedOptions = options
        resolvedOptions.path = options.path ?? resourcePath(url)
        resolvedOptions.archiveResolver = options.archiveResolver ?? resolver
        return try parseTextInternal(text, options: resolvedOptions)
    }

    private func parseTextInternal(
        _ text: String,
        options: MaterialXLoaderOptions,
    ) throws -> (document: MaterialXDocument, result: MaterialXParseResult) {
        let log = MaterialXLog()
        let document = MaterialXDocument(
            manager: manager,
            path: options.path ?? path,
            log: log,
            archiveResolver: options.archiveResolver,
            uvSpace: options.uvSpace ?? "bottom-left",
        )
        document.imageLoader.setPriority(priority)
        document.imageLoader.setCache(cache)
        document.imageLoader.setCrossOrigin(crossOrigin)
        document.textureLoader.setPriority(priority)
        document.textureLoader.setCache(cache)
        document.textureLoader.setCrossOrigin(crossOrigin)
        document.textureLoader.setRequestHeader(requestHeader)
        document.textureLoader.setWithCredentials(withCredentials)
        let result = try document.parse(
            text,
            materialName: options.materialName,
            options: MaterialXParseOptions(
                interfaceValidator: options.interfaceValidator,
                nodeResolver: options.nodeResolver,
            ),
        )
        return (document, result)
    }

    private func throwOnErrors(_ result: MaterialXParseResult, options: MaterialXLoaderOptions) throws {
        guard options.throwOnErrors != false, !result.errors.isEmpty else { return }
        let details = result.errors.map(\.message).joined(separator: " ")
        throw LoaderError(
            "THREE.MaterialXLoader: MaterialX translation failed with \(result.errors.count) error(s). \(details)"
        )
    }

    private func startLoad(
        _ url: String,
        onLoad: ((MaterialXParseResult) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
        options: MaterialXLoaderOptions,
    ) {
        manager.itemStart(url)
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("MaterialXLoader: Expected binary data for \"\(url)\".")
                    (onError ?? { _ in })(error)
                    self.manager.itemError(url)
                    self.manager.itemEnd(url)
                    return
                }
                do {
                    let parsed = try self.parseBufferInternal(data, url, options: options)
                    let document = parsed.document
                    let log = document.log
                    Task { @MainActor in
                        await document.waitForResources()
                        var result = parsed.result
                        result.errors = log.errors
                        result.warnings = log.warnings
                        do {
                            try self.throwOnErrors(result, options: options)
                            onLoad?(result)
                            self.manager.itemEnd(url)
                        } catch {
                            (onError ?? { _ in })(error)
                            self.manager.itemError(url)
                            self.manager.itemEnd(url)
                        }
                    }
                } catch {
                    (onError ?? { _ in })(error)
                    self.manager.itemError(url)
                    self.manager.itemEnd(url)
                }
            },
            onProgress,
            { error in
                (onError ?? { _ in })(error)
                self.manager.itemError(url)
                self.manager.itemEnd(url)
            },
        )
    }
}
