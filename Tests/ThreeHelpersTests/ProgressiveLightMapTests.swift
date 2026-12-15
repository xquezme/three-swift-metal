import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("ProgressiveLightMap")
struct ProgressiveLightMapTests {
    @Test("Accumulates lightmap targets and debug plane")
    func lightMap() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let parent = Group()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshStandardMaterial())
        parent.add(mesh)
        let light = DirectionalLight()
        light.position.set(1, 2, 1)
        parent.add(light)
        let plm = ProgressiveLightMap(renderer: renderer, res: 32)
        #expect(plm.progressiveLightMap1 != nil)
        #expect(plm.progressiveLightMap2 != nil)
        #expect(plm.progressiveLightMap1?.texture.channel == 0)
        #expect(plm.progressiveLightMap2?.texture.channel == 1)
        plm.addObjectsToLightMap([mesh, light])
        #expect(plm.lightMapContainers.count == 1)
        #expect(plm.scene.children.contains { $0 === light })
        #expect(mesh.geometry.attributes["uv1"] != nil)
        #expect(plm.uvBoxes.count == 1)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 4)
        plm.update(camera: camera)
        #expect(!plm.firstUpdate)
        #expect(plm.buffer1Active)
        plm.showDebugLightmap(true)
        #expect(plm.labelMesh != nil)
        plm.showDebugLightmap(false)
        #expect(plm.labelMesh?.visible == false)
        plm.dispose()
        #expect(plm.lightMapContainers.isEmpty)
        #expect(plm.labelMesh == nil)
        #expect(plm.progressiveLightMap1 == nil)
    }
}
