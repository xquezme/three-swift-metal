import Testing
import ThreeCore
import ThreeNodes
import ThreeTextures

@MainActor
private final class MockDepthCanvasTarget {}

@MainActor
private final class DepthViewportTestRenderer: WebGLNodesRenderer {
    var renderTarget: AnyObject?
    var canvasTarget: AnyObject?
    var drawingBufferSize: (width: Int, height: Int) = (0, 0)
    private(set) var copiedTextures: [Texture] = []

    func getRenderTarget() -> AnyObject? { renderTarget }
    func getCanvasTarget() -> AnyObject? { canvasTarget }
    func getDrawingBufferSize() -> (width: Int, height: Int) { drawingBufferSize }

    func copyFramebufferToTexture(_ texture: Texture) {
        copiedTextures.append(texture)
    }
}

/// Tests viewport depth texture nodes, sampling, and lifecycle.
@MainActor
@Suite("ViewportDepthTextureNode")
struct ViewportDepthTextureNodeTests {
    @Test("getTextureForReference returns shared buffer for null reference")
    func nullReferenceReturnsSharedBuffer() {
        let node = viewportDepthTexture()
        let texture = node.getTextureForReference(nil)
        #expect(texture === node.defaultFramebuffer)
        #expect(texture is DepthTexture)
    }

    @Test("different references get independent cached depth textures")
    func independentCachedTextures() {
        let node = viewportDepthTexture()
        let canvasTarget1 = MockDepthCanvasTarget()
        let canvasTarget2 = MockDepthCanvasTarget()

        let depthTex1 = node.getTextureForReference(canvasTarget1)
        let depthTex2 = node.getTextureForReference(canvasTarget2)

        #expect(depthTex1 !== depthTex2)
        #expect(depthTex1 is DepthTexture)
        #expect(depthTex2 is DepthTexture)
        #expect(depthTex1 !== node.defaultFramebuffer)
        #expect(depthTex2 !== node.defaultFramebuffer)
    }

    @Test("same reference returns same cached depth texture")
    func sameReferenceReturnsSameTexture() {
        let node = viewportDepthTexture()
        let canvasTarget = MockDepthCanvasTarget()
        let depthTex1 = node.getTextureForReference(canvasTarget)
        let depthTex2 = node.getTextureForReference(canvasTarget)
        #expect(depthTex1 === depthTex2)
    }

    @Test("RenderTargets get independent cached depth textures")
    func renderTargetsGetIndependentCaches() {
        let node = viewportDepthTexture()
        let renderTarget1 = RenderTarget(512, 512)
        let renderTarget2 = RenderTarget(256, 256)
        let depthTex1 = node.getTextureForReference(renderTarget1)
        let depthTex2 = node.getTextureForReference(renderTarget2)
        #expect(depthTex1 !== depthTex2)
    }

    @Test("CanvasTarget and RenderTarget get independent caches")
    func mixedReferencesGetIndependentCaches() {
        let node = viewportDepthTexture()
        let canvasTarget = MockDepthCanvasTarget()
        let renderTarget = RenderTarget(512, 512)
        let canvasDepthTex = node.getTextureForReference(canvasTarget)
        let renderDepthTex = node.getTextureForReference(renderTarget)
        #expect(canvasDepthTex !== renderDepthTex)
    }

    @Test("updateBefore resizes and copies a render target depth texture")
    func updateBeforeResizesAndCopiesDepth() {
        let node = viewportDepthTexture()
        let renderTarget = RenderTarget(128, 64)
        let renderer = DepthViewportTestRenderer()
        renderer.renderTarget = renderTarget
        let frame = NodeFrame()
        frame.renderTarget = renderTarget
        frame.renderer = renderer

        node.updateBefore(frame)

        let cached = node.getTextureForReference(renderTarget)
        #expect(cached is DepthTexture)
        #expect(cached.width == 128 && cached.height == 64)
        #expect(node.texture === cached)
        #expect(renderer.copiedTextures.count == 1)
        #expect(renderer.copiedTextures.first === cached)
    }
}
