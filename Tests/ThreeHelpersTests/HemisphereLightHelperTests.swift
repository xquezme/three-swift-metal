import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("HemisphereLightHelper")
struct HemisphereLightHelperTests {
    @Test("Extending")
    func extending() {
        let light = HemisphereLight(0x123456)
        let object = HemisphereLightHelper(light, 1, 0xabc012)
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let light = HemisphereLight(0x123456)
        let object = HemisphereLightHelper(light, 1, 0xabc012)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let light = HemisphereLight(0x123456)
        let object = HemisphereLightHelper(light, 1, 0xabc012)
        #expect(object.type == "HemisphereLightHelper")
    }

    @Test("isHemisphereLightHelper")
    func isHemisphereLightHelper() {
        let object = HemisphereLightHelper(HemisphereLight(0x123456))
        #expect(object.isHemisphereLightHelper)
    }

    @Test("dispose")
    func dispose() {
        let light = HemisphereLight(0x123456)
        let object = HemisphereLightHelper(light, 1, 0xabc012)
        object.dispose()
    }

    @Test("defaults and colors")
    func defaultsAndColors() {
        let light = HemisphereLight(0x123456, 0xabc012, 1)
        let helper = HemisphereLightHelper(light, 5)
        #expect(helper.light === light)
        #expect(helper.color == nil)
        #expect(!helper.matrixAutoUpdate)
        #expect(helper.children.count == 1)
        guard let mesh = helper.children.first as? Mesh else {
            Issue.record("child should be a Mesh")
            return
        }
        #expect(helper.material === mesh.material)
        #expect(helper.material.wireframe)
        #expect(!helper.material.fog)
        #expect(!helper.material.toneMapped)
        #expect(helper.material.vertexColors)
        #expect(mesh.geometry.attributes["color"] != nil)
        if let geometry = mesh.geometry as? OctahedronGeometry {
            #expect(geometry.parameters.radius == 5)
        }
        guard let colorAttribute = mesh.geometry.attributes["color"] as? BufferAttribute else {
            Issue.record("missing color attribute")
            return
        }
        let count = colorAttribute.count
        #expect(count > 0)
        let sky = light.color
        let ground = light.groundColor
        for index in 0..<count {
            let expected = CGFloat(index) < CGFloat(count) / 2 ? sky : ground
            expectClose(colorAttribute.getX(index), expected.r)
            expectClose(colorAttribute.getY(index), expected.g)
            expectClose(colorAttribute.getZ(index), expected.b)
        }
    }

    @Test("custom color")
    func customColor() {
        let light = HemisphereLight(0x123456, 0xabc012, 1)
        let helper = HemisphereLightHelper(light, 5, 0xff0000)
        #expect(helper.material.vertexColors == false)
        expectColorClose(helper.material.color, Color(0xff0000))
        light.color.setHex(0x00ff00)
        helper.update()
        expectColorClose(helper.material.color, Color(0xff0000))
    }

    @Test("update follows light")
    func updateFollowsLight() {
        let light = HemisphereLight(0x123456, 0xabc012, 1)
        let helper = HemisphereLightHelper(light, 2)
        light.color.setHex(0xff0000)
        light.groundColor.setHex(0x0000ff)
        light.position.set(0, 3, 0)
        helper.update()
        #expect(helper.matrix == light.matrixWorld)
        guard let mesh = helper.children.first as? Mesh,
            let colorAttribute = mesh.geometry.attributes["color"] as? BufferAttribute
        else {
            Issue.record("missing mesh color attribute")
            return
        }
        expectColorClose(
            Color(colorAttribute.getX(0), colorAttribute.getY(0), colorAttribute.getZ(0)),
            Color(0xff0000),
        )
        let last = colorAttribute.count - 1
        expectColorClose(
            Color(colorAttribute.getX(last), colorAttribute.getY(last), colorAttribute.getZ(last)),
            Color(0x0000ff),
        )
        helper.updateMatrixWorld()
        #expect(helper.matrixWorld == light.matrixWorld)
    }
}
