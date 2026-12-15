import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeMaterials
import ThreeObjects
import ThreeRenderMetal

/// A post-processing pass that writes a stencil mask from a scene.
///
/// Subsequent passes draw only where the stencil buffer matches the mask. Use a render
/// target with a `.depth32Float_stencil8` depth attachment.
///
/// ```js
/// const maskPass = new MaskPass( scene, camera );
/// composer.addPass( maskPass );
/// ```
///
/// ```swift
/// let maskPass = MaskPass(scene: scene, camera: camera)
/// composer.addPass(maskPass)
/// ```
@MainActor
public final class MaskPass: Pass {
    /// The scene that defines the mask.
    public let scene: Scene
    /// The camera used to render the mask scene.
    public let camera: Camera
    /// Whether the mask is inverted.
    public var inverse = false

    /// Creates a mask pass for the given scene and camera.
    public init(scene: Scene, camera: Camera) {
        self.scene = scene
        self.camera = camera
        super.init()
        clear = true
        needsSwap = false
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        renderer.setColorWrite(false)
        renderer.setDepthWrite(false)
        let writeValue = inverse ? 0 : 1
        let clearValue = inverse ? 1 : 0
        renderer.setStencilTest(true)
        renderer.setStencilOp(fail: ReplaceStencilOp, zFail: ReplaceStencilOp, zPass: ReplaceStencilOp)
        renderer.setStencilWriteMask(0xff)
        renderer.setStencilFunc(AlwaysStencilFunc, reference: writeValue, mask: 0xff)
        renderer.setStencilClear(clearValue)
        renderer.setStencilLocked(false)
        let previousAutoClear = renderer.autoClear
        renderer.autoClear = clear
        renderer.setRenderTarget(readBuffer)
        if clear { renderer.clear() }
        renderer.render(scene, camera)
        renderer.setRenderTarget(writeBuffer)
        if clear { renderer.clear() }
        renderer.render(scene, camera)
        renderer.autoClear = previousAutoClear
        renderer.setColorWrite(true)
        renderer.setDepthWrite(true)
        renderer.setStencilFunc(EqualStencilFunc, reference: 1, mask: 0xff)
        renderer.setStencilOp(fail: KeepStencilOp, zFail: KeepStencilOp, zPass: KeepStencilOp)
        renderer.setStencilLocked(true)
    }
}

/// A post-processing pass that clears the stencil mask set by ``MaskPass``.
///
/// ```js
/// const clearMaskPass = new ClearMaskPass();
/// composer.addPass( clearMaskPass );
/// ```
///
/// ```swift
/// let clearMaskPass = ClearMaskPass()
/// composer.addPass(clearMaskPass)
/// ```
@MainActor
public final class ClearMaskPass: Pass {
    /// Creates a mask-clearing pass.
    public override init() {
        super.init()
        needsSwap = false
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        renderer.setStencilLocked(false)
        renderer.setStencilTest(false)
    }
}
