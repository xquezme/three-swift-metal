import CoreGraphics
import Foundation
import ThreeCore
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// A render pass that produces a pixelated beauty pass.
///
/// ```js
/// const pass = new RenderPixelatedPass( 6, scene, camera );
/// composer.addPass( pass );
/// ```
///
/// ```swift
/// let pass = RenderPixelatedPass(pixelSize: 6, scene: scene, camera: camera)
/// composer.addPass(pass)
/// ```
@MainActor
public final class RenderPixelatedPass: Pass {
    public var pixelSize: CGFloat {
        get { pixelation.pixelSize }
        set { pixelation.pixelSize = newValue }
    }
    public let scene: Scene
    public let camera: Camera
    public let renderPass: RenderPass
    public let pixelation: PixelationPass
    public var normalEdgeStrength: CGFloat
    public var depthEdgeStrength: CGFloat

    public init(
        pixelSize: CGFloat,
        scene: Scene,
        camera: Camera,
        normalEdgeStrength: CGFloat = 0.3,
        depthEdgeStrength: CGFloat = 1.0,
    ) {
        self.scene = scene
        self.camera = camera
        self.normalEdgeStrength = normalEdgeStrength
        self.depthEdgeStrength = depthEdgeStrength
        renderPass = RenderPass(scene: scene, camera: camera)
        pixelation = PixelationPass(pixelSize: max(1, pixelSize))
        super.init()
        needsSwap = true
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        renderPass.render(
            renderer: renderer,
            writeBuffer: writeBuffer,
            readBuffer: readBuffer,
            deltaTime: deltaTime,
            maskActive: maskActive,
        )
        pixelation.render(
            renderer: renderer,
            writeBuffer: writeBuffer,
            readBuffer: readBuffer,
            deltaTime: deltaTime,
            maskActive: maskActive,
        )
    }

    public override func setSize(width: Int, height: Int) {
        renderPass.setSize(width: width, height: height)
        pixelation.setSize(width: width, height: height)
    }

    public override func dispose() {
        renderPass.dispose()
        pixelation.dispose()
    }
}
