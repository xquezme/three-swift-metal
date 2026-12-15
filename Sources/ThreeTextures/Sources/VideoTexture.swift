import CoreGraphics
import CoreMedia
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A texture backed by a video frame source.
///
/// Frames come from an `AVPlayerItemVideoOutput` or from pixel buffers supplied through
/// `VideoFrameSource`.
///
/// ```js
/// const video = document.getElementById( 'video' );
/// const texture = new THREE.VideoTexture( video );
/// texture.minFilter = THREE.LinearFilter;
/// texture.generateMipmaps = false;
/// ```
///
/// ```swift
/// let texture = VideoTexture(VideoFrameSource(videoOutput))
/// texture.minFilter = LinearFilter
/// texture.generateMipmaps = false
/// ```
@MainActor
@ThreeFlag("isVideoTexture")
open class VideoTexture: Texture {
    public init(
        _ video: VideoFrameSource? = nil,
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
            video.map { ImageSource.video($0) },
            mapping,
            wrapS,
            wrapT,
            magFilter,
            minFilter,
            format,
            type,
            anisotropy,
            NoColorSpace,
        )
        generateMipmaps = false
    }

    public required convenience init() {
        self.init(nil)
    }

    /// Marks the texture for upload when a new frame is available.
    ///
    /// The renderer calls this when a video source does not notify the texture about new frames.
    open func update() {
        guard case .video(let source)? = image else { return }
        if source.output == nil, source.pixelBuffer != nil {
            needsUpdate = true
        }
    }

    /// Reads a frame from the video output and marks the texture for upload when one is available.
    @discardableResult
    open func update(
        at itemTime: CMTime,
        itemTimeForDisplay: UnsafeMutablePointer<CMTime>? = nil,
    ) -> Bool {
        guard case .video(let source)? = image else { return false }
        let updated = source.update(at: itemTime, itemTimeForDisplay: itemTimeForDisplay)
        if updated {
            needsUpdate = true
        }
        return updated
    }
}
