import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// Abstract base class for loading binary data texture formats.
///
/// Subclasses implement `parse(_:)` and return a `TexData` describing the
/// decoded pixels and texture parameters.
///
/// ```js
/// class MyDataTextureLoader extends THREE.DataTextureLoader {
///   parse( buffer ) {
///     return { width: 1, height: 1, data: new Uint8Array( 4 ) };
///   }
/// }
/// ```
///
/// ```swift
/// final class MyDataTextureLoader: DataTextureLoader {
///     override func parse(_ buffer: Data) throws -> TexData {
///         TexData(width: 1, height: 1, data: TypedArray.uint8([0, 0, 0, 255]))
///     }
/// }
/// ```
@MainActor
open class DataTextureLoader: Loader {
    /// The decoded result returned by `parse(_:)`.
    @ThreeMemberwiseInit
    public struct TexData: Sendable {
        /// A complete image source, when the decoder produces one directly.
        @ThreeInit(default: nil)
        public var image: ImageSource?

        /// The width of the base mip level in pixels.
        @ThreeInit(default: nil)
        public var width: Int?

        /// The height of the base mip level in pixels.
        @ThreeInit(default: nil)
        public var height: Int?

        /// The decoded pixel data.
        @ThreeInit(default: nil)
        public var data: TypedArray?

        /// The pixel format of the decoded data.
        @ThreeInit(default: nil)
        public var format: TextureFormat?

        /// The component type of the decoded data.
        @ThreeInit(default: nil)
        public var type: TextureDataType?

        /// Whether the texture is flipped vertically when uploaded.
        @ThreeInit(default: nil)
        public var flipY: Bool?

        /// The horizontal wrapping mode.
        @ThreeInit(default: nil)
        public var wrapS: TextureWrapping?

        /// The vertical wrapping mode.
        @ThreeInit(default: nil)
        public var wrapT: TextureWrapping?

        /// The anisotropic filtering level.
        @ThreeInit(default: nil)
        public var anisotropy: Int?

        /// Whether the renderer generates mipmaps.
        @ThreeInit(default: nil)
        public var generateMipmaps: Bool?

        /// The color space of the decoded texture.
        @ThreeInit(default: nil)
        public var colorSpace: ColorSpace?

        /// The magnification filter.
        @ThreeInit(default: nil)
        public var magFilter: TextureFilter?

        /// The minification filter.
        @ThreeInit(default: nil)
        public var minFilter: TextureFilter?

        /// Explicit mipmap levels, when present.
        @ThreeInit(default: nil)
        public var mipmaps: [TextureMipmap]?

        /// The number of mipmap levels in the decoded payload.
        @ThreeInit(default: nil)
        public var mipmapCount: Int?

        /// The textual format header consumed by the decoder, when reported.
        @ThreeInit(default: nil)
        public var header: String?

        /// The gamma value reported by an RGBE header.
        @ThreeInit(default: nil)
        public var gamma: CGFloat?

        /// The exposure value reported by an RGBE header.
        @ThreeInit(default: nil)
        public var exposure: CGFloat?

        /// The structured OpenEXR header, when the decoder is an `EXRLoader`.
        @ThreeInit(default: nil)
        public var exrHeader: EXRHeader?
    }

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Parses raw texture bytes into texture data.
    ///
    /// Subclasses must override this method.
    ///
    /// ```js
    /// const texData = loader.parse( buffer );
    /// ```
    ///
    /// ```swift
    /// let texData = try loader.parse(data)
    /// ```
    open func parse(_ buffer: Data) throws -> TexData {
        throw LoaderError("DataTextureLoader: Subclasses must implement parse(_:).")
    }

    /// Parses raw texture bytes through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
    }

    /// Parses the given buffer and returns a configured `DataTexture`.
    ///
    /// ```js
    /// const texture = loader.createDataTexture( buffer );
    /// ```
    ///
    /// ```swift
    /// let texture = try loader.createDataTexture(data)
    /// ```
    public func createDataTexture(_ buffer: Data) throws -> DataTexture {
        let texture = DataTexture()
        let texData = try parse(buffer)
        applyTexData(texture, texData)
        return texture
    }

    /// Starts loading a data texture from the given URL and returns the texture object.
    ///
    /// ```js
    /// const texture = loader.load( 'texture.hdr', ( loaded, texData ) => console.log( texData ) );
    /// ```
    ///
    /// ```swift
    /// let texture = loader.load("texture.hdr") { loaded, texData in
    ///     print(loaded.width, loaded.height)
    /// }
    /// ```
    @discardableResult
    public func load(
        _ url: String,
        _ onLoad: ((DataTexture, TexData) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) -> DataTexture {
        loadTexture(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)?,
        _ onProgress: ((Loader.Progress) -> Void)?,
        _ onError: ((Error) -> Void)?,
    ) {
        _ = loadTexture(
            url,
            onLoad: onLoad.map { callback in { texture, _ in callback(texture) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a data texture asynchronously.
    ///
    /// ```js
    /// const texture = await loader.loadAsync( 'texture.hdr' );
    /// ```
    ///
    /// ```swift
    /// let texture = try await loader.loadAsync("texture.hdr") as? DataTexture
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: DataTexture?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            _ = loadTexture(
                url,
                onLoad: { texture, _ in
                    result = texture
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("DataTextureLoader: No texture was loaded for \"\(url)\".")
        }
        return result
    }

    private func loadTexture(
        _ url: String,
        onLoad: ((DataTexture, TexData) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) -> DataTexture {
        let texture = DataTexture()
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setPath(path)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let buffer = payload as? Data else {
                    let error = LoaderError("DataTextureLoader: Expected binary data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    let texData = try self.parse(buffer)
                    self.applyTexData(texture, texData)
                    onLoad?(texture, texData)
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
        return texture
    }

    private func applyTexData(_ texture: DataTexture, _ texData: TexData) {
        if let image = texData.image {
            texture.image = image
        } else if let data = texData.data {
            texture.image = .typedArray(
                data,
                width: texData.width ?? 0,
                height: texData.height ?? 0,
                depth: 0,
            )
        }

        texture.wrapS = texData.wrapS ?? ClampToEdgeWrapping
        texture.wrapT = texData.wrapT ?? ClampToEdgeWrapping
        texture.magFilter = texData.magFilter ?? LinearFilter
        texture.minFilter = texData.minFilter ?? LinearFilter
        texture.anisotropy = texData.anisotropy ?? 1

        if let colorSpace = texData.colorSpace {
            texture.colorSpace = colorSpace
        }
        if let flipY = texData.flipY {
            texture.flipY = flipY
        }
        if let format = texData.format {
            texture.format = format
        }
        if let type = texData.type {
            texture.type = type
        }
        if let mipmaps = texData.mipmaps {
            texture.mipmaps = mipmaps
            texture.minFilter = LinearMipmapLinearFilter
        }
        if texData.mipmapCount == 1 {
            texture.minFilter = LinearFilter
        }
        if let generateMipmaps = texData.generateMipmaps {
            texture.generateMipmaps = generateMipmaps
        }
        texture.needsUpdate = true
    }
}
