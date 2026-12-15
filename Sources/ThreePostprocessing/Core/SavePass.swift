import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeRenderMetal

/// A pass that saves the contents of the read buffer into a render target.
///
/// ```js
/// const savePass = new SavePass( customRenderTarget );
/// composer.addPass( savePass );
/// ```
///
/// ```swift
/// let savePass = SavePass(renderTarget: customRenderTarget)
/// composer.addPass(savePass)
/// ```
@MainActor
@ThreeFlag("isSavePass")
public final class SavePass: Pass {
    /// The material used to copy the read buffer.
    public let material: MeshBasicMaterial
    /// The full-screen quad used to copy the read buffer.
    public let fsQuad: FullScreenQuad
    /// The render target that receives the saved image.
    public var renderTarget: MetalRenderTarget?

    /// Creates a save pass with an optional render target.
    public init(renderTarget: MetalRenderTarget? = nil) {
        let material = MeshBasicMaterial()
        material.depthTest = false
        material.depthWrite = false
        material.blending = NoBlending
        self.material = material
        self.fsQuad = FullScreenQuad(material: material)
        super.init()
        needsSwap = false
        if let renderTarget {
            self.renderTarget = renderTarget
        } else {
            self.renderTarget = try? MetalRenderTarget(
                width: 1,
                height: 1,
                pixelFormat: .rgba16Float,
                depthFormat: .invalid,
            )
        }
        self.renderTarget?.texture.name = "SavePass.rt"
    }

    /// Copies the read buffer into the save target.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        guard let renderTarget else { return }
        let oldAutoClear = renderer.autoClear
        renderer.autoClear = false
        material.map = readBuffer.texture
        fsQuad.material = material
        renderer.setRenderTarget(renderTarget)
        if clear {
            renderer.clear()
        }
        fsQuad.render(renderer)
        renderer.autoClear = oldAutoClear
    }

    /// Resizes the save target.
    public override func setSize(width: Int, height: Int) {
        guard let renderTarget else { return }
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        if renderTarget.width == newWidth && renderTarget.height == newHeight { return }
        renderTarget.dispose()
        self.renderTarget = try? MetalRenderTarget(
            width: newWidth,
            height: newHeight,
            pixelFormat: renderTarget.pixelFormat,
            depthFormat: renderTarget.depthFormat,
            generateMipmaps: renderTarget.generateMipmaps,
            sampleCount: renderTarget.sampleCount,
        )
        self.renderTarget?.texture.name = "SavePass.rt"
    }

    /// Releases the save target, material, and quad.
    public override func dispose() {
        renderTarget?.dispose()
        material.dispose()
        fsQuad.dispose()
    }
}
