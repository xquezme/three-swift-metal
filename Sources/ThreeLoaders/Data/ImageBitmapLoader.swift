import CoreGraphics
import Foundation
import ImageIO
import ThreeCore
import ThreeMacros
import ThreeTextures

/// Options configuring how an image bitmap is decoded.
///
/// This mirrors the `options` object accepted by the browser `createImageBitmap`
/// API. Native decoding applies `resizeWidth`/`resizeHeight` through ImageIO
/// thumbnails and `imageOrientation: "flipY"` by flipping the decoded image.
/// `premultiplyAlpha` and `colorSpaceConversion` are retained for translation
/// but do not alter CoreGraphics pixel storage.
///
/// ```js
/// const loader = new THREE.ImageBitmapLoader();
/// loader.setOptions( { premultiplyAlpha: 'none', resizeWidth: 128 } );
/// ```
///
/// ```swift
/// let loader = ImageBitmapLoader()
/// loader.setOptions(ImageBitmapOptions(premultiplyAlpha: "none", resizeWidth: 128))
/// ```
@ThreeMemberwiseInit
public struct ImageBitmapOptions: Sendable, Equatable {
    /// The image orientation hint.
    @ThreeInit(default: nil)
    public var imageOrientation: String?

    /// The alpha premultiplication hint.
    @ThreeInit(default: "none")
    public var premultiplyAlpha: String?

    /// The color-space conversion hint.
    @ThreeInit(default: nil)
    public var colorSpaceConversion: String?

    /// The target decode width.
    @ThreeInit(default: nil)
    public var resizeWidth: Int?

    /// The target decode height.
    @ThreeInit(default: nil)
    public var resizeHeight: Int?

    /// The decoder quality hint.
    @ThreeInit(default: nil)
    public var resizeQuality: String?

    var thumbnailMaxPixelSize: Int? {
        let width = resizeWidth ?? 0
        let height = resizeHeight ?? 0
        let maximum = max(width, height)
        return maximum > 0 ? maximum : nil
    }
}

/// Loads images asynchronously into `ImageSource` values.
///
/// The browser `createImageBitmap()` pathway is replaced with `ImageIO` and
/// `CoreGraphics`. The result is an `ImageSource` wrapping a `CGImage`.
///
/// ```js
/// const loader = new THREE.ImageBitmapLoader();
/// loader.setOptions( { imageOrientation: 'flipY' } );
/// const imageBitmap = await loader.loadAsync( 'image.png' );
/// const texture = new THREE.Texture( imageBitmap );
/// ```
///
/// ```swift
/// let loader = ImageBitmapLoader()
/// loader.setOptions(ImageBitmapOptions(imageOrientation: "flipY"))
/// let imageBitmap = try await loader.loadAsync("image.png") as? ImageSource
/// let texture = Texture(imageBitmap)
/// ```
@MainActor
@ThreeFlag("isImageBitmapLoader")
open class ImageBitmapLoader: Loader {
    /// Options applied while decoding the image.
    public var options: ImageBitmapOptions = ImageBitmapOptions()

    private struct PendingRequest {
        let onLoad: ((ImageSource) -> Void)?
        let onError: ((Error) -> Void)?
        let manager: LoadingManager
        let url: String
    }

    private static var sharedPending: [String: [PendingRequest]] = [:]
    private var tasks: [String: Task<Void, Never>] = [:]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the image decoding options.
    ///
    /// ```js
    /// loader.setOptions( { premultiplyAlpha: 'none' } );
    /// ```
    ///
    /// ```swift
    /// loader.setOptions(ImageBitmapOptions(premultiplyAlpha: "none"))
    /// ```
    @discardableResult
    public func setOptions(_ options: ImageBitmapOptions) -> Self {
        self.options = options
        return self
    }

    /// Starts loading the image bitmap at the given URL.
    ///
    /// ```js
    /// loader.load( 'image.png', ( imageBitmap ) => console.log( imageBitmap ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { imageBitmap in
    ///     print(imageBitmap.size.width)
    /// }
    /// ```
    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { image in callback(image) } },
            onError: onError,
        )
    }

    /// Starts loading the image bitmap at the given URL and delivers an `ImageSource`.
    ///
    /// ```js
    /// loader.load( 'image.png', ( imageBitmap ) => console.log( imageBitmap ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { imageBitmap in
    ///     print(imageBitmap.size.width, imageBitmap.size.height)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((ImageSource) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onError: onError)
    }

    /// Loads the image bitmap at the given URL asynchronously.
    ///
    /// ```js
    /// const imageBitmap = await loader.loadAsync( 'image.png' );
    /// ```
    ///
    /// ```swift
    /// let imageBitmap = try await loader.loadAsync("image.png") as? ImageSource
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: ImageSource?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { image in
                    result = image
                    continuation.resume()
                },
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("ImageBitmapLoader: No image bitmap was decoded for \"\(url)\".")
        }
        return result
    }

    /// Aborts ongoing fetch requests.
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

    private func startLoad(
        _ url: String,
        onLoad: ((ImageSource) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let combined = path + url
        let resolved = manager.resolveURL(combined)
        let cacheKey = "image-bitmap:\(resolved)"
        let cacheEnabled = Cache.enabled

        if let cached = Cache.get(cacheKey) as? ImageSource {
            manager.itemStart(resolved)
            let manager = manager
            Task { @MainActor in
                onLoad?(cached)
                manager.itemEnd(resolved)
            }
            return
        }

        let request = PendingRequest(
            onLoad: onLoad,
            onError: onError,
            manager: manager,
            url: resolved,
        )

        if cacheEnabled {
            if ImageBitmapLoader.sharedPending[cacheKey] != nil {
                ImageBitmapLoader.sharedPending[cacheKey]?.append(request)
                manager.itemStart(resolved)
                return
            }
            ImageBitmapLoader.sharedPending[cacheKey] = [request]
        }
        manager.itemStart(resolved)

        guard let resourceURL = LoaderNetworking.url(from: resolved) else {
            finishFailure(
                cacheKey: cacheKey,
                resolved: resolved,
                error: LoaderError("ImageBitmapLoader: Invalid URL \"\(resolved)\"."),
                cacheEnabled: cacheEnabled,
                onError: onError,
            )
            return
        }

        let headers = requestHeader
        let withCredentials = withCredentials
        let cacheMode = cache
        let priority = priority
        let options = self.options

        tasks[resolved] = Task { @MainActor in
            do {
                let fetched = try await LoaderNetworking.fetchData(
                    resourceURL,
                    requestHeader: headers,
                    withCredentials: withCredentials,
                    cache: cacheMode,
                    priority: priority,
                )
                let image = try ImageLoader.decodeImageSource(data: fetched.data, options: options)
                Cache.add(cacheKey, image)
                self.tasks.removeValue(forKey: resolved)
                if cacheEnabled {
                    let callbacks = ImageBitmapLoader.sharedPending.removeValue(forKey: cacheKey) ?? []
                    for callback in callbacks {
                        callback.onLoad?(image)
                        callback.manager.itemEnd(callback.url)
                    }
                } else {
                    onLoad?(image)
                    self.manager.itemEnd(resolved)
                }
            } catch {
                self.tasks.removeValue(forKey: resolved)
                if cacheEnabled {
                    Cache.remove(cacheKey)
                    let callbacks = ImageBitmapLoader.sharedPending.removeValue(forKey: cacheKey) ?? []
                    for callback in callbacks {
                        callback.onError?(error)
                        callback.manager.itemError(callback.url)
                        callback.manager.itemEnd(callback.url)
                    }
                } else {
                    onError?(error)
                    self.manager.itemError(resolved)
                    self.manager.itemEnd(resolved)
                }
            }
        }
    }

    private func finishFailure(
        cacheKey: String,
        resolved: String,
        error: Error,
        cacheEnabled: Bool,
        onError: ((Error) -> Void)?,
    ) {
        tasks.removeValue(forKey: resolved)
        if cacheEnabled {
            let callbacks = ImageBitmapLoader.sharedPending.removeValue(forKey: cacheKey) ?? []
            for callback in callbacks {
                callback.onError?(error)
                callback.manager.itemError(callback.url)
                callback.manager.itemEnd(callback.url)
            }
        } else {
            onError?(error)
            manager.itemError(resolved)
            manager.itemEnd(resolved)
        }
    }
}
