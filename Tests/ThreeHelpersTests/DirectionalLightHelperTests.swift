import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("DirectionalLightHelper")
struct DirectionalLightHelperTests {
    @Test("Extending")
    func extending() {
        let light = DirectionalLight(0xaaaaaa)
        let object = DirectionalLightHelper(light, 1, 0xaaaaaa)
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let light = DirectionalLight(0xaaaaaa)
        let object = DirectionalLightHelper(light, 1, 0xaaaaaa)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let light = DirectionalLight(0xaaaaaa)
        let object = DirectionalLightHelper(light, 1, 0xaaaaaa)
        #expect(object.type == "DirectionalLightHelper")
    }

    @Test("isDirectionalLightHelper")
    func isDirectionalLightHelper() {
        let light = DirectionalLight(0xaaaaaa)
        let object = DirectionalLightHelper(light)
        #expect(object.isDirectionalLightHelper)
    }

    @Test("dispose")
    func dispose() {
        let light = DirectionalLight(0xaaaaaa)
        let object = DirectionalLightHelper(light, 1, 0xaaaaaa)
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let light = DirectionalLight(0xaaaaaa)
        let helper = DirectionalLightHelper(light, 2)
        #expect(helper.light === light)
        #expect(helper.color == nil)
        #expect(!helper.matrixAutoUpdate)
        #expect(helper.children.count == 2)
        #expect(helper.lightPlane === helper.children[0])
        #expect(helper.targetLine === helper.children[1])
        #expect(helper.lightPlane.material === helper.targetLine.material)
        expectAttributeClose(
            geometryAttributeValues(helper.lightPlane.geometry, "position"),
            [
                -2, 2, 0,
                2, 2, 0,
                2, -2, 0,
                -2, -2, 0,
                -2, 2, 0,
            ],
        )
        expectAttributeClose(
            geometryAttributeValues(helper.targetLine.geometry, "position"),
            [
                0, 0, 0, 0, 0, 1,
            ],
        )
        if let material = helper.lightPlane.material as? LineBasicMaterial {
            #expect(!material.fog)
            #expect(!material.toneMapped)
            expectColorClose(material.color, light.color)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
        expectClose(helper.targetLine.scale.z, 1)
    }

    @Test("update")
    func update() {
        let light = DirectionalLight(0xffffff)
        light.position.set(0, 5, 0)
        light.target.position.set(0, 0, 2)
        let helper = DirectionalLightHelper(light, 5)
        #expect(helper.matrix == light.matrixWorld)
        expectClose(helper.targetLine.scale.z, (5 * 5 + 2 * 2).squareRoot(), tolerance: 1e-4)

        light.position.set(3, 0, 0)
        light.color.setHex(0x00ff00)
        helper.update()
        #expect(helper.matrix == light.matrixWorld)
        expectClose(helper.targetLine.scale.z, (3 * 3 + 2 * 2).squareRoot(), tolerance: 1e-4)
        if let material = helper.lightPlane.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0x00ff00))
        }
    }

    @Test("custom color")
    func customColor() {
        let light = DirectionalLight(0x00ff00)
        let helper = DirectionalLightHelper(light, 5, 0xff0000)
        #expect(helper.color != nil)
        if let color = helper.color {
            expectColorClose(color, Color(0xff0000))
        }
        if let material = helper.lightPlane.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        if let material = helper.targetLine.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        light.color.setHex(0x0000ff)
        helper.update()
        if let material = helper.lightPlane.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
    }
}
