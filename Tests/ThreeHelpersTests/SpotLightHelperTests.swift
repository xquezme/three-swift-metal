import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SpotLightHelper")
struct SpotLightHelperTests {
    @Test("Extending")
    func extending() {
        let light = SpotLight(0xaaaaaa)
        let object = SpotLightHelper(light, 0xaaaaaa)
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let light = SpotLight(0xaaaaaa)
        let object = SpotLightHelper(light, 0xaaaaaa)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let light = SpotLight(0xaaaaaa)
        let object = SpotLightHelper(light, 0xaaaaaa)
        #expect(object.type == "SpotLightHelper")
    }

    @Test("isSpotLightHelper")
    func isSpotLightHelper() {
        let object = SpotLightHelper(SpotLight(0xaaaaaa))
        #expect(object.isSpotLightHelper)
    }

    @Test("dispose")
    func dispose() {
        let light = SpotLight(0xaaaaaa)
        let object = SpotLightHelper(light, 0xaaaaaa)
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let light = SpotLight(0xaaaaaa)
        let helper = SpotLightHelper(light)
        #expect(helper.light === light)
        #expect(helper.color == nil)
        #expect(!helper.matrixAutoUpdate)
        #expect(helper.children.count == 1)
        #expect(helper.cone === helper.children[0])
        #expect(geometryAttributeValues(helper.cone.geometry, "position").count == 74 * 3)
        if let material = helper.cone.material as? LineBasicMaterial {
            #expect(!material.fog)
            #expect(!material.toneMapped)
            expectColorClose(material.color, light.color)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
        let expectedWidth = 1000 * tan(light.angle)
        expectClose(helper.cone.scale.x, expectedWidth, tolerance: 1e-3)
        expectClose(helper.cone.scale.y, expectedWidth, tolerance: 1e-3)
        expectClose(helper.cone.scale.z, 1000)
    }

    @Test("update with distance and angle")
    func updateDistanceAndAngle() {
        let light = SpotLight(0xffffff)
        light.distance = 10
        light.angle = 0.5
        let helper = SpotLightHelper(light)
        helper.update()
        let expectedWidth = 10 * tan(CGFloat(0.5))
        expectClose(helper.cone.scale.x, expectedWidth)
        expectClose(helper.cone.scale.y, expectedWidth)
        expectClose(helper.cone.scale.z, 10)
    }

    @Test("update follows light color and target")
    func updateColorAndTarget() {
        let light = SpotLight(0xffffff)
        let helper = SpotLightHelper(light)
        light.color.setHex(0xff0000)
        light.position.set(0, 5, 0)
        light.target.position.set(0, 0, 2)
        helper.update()
        if let material = helper.cone.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        #expect(helper.matrix == light.matrixWorld)
        helper.updateMatrixWorld()
        #expect(helper.matrixWorld == light.matrixWorld)
    }

    @Test("custom color")
    func customColor() {
        let light = SpotLight(0x00ff00)
        let helper = SpotLightHelper(light, 0xff0000)
        #expect(helper.color != nil)
        if let material = helper.cone.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        light.color.setHex(0x0000ff)
        helper.update()
        if let material = helper.cone.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
    }

    @Test("update under parent")
    func updateUnderParent() {
        let light = SpotLight(0xffffff)
        let helper = SpotLightHelper(light)
        let parent = Group()
        parent.position.set(10, 0, 0)
        parent.add(helper)
        helper.update()

        var expected = parent.matrixWorld
        expected.invert()
        expected.multiply(light.matrixWorld)
        #expect(helper.matrix == expected)
        expectClose(helper.matrix.elements[12], -10, tolerance: 1e-4)

        helper.updateMatrixWorld(true)
        #expect(helper.matrixWorld == light.matrixWorld)
    }
}
