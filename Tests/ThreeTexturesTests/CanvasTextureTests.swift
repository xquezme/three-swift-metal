import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("CanvasTexture")
struct CanvasTextureTests {
    @Test("Extending")
    func extending() {
        let object = CanvasTexture()
        let base: Texture = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CanvasTexture()
        #expect(object.isCanvasTexture)
        #expect(object.needsUpdate == false)
    }

    @Test("isCanvasTexture")
    func isCanvasTexture() {
        let object = CanvasTexture()
        #expect(object.isCanvasTexture)
        #expect(object.isTexture)
    }

    @Test("defaults and needsUpdate")
    func defaultsAndNeedsUpdate() {
        let texture = CanvasTexture()
        #expect(texture.image == nil)
        #expect(texture.mapping == UVMapping)
        #expect(texture.magFilter == LinearFilter)
        #expect(texture.minFilter == LinearMipmapLinearFilter)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == UnsignedByteType)
        #expect(texture.colorSpace == NoColorSpace)
        #expect(texture.generateMipmaps)
        #expect(texture.version == 1)
        #expect(texture.source.version == 1)
    }

    @Test("canvas source and copy clone")
    func canvasSourceAndCopyClone() {
        let canvas = CGContextCanvas(width: 16, height: 8)
        let texture = CanvasTexture(canvas)
        #expect(texture.width == 16)
        #expect(texture.height == 8)
        #expect(texture.version == 1)
        if case .canvas(let stored) = texture.image {
            #expect(stored === canvas)
        } else {
            Issue.record("CanvasTexture image should be a canvas source")
        }

        texture.name = "canvas"
        let clone: CanvasTexture = texture.clone()
        #expect(clone !== texture)
        #expect(clone.isCanvasTexture)
        #expect(clone.name == "canvas")
        #expect(clone.width == 16)
        #expect(clone.height == 8)
        #expect(clone.version == 2)
        #expect(clone.source === texture.source)
        #expect(clone.source.version == 2)
    }

    @Test("needsUpdate and dispose events")
    func needsUpdateAndDispose() {
        let texture = CanvasTexture()
        var disposeCount = 0
        texture.addEventListener("dispose") { _ in disposeCount += 1 }
        texture.needsUpdate = true
        #expect(texture.version == 2)
        #expect(texture.source.version == 2)
        texture.dispose()
        #expect(disposeCount == 1)
    }
}
