import CoreGraphics
import Foundation
import ImageIO

public enum SnapshotPNGError: Error, CustomStringConvertible, Sendable {
    case encodingFailed
    case decodingFailed
    case contextCreationFailed
    case unsupportedDimensions(width: Int, height: Int)

    public var description: String {
        switch self {
        case .encodingFailed: return "SnapshotPNG: failed to encode PNG"
        case .decodingFailed: return "SnapshotPNG: failed to decode PNG data"
        case .contextCreationFailed: return "SnapshotPNG: failed to create RGBA8 bitmap context"
        case .unsupportedDimensions(let width, let height):
            return "SnapshotPNG: unsupported dimensions \(width)x\(height)"
        }
    }
}

public enum SnapshotPNG: Sendable {
    public static func encode(_ bitmap: SnapshotBitmap) throws -> Data {
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw SnapshotPNGError.encodingFailed
        }
        let data = Data(bitmap.pixels)
        guard let provider = CGDataProvider(data: data as CFData) else {
            throw SnapshotPNGError.encodingFailed
        }
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        guard
            let image = CGImage(
                width: bitmap.width,
                height: bitmap.height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: bitmap.width * 4,
                space: colorSpace,
                bitmapInfo: bitmapInfo,
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent,
            )
        else {
            throw SnapshotPNGError.encodingFailed
        }

        let output = NSMutableData()
        guard
            let destination = CGImageDestinationCreateWithData(
                output as CFMutableData,
                "public.png" as CFString,
                1,
                nil,
            )
        else {
            throw SnapshotPNGError.encodingFailed
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw SnapshotPNGError.encodingFailed
        }
        return output as Data
    }

    public static func decode(_ data: Data) throws -> SnapshotBitmap {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            throw SnapshotPNGError.decodingFailed
        }
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else {
            throw SnapshotPNGError.unsupportedDimensions(width: width, height: height)
        }
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw SnapshotPNGError.decodingFailed
        }
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let success: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard
                let context = CGContext(
                    data: buffer.baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: width * 4,
                    space: colorSpace,
                    bitmapInfo: bitmapInfo.rawValue,
                )
            else {
                return false
            }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard success else {
            throw SnapshotPNGError.contextCreationFailed
        }
        return SnapshotBitmap(width: width, height: height, pixels: pixels)
    }
}
