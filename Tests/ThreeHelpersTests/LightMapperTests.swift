import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("LightMapper")
struct LightMapperTests {
    @Test("Accumulates samples and manages bake objects")
    func mapper() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let mapper = LightMapper(renderer: renderer, size: 32)
        #expect(mapper.size == 32)
        #expect(mapper.samples == 0)
        #expect(mapper.accumulation != nil)
        #expect(mapper.texture.channel == 1)
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        mapper.addObjects([mesh])
        #expect(mapper.objects.count == 1)
        #expect(mapper.proxies.count == 1)
        #expect(mapper.scene.children.count == 1)
        mapper.update()
        #expect(mapper.samples == 1)
        mapper.update(samples: 3)
        #expect(mapper.samples == 4)
        mapper.reset()
        #expect(mapper.samples == 0)
        mapper.dispose()
        #expect(mapper.objects.isEmpty)
        #expect(mapper.accumulation == nil)
    }
}
