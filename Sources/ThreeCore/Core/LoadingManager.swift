import Foundation

/// A cancellation signal for loader requests.
///
/// ```js
/// const signal = controller.signal;
/// console.log( signal.aborted );
/// ```
///
/// ```swift
/// let signal = controller.signal
/// print(signal.aborted)
/// ```
@MainActor
public final class AbortSignal {
    /// Whether the signal has been aborted.
    public private(set) var aborted: Bool = false

    /// Alias for `aborted`.
    public var isAborted: Bool { aborted }

    init() {}

    func abort() {
        aborted = true
    }
}

/// A controller that can abort loader requests.
///
/// ```js
/// const controller = new AbortController();
/// controller.abort();
/// ```
///
/// ```swift
/// let controller = AbortController()
/// controller.abort()
/// ```
@MainActor
public final class AbortController {
    /// The cancellation signal of this controller.
    public let signal = AbortSignal()

    public init() {}

    /// Aborts requests associated with the controller's signal.
    public func abort() {
        signal.abort()
    }
}

/// Tracks loaded and pending resources for loaders.
///
/// ```js
/// const manager = new THREE.LoadingManager();
/// manager.onLoad = () => console.log( 'Loading complete!' );
/// ```
///
/// ```swift
/// let manager = LoadingManager()
/// manager.onLoad = { print("Loading complete!") }
/// ```
@MainActor
public final class LoadingManager {
    private struct Handler {
        let regex: NSRegularExpression
        let loader: Loader
    }

    /// Called when an item starts loading.
    public var onStart: ((String, Int, Int) -> Void)?

    /// Called when all items have loaded.
    public var onLoad: (() -> Void)?

    /// Called when a single item has loaded.
    public var onProgress: ((String, Int, Int) -> Void)?

    /// Called when an error occurs.
    public var onError: ((String) -> Void)?

    private var isLoading = false
    private var itemsLoaded = 0
    private var itemsTotal = 0
    private var urlModifier: ((String) -> String)?
    private var handlers: [Handler] = []

    var _abortController: AbortController?

    public init(
        _ onLoad: (() -> Void)? = nil,
        _ onProgress: ((String, Int, Int) -> Void)? = nil,
        _ onError: ((String) -> Void)? = nil,
    ) {
        self.onLoad = onLoad
        self.onProgress = onProgress
        self.onError = onError
    }

    /// Called by a loader when an item starts loading.
    public func itemStart(_ url: String) {
        itemsTotal += 1

        if !isLoading {
            onStart?(url, itemsLoaded, itemsTotal)
        }

        isLoading = true
    }

    /// Called by a loader when an item finishes loading.
    public func itemEnd(_ url: String) {
        itemsLoaded += 1
        onProgress?(url, itemsLoaded, itemsTotal)

        if itemsLoaded == itemsTotal {
            isLoading = false
            onLoad?()
        }
    }

    /// Called by a loader when an item fails to load.
    public func itemError(_ url: String) {
        onError?(url)
    }

    /// Resolves a URL through the configured URL modifier.
    public func resolveURL(_ url: String) -> String {
        let normalized = url.precomposedStringWithCanonicalMapping
        if let urlModifier {
            return urlModifier(normalized)
        }
        return normalized
    }

    /// Sets a callback that transforms resource URLs before requests.
    @discardableResult
    public func setURLModifier(_ transform: @escaping (String) -> String) -> Self {
        urlModifier = transform
        return self
    }

    /// Registers a loader for file names matching the given regular expression.
    @discardableResult
    public func addHandler(_ regex: NSRegularExpression, _ loader: Loader) -> Self {
        handlers.append(Handler(regex: regex, loader: loader))
        return self
    }

    /// Removes the handler registered for the given regular expression.
    @discardableResult
    public func removeHandler(_ regex: NSRegularExpression) -> Self {
        if let index = handlers.firstIndex(where: { $0.regex === regex }) {
            handlers.remove(at: index)
        }
        return self
    }

    /// Returns the registered loader for the given file name, or `nil`.
    public func getHandler(_ file: String) -> Loader? {
        let range = NSRange(location: 0, length: (file as NSString).length)
        for handler in handlers where handler.regex.firstMatch(in: file, options: [], range: range) != nil {
            return handler.loader
        }
        return nil
    }

    /// Lazily creates the abort controller used by loaders sharing this manager.
    public var abortController: AbortController {
        if _abortController == nil {
            _abortController = AbortController()
        }
        return _abortController!
    }

    /// Aborts ongoing requests and resets the abort controller.
    @discardableResult
    public func abort() -> Self {
        abortController.abort()
        _abortController = nil
        return self
    }
}

/// The global default loading manager.
@MainActor
public let DefaultLoadingManager = LoadingManager()
