import AVFoundation
import CoreMedia
import CoreVideo
import Foundation

/// A native video frame source for `VideoTexture`.
///
/// A source can read frames from an `AVPlayerItemVideoOutput` or hold a pixel buffer supplied directly.
///
/// ```js
/// const video = document.getElementById( 'video' );
/// const texture = new THREE.VideoTexture( video );
/// ```
///
/// ```swift
/// let source = VideoFrameSource( videoOutput )
/// let texture = VideoTexture(source)
/// ```
@MainActor
public final class VideoFrameSource {
    /// The player item video output that supplies frames, if any.
    public let output: AVPlayerItemVideoOutput?

    /// The most recent pixel buffer.
    public var pixelBuffer: CVPixelBuffer?

    public init(_ output: AVPlayerItemVideoOutput? = nil) {
        self.output = output
    }

    /// The width of the current frame in pixels.
    public var width: Int {
        pixelBuffer.map { CVPixelBufferGetWidth($0) } ?? 0
    }

    /// The height of the current frame in pixels.
    public var height: Int {
        pixelBuffer.map { CVPixelBufferGetHeight($0) } ?? 0
    }

    /// Sets the current frame from a pixel buffer.
    public func setFrame(_ pixelBuffer: CVPixelBuffer?) {
        self.pixelBuffer = pixelBuffer
    }

    /// Returns whether the video output has a new pixel buffer for the given item time.
    public func hasNewPixelBuffer(forItemTime itemTime: CMTime) -> Bool {
        output?.hasNewPixelBuffer(forItemTime: itemTime) ?? false
    }

    /// Copies the pixel buffer for the given item time.
    @discardableResult
    public func copyPixelBuffer(
        forItemTime itemTime: CMTime,
        itemTimeForDisplay: UnsafeMutablePointer<CMTime>? = nil,
    ) -> CVPixelBuffer? {
        if let output,
            let buffer = output.copyPixelBuffer(forItemTime: itemTime, itemTimeForDisplay: itemTimeForDisplay)
        {
            pixelBuffer = buffer
            return buffer
        }
        return pixelBuffer
    }

    /// Reads a new frame from the video output when one is available.
    @discardableResult
    public func update(
        at itemTime: CMTime,
        itemTimeForDisplay: UnsafeMutablePointer<CMTime>? = nil,
    ) -> Bool {
        guard let output else { return pixelBuffer != nil }
        guard output.hasNewPixelBuffer(forItemTime: itemTime),
            let buffer = output.copyPixelBuffer(
                forItemTime: itemTime,
                itemTimeForDisplay: itemTimeForDisplay,
            )
        else {
            return false
        }
        pixelBuffer = buffer
        return true
    }
}
