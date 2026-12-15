import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("FramebufferTexture")
struct FramebufferTextureTests {
    @Test("Extending")
    func extending() {
        let object = FramebufferTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = FramebufferTexture()
        #expect(object.width == 0)
        #expect(object.height == 0)
    }

    @Test("isFramebufferTexture")
    func isFramebufferTexture() {
        let object = FramebufferTexture()
        #expect(object.isFramebufferTexture)
        #expect(object.isTexture)
    }

    @Test("defaults and construction")
    func defaultsAndConstruction() {
        let texture = FramebufferTexture(128, 64)
        #expect(texture.width == 128)
        #expect(texture.height == 64)
        #expect(texture.depth == 0)
        #expect(texture.magFilter == NearestFilter)
        #expect(texture.minFilter == NearestFilter)
        #expect(!texture.generateMipmaps)
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
        if case .dimensions(let dimensions) = texture.image {
            #expect(dimensions == ImageDimensions(width: 128, height: 64, depth: 0))
        } else {
            Issue.record("FramebufferTexture image should be dimensions")
        }
    }

    @Test("copy and clone")
    func copyAndClone() {
        let texture = FramebufferTexture(64, 32)
        texture.name = "framebuffer"
        let clone: FramebufferTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isFramebufferTexture)
        #expect(clone.name == "framebuffer")
        #expect(clone.width == 64)
        #expect(clone.height == 32)
        #expect(clone.version == 2)
        #expect(clone.source !== texture.source)
        #expect(clone.source.version == 0)
        #expect(texture.source.version == 2)
        if case .dimensions(let dimensions) = clone.image {
            #expect(dimensions == ImageDimensions(width: 64, height: 32, depth: 0))
        } else {
            Issue.record("FramebufferTexture clone image should be dimensions")
        }
    }
}
