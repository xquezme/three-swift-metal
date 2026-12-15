import CoreGraphics
import Foundation
import ImageIO
import ThreeCore
import ThreeMath
import ThreeTextures

/// Errors thrown by `JXLLoader`.
public enum JXLLoaderError: Error, LocalizedError, Sendable {
    case invalidImageData
    case unsupportedImage

    public var errorDescription: String? {
        switch self {
        case .invalidImageData: return "JXLLoader: Unable to decode image data."
        case .unsupportedImage: return "JXLLoader: Image decoder is unavailable."
        }
    }
}

/// Loads JPEG XL images into linear half-float data textures.
///
/// ```js
/// const loader = new JXLLoader();
/// const texture = await loader.loadAsync( 'image.jxl' );
/// ```
///
/// ```swift
/// let loader = JXLLoader()
/// let texture = try await loader.loadAsync("image.jxl") as? DataTexture
/// ```
@MainActor
open class JXLLoader: Loader {
    /// The texture data type. Defaults to `HalfFloatType`.
    public var type: TextureDataType = HalfFloatType

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a JXL file from the given URL.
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
                    onError?(JXLLoaderError.invalidImageData)
                    self.manager.itemError(url)
                    return
                }
                Task { @MainActor in
                    do {
                        let texture = try await self.parseAsync(data)
                        onLoad?(texture)
                    } catch {
                        onError?(error)
                        self.manager.itemError(url)
                    }
                    self.manager.itemEnd(url)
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

    /// Parses image bytes and returns a half-float RGBA data texture.
    public func parseAsync(_ buffer: Data) async throws -> DataTexture {
        try parse(buffer)
    }

    /// Parses image bytes synchronously using the platform image decoder.
    public func parse(_ buffer: Data) throws -> DataTexture {
        guard !buffer.isEmpty else { throw JXLLoaderError.invalidImageData }
        guard let source = CGImageSourceCreateWithData(buffer as CFData, nil) else {
            throw JXLLoaderError.invalidImageData
        }
        guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw JXLLoaderError.invalidImageData
        }
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else { throw JXLLoaderError.invalidImageData }
        let bytesPerRow = width * 8
        var pixels = [UInt16](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpace(name: CGColorSpace.linearSRGB) ?? CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(
            rawValue:
                CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue
                | CGBitmapInfo.byteOrder16Little.rawValue
        )
        var decoded = false
        pixels.withUnsafeMutableBytes { rawBuffer in
            if let context = CGContext(
                data: rawBuffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 16,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: bitmapInfo.rawValue,
            ) {
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
                decoded = true
            }
        }
        if !decoded {
            var rgba = [UInt8](repeating: 0, count: width * height * 4)
            rgba.withUnsafeMutableBytes { rawBuffer in
                if let context = CGContext(
                    data: rawBuffer.baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: width * 4,
                    space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                ) {
                    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
                    decoded = true
                }
            }
            guard decoded else { throw JXLLoaderError.unsupportedImage }
            for index in 0..<rgba.count {
                pixels[index] = Float16(CGFloat(rgba[index]) / 255).bitPattern
            }
        }
        let array = TypedArray(kind: .uint16, length: pixels.count)
        for (index, value) in pixels.enumerated() {
            array.setElement(at: index, CGFloat(value))
        }
        return applyData(to: DataTexture(), data: array, width: width, height: height)
    }

    private func applyData(to texture: DataTexture, data: TypedArray, width: Int, height: Int) -> DataTexture {
        let result = DataTexture(
            data,
            width,
            height,
            RGBAFormat,
            HalfFloatType,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            LinearFilter,
            LinearFilter,
            1,
            LinearSRGBColorSpace,
        )
        result.flipY = true
        result.needsUpdate = true
        return result
    }
}
