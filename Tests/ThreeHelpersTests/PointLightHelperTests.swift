import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PointLightHelper")
struct PointLightHelperTests {
    @Test("Extending")
    func extending() {
        let light = PointLight(0xaaaaaa)
        let object = PointLightHelper(light, 1, 0xaaaaaa)
        let base: Mesh = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let light = PointLight(0xaaaaaa)
        let object = PointLightHelper(light, 1, 0xaaaaaa)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let light = PointLight(0xaaaaaa)
        let object = PointLightHelper(light, 1, 0xaaaaaa)
        #expect(object.type == "PointLightHelper")
    }

    @Test("isPointLightHelper")
    func isPointLightHelper() {
        let object = PointLightHelper(PointLight(0xaaaaaa))
        #expect(object.isPointLightHelper)
    }

    @Test("dispose")
    func dispose() {
        let light = PointLight(0xaaaaaa)
        let object = PointLightHelper(light, 1, 0xaaaaaa)
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let light = PointLight(0xaaaaaa)
        let helper = PointLightHelper(light)
        #expect(helper.light === light)
        #expect(helper.color == nil)
        #expect(!helper.matrixAutoUpdate)
        #expect((helper.geometry as? SphereGeometry)?.parameters.radius == 1)
        #expect(helper.matrix == light.matrixWorld)
        if let material = helper.material as? MeshBasicMaterial {
            #expect(material.wireframe)
            #expect(!material.fog)
            #expect(!material.toneMapped)
            expectColorClose(material.color, light.color)
        } else {
            Issue.record("material should be MeshBasicMaterial")
        }
    }

    @Test("sphereSize and color")
    func sphereSizeAndColor() {
        let light = PointLight(0x00ff00)
        let helper = PointLightHelper(light, 3, 0xff0000)
        #expect((helper.geometry as? SphereGeometry)?.parameters.radius == 3)
        if let material = helper.material as? MeshBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        light.color.setHex(0x0000ff)
        helper.update()
        if let material = helper.material as? MeshBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
    }

    @Test("update")
    func update() {
        let light = PointLight(0xaaaaaa)
        let helper = PointLightHelper(light, 1)
        light.position.set(1, 2, 3)
        light.color.setHex(0xff0000)
        helper.update()
        #expect(helper.matrix == light.matrixWorld)
        if let material = helper.material as? MeshBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        helper.updateMatrixWorld()
        #expect(helper.matrixWorld == light.matrixWorld)
    }
}
