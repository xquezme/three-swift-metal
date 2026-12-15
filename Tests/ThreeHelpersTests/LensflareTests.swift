import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

@MainActor
@Suite("Lensflare")
struct LensflareTests {
    @Test("Adds elements and renders additive flares")
    func flare() throws {
        let flare = Lensflare()
        #expect(flare.isLensflare)
        #expect(flare.type == "Lensflare")
        #expect(flare.frustumCulled == false)
        #expect(flare.renderOrder == Int.max)
        let texture = Texture()
        let element = LensflareElement(texture: texture, size: 128, distance: 0.5, color: Color(0xff8800))
        flare.addElement(element)
        #expect(flare.elements.count == 1)
        #expect(flare.children.count == 1)
        let sprite = flare.children.first as? Sprite
        #expect(sprite?.material.map === texture)
        #expect(sprite?.material.blending == AdditiveBlending)

        let scene = Scene()
        scene.add(flare)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        camera.lookAt(Vector3(0, 0, 0))
        scene.updateMatrixWorld(true)
        let renderer = try MetalRenderer(offscreenWidth: 32, offscreenHeight: 32)
        renderer.render(scene, camera)
        #expect(sprite?.visible == true)
        flare.dispose()
    }
}
