import Foundation
import ThreeMacros

/// Abstract base class for asset loaders.
///
/// ```js
/// const loader = new THREE.Loader();
/// loader.setPath( 'assets/' ).setCrossOrigin( 'anonymous' );
/// ```
///
/// ```swift
/// let loader = Loader()
/// loader.setPath("assets/").setCrossOrigin("anonymous")
/// ```
@MainActor
open class Loader {
    /// The default material name used by loaders.
    public static let DEFAULT_MATERIAL_NAME = "__DEFAULT"

    /// A progress payload reported while loading.
    ///
    /// ```js
    /// loader.load( 'model.glb', onLoad, ( event ) => console.log( event.loaded, event.total ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.glb", onLoad, { progress in print(progress.loaded, progress.total) })
    /// ```
    @ThreeMemberwiseInit
    public struct Progress: Sendable {
        @ThreeInit(default: 0)
        public var loaded: Double
        @ThreeInit(default: 0)
        public var total: Double
        @ThreeInit(default: false)
        public var lengthComputable: Bool
    }

    /// The loading manager used by this loader.
    public var manager: LoadingManager

    /// The cross-origin setting for requests.
    public var crossOrigin: String = "anonymous"

    /// Whether requests include credentials.
    public var withCredentials: Bool = false

    /// The base path from which the asset is loaded.
    public var path: String = ""

    /// The base path for dependent resources such as textures.
    public var resourcePath: String = ""

    /// Request headers sent with HTTP requests.
    public var requestHeader: [String: String] = [:]

    /// A request priority hint.
    public var priority: String = "auto"

    /// The HTTP cache mode for fetch-style requests.
    public var cache: String = "default"

    public init(_ manager: LoadingManager? = nil) {
        self.manager = manager ?? DefaultLoadingManager
    }

    /// Loads an asset from a URL. Concrete loaders override this method.
    open func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {}

    /// An asynchronous version of `load(_:_:_:_:)`.
    open func loadAsync(
        _ url: String,
        _ onProgress: ((Progress) -> Void)? = nil,
    ) async throws -> Any {
        throw LoaderNotImplementedError()
    }

    /// Parses loaded data. Concrete loaders override this method.
    open func parse(_ data: Any) -> Any? {
        nil
    }

    /// Sets the `crossOrigin` value.
    @discardableResult
    public func setCrossOrigin(_ crossOrigin: String) -> Self {
        self.crossOrigin = crossOrigin
        return self
    }

    /// Sets whether requests include credentials.
    @discardableResult
    public func setWithCredentials(_ value: Bool) -> Self {
        withCredentials = value
        return self
    }

    /// Sets the base path for assets.
    @discardableResult
    public func setPath(_ path: String) -> Self {
        self.path = path
        return self
    }

    /// Sets the base path for dependent resources.
    @discardableResult
    public func setResourcePath(_ resourcePath: String) -> Self {
        self.resourcePath = resourcePath
        return self
    }

    /// Sets request headers.
    @discardableResult
    public func setRequestHeader(_ requestHeader: [String: String]) -> Self {
        self.requestHeader = requestHeader
        return self
    }

    /// Sets the request priority hint.
    @discardableResult
    public func setPriority(_ value: String) -> Self {
        priority = value
        return self
    }

    /// Sets the HTTP cache mode.
    @discardableResult
    public func setCache(_ value: String) -> Self {
        cache = value
        return self
    }

    /// Cancels ongoing requests in concrete loaders.
    @discardableResult
    open func abort() -> Self {
        self
    }
}

struct LoaderNotImplementedError: Error {}
