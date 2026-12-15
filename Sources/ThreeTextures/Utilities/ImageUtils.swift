import CoreGraphics
import Foundation
import ImageIO
import ThreeCore
import ThreeMath

/// Utility helpers for native image sources.
///
/// Browser canvas and image element helpers map to `ImageSource`, `CGImage`, and `Canvas2D`.
///
/// ```js
/// const dataURL = THREE.ImageUtils.getDataURL( image );
/// ```
///
/// ```swift
/// let dataURL = ImageUtils.getDataURL(image)
/// ```
@MainActor
public final class ImageUtils {
    private init() {}

    /// Returns a data URI containing a representation of the given image source.
    ///
    /// Supports `cgImage`, `canvas`, `data` (RGBA8 or RGB8 bytes), `typedArray`
    /// (byte or float RGBA/RGB components), and image lists through their first entry.
    /// Returns `nil` for sources that cannot be decoded or encoded.
    public static func getDataURL(_ image: ImageSource, type: String = "image/png") -> String? {
        switch image {
        case .cgImage(let cgImage):
            return getDataURL(cgImage, type: type)
        case .canvas(let canvas):
            guard let cgImage = canvas.cgImage else { return nil }
            return getDataURL(cgImage, type: type)
        case .images(let images):
            for item in images {
                if let result = getDataURL(item, type: type) { return result }
            }
            return nil
        case .data(let data, let width, let height, _):
            guard let cgImage = makeCGImage(from: data, width: width, height: height) else { return nil }
            return getDataURL(cgImage, type: type)
        case .typedArray(let array, let width, let height, _):
            guard let array,
                let data = makeRGBA8Data(from: array, width: width, height: height),
                let cgImage = makeCGImage(from: data, width: width, height: height)
            else {
                return nil
            }
            return getDataURL(cgImage, type: type)
        default:
            return nil
        }
    }

    /// Returns a data URI containing a representation of the given CoreGraphics image.
    public static func getDataURL(_ image: CGImage, type: String = "image/png") -> String? {
        let mimeType = normalizedMIMEType(type)
        let output = NSMutableData()
        guard
            let destination = CGImageDestinationCreateWithData(
                output as CFMutableData,
                uniformTypeIdentifier(for: mimeType) as CFString,
                1,
                nil,
            )
        else {
            return nil
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { return nil }
        let encoded = output as Data
        return "data:\(mimeType);base64,\(encoded.base64EncodedString())"
    }

    /// Converts the given sRGB image source to linear color space.
    ///
    /// `cgImage`, `canvas`, and `images` are redrawn into an RGBA8 sRGB bitmap and converted
    /// with the sRGB electro-optical transfer function. `data` bytes are treated as 8-bit
    /// sRGB channels; `typedArray` values are treated as bytes for integer kinds and as
    /// normalized floats otherwise. Alpha channels are left unchanged.
    public static func sRGBToLinear(_ image: ImageSource) -> ImageSource {
        switch image {
        case .cgImage(let cgImage):
            guard let converted = convertCGImageToLinear(cgImage) else { return image }
            return .cgImage(converted)
        case .canvas(let canvas):
            guard let cgImage = canvas.cgImage, let converted = convertCGImageToLinear(cgImage) else {
                return image
            }
            return .cgImage(converted)
        case .data(let data, let width, let height, let depth):
            var bytes = [UInt8](data)
            let channelCount = rgbaChannelCount(for: bytes.count, width: width, height: height)
            guard channelCount > 0 else { return image }
            for index in 0..<bytes.count {
                if index % channelCount == 3 { continue }
                bytes[index] = UInt8(floor(SRGBToLinear(CGFloat(bytes[index]) / 255.0) * 255.0))
            }
            return .data(Data(bytes), width: width, height: height, depth: depth)
        case .typedArray(let array, let width, let height, let depth):
            guard let array else { return image }
            let isByteKind = array.kind == .uint8 || array.kind == .uint8Clamped
            let converted = array
            let channelCount = max(1, min(4, array.length % 4 == 0 ? 4 : 3))
            for index in 0..<converted.length {
                if index % channelCount == 3 { continue }
                let value = converted[index]
                if isByteKind {
                    converted[index] = floor(SRGBToLinear(value / 255.0) * 255.0)
                } else {
                    converted[index] = SRGBToLinear(value)
                }
            }
            return .typedArray(converted, width: width, height: height, depth: depth)
        case .images(let images):
            return .images(images.map { sRGBToLinear($0) })
        default:
            return image
        }
    }

    private static func normalizedMIMEType(_ type: String) -> String {
        if type.contains("/") { return type.lowercased() }
        return "image/\(type.lowercased())"
    }

    private static func uniformTypeIdentifier(for mimeType: String) -> String {
        switch mimeType {
        case "image/png": return "public.png"
        case "image/jpeg", "image/jpg": return "public.jpeg"
        case "image/webp": return "org.webmproject.webp"
        default:
            let extensionName = mimeType.split(separator: "/").last.map(String.init) ?? "png"
            return "public.\(extensionName)"
        }
    }

    private static func makeCGImage(from data: Data, width: Int, height: Int) -> CGImage? {
        guard width > 0, height > 0 else { return nil }
        let channels = rgbaChannelCount(for: data.count, width: width, height: height)
        guard channels == 4 else { return nil }
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent,
        )
    }

    private static func rgbaChannelCount(for byteCount: Int, width: Int, height: Int) -> Int {
        guard width > 0, height > 0 else { return 0 }
        let pixelCount = width * height
        if byteCount >= pixelCount * 4 { return 4 }
        if byteCount >= pixelCount * 3 { return 3 }
        return 0
    }

    private static func makeRGBA8Data(from array: TypedArray, width: Int, height: Int) -> Data? {
        guard width > 0, height > 0 else { return nil }
        let pixelCount = width * height
        let channels: Int
        if array.length >= pixelCount * 4 {
            channels = 4
        } else if array.length >= pixelCount * 3 {
            channels = 3
        } else {
            return nil
        }
        let isByteKind = array.kind == .uint8 || array.kind == .uint8Clamped
        var bytes = [UInt8](repeating: 255, count: pixelCount * 4)
        for pixel in 0..<pixelCount {
            for channel in 0..<channels {
                let raw = array[pixel * channels + channel]
                let byte: CGFloat
                if isByteKind {
                    byte = raw.rounded(.toNearestOrEven)
                } else {
                    byte = (raw * 255.0).rounded(.toNearestOrEven)
                }
                bytes[pixel * 4 + channel] = UInt8(max(0, min(255, byte)))
            }
        }
        return Data(bytes)
    }

    private static func convertCGImageToLinear(_ image: CGImage) -> CGImage? {
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else { return nil }
        let bytesPerRow = width * 4
        var bytes = [UInt8](repeating: 0, count: bytesPerRow * height)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let converted: CGImage? = bytes.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) -> CGImage? in
            guard
                let context = CGContext(
                    data: buffer.baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: bytesPerRow,
                    space: colorSpace,
                    bitmapInfo: bitmapInfo.rawValue,
                )
            else {
                return nil
            }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            let raw = buffer.bindMemory(to: UInt8.self)
            for index in stride(from: 0, to: raw.count, by: 4) {
                raw[index] = UInt8(floor(SRGBToLinear(CGFloat(raw[index]) / 255.0) * 255.0))
                raw[index + 1] = UInt8(floor(SRGBToLinear(CGFloat(raw[index + 1]) / 255.0) * 255.0))
                raw[index + 2] = UInt8(floor(SRGBToLinear(CGFloat(raw[index + 2]) / 255.0) * 255.0))
            }
            let linearData = Data(UnsafeRawBufferPointer(buffer))
            guard let provider = CGDataProvider(data: linearData as CFData) else { return nil }
            return CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: bitmapInfo,
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent,
            )
        }
        return converted
    }
}
