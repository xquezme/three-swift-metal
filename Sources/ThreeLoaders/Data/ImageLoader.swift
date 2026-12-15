import CoreGraphics
import Foundation
import ImageIO
import ThreeCore
import ThreeTextures

/// Loads images from URLs or local files and decodes them into `ImageSource` values.
///
/// The browser `HTMLImageElement` pathway is replaced with `ImageIO` and
/// `CoreGraphics`. The loaded image is an `ImageSource` wrapping a `CGImage`.
///
/// ```js
/// const loader = new THREE.ImageLoader();
/// const image = await loader.loadAsync( 'image.png' );
/// ```
///
/// ```swift
/// let loader = ImageLoader()
/// let image = try await loader.loadAsync("image.png") as? ImageSource
/// ```
@MainActor
open class ImageLoader: Loader {
    private struct PendingRequest {
        let onLoad: ((ImageSource) -> Void)?
        let onError: ((Error) -> Void)?
    }

    private var pending: [String: [PendingRequest]] = [:]
    private var tasks: [String: Task<Void, Never>] = [:]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading the image at the given URL.
    ///
    /// Progress events are not supported by `ImageLoader`, matching Three.js.
    ///
    /// ```js
    /// loader.load( 'image.png', ( image ) => console.log( image.width ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { image in
    ///     print(image.size.width)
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

    /// Starts loading the image at the given URL and delivers an `ImageSource`.
    ///
    /// ```js
    /// loader.load( 'image.png', ( image ) => console.log( image ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("image.png") { image in
    ///     print(image.size.width, image.size.height)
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

    /// Loads the image at the given URL asynchronously.
    ///
    /// ```js
    /// const image = await loader.loadAsync( 'image.png' );
    /// ```
    ///
    /// ```swift
    /// let image = try await loader.loadAsync("image.png") as? ImageSource
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadImageAsync(url, onProgress: onProgress)
    }

    func loadImageAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> ImageSource {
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
            throw LoaderError("ImageLoader: No image was decoded for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((ImageSource) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let combined = path + url
        let resolved = manager.resolveURL(combined)
        let cacheKey = "image:\(resolved)"

        if let cached = Cache.get(cacheKey) as? ImageSource {
            manager.itemStart(resolved)
            let manager = manager
            Task { @MainActor in
                onLoad?(cached)
                manager.itemEnd(resolved)
            }
            return
        }

        let request = PendingRequest(onLoad: onLoad, onError: onError)
        if pending[resolved] != nil {
            pending[resolved]?.append(request)
            return
        }
        pending[resolved] = [request]
        manager.itemStart(resolved)

        guard let resourceURL = LoaderNetworking.url(from: resolved) else {
            finishFailure(
                resolved: resolved,
                error: LoaderError("ImageLoader: Invalid URL \"\(resolved)\"."),
            )
            return
        }

        let headers = requestHeader
        let withCredentials = withCredentials
        let cacheMode = cache
        let priority = priority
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
                let image = try ImageLoader.decodeImageSource(data: fetched.data)
                Cache.add(cacheKey, image)
                self.tasks.removeValue(forKey: resolved)
                let callbacks = self.pending.removeValue(forKey: resolved) ?? []
                for callback in callbacks {
                    callback.onLoad?(image)
                }
                manager.itemEnd(resolved)
            } catch {
                self.tasks.removeValue(forKey: resolved)
                let callbacks = self.pending.removeValue(forKey: resolved) ?? []
                for callback in callbacks {
                    callback.onError?(error)
                }
                self.manager.itemError(resolved)
                self.manager.itemEnd(resolved)
            }
        }
    }

    private func finishFailure(resolved: String, error: Error) {
        tasks.removeValue(forKey: resolved)
        let callbacks = pending.removeValue(forKey: resolved) ?? []
        for callback in callbacks {
            callback.onError?(error)
        }
        manager.itemError(resolved)
        manager.itemEnd(resolved)
    }

    static func decodeImageSource(data: Data, options: ImageBitmapOptions? = nil) throws -> ImageSource {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            throw LoaderError("ImageLoader: Unable to decode image data.")
        }

        var imageOptions: [CFString: Any] = [
            kCGImageSourceShouldCacheImmediately: true
        ]

        var image: CGImage?
        if let options,
            let maxPixelSize = options.thumbnailMaxPixelSize,
            maxPixelSize > 0
        {
            imageOptions[kCGImageSourceCreateThumbnailFromImageAlways] = true
            imageOptions[kCGImageSourceCreateThumbnailWithTransform] = true
            imageOptions[kCGImageSourceThumbnailMaxPixelSize] = maxPixelSize
            image = CGImageSourceCreateThumbnailAtIndex(source, 0, imageOptions as CFDictionary)
        } else {
            image = CGImageSourceCreateImageAtIndex(source, 0, imageOptions as CFDictionary)
        }

        guard var decoded = image else {
            throw LoaderError("ImageLoader: Unable to decode image data.")
        }
        if options?.imageOrientation == "flipY", let flipped = flipVertically(decoded) {
            decoded = flipped
        }
        return .cgImage(decoded)
    }

    private static func flipVertically(_ image: CGImage) -> CGImage? {
        let width = image.width
        let height = image.height
        guard width > 0, height > 0,
            let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
            let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else {
            return nil
        }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()
    }
}
