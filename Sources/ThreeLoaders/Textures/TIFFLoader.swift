import CoreGraphics
import Foundation
import ImageIO
import ThreeCore
import ThreeMath

/// A loader for TIFF texture data.
///
/// ```js
/// const loader = new TIFFLoader();
/// const texture = await loader.loadAsync( 'textures/tiff/crate_lzw.tif' );
/// ```
///
/// ```swift
/// let loader = TIFFLoader()
/// let texture = try await loader.loadAsync("textures/tiff/crate_lzw.tif") as? DataTexture
/// ```
@MainActor
open class TIFFLoader: DataTextureLoader {
    /// Parses TIFF bytes into RGBA pixel data.
    public override func parse(_ buffer: Data) throws -> TexData {
        guard let source = CGImageSourceCreateWithData(buffer as CFData, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            throw LoaderError("TIFFLoader: Unable to decode TIFF image data.")
        }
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
            ),
            let pixels = context.data
        else {
            throw LoaderError("TIFFLoader: Unable to allocate TIFF pixel buffer.")
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let byteCount = width * height * 4
        let bytes = Array(UnsafeBufferPointer(start: pixels.assumingMemoryBound(to: UInt8.self), count: byteCount))
        return TexData(
            width: width,
            height: height,
            data: TypedArray.uint8(bytes),
            format: RGBAFormat,
            type: UnsignedByteType,
            flipY: true,
            magFilter: LinearFilter,
            minFilter: LinearMipmapLinearFilter,
        )
    }
}
