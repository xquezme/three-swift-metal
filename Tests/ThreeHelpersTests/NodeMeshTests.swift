import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

@MainActor
@Suite("Node-style meshes")
struct NodeMeshTests {
    @Test("SkyMesh and water mesh properties and rendering")
    func nodeStyleMeshes() throws {
        let sky = SkyMesh()
        #expect(sky.isSky && sky.isSkyMesh)
        sky.turbidity = 4
        sky.rayleigh = 2
        sky.mieCoefficient = 0.01
        sky.mieDirectionalG = 0.7
        sky.sunPosition = Vector3(0, 1, 0)
        sky.cloudScale = 0.001
        sky.cloudSpeed = 0.002
        sky.cloudCoverage = 0.5
        sky.cloudDensity = 0.6
        sky.cloudElevation = 0.7
        sky.showSunDisc = 0
        #expect(sky.turbidity == 4 && sky.rayleigh == 2 && sky.showSunDisc == 0)

        let water = WaterMesh(geometry: PlaneGeometry(4, 4))
        #expect(water.isWaterMesh && water.type == "WaterMesh")
        water.alpha = 0.5
        water.size = 2
        water.distortionScale = 10
        #expect(water.alpha == 0.5 && water.size == 2 && water.distortionScale == 10)
        #expect(water.material.transparent)

        let water2 = Water2Mesh(geometry: PlaneGeometry(4, 4))
        #expect(water2.isWater && water2.type == "Water2Mesh")
        water2.color = Color(0x336699)
        water2.reflectivity = 0.3
        water2.normalScale = 2
        #expect(water2.reflectivity == 0.3 && water2.normalScale == 2)
        #expect(water2.material.transparent)

        let renderer = try MetalRenderer(offscreenWidth: 32, offscreenHeight: 32)
        let scene = Scene()
        let box = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(box)
        scene.add(sky)
        let plane = PlaneGeometry(4, 4)
        let waterMesh = WaterMesh(geometry: plane)
        waterMesh.position.y = -1
        scene.add(waterMesh)
        let water2Mesh = Water2Mesh(geometry: plane)
        water2Mesh.position.y = -2
        scene.add(water2Mesh)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 1, 5)
        camera.lookAt(Vector3(0, 0, 0))
        scene.updateMatrixWorld(true)
        renderer.render(scene, camera)
        #expect(waterMesh.visible && water2Mesh.visible && sky.visible)
    }
}
