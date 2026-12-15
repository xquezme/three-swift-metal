import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

@MainActor
@Suite("LightProbeGridWebGL")
struct LightProbeGridWebGLTests {
    @Test("Bakes ambient SH atlas and fills padding")
    func bake() throws {
        let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
        let scene = Scene()
        scene.background = Color(1, 0, 0)
        let grid = LightProbeGridWebGL(width: 1, height: 1, depth: 1, widthProbes: 1, heightProbes: 1, depthProbes: 1)
        #expect(grid.type == "LightProbeGridWebGL")
        #expect(grid.getProbePosition(0, 0, 0) == Vector3(0, 0, 0))
        try grid.bake(renderer: renderer, scene: scene, options: ["cubemapSize": 4])
        let texture = try #require(grid.texture as? Data3DTexture)
        #expect(texture.width == 1)
        #expect(texture.height == 1)
        #expect(texture.depth == 21)
        guard case .typedArray(let stored, _, _, _) = texture.image else {
            Issue.record("Missing atlas data")
            return
        }
        let values = try #require(stored).toArray()
        #expect(values.count == 1 * 1 * 21 * 4)
        // sub-volume 0 slice 1 contains c0.rgb and c1.r
        #expect(values[1 * 4] > 0.1)
        #expect(abs(values[1 * 4 + 1]) < 0.01)
        #expect(abs(values[1 * 4 + 2]) < 0.01)
        // padding slices copy nearest data slices
        #expect(values[0] == values[1 * 4])
        // last sub-volume stores c8.rgb and zero alpha
        let lastSlice = 6 * 3 + 1
        #expect(values[lastSlice * 4 + 3] == 0)

        #expect(throws: LightProbeGridWebGLError.self) {
            try grid.bake(renderer: renderer, scene: scene, options: ["start": 2])
        }
        #expect(throws: LightProbeGridWebGLError.self) {
            try grid.bake(renderer: renderer, scene: scene, options: ["bounces": 1, "count": 0])
        }
        grid.dispose()
        #expect(grid.texture == nil)
    }
}
