import CoreGraphics
import CoreVideo
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// The pixel dimensions of an image source.
///
/// ```js
/// const image = { width: 256, height: 128 };
/// ```
///
/// ```swift
/// let image = ImageDimensions(width: 256, height: 128)
/// ```
@ThreeMemberwiseInit
public struct ImageDimensions: Sendable, Equatable, Hashable {
    /// The width in pixels.
    @ThreeInit(default: 0)
    public var width: Int

    /// The height in pixels.
    @ThreeInit(default: 0)
    public var height: Int

    /// The depth in pixels. A value of `0` represents a non-array image.
    @ThreeInit(default: 0)
    public var depth: Int
}

/// A native image that can back a texture.
///
/// The image sources replace browser DOM image types with CoreGraphics, CoreVideo, and raw data storage.
/// A source can be shared across textures through `TextureSource`.
///
/// ```js
/// const texture = new THREE.Texture( image );
/// texture.image = image;
/// ```
///
/// ```swift
/// let texture = Texture(.cgImage(cgImage))
/// texture.image = .cgImage(cgImage)
/// ```
@MainActor
public enum ImageSource: Sendable {
    /// A CoreGraphics image.
    case cgImage(CGImage)

    /// A CoreVideo pixel buffer.
    case pixelBuffer(CVPixelBuffer)

    /// Raw pixel bytes with their dimensions.
    case data(Data, width: Int, height: Int, depth: Int = 0)

    /// A typed numeric buffer with its dimensions.
    case typedArray(TypedArray?, width: Int, height: Int, depth: Int = 0)

    /// Dimensions without pixel storage, used by depth and compressed textures.
    case dimensions(ImageDimensions)

    /// A two-dimensional drawing surface.
    case canvas(any Canvas2D)

    /// A video frame source backed by an `AVPlayerItemVideoOutput` or supplied pixel buffers.
    case video(VideoFrameSource)

    /// An ordered list of face or layer images.
    case images([ImageSource])

    /// An ordered list of compressed cube face textures.
    case compressedCube([CompressedTexture])

    /// The pixel dimensions reported by this source.
    public var size: ImageDimensions {
        switch self {
        case .cgImage(let image):
            return ImageDimensions(width: image.width, height: image.height, depth: 0)
        case .pixelBuffer(let buffer):
            return ImageDimensions(
                width: CVPixelBufferGetWidth(buffer),
                height: CVPixelBufferGetHeight(buffer),
                depth: 0,
            )
        case .data(_, let width, let height, let depth):
            return ImageDimensions(width: width, height: height, depth: depth)
        case .typedArray(_, let width, let height, let depth):
            return ImageDimensions(width: width, height: height, depth: depth)
        case .dimensions(let dimensions):
            return dimensions
        case .canvas(let canvas):
            return ImageDimensions(width: canvas.width, height: canvas.height, depth: 0)
        case .video(let video):
            return ImageDimensions(width: video.width, height: video.height, depth: 0)
        case .images(let images):
            guard let first = images.first else { return ImageDimensions() }
            return first.size
        case .compressedCube(let images):
            guard let first = images.first, let image = first.image else { return ImageDimensions() }
            return image.size
        }
    }
}
