import Foundation
import ThreeCore

/// Loads arbitrary resources from local files or HTTP(S) endpoints.
///
/// `FileLoader` replaces the browser Fetch API with `URLSession` and Foundation
/// file reads. It supports response types `""`/`"text"`, `"arraybuffer"`,
/// `"json"`, and `"blob"` (mapped to `Data`). `"document"` is not available
/// without a DOM.
///
/// ```js
/// const loader = new THREE.FileLoader();
/// const data = await loader.loadAsync( 'example.txt' );
/// ```
///
/// ```swift
/// let loader = FileLoader()
/// let data = try await loader.loadAsync("example.txt") as? String
/// ```
@MainActor
open class FileLoader: Loader {
    /// The expected MIME type used to select a text encoding.
    public var mimeType: String = ""

    /// The expected response type.
    ///
    /// Supported values are `""`, `"text"`, `"arraybuffer"`, `"json"`, and
    /// `"blob"`. `"document"` is reported as not applicable.
    public var responseType: String = ""

    private struct PendingRequest {
        let onLoad: ((Any) -> Void)?
        let onProgress: ((Loader.Progress) -> Void)?
        let onError: ((Error) -> Void)?
    }

    private var pending: [String: [PendingRequest]] = [:]
    private var tasks: [String: Task<Void, Never>] = [:]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading the given URL and passes the decoded response to `onLoad`.
    ///
    /// ```js
    /// loader.load( 'example.txt', ( text ) => console.log( text ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("example.txt") { text in
    ///     print(text as? String ?? "")
    /// }
    /// ```
    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let combined = path + url
        let resolved = manager.resolveURL(combined)
        let cacheKey = "file:\(resolved)"

        if let cached = Cache.get(cacheKey) {
            manager.itemStart(resolved)
            let manager = manager
            Task { @MainActor in
                onLoad?(cached)
                manager.itemEnd(resolved)
            }
            return
        }

        let request = PendingRequest(onLoad: onLoad, onProgress: onProgress, onError: onError)
        if pending[resolved] != nil {
            pending[resolved]?.append(request)
            return
        }
        pending[resolved] = [request]
        manager.itemStart(resolved)

        guard let resourceURL = LoaderNetworking.url(from: resolved) else {
            let callbacks = pending.removeValue(forKey: resolved) ?? []
            for callback in callbacks {
                callback.onError?(LoaderError("FileLoader: Invalid URL \"\(resolved)\"."))
            }
            manager.itemError(resolved)
            manager.itemEnd(resolved)
            return
        }

        let responseType = self.responseType
        let mimeType = self.mimeType
        let headers = self.requestHeader
        let withCredentials = self.withCredentials
        let cacheMode = self.cache
        let priority = self.priority
        let manager = self.manager

        tasks[resolved] = Task { @MainActor in
            do {
                let fetched = try await LoaderNetworking.fetchData(
                    resourceURL,
                    requestHeader: headers,
                    withCredentials: withCredentials,
                    cache: cacheMode,
                    priority: priority,
                )
                let value = try FileLoader.decode(
                    fetched.data,
                    responseType: responseType,
                    mimeType: mimeType,
                )
                Cache.add(cacheKey, value)
                let callbacks = self.pending.removeValue(forKey: resolved) ?? []
                self.tasks.removeValue(forKey: resolved)
                let total = fetched.expectedLength ?? 0
                let progress = Loader.Progress(
                    loaded: Double(fetched.data.count),
                    total: Double(total),
                    lengthComputable: total != 0,
                )
                for callback in callbacks {
                    callback.onProgress?(progress)
                    callback.onLoad?(value)
                }
                manager.itemEnd(resolved)
            } catch {
                let callbacks = self.pending.removeValue(forKey: resolved) ?? []
                self.tasks.removeValue(forKey: resolved)
                for callback in callbacks {
                    callback.onError?(error)
                }
                self.manager.itemError(resolved)
                self.manager.itemEnd(resolved)
            }
        }
    }

    /// Loads the given URL asynchronously and returns the decoded response.
    ///
    /// ```js
    /// const text = await loader.loadAsync( 'example.txt', onProgress );
    /// ```
    ///
    /// ```swift
    /// let text = try await loader.loadAsync("example.txt") as? String
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Any?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            load(
                url,
                { value in
                    result = value
                    continuation.resume()
                },
                onProgress,
                { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("FileLoader: No result was produced for \"\(url)\".")
        }
        return result
    }

    /// Sets the expected response type.
    ///
    /// ```js
    /// loader.setResponseType( 'arraybuffer' );
    /// ```
    ///
    /// ```swift
    /// loader.setResponseType("arraybuffer")
    /// ```
    @discardableResult
    public func setResponseType(_ value: String) -> Self {
        responseType = value
        return self
    }

    /// Sets the expected MIME type of the loaded file.
    ///
    /// ```js
    /// loader.setMimeType( 'text/plain; charset=utf-8' );
    /// ```
    ///
    /// ```swift
    /// loader.setMimeType("text/plain; charset=utf-8")
    /// ```
    @discardableResult
    public func setMimeType(_ value: String) -> Self {
        mimeType = value
        return self
    }

    /// Aborts ongoing requests.
    ///
    /// ```js
    /// loader.abort();
    /// ```
    ///
    /// ```swift
    /// loader.abort()
    /// ```
    @discardableResult
    open override func abort() -> Self {
        for task in tasks.values {
            task.cancel()
        }
        return self
    }

    nonisolated static func decode(_ data: Data, responseType: String, mimeType: String) throws -> Any {
        switch responseType {
        case "arraybuffer", "blob":
            return data
        case "json":
            do {
                return try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            } catch {
                throw LoaderError("FileLoader: Unable to parse JSON response: \(error.localizedDescription)")
            }
        case "document":
            throw LoaderError("FileLoader: responseType \"document\" is not applicable on Apple platforms.")
        default:
            return LoaderUtils.decodeText(data, mimeType)
        }
    }
}
