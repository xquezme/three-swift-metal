import CoreGraphics
import Foundation
import ImageIO
import ThreeCore
import ThreeMath
import ThreeTextures

/// Errors thrown by `UltraHDRLoader`.
public enum UltraHDRLoaderError: Error, LocalizedError, Sendable {
    case invalidImage
    case unsupportedType

    public var errorDescription: String? {
        switch self {
        case .invalidImage: return "UltraHDRLoader: Invalid image data."
        case .unsupportedType: return "UltraHDRLoader: Unsupported texture data type."
        }
    }
}

/// Loads UltraHDR images into linear half-float or float data textures.
///
/// ```js
/// const loader = new UltraHDRLoader();
/// const texture = await loader.loadAsync( 'image.ultrahdr' );
/// ```
///
/// ```swift
/// let loader = UltraHDRLoader()
/// let texture = try await loader.loadAsync("image.ultrahdr") as? DataTexture
/// ```
@MainActor
open class UltraHDRLoader: Loader {
    /// The texture data type. Defaults to `HalfFloatType`.
    public var type: TextureDataType = HalfFloatType

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    public func setDataType(_ value: TextureDataType) -> UltraHDRLoader {
        type = value
        return self
    }

    /// Starts loading an UltraHDR image from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((DataTexture) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                let data: Data?
                if let value = payload as? Data {
                    data = value
                } else if let value = payload as? TypedArray {
                    data = Data(value.toArray().map { UInt8(truncatingIfNeeded: Int($0)) })
                } else {
                    data = nil
                }
                guard let data else {
                    onError?(UltraHDRLoaderError.invalidImage)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let onTexture: ((DataTexture) -> Void)? = onLoad.map { handler in { texture in handler(texture) } }
        load(url, onTexture, onProgress, onError)
    }

    public func parseAsync(_ buffer: Data) async throws -> DataTexture {
        try parse(buffer)
    }

    /// Decodes image data into a linear half-float or float texture.
    public func parse(_ buffer: Data) throws -> DataTexture {
        guard !buffer.isEmpty, let source = CGImageSourceCreateWithData(buffer as CFData, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            throw UltraHDRLoaderError.invalidImage
        }
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else { throw UltraHDRLoaderError.invalidImage }
        var rgba = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        rgba.withUnsafeMutableBytes { rawBuffer in
            if let context = CGContext(
                data: rawBuffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            ) {
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            }
        }
        let isHalf = type == HalfFloatType
        var values = [CGFloat](repeating: 0, count: width * height * 4)
        for i in 0..<values.count {
            let linear = srgbToLinear(CGFloat(rgba[i]) / 255)
            values[i] = isHalf ? CGFloat(Float16(linear).bitPattern) : linear
        }
        let array = TypedArray(values, kind: isHalf ? .uint16 : .float32)
        let texture = DataTexture(
            array,
            width,
            height,
            RGBAFormat,
            type,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            LinearFilter,
            LinearMipmapLinearFilter,
            1,
            LinearSRGBColorSpace,
        )
        texture.generateMipmaps = true
        texture.flipY = true
        texture.needsUpdate = true
        return texture
    }

    private func srgbToLinear(_ value: CGFloat) -> CGFloat {
        value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }
}
