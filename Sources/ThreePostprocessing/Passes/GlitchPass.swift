import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

/// Pass for creating a digital glitch effect.
///
/// ```js
/// const glitchPass = new GlitchPass();
/// composer.addPass( glitchPass );
/// ```
///
/// ```swift
/// let glitchPass = GlitchPass()
/// composer.addPass(glitchPass)
/// ```
@MainActor
public final class GlitchPass: ShaderPass {
    /// Increases the glitch intensity when set.
    public var goWild = false
    private let heightMap: DataTexture
    private var curFrame = 0
    private var randomTrigger = 0

    public init(dtSize: Int = 64) {
        let size = max(1, dtSize)
        var values: [CGFloat] = []
        values.reserveCapacity(size * size)
        for _ in 0..<(size * size) {
            values.append(CGFloat.random(in: 0...1))
        }
        let map = DataTexture(
            TypedArray(values),
            size,
            size,
            RedFormat,
            FloatType,
        )
        map.needsUpdate = true
        heightMap = map
        super.init(shader: .digitalGlitch)
        uniforms["tDisp"]?.value = heightMap
        generateTrigger()
    }

    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        uniforms["seed"]?.value = CGFloat.random(in: 0...1)
        uniforms["byp"]?.value = 0

        if curFrame % max(1, randomTrigger) == 0 || goWild {
            uniforms["amount"]?.value = CGFloat.random(in: 0...1) / 30
            uniforms["angle"]?.value = CGFloat.random(in: -CGFloat.pi...CGFloat.pi)
            uniforms["seed_x"]?.value = CGFloat.random(in: -1...1)
            uniforms["seed_y"]?.value = CGFloat.random(in: -1...1)
            uniforms["distortion_x"]?.value = CGFloat.random(in: 0...1)
            uniforms["distortion_y"]?.value = CGFloat.random(in: 0...1)
            curFrame = 0
            generateTrigger()
        } else if curFrame % max(1, randomTrigger) < max(1, randomTrigger) / 5 {
            uniforms["amount"]?.value = CGFloat.random(in: 0...1) / 90
            uniforms["angle"]?.value = CGFloat.random(in: -CGFloat.pi...CGFloat.pi)
            uniforms["distortion_x"]?.value = CGFloat.random(in: 0...1)
            uniforms["distortion_y"]?.value = CGFloat.random(in: 0...1)
            uniforms["seed_x"]?.value = CGFloat.random(in: -0.3...0.3)
            uniforms["seed_y"]?.value = CGFloat.random(in: -0.3...0.3)
        } else if !goWild {
            uniforms["byp"]?.value = 1
        }

        curFrame += 1
        super.render(
            renderer: renderer,
            writeBuffer: writeBuffer,
            readBuffer: readBuffer,
            deltaTime: deltaTime,
            maskActive: maskActive,
        )
    }

    public override func dispose() {
        heightMap.dispose()
        super.dispose()
    }

    private func generateTrigger() {
        randomTrigger = Int.random(in: 120...240)
    }
}
