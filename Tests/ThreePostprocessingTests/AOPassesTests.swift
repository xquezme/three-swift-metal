import Testing
import ThreeCore
import ThreeMath
import ThreeObjects
import ThreePostprocessing
import ThreeRenderMetal

@MainActor
@Suite("AOPasses")
struct AOPassesTests {
    @Test("Constructs SSAO, SAO, and GTAO passes")
    func passes() throws {
        let scene = Scene()
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        let ssao = SSAOPass(scene: scene, camera: camera, width: 32, height: 32, kernelSize: 16)
        #expect(ssao.width == 32 && ssao.height == 32)
        #expect(ssao.kernelSize == 16)
        #expect(ssao.kernel.count == 16)
        #expect(ssao.kernelRadius == 8)
        #expect(ssao.minDistance == 0.005 && ssao.maxDistance == 0.1)
        #expect(ssao.clear && !ssao.needsSwap)
        #expect(ssao.ssaoMaterial.name == "SSAOPass.material")
        #expect(ssao.ssaoMaterial.uniforms.count > 0)
        #expect(ssao.ssaoRenderTarget != nil)
        ssao.setSize(width: 64, height: 48)
        #expect(ssao.width == 64 && ssao.height == 48)

        let sao = SAOPass(scene: scene, camera: camera, resolution: Vector2(64, 64))
        #expect(sao.resolution.x == 64)
        #expect(sao.output == .beauty)
        #expect(sao.params.saoIntensity == 0.18)
        #expect(sao.params.saoSamples == 2)
        #expect(sao.saoRenderTarget != nil)
        sao.setSize(width: 128, height: 96)
        #expect(sao.resolution.y == 96)

        let gtao = GTAOPass(scene: scene, camera: camera, width: 32, height: 32)
        #expect(gtao.width == 32 && gtao.height == 32)
        #expect(gtao.output == 0 && gtao.blendIntensity == 1)
        #expect(gtao.pdRings == 2 && gtao.pdSamples == 16)
        #expect(gtao.gtaoRenderTarget != nil)
        gtao.setSize(width: 48, height: 48)
        #expect(gtao.width == 48)

        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let write = try MetalRenderTarget(width: 64, height: 64)
        let read = try MetalRenderTarget(width: 64, height: 64)
        ssao.render(renderer: renderer, writeBuffer: write, readBuffer: read, deltaTime: 0, maskActive: false)
        sao.render(renderer: renderer, writeBuffer: write, readBuffer: read, deltaTime: 0, maskActive: false)
        gtao.render(renderer: renderer, writeBuffer: write, readBuffer: read, deltaTime: 0, maskActive: false)
        ssao.dispose()
        sao.dispose()
        gtao.dispose()
        #expect(ssao.ssaoRenderTarget == nil)
        #expect(sao.saoRenderTarget == nil)
        #expect(gtao.gtaoRenderTarget == nil)
    }
}
