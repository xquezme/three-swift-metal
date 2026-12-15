import Foundation
import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("RenderTarget")
struct RenderTargetTests {
    @Test("Constructor")
    func constructor() {
        let empty = RenderTarget()
        #expect(empty.width == 1 && empty.height == 1 && empty.textures.count == 1)

        let sized = RenderTarget(1, 1)
        #expect(sized.width == 1 && sized.height == 1 && sized.textures.count == 1)

        let mrt = RenderTarget(1, 1, RenderTarget.Options(count: 2))
        #expect(mrt.width == 1 && mrt.height == 1 && mrt.textures.count == 2)

        let options = RenderTarget(1, 1, RenderTarget.Options(magFilter: NearestFilter))
        #expect(options.width == 1 && options.height == 1 && options.texture.magFilter == NearestFilter)
    }

    @Test("setSize")
    func setSize() {
        let renderTarget = RenderTarget()
        renderTarget.setSize(128, 128)
        #expect(renderTarget.width == 128 && renderTarget.height == 128)
        #expect(renderTarget.texture.image.width == 128 && renderTarget.texture.image.height == 128)
        #expect(renderTarget.viewport.width == 128 && renderTarget.viewport.height == 128)
        #expect(renderTarget.scissor.width == 128 && renderTarget.scissor.height == 128)

        let mrt = RenderTarget(0, 0, RenderTarget.Options(count: 2))
        mrt.setSize(128, 128)
        #expect(mrt.width == 128 && mrt.height == 128)
        #expect(mrt.textures[0].image.width == 128 && mrt.textures[0].image.height == 128)
        #expect(mrt.textures[1].image.width == 128 && mrt.textures[1].image.height == 128)
        #expect(mrt.viewport.width == 128 && mrt.viewport.height == 128)
        #expect(mrt.scissor.width == 128 && mrt.scissor.height == 128)

        let renderTarget3D = RenderTarget()
        renderTarget3D.setSize(128, 128, 16)
        #expect(renderTarget3D.width == 128 && renderTarget3D.height == 128 && renderTarget3D.depth == 16)
        #expect(renderTarget3D.texture.image.width == 128)
        #expect(renderTarget3D.texture.image.height == 128)
        #expect(renderTarget3D.texture.image.depth == 16)
        #expect(renderTarget3D.viewport.width == 128 && renderTarget3D.viewport.height == 128)
        #expect(renderTarget3D.scissor.width == 128 && renderTarget3D.scissor.height == 128)
    }

    @Test("options defaults")
    func optionsDefaults() {
        let options = RenderTarget.Options()
        #expect(options.generateMipmaps == false)
        #expect(options.magFilter == LinearFilter)
        #expect(options.minFilter == LinearFilter)
        #expect(options.format == RGBAFormat)
        #expect(options.type == UnsignedByteType)
        #expect(options.wrapS == ClampToEdgeWrapping)
        #expect(options.wrapT == ClampToEdgeWrapping)
        #expect(options.wrapR == ClampToEdgeWrapping)
        #expect(options.colorSpace == NoColorSpace)
        #expect(options.depthBuffer)
        #expect(!options.stencilBuffer)
        #expect(options.samples == 0)
        #expect(options.count == 1)
        #expect(options.depth == 1)
    }

    @Test("setSize dispatches dispose only on change")
    func setSizeDispose() {
        let renderTarget = RenderTarget(4, 4)
        var disposeCount = 0
        renderTarget.addEventListener("dispose") { _ in disposeCount += 1 }

        renderTarget.setSize(4, 4)
        #expect(disposeCount == 0)

        renderTarget.setSize(8, 8)
        #expect(disposeCount == 1)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let source = RenderTarget(64, 32, RenderTarget.Options(magFilter: NearestFilter, samples: 4, count: 2))
        source.scissorTest = true
        source.depthBuffer = false
        source.stencilBuffer = true

        let clone = source.clone()
        #expect(clone.width == 64)
        #expect(clone.height == 32)
        #expect(clone.textures.count == 2)
        #expect(clone.texture.magFilter == NearestFilter)
        #expect(clone.samples == 4)
        #expect(clone.scissorTest)
        #expect(!clone.depthBuffer)
        #expect(clone.stencilBuffer)
        #expect(clone.textures[0].renderTarget === clone)

        let copied = RenderTarget()
        let returned = copied.copy(source)
        #expect(returned === copied)
        #expect(copied.textures.count == 2)
        #expect(copied.texture !== source.texture)
    }

    @Test("depthTexture association")
    func depthTextureAssociation() {
        let target = RenderTarget()
        let depth = RenderTargetTexture(width: 1, height: 1)

        target.depthTexture = depth
        #expect(target.depthTexture === depth)
        #expect(depth.renderTarget === target)

        let other = RenderTarget()
        let depth2 = RenderTargetTexture(width: 1, height: 1)
        other.depthTexture = depth2
        #expect(depth2.renderTarget === other)

        target.depthTexture = nil
        #expect(target.depthTexture == nil)
        #expect(depth.renderTarget == nil)
        #expect(other.depthTexture === depth2)

        other.depthTexture = nil
        #expect(depth2.renderTarget == nil)
    }

    @Test("isRenderTarget")
    func isRenderTarget() {
        #expect(RenderTarget().isRenderTarget)
    }
}

@MainActor
@Suite("RenderTarget3D")
struct RenderTarget3DTests {
    @Test("Extending")
    func extending() {
        let object = RenderTarget3D()
        let base: EventDispatcher = object
        #expect(base === object)

        let options = RenderTarget3D(
            1,
            1,
            1,
            RenderTarget.Options(magFilter: NearestFilter, wrapR: RepeatWrapping),
        )
        #expect(options.width == 1 && options.height == 1 && options.depth == 1)
        #expect(options.texture.magFilter == NearestFilter)
        #expect(options.texture.wrapR == RepeatWrapping)
    }

    @Test("isRenderTarget3D and 3D textures")
    func isRenderTarget3D() {
        let target = RenderTarget3D(8, 4, 16)
        #expect(target.isRenderTarget3D)
        #expect(target.isRenderTarget)
        #expect(target.depth == 16)
        #expect(target.textures.count == 1)
        #expect(target.texture.image.width == 8)
        #expect(target.texture.image.height == 4)
        #expect(target.texture.image.depth == 16)
        #expect(target.texture.isData3DTexture)
        #expect(target.texture.renderTarget === target)
    }

    @Test("clone preserves 3D")
    func clone() {
        let target = RenderTarget3D(4, 4, 8, RenderTarget.Options(count: 2))
        let clone = target.clone()
        #expect(type(of: clone) == RenderTarget3D.self)
        #expect(clone.depth == 8)
        #expect(clone.textures.count == 2)
        #expect(clone.texture.isData3DTexture)
        #expect(clone.texture.image.depth == 8)
    }
}
