import CoreVideo
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("VideoFrameTexture")
struct VideoFrameTextureTests {
    @Test("flags")
    func flags() {
        let object = VideoFrameTexture()
        #expect(object.isVideoFrameTexture)
        #expect(object.isVideoTexture)
        #expect(object.isTexture)
    }

    @Test("defaults")
    func defaults() {
        let texture = VideoFrameTexture()
        #expect(texture.width == 0)
        #expect(texture.height == 0)
        #expect(texture.mapping == UVMapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearFilter)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(!texture.generateMipmaps)
        #expect(texture.version == 0)
        if case .dimensions(let dimensions) = texture.image {
            #expect(dimensions == ImageDimensions(width: 0, height: 0, depth: 0))
        } else {
            Issue.record("VideoFrameTexture should start with empty dimensions")
        }
    }

    @Test("setFrame")
    func setFrame() {
        let texture = VideoFrameTexture()
        let buffer = makePixelBuffer(width: 12, height: 8)
        texture.setFrame(buffer)
        #expect(texture.width == 12)
        #expect(texture.height == 8)
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        if case .pixelBuffer(let stored) = texture.image {
            #expect(stored === buffer)
        } else {
            Issue.record("VideoFrameTexture image should be a pixel buffer")
        }

        texture.update()
        #expect(texture.version == 1)

        texture.setFrame(makePixelBuffer(width: 4, height: 4))
        #expect(texture.width == 4)
        #expect(texture.version == 2)
        #expect(texture.source.version == 2)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let texture = VideoFrameTexture()
        texture.setFrame(makePixelBuffer(width: 10, height: 6))
        texture.name = "frame"

        let clone: VideoFrameTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isVideoFrameTexture)
        #expect(clone.isVideoTexture)
        #expect(clone.name == "frame")
        #expect(clone.width == 10)
        #expect(clone.height == 6)
        #expect(clone.source === texture.source)
    }
}
