import CoreGraphics
import Foundation
import ThreeCodecs
import ThreeCore
import ThreeMath
import ThreeTextures

/// Errors thrown while decoding a KTX2 texture.
public enum KTX2LoaderError: Error, LocalizedError, Sendable, Equatable {
    /// The KTX2 container header, level index, or level data is invalid.
    case invalidContainer(String)
    /// The container uses a supercompression scheme that is not available.
    case unsupportedSupercompression(UInt32)
    /// Basis Universal transcoding is not available in this build.
    case basisTranscodingUnavailable
    /// The container uses a Vulkan format that is not supported.
    case unsupportedFormat(UInt32)
    /// The container layout, such as a 3D or layered texture, is not supported.
    case unsupportedLayout(String)
    /// No texture could be produced while loading a URL.
    case noTextureLoaded

    /// A human-readable description of the error.
    public var message: String {
        switch self {
        case .invalidContainer(let detail):
            return "KTX2Loader: \(detail)"
        case .unsupportedSupercompression(let scheme):
            return "KTX2Loader: Unsupported KTX2 supercompression scheme \(scheme)."
        case .basisTranscodingUnavailable:
            return "KTX2Loader: Basis Universal transcoding is unavailable in this build."
        case .unsupportedFormat(let format):
            return "KTX2Loader: Unsupported KTX2 vkFormat \(format)."
        case .unsupportedLayout(let detail):
            return "KTX2Loader: \(detail)"
        case .noTextureLoaded:
            return "KTX2Loader: No texture was loaded."
        }
    }

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

private struct KTX2FormatInfo {
    let bytesPerTexel: Int
    let format: TextureFormat
    let type: TextureDataType
    let colorSpace: ColorSpace
    let swizzleBGRA: Bool
    let isFloat: Bool
}

/// Loads KTX2 textures into `CompressedTexture` objects.
///
/// The container is parsed with the `ThreeCodecs` KTX2 reader. Uncompressed
/// RGBA8, RGB8, RG8, R8, BGRA8, and 32-bit float formats are copied into
/// `CompressedTexture` mipmaps, with sRGB variants setting `SRGBColorSpace`.
/// Basis Universal (ETC1S/UASTC) supercompression and unsupported Vulkan
/// formats fail with typed `KTX2LoaderError` values.
///
/// ```js
/// const loader = new KTX2Loader();
/// const texture = await loader.loadAsync( 'textures/checker.ktx2' );
/// ```
///
/// ```swift
/// let loader = KTX2Loader()
/// let texture = try await loader.loadAsync("textures/checker.ktx2")
/// ```
@MainActor
open class KTX2Loader: Loader {
    /// The maximum number of worker tasks used for decoding.
    public var workerLimit: Int = 4

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the maximum number of decoding workers.
    ///
    /// ```js
    /// loader.setWorkerLimit( 2 );
    /// ```
    ///
    /// ```swift
    /// loader.setWorkerLimit(2)
    /// ```
    @discardableResult
    public func setWorkerLimit(_ workerLimit: Int) -> Self {
        self.workerLimit = max(1, workerLimit)
        return self
    }

    /// Releases cached decoder resources.
    ///
    /// ```js
    /// loader.dispose();
    /// ```
    ///
    /// ```swift
    /// loader.dispose()
    /// ```
    public func dispose() {
        workerLimit = 4
    }

    /// Starts loading a KTX2 texture from the given URL.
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
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        _ = startLoad(
            url,
            onLoad: onLoad.map { callback in { texture in callback(texture) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a KTX2 texture asynchronously through the untyped loader interface.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadTextureAsync(url, onProgress: onProgress)
    }

    /// Loads a KTX2 texture asynchronously.
    ///
    /// ```js
    /// const texture = await loader.loadAsync( 'texture.ktx2' );
    /// ```
    ///
    /// ```swift
    /// let texture = try await loader.loadAsync("texture.ktx2")
    /// ```
    public func loadAsync(_ url: String) async throws -> CompressedTexture {
        try await loadTextureAsync(url, onProgress: nil)
    }

    /// Loads a KTX2 texture asynchronously while reporting progress.
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> CompressedTexture {
        try await loadTextureAsync(url, onProgress: onProgress)
    }

    /// Parses KTX2 bytes and returns the decoded compressed texture.
    ///
    /// ```js
    /// const texture = loader.parse( buffer );
    /// ```
    ///
    /// ```swift
    /// let texture = try loader.parse(data)
    /// ```
    public func parse(_ buffer: Data) throws -> CompressedTexture {
        try parse(buffer, loadMipmaps: true)
    }

    /// Parses KTX2 bytes and returns the decoded compressed texture.
    ///
    /// Pass `loadMipmaps: false` to keep only the base level.
    public func parse(_ buffer: Data, loadMipmaps: Bool) throws -> CompressedTexture {
        let container: KTX2File
        do {
            container = try KTX2File(data: buffer)
        } catch let error as KTX2Error {
            throw KTX2LoaderError.invalidContainer("Invalid KTX2 container (\(error)).")
        } catch {
            throw KTX2LoaderError.invalidContainer(error.localizedDescription)
        }

        let header = container.header
        if header.supercompressionScheme == 1 || (header.vkFormat == 0 && header.supercompressionScheme == 0) {
            throw KTX2LoaderError.basisTranscodingUnavailable
        }
        if header.supercompressionScheme != 0 && header.supercompressionScheme != 2 {
            throw KTX2LoaderError.unsupportedSupercompression(header.supercompressionScheme)
        }
        if header.pixelDepth > 1 || header.layerCount > 1 {
            throw KTX2LoaderError.unsupportedLayout("3D and layered KTX2 textures are not supported.")
        }
        guard let formatInfo = Self.formatInfo(for: header.vkFormat) else {
            throw KTX2LoaderError.unsupportedFormat(header.vkFormat)
        }
        guard header.pixelWidth > 0 else {
            throw KTX2LoaderError.invalidContainer("KTX2 texture has zero width.")
        }
        let height = max(header.pixelHeight, 1)
        let width = Int(header.pixelWidth)
        let heightValue = Int(height)
        let faceCount = max(Int(header.faceCount), 1)
        let levelCount = Int(header.levelCount)
        let usableLevels = loadMipmaps ? levelCount : 1
        guard container.levels.count >= usableLevels, usableLevels > 0 else {
            throw KTX2LoaderError.invalidContainer("KTX2 level index is incomplete.")
        }

        var mipmaps: [TextureMipmap] = []
        mipmaps.reserveCapacity(usableLevels * faceCount)
        for level in 0..<usableLevels {
            let levelWidth = max(width >> level, 1)
            let levelHeight = max(heightValue >> level, 1)
            let faceBytes = formatInfo.bytesPerTexel * levelWidth * levelHeight
            let expected = faceBytes * faceCount
            var raw = container.levels[level]
            if header.supercompressionScheme == 2 {
                do {
                    raw = try Zstd.decompress(raw, expectedSize: expected)
                } catch {
                    throw KTX2LoaderError.invalidContainer(
                        "KTX2 level \(level) Zstd decompression failed: \(error.localizedDescription)"
                    )
                }
            }
            guard raw.count >= expected else {
                throw KTX2LoaderError.invalidContainer(
                    "KTX2 level \(level) has \(raw.count) bytes; expected at least \(expected)."
                )
            }
            let bytes = [UInt8](raw.prefix(expected))
            for face in 0..<faceCount {
                let start = face * faceBytes
                let faceSlice = Array(bytes[start..<(start + faceBytes)])
                let data = try makeTypedArray(
                    bytes: faceSlice,
                    formatInfo: formatInfo,
                    width: levelWidth,
                    height: levelHeight,
                )
                mipmaps.append(TextureMipmap(data: data, width: levelWidth, height: levelHeight))
            }
        }

        if faceCount == 6 {
            let texture = CompressedTexture([], width, heightValue, formatInfo.format, formatInfo.type)
            texture.colorSpace = formatInfo.colorSpace
            texture.generateMipmaps = false
            var faces: [CompressedTexture] = []
            faces.reserveCapacity(6)
            for faceIndex in 0..<6 {
                let faceMips = (0..<usableLevels).map { level in
                    mipmaps[level * 6 + faceIndex]
                }
                let face = CompressedTexture(
                    faceMips,
                    width,
                    heightValue,
                    formatInfo.format,
                    formatInfo.type,
                )
                face.colorSpace = formatInfo.colorSpace
                face.generateMipmaps = false
                if usableLevels == 1 {
                    face.minFilter = LinearFilter
                }
                faces.append(face)
            }
            texture.image = .compressedCube(faces)
            if usableLevels == 1 {
                texture.minFilter = LinearFilter
            }
            texture.needsUpdate = true
            return texture
        }

        let texture = CompressedTexture(
            mipmaps,
            width,
            heightValue,
            formatInfo.format,
            formatInfo.type,
        )
        texture.colorSpace = formatInfo.colorSpace
        texture.generateMipmaps = false
        if usableLevels == 1 {
            texture.minFilter = LinearFilter
        }
        texture.needsUpdate = true
        return texture
    }

    /// Parses KTX2 bytes and reports the result through callbacks.
    ///
    /// ```js
    /// loader.parse( buffer, ( texture ) => console.log( texture ), onError );
    /// ```
    ///
    /// ```swift
    /// loader.parse(data, onLoad: { texture in
    ///     print(texture.width, texture.height)
    /// }, onError: { error in
    ///     print(error.localizedDescription)
    /// })
    /// ```
    public func parse(
        _ buffer: Data,
        onLoad: ((CompressedTexture) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        do {
            onLoad?(try parse(buffer, loadMipmaps: true))
        } catch {
            onError?(error)
        }
    }

    /// Parses KTX2 data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data, loadMipmaps: true)
    }

    private func loadTextureAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> CompressedTexture {
        var result: CompressedTexture?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            _ = startLoad(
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
            throw KTX2LoaderError.noTextureLoaded
        }
        return result
    }

    @discardableResult
    private func startLoad(
        _ url: String,
        onLoad: ((CompressedTexture) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) -> CompressedTexture {
        let placeholder = CompressedTexture()
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = KTX2LoaderError.invalidContainer("Expected binary KTX2 data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    let loaded = try self.parse(data, loadMipmaps: true)
                    self.copy(loaded, into: placeholder)
                    onLoad?(placeholder)
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
        return placeholder
    }

    private func copy(_ source: CompressedTexture, into target: CompressedTexture) {
        target.mipmaps = source.mipmaps
        target.image = source.image
        target.format = source.format
        target.type = source.type
        target.colorSpace = source.colorSpace
        target.minFilter = source.minFilter
        target.magFilter = source.magFilter
        target.generateMipmaps = source.generateMipmaps
        target.name = source.name
        target.userData = source.userData
        target.needsUpdate = true
    }

    private func makeTypedArray(
        bytes: [UInt8],
        formatInfo: KTX2FormatInfo,
        width: Int,
        height: Int,
    ) throws -> TypedArray {
        var working = bytes
        if formatInfo.swizzleBGRA {
            let texelCount = width * height
            for texel in 0..<texelCount {
                let base = texel * 4
                working.swapAt(base, base + 2)
            }
        }
        if formatInfo.isFloat {
            let count = working.count / 4
            var values: [CGFloat] = []
            values.reserveCapacity(count)
            for index in 0..<count {
                let offset = index * 4
                let raw =
                    UInt32(working[offset])
                    | (UInt32(working[offset + 1]) << 8)
                    | (UInt32(working[offset + 2]) << 16)
                    | (UInt32(working[offset + 3]) << 24)
                values.append(CGFloat(floatBits: raw))
            }
            return TypedArray(values, kind: .float32)
        }
        return TypedArray(working.map { CGFloat($0) }, kind: .uint8)
    }

    private static func formatInfo(for vkFormat: UInt32) -> KTX2FormatInfo? {
        switch vkFormat {
        case 9:
            return KTX2FormatInfo(
                bytesPerTexel: 1,
                format: RedFormat,
                type: UnsignedByteType,
                colorSpace: NoColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 15:
            return KTX2FormatInfo(
                bytesPerTexel: 1,
                format: RedFormat,
                type: UnsignedByteType,
                colorSpace: SRGBColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 16:
            return KTX2FormatInfo(
                bytesPerTexel: 2,
                format: RGFormat,
                type: UnsignedByteType,
                colorSpace: NoColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 22:
            return KTX2FormatInfo(
                bytesPerTexel: 2,
                format: RGFormat,
                type: UnsignedByteType,
                colorSpace: SRGBColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 23:
            return KTX2FormatInfo(
                bytesPerTexel: 3,
                format: RGBFormat,
                type: UnsignedByteType,
                colorSpace: NoColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 29:
            return KTX2FormatInfo(
                bytesPerTexel: 3,
                format: RGBFormat,
                type: UnsignedByteType,
                colorSpace: SRGBColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 37:
            return KTX2FormatInfo(
                bytesPerTexel: 4,
                format: RGBAFormat,
                type: UnsignedByteType,
                colorSpace: NoColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 43:
            return KTX2FormatInfo(
                bytesPerTexel: 4,
                format: RGBAFormat,
                type: UnsignedByteType,
                colorSpace: SRGBColorSpace,
                swizzleBGRA: false,
                isFloat: false,
            )
        case 44:
            return KTX2FormatInfo(
                bytesPerTexel: 4,
                format: RGBAFormat,
                type: UnsignedByteType,
                colorSpace: NoColorSpace,
                swizzleBGRA: true,
                isFloat: false,
            )
        case 50:
            return KTX2FormatInfo(
                bytesPerTexel: 4,
                format: RGBAFormat,
                type: UnsignedByteType,
                colorSpace: SRGBColorSpace,
                swizzleBGRA: true,
                isFloat: false,
            )
        case 100:
            return KTX2FormatInfo(
                bytesPerTexel: 4,
                format: RedFormat,
                type: FloatType,
                colorSpace: NoColorSpace,
                swizzleBGRA: false,
                isFloat: true,
            )
        case 103:
            return KTX2FormatInfo(
                bytesPerTexel: 8,
                format: RGFormat,
                type: FloatType,
                colorSpace: NoColorSpace,
                swizzleBGRA: false,
                isFloat: true,
            )
        case 109:
            return KTX2FormatInfo(
                bytesPerTexel: 16,
                format: RGBAFormat,
                type: FloatType,
                colorSpace: NoColorSpace,
                swizzleBGRA: false,
                isFloat: true,
            )
        default:
            return nil
        }
    }
}
