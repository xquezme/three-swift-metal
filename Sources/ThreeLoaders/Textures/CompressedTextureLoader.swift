import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeTextures

/// Abstract base class for loading compressed texture formats.
///
/// Subclasses implement `parse(_:_:)` and return a `TexData` describing the
/// decoded compressed mipmaps. The base loader handles single-image and
/// six-face cube texture inputs.
///
/// ```js
/// class MyCompressedTextureLoader extends THREE.CompressedTextureLoader {
///   parse( buffer, loadMipmaps ) {
///     return { width: 1, height: 1, mipmapCount: 1, mipmaps: [ { data: buffer, width: 1, height: 1 } ], format: THREE.RGBAFormat };
///   }
/// }
/// ```
///
/// ```swift
/// final class MyCompressedTextureLoader: CompressedTextureLoader {
///     override func parse(_ buffer: Data, _ loadMipmaps: Bool) throws -> TexData {
///         let mipmap = TextureMipmap(data: TypedArray.uint8([0, 0, 0, 255]), width: 1, height: 1)
///         return TexData(width: 1, height: 1, mipmapCount: 1, mipmaps: [mipmap], format: RGBAFormat)
///     }
/// }
/// ```
@MainActor
open class CompressedTextureLoader: Loader {
    /// The decoded result returned by `parse(_:_:)`.
    @ThreeMemberwiseInit
    public struct TexData: Sendable {
        /// The width of the base mip level in pixels.
        @ThreeInit(default: 0)
        public var width: Int

        /// The height of the base mip level in pixels.
        @ThreeInit(default: 0)
        public var height: Int

        /// Whether the decoded data represent a cubemap.
        @ThreeInit(default: false)
        public var isCubemap: Bool

        /// The number of mipmap levels per image or face.
        @ThreeInit(default: 1)
        public var mipmapCount: Int

        /// The decoded mipmaps.
        @ThreeInit(default: [])
        public var mipmaps: [TextureMipmap]

        /// The pixel format of the compressed data.
        @ThreeInit(default: RGBAFormat)
        public var format: TextureFormat
    }

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Parses raw compressed texture bytes into texture data.
    ///
    /// Subclasses must override this method.
    ///
    /// ```js
    /// const texData = loader.parse( buffer, true );
    /// ```
    ///
    /// ```swift
    /// let texData = try loader.parse(data, true)
    /// ```
    open func parse(_ buffer: Data, _ loadMipmaps: Bool = true) throws -> TexData {
        throw LoaderError("CompressedTextureLoader: Subclasses must implement parse(_:_:).")
    }

    /// Parses raw compressed texture bytes through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data, true)
    }

    /// Starts loading a compressed texture from the given URL and returns the texture object.
    ///
    /// ```js
    /// const texture = loader.load( 'texture.ktx2', ( loaded ) => console.log( loaded ) );
    /// ```
    ///
    /// ```swift
    /// let texture = loader.load("texture.ktx2") { loaded in
    ///     print(loaded.width, loaded.height)
    /// }
    /// ```
    @discardableResult
    public func load(
        _ url: String,
        _ onLoad: ((CompressedTexture) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) -> CompressedTexture {
        loadSingle(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)?,
        _ onProgress: ((Loader.Progress) -> Void)?,
        _ onError: ((Error) -> Void)?,
    ) {
        _ = loadSingle(
            url,
            onLoad: onLoad.map { callback in { texture in callback(texture) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Starts loading a six-face compressed cube texture from face URLs.
    ///
    /// ```js
    /// const texture = loader.load( [ 'px.ktx2', 'nx.ktx2', 'py.ktx2', 'ny.ktx2', 'pz.ktx2', 'nz.ktx2' ] );
    /// ```
    ///
    /// ```swift
    /// let texture = loader.load(["px.ktx2", "nx.ktx2", "py.ktx2", "ny.ktx2", "pz.ktx2", "nz.ktx2"])
    /// ```
    @discardableResult
    public func load(
        _ urls: [String],
        _ onLoad: ((CompressedTexture) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) -> CompressedTexture {
        loadFaces(urls, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    /// Loads a compressed texture asynchronously.
    ///
    /// ```js
    /// const texture = await loader.loadAsync( 'texture.ktx2' );
    /// ```
    ///
    /// ```swift
    /// let texture = try await loader.loadAsync("texture.ktx2") as? CompressedTexture
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: CompressedTexture?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            _ = loadSingle(
                url,
                onLoad: { texture in
                    result = texture
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("CompressedTextureLoader: No texture was loaded for \"\(url)\".")
        }
        return result
    }

    /// Loads a six-face compressed cube texture asynchronously.
    public func loadAsync(
        _ urls: [String],
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> CompressedTexture {
        var result: CompressedTexture?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            _ = loadFaces(
                urls,
                onLoad: { texture in
                    result = texture
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("CompressedTextureLoader: No texture was loaded.")
        }
        return result
    }

    private func makeFileLoader() -> FileLoader {
        let loader = FileLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setPath(path)
        loader.setResponseType("arraybuffer")
        loader.setRequestHeader(requestHeader)
        loader.setWithCredentials(withCredentials)
        return loader
    }

    private func loadSingle(
        _ url: String,
        onLoad: ((CompressedTexture) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) -> CompressedTexture {
        let texture = CompressedTexture()
        let loader = makeFileLoader()
        loader.load(
            url,
            { payload in
                guard let buffer = payload as? Data else {
                    onError?(LoaderError("CompressedTextureLoader: Expected binary data for \"\(url)\"."))
                    return
                }
                do {
                    let texData = try self.parse(buffer, true)
                    if texData.isCubemap {
                        let faceCount = texData.mipmapCount > 0 ? texData.mipmaps.count / texData.mipmapCount : 0
                        var faces: [CompressedTexture] = []
                        faces.reserveCapacity(faceCount)
                        for faceIndex in 0..<faceCount {
                            let start = faceIndex * texData.mipmapCount
                            let end = start + texData.mipmapCount
                            let faceMips = Array(texData.mipmaps[start..<min(end, texData.mipmaps.count)])
                            let face = CompressedTexture(
                                faceMips,
                                texData.width,
                                texData.height,
                                texData.format,
                                UnsignedByteType,
                            )
                            if texData.mipmapCount == 1 {
                                face.minFilter = LinearFilter
                            }
                            faces.append(face)
                        }
                        texture.image = .compressedCube(faces)
                    } else {
                        texture.image = .dimensions(
                            ImageDimensions(width: texData.width, height: texData.height, depth: 0)
                        )
                        texture.mipmaps = texData.mipmaps
                    }
                    if texData.mipmapCount == 1 {
                        texture.minFilter = LinearFilter
                    }
                    texture.format = texData.format
                    texture.needsUpdate = true
                    onLoad?(texture)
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

    private func loadFaces(
        _ urls: [String],
        onLoad: ((CompressedTexture) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) -> CompressedTexture {
        let texture = CompressedTexture()
        guard !urls.isEmpty else {
            onError?(LoaderError("CompressedTextureLoader: No face URLs were provided."))
            return texture
        }

        let loader = makeFileLoader()
        var faces = [CompressedTexture?](repeating: nil, count: urls.count)
        var loaded = 0
        var failed = false
        var lastTexData: TexData?

        for (index, url) in urls.enumerated() {
            loader.load(
                url,
                { payload in
                    guard !failed else { return }
                    guard let buffer = payload as? Data else {
                        failed = true
                        onError?(LoaderError("CompressedTextureLoader: Expected binary data for \"\(url)\"."))
                        return
                    }
                    do {
                        let texData = try self.parse(buffer, true)
                        lastTexData = texData
                        let face = CompressedTexture(
                            texData.mipmaps,
                            texData.width,
                            texData.height,
                            texData.format,
                            UnsignedByteType,
                        )
                        if texData.mipmapCount == 1 {
                            face.minFilter = LinearFilter
                        }
                        faces[index] = face
                        loaded += 1
                        if loaded == urls.count {
                            texture.image = .compressedCube(faces.compactMap { $0 })
                            if lastTexData?.mipmapCount == 1 {
                                texture.minFilter = LinearFilter
                            }
                            texture.format = lastTexData?.format ?? RGBAFormat
                            texture.needsUpdate = true
                            onLoad?(texture)
                        }
                    } catch {
                        failed = true
                        onError?(error)
                        self.manager.itemError(url)
                    }
                },
                onProgress,
                onError,
            )
        }
        return texture
    }
}
