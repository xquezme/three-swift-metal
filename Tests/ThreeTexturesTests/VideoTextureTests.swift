import CoreMedia
import CoreVideo
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("VideoTexture")
struct VideoTextureTests {
    @Test("Extending")
    func extending() {
        let object = VideoTexture(VideoFrameSource())
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let source = VideoFrameSource()
        let object = VideoTexture(source)
        #expect(object.isVideoTexture)
        #expect(object.isTexture)
        if case .video(let stored) = object.image {
            #expect(stored === source)
        } else {
            Issue.record("VideoTexture image should be a video source")
        }
    }

    @Test("isVideoTexture")
    func isVideoTexture() {
        let object = VideoTexture(VideoFrameSource())
        #expect(object.isVideoTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = VideoTexture()
        #expect(texture.image == nil)
        #expect(texture.mapping == UVMapping)
        #expect(texture.wrapS == ClampToEdgeWrapping)
        #expect(texture.wrapT == ClampToEdgeWrapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(!texture.generateMipmaps)
        #expect(texture.version == 0)
    }

    @Test("frame source dimensions and update")
    func frameSourceDimensionsAndUpdate() {
        let source = VideoFrameSource()
        let texture = VideoTexture(source)
        #expect(texture.width == 0)
        #expect(texture.height == 0)

        texture.update()
        #expect(texture.version == 0)

        source.setFrame(makePixelBuffer(width: 32, height: 16))
        #expect(texture.width == 32)
        #expect(texture.height == 16)
        texture.update()
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
    }

    @Test("update at item time without output")
    func updateAtItemTime() {
        let source = VideoFrameSource()
        let texture = VideoTexture(source)
        #expect(!texture.update(at: CMTime(value: 1, timescale: 60)))
        #expect(texture.version == 0)

        source.setFrame(makePixelBuffer(width: 4, height: 4))
        #expect(texture.update(at: CMTime(value: 1, timescale: 60)))
        #expect(texture.version == 1)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let source = VideoFrameSource()
        source.setFrame(makePixelBuffer(width: 8, height: 6))
        let texture = VideoTexture(source)
        texture.name = "video"
        texture.colorSpace = SRGBColorSpace

        let clone: VideoTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isVideoTexture)
        #expect(clone.name == "video")
        #expect(clone.width == 8)
        #expect(clone.height == 6)
        #expect(clone.colorSpace == SRGBColorSpace)
        #expect(!clone.generateMipmaps)
        #expect(clone.source === texture.source)
    }

    @Test("dispose event")
    func dispose() {
        let texture = VideoTexture(VideoFrameSource())
        var count = 0
        texture.addEventListener("dispose") { _ in count += 1 }
        texture.dispose()
        #expect(count == 1)
    }
}
