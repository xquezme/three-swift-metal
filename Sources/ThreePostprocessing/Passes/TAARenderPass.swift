import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

/// Accumulates jittered camera samples across frames for temporal anti-aliasing.
///
/// ```js
/// const taaRenderPass = new TAARenderPass( scene, camera );
/// taaRenderPass.unbiased = false;
/// composer.addPass( taaRenderPass );
/// ```
///
/// ```swift
/// let taaRenderPass = TAARenderPass(scene: scene, camera: camera)
/// taaRenderPass.unbiased = false
/// composer.addPass(taaRenderPass)
/// ```
@MainActor
public final class TAARenderPass: SSAARenderPass {
    /// Whether render results accumulate across frames.
    public var accumulate: Bool = false

    /// The accumulation index in the jitter sequence.
    public var accumulateIndex: Int = -1

    private var holdRenderTarget: MetalRenderTarget?

    /// Creates a TAA render pass.
    public override init(
        scene: Scene,
        camera: Camera,
        clearColor: Color = Color(0, 0, 0),
        clearAlpha: CGFloat = 0,
    ) {
        super.init(scene: scene, camera: camera, clearColor: clearColor, clearAlpha: clearAlpha)
        sampleLevel = 0
    }

    public override func setSize(width: Int, height: Int) {
        super.setSize(width: width, height: height)
        guard holdRenderTarget != nil else { return }
        holdRenderTarget?.dispose()
        let target = try? MetalRenderTarget(
            width: max(1, width),
            height: max(1, height),
            pixelFormat: .rgba16Float,
            depthFormat: .invalid,
        )
        target?.texture.name = "TAARenderPass.hold"
        holdRenderTarget = target
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        guard accumulate else {
            super.render(
                renderer: renderer,
                writeBuffer: writeBuffer,
                readBuffer: readBuffer,
                deltaTime: deltaTime,
                maskActive: maskActive,
            )
            accumulateIndex = -1
            return
        }

        let jitterOffsets = SSAARenderPass.jitterVectors[5]
        if sampleRenderTarget == nil {
            let target = try? MetalRenderTarget(
                width: readBuffer.width,
                height: readBuffer.height,
                pixelFormat: .rgba16Float,
                depthFormat: .invalid,
            )
            target?.texture.name = "TAARenderPass.sample"
            sampleRenderTarget = target
        }
        if holdRenderTarget == nil {
            let target = try? MetalRenderTarget(
                width: readBuffer.width,
                height: readBuffer.height,
                pixelFormat: .rgba16Float,
                depthFormat: .invalid,
            )
            target?.texture.name = "TAARenderPass.hold"
            holdRenderTarget = target
        }
        guard let sampleTarget = sampleRenderTarget, let holdTarget = holdRenderTarget else {
            return
        }

        if accumulateIndex == -1 {
            super.render(
                renderer: renderer,
                writeBuffer: holdTarget,
                readBuffer: readBuffer,
                deltaTime: deltaTime,
                maskActive: maskActive,
            )
            accumulateIndex = 0
        }

        let autoClear = renderer.autoClear
        renderer.autoClear = false
        let oldClearColor = renderer.getClearColor()
        let oldClearAlpha = renderer.getClearAlpha()
        let sampleWeight = 1.0 / CGFloat(jitterOffsets.count)

        if accumulateIndex >= 0 && accumulateIndex < jitterOffsets.count {
            copyMaterial.uniforms["opacity"]?.value = sampleWeight
            copyMaterial.uniforms["tDiffuse"]?.value = writeBuffer.texture
            let numSamplesPerFrame = Int(pow(2.0, Double(sampleLevel)))
            if numSamplesPerFrame > 0 {
                for _ in 0..<numSamplesPerFrame {
                    let j = accumulateIndex
                    let jitterOffset = jitterOffsets[j]
                    _ = setViewOffset(
                        on: camera,
                        fullWidth: CGFloat(readBuffer.width),
                        fullHeight: CGFloat(readBuffer.height),
                        x: jitterOffset.x * 0.0625,
                        y: jitterOffset.y * 0.0625,
                        width: CGFloat(readBuffer.width),
                        height: CGFloat(readBuffer.height),
                    )
                    renderer.setRenderTarget(writeBuffer)
                    renderer.setClearColor(clearColor, alpha: clearAlpha)
                    renderer.clear()
                    renderer.render(scene, camera)
                    renderer.setRenderTarget(sampleTarget)
                    if accumulateIndex == 0 {
                        renderer.setClearColor(Color(0, 0, 0), alpha: 0)
                        renderer.clear()
                    }
                    fsQuad.render(renderer)
                    accumulateIndex += 1
                    if accumulateIndex >= jitterOffsets.count { break }
                }
                clearViewOffset(on: camera)
            }
        }

        renderer.setClearColor(clearColor, alpha: clearAlpha)
        let accumulationWeight = CGFloat(accumulateIndex) * sampleWeight
        if accumulationWeight > 0 {
            copyMaterial.uniforms["opacity"]?.value = CGFloat(1)
            copyMaterial.uniforms["tDiffuse"]?.value = sampleTarget.texture
            renderer.setRenderTarget(writeBuffer)
            renderer.clear()
            fsQuad.render(renderer)
        }
        if accumulationWeight < 1 {
            copyMaterial.uniforms["opacity"]?.value = CGFloat(1) - accumulationWeight
            copyMaterial.uniforms["tDiffuse"]?.value = holdTarget.texture
            renderer.setRenderTarget(writeBuffer)
            fsQuad.render(renderer)
        }
        renderer.autoClear = autoClear
        renderer.setClearColor(oldClearColor, alpha: oldClearAlpha)
    }

    public override func dispose() {
        super.dispose()
        holdRenderTarget?.dispose()
        holdRenderTarget = nil
    }
}
