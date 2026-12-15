import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("LightProbeGridUtils")
struct LightProbeGridUtilsTests {
    @Test("Replaces and restores sun lights")
    func replaceAndRestore() {
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
        mesh.castShadow = true
        scene.add(mesh)
        let sun = SunLight(0xffffff, 2)
        sun.castShadow = true
        sun.position.set(0, 1, 0)
        scene.add(sun)
        scene.updateMatrixWorld(true)
        let hiddenSun = SunLight(0xffffff, 1)
        hiddenSun.castShadow = true
        hiddenSun.visible = false
        scene.add(hiddenSun)
        let replacements = LightProbeGridUtils.replaceSunLights(scene)
        #expect(replacements?.count == 1)
        #expect(sun.visible == false)
        #expect(hiddenSun.visible == false)
        guard let replacement = replacements?.first else {
            Issue.record("Expected a replacement")
            return
        }
        #expect(replacement.bakeLight.parent === scene)
        #expect(replacement.bakeLight.target.parent === scene)
        #expect(replacement.bakeLight.castShadow == true)
        #expect(replacement.bakeLight.intensity == 2)
        if let camera = replacement.bakeLight.shadow.camera as? OrthographicCamera {
            #expect(camera.left == -camera.right)
            #expect(camera.near > 0)
        }
        LightProbeGridUtils.restoreSunLights(scene, replacements ?? [])
        #expect(sun.visible == true)
        #expect(replacement.bakeLight.parent == nil)
        #expect(replacement.bakeLight.target.parent == nil)

        let emptyScene = Scene()
        #expect(LightProbeGridUtils.replaceSunLights(emptyScene) == nil)
    }
}
