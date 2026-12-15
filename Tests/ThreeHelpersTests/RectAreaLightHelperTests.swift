import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("RectAreaLightHelper")
struct RectAreaLightHelperTests {
    @Test("Defaults and structure")
    func defaults() {
        let helper = RectAreaLightHelper()
        #expect((helper as Any) is Line)
        #expect(helper.type == "RectAreaLightHelper")
        #expect(helper.isRectAreaLightHelper)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 15)
        #expect(helper.geometry.boundingSphere != nil)
        #expect(helper.children.count == 1)
        let material = helper.material as? LineBasicMaterial
        #expect(material != nil)
        #expect(material?.fog == false)
        let child = helper.children.first as? Mesh
        #expect(child != nil)
        #expect(geometryAttributeValues(child?.geometry ?? BufferGeometry(), "position").count == 18)
        let childMaterial = child?.material as? MeshBasicMaterial
        #expect(childMaterial?.side == BackSide)
        #expect(childMaterial?.fog == false)
    }

    @Test("Tracks light size, color, and transform")
    func updateAndDispose() {
        let light = RectAreaLight(0xff0000, 2, 4, 2)
        let helper = RectAreaLightHelper(light)
        #expect(helper.light === light)
        helper.updateMatrixWorld()
        #expect(helper.scale.x == 2)
        #expect(helper.scale.y == 1)
        #expect(helper.scale.z == 1)
        let material = helper.material as? LineBasicMaterial
        expectColorClose(material?.color ?? Color(), Color(1, 0, 0))
        let explicit = RectAreaLightHelper(light, 0x00ff00)
        explicit.updateMatrixWorld()
        let explicitMaterial = explicit.material as? LineBasicMaterial
        expectColorClose(explicitMaterial?.color ?? Color(), Color(0, 1, 0))
        helper.dispose()
        explicit.dispose()
    }
}
