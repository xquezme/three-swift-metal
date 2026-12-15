import CoreGraphics
import CoreVideo
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A texture updated explicitly with video frames.
///
/// `VideoFrameTexture` is the native equivalent of the browser video frame texture: each frame is
/// supplied as a `CVPixelBuffer` through `setFrame(_:)` instead of being read from a video output.
///
/// ```js
/// const texture = new THREE.VideoFrameTexture();
/// texture.setFrame( frame );
/// ```
///
/// ```swift
/// let texture = VideoFrameTexture()
/// texture.setFrame(pixelBuffer)
/// ```
@MainActor
@ThreeFlag("isVideoFrameTexture")
open class VideoFrameTexture: VideoTexture {
    public init(
        _ mapping: TextureMapping = UVMapping,
        _ wrapS: TextureWrapping = ClampToEdgeWrapping,
        _ wrapT: TextureWrapping = ClampToEdgeWrapping,
        _ magFilter: TextureFilter = LinearFilter,
        _ minFilter: TextureFilter = LinearFilter,
        _ format: TextureFormat = RGBAFormat,
        _ type: TextureDataType = UnsignedByteType,
        _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    ) {
        super.init(
            nil,
            mapping,
            wrapS,
            wrapT,
            magFilter,
            minFilter,
            format,
            type,
            anisotropy,
        )
        image = .dimensions(ImageDimensions(width: 0, height: 0, depth: 0))
    }

    public required convenience init() {
        self.init(UVMapping)
    }

    /// Frames are supplied through `setFrame(_:)`, so frame polling is a no-op.
    public override func update() {}

    /// Sets the current frame and marks the texture for upload.
    public func setFrame(_ frame: CVPixelBuffer) {
        image = .pixelBuffer(frame)
        needsUpdate = true
    }
}
