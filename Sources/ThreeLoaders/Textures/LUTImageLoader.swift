import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// Result of loading a LUT image.
@MainActor
public struct LUTImageResult {
    public let size: Int
    public let texture3D: Data3DTexture
}

/// Loads color lookup table images as 3D data textures.
///
/// ```js
/// const loader = new LUTImageLoader();
/// const map = await loader.loadAsync( 'luts/NeutralLUT.png' );
/// ```
///
/// ```swift
/// let loader = LUTImageLoader()
/// let map = try await loader.loadAsync("luts/NeutralLUT.png")
/// ```
@MainActor
open class LUTImageLoader: Loader {
    public var flip = false

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    public func load(
        _ url: String,
        _ onLoad: ((LUTImageResult) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let loader = TextureLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setCrossOrigin(crossOrigin)
        loader.setPath(path)
        loader.load(
            url,
            { [weak self] texture in
                guard let self else { return }
                do {
                    let result = try self.process(texture: texture)
                    onLoad?(result)
                } catch {
                    onError?(error)
                }
            },
            onProgress,
            onError,
        )
    }

    public func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> LUTImageResult {
        let loader = TextureLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setCrossOrigin(crossOrigin)
        loader.setPath(path)
        let object = try await loader.loadAsync(url, onProgress)
        guard let texture = object as? Texture else {
            throw LoaderError("LUTImageLoader: No texture was loaded for \"\(url)\".")
        }
        return try process(texture: texture)
    }

    /// Parses raw RGBA byte data into a 3D LUT texture.
    public func parse(_ data: [UInt8], size: Int) -> LUTImageResult {
        let texture = Data3DTexture(TypedArray.uint8(data), size, size, size)
        texture.format = RGBAFormat
        texture.type = UnsignedByteType
        texture.magFilter = LinearFilter
        texture.minFilter = LinearFilter
        texture.wrapS = ClampToEdgeWrapping
        texture.wrapT = ClampToEdgeWrapping
        texture.wrapR = ClampToEdgeWrapping
        texture.generateMipmaps = false
        texture.needsUpdate = true
        return LUTImageResult(size: size, texture3D: texture)
    }

    private func process(texture: Texture) throws -> LUTImageResult {
        guard let imageSource = texture.image else {
            throw LoaderError("LUTImageLoader: The LUT texture has no image.")
        }
        let size = imageSource.size
        let width = size.width
        let height = size.height
        guard width > 0, height > 0 else {
            throw LoaderError("LUTImageLoader: The LUT image has no pixels.")
        }
        guard case .cgImage(let image) = imageSource else {
            throw LoaderError("LUTImageLoader: The LUT image must contain a decoded image.")
        }
        let pixels = try Self.rgbaPixels(from: image)
        if width < height {
            let flipped = flip ? Self.flipVertically(pixels, width: width, height: height) : pixels
            return parse(flipped, size: min(width, height))
        }
        let converted = Self.horizontalToVertical(pixels, width: width, height: height, flip: flip)
        return parse(converted, size: min(width, height))
    }

    private static func rgbaPixels(from image: CGImage) throws -> [UInt8] {
        let width = image.width
        let height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard
            let context = CGContext(
                data: &bytes,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue,
            )
        else {
            throw LoaderError("LUTImageLoader: Cannot create an image context.")
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return bytes
    }

    private static func flipVertically(_ pixels: [UInt8], width: Int, height: Int) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: pixels.count)
        let rowBytes = width * 4
        for y in 0..<height {
            let source = (height - 1 - y) * rowBytes
            let destination = y * rowBytes
            result.replaceSubrange(destination..<(destination + rowBytes), with: pixels[source..<(source + rowBytes)])
        }
        return result
    }

    private static func horizontalToVertical(
        _ pixels: [UInt8],
        width: Int,
        height: Int,
        flip: Bool,
    ) -> [UInt8] {
        let tile = height
        let tiles = width / tile
        var result = [UInt8](repeating: 0, count: width * height * 4)
        let tileRowBytes = tile * 4
        let sourceRowBytes = width * 4
        let destinationRowBytes = tile * 4
        for tileIndex in 0..<tiles {
            let destinationTile = flip ? tiles - 1 - tileIndex : tileIndex
            for row in 0..<tile {
                let sourceStart = row * sourceRowBytes + tileIndex * tileRowBytes
                let destinationStart = destinationTile * tile * destinationRowBytes + row * destinationRowBytes
                result.replaceSubrange(
                    destinationStart..<(destinationStart + tileRowBytes),
                    with: pixels[sourceStart..<(sourceStart + tileRowBytes)],
                )
            }
        }
        return result
    }
}
