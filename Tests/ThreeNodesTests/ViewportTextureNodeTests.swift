import Foundation
import Testing
import ThreeCore
import ThreeNodes
import ThreeTextures

@MainActor
private final class MockCanvasTarget {}

@MainActor
private final class ViewportTestRenderer: WebGLNodesRenderer {
    var renderTarget: AnyObject?
    var canvasTarget: AnyObject?
    var drawingBufferSize: (width: Int, height: Int) = (0, 0)
    private(set) var copiedTextures: [Texture] = []
    private(set) var generateMipmapsDuringCopy: [Bool] = []

    func getRenderTarget() -> AnyObject? { renderTarget }
    func getCanvasTarget() -> AnyObject? { canvasTarget }
    func getDrawingBufferSize() -> (width: Int, height: Int) { drawingBufferSize }

    func copyFramebufferToTexture(_ texture: Texture) {
        copiedTextures.append(texture)
        generateMipmapsDuringCopy.append(texture.generateMipmaps)
    }
}

/// Tests viewport texture nodes, sampling, and lifecycle.
@MainActor
@Suite("ViewportTextureNode")
struct ViewportTextureNodeTests {
    @Test("getTextureForReference returns defaultFramebuffer for null reference")
    func nullReferenceReturnsDefaultFramebuffer() {
        let node = viewportTexture()
        #expect(node.getTextureForReference(nil) === node.defaultFramebuffer)
    }

    @Test("getTextureForReference caches textures per reference")
    func cachesTexturesPerReference() {
        let node = viewportTexture()
        let renderTarget1 = RenderTarget(512, 512)
        let renderTarget2 = RenderTarget(256, 256)

        let texture1a = node.getTextureForReference(renderTarget1)
        let texture1b = node.getTextureForReference(renderTarget1)
        let texture2 = node.getTextureForReference(renderTarget2)

        #expect(texture1a === texture1b)
        #expect(texture1a !== texture2)
        #expect(texture1a is FramebufferTexture)
        #expect(texture2 is FramebufferTexture)
    }

    @Test("cached textures are independent from defaultFramebuffer")
    func cachedTexturesAreIndependent() {
        let node = viewportTexture()
        let renderTarget = RenderTarget(512, 512)
        let cachedTexture = node.getTextureForReference(renderTarget)
        #expect(cachedTexture !== node.defaultFramebuffer)
    }

    @Test("multiple render targets get independent caches")
    func multipleRenderTargetsGetIndependentCaches() {
        let node = viewportTexture()
        let targets = [
            RenderTarget(512, 512),
            RenderTarget(256, 256),
            RenderTarget(128, 128),
            RenderTarget(1024, 1024),
        ]
        let textures = targets.map { node.getTextureForReference($0) }
        for i in 0..<targets.count {
            for j in (i + 1)..<targets.count {
                #expect(textures[i] !== textures[j])
            }
        }
        for (index, target) in targets.enumerated() {
            #expect(node.getTextureForReference(target) === textures[index])
        }
    }

    @Test("referenceNode delegation uses the referenced node cache")
    func referenceNodeDelegation() {
        let parentNode = viewportTexture()
        let childNode = viewportTexture()
        childNode.referenceNode = parentNode
        let renderTarget = RenderTarget(512, 512)

        let textureFromChild = childNode.getTextureForReference(renderTarget)
        let textureFromParent = parentNode.getTextureForReference(renderTarget)
        #expect(textureFromChild === textureFromParent)
        #expect(childNode.getTextureForReference(nil) === parentNode.defaultFramebuffer)
    }

    @Test("updateReference prioritizes renderTarget over canvasTarget")
    func updateReferencePrioritizesRenderTarget() {
        let node = viewportTexture()
        let renderTarget = RenderTarget(512, 512)
        let canvasTarget = MockCanvasTarget()
        let frame = NodeFrame()
        frame.renderTarget = renderTarget
        frame.canvasTarget = canvasTarget

        node.updateReference(frame)

        let expectedTexture = node.getTextureForReference(renderTarget)
        let canvasTexture = node.getTextureForReference(canvasTarget)
        #expect(node.texture === expectedTexture)
        #expect((node.value as? Texture) === expectedTexture)
        #expect(node.texture !== canvasTexture)
    }

    @Test("updateReference uses canvasTarget when renderTarget is null")
    func updateReferenceUsesCanvasTargetFallback() {
        let node = viewportTexture()
        let canvasTarget = MockCanvasTarget()
        let frame = NodeFrame()
        frame.canvasTarget = canvasTarget

        node.updateReference(frame)

        let expectedTexture = node.getTextureForReference(canvasTarget)
        #expect(node.texture === expectedTexture)
        #expect((node.value as? Texture) === expectedTexture)
    }

    @Test("updateBefore resizes the framebuffer texture and copies it")
    func updateBeforeResizesAndCopies() {
        let node = viewportTexture()
        node.generateMipmaps = true
        let renderTarget = RenderTarget(512, 512)
        let renderer = ViewportTestRenderer()
        renderer.renderTarget = renderTarget
        let frame = NodeFrame()
        frame.renderTarget = renderTarget
        frame.renderer = renderer

        node.updateBefore(frame)

        let cached = node.getTextureForReference(renderTarget)
        #expect(cached.width == 512 && cached.height == 512)
        #expect(node.texture === cached)
        #expect((node.value as? Texture) === cached)
        #expect(renderer.copiedTextures.count == 1)
        #expect(renderer.copiedTextures.first === cached)
        #expect(renderer.generateMipmapsDuringCopy == [true])
        #expect(cached.generateMipmaps == false)
    }

    @Test("updateBefore uses the drawing buffer size for a canvas target")
    func updateBeforeUsesDrawingBufferSize() {
        let node = viewportTexture()
        let canvasTarget = MockCanvasTarget()
        let renderer = ViewportTestRenderer()
        renderer.canvasTarget = canvasTarget
        renderer.drawingBufferSize = (320, 200)
        let frame = NodeFrame()
        frame.canvasTarget = canvasTarget
        frame.renderer = renderer

        node.updateBefore(frame)

        let cached = node.getTextureForReference(canvasTarget)
        #expect(cached.width == 320 && cached.height == 200)
        #expect(renderer.copiedTextures.first === cached)
    }

    @Test("updateReference prefers the renderer targets")
    func updateReferencePrefersRendererTargets() {
        let node = viewportTexture()
        let renderTarget = RenderTarget(256, 256)
        let canvasTarget = MockCanvasTarget()
        let frame = NodeFrame()
        frame.canvasTarget = canvasTarget
        let renderer = ViewportTestRenderer()
        renderer.renderTarget = renderTarget
        renderer.canvasTarget = canvasTarget
        frame.renderer = renderer

        node.updateReference(frame)

        let expected = node.getTextureForReference(renderTarget)
        #expect(node.texture === expected)
        #expect(node.texture !== node.getTextureForReference(canvasTarget))
    }
}
