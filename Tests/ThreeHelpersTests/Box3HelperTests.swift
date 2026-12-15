import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Box3Helper")
struct Box3HelperTests {
    @Test("Extending")
    func extending() {
        let object = Box3Helper()
        let base: LineSegments = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Box3Helper()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Box3Helper()
        #expect(object.type == "Box3Helper")
    }

    @Test("isBox3Helper")
    func isBox3Helper() {
        let object = Box3Helper()
        #expect(object.isBox3Helper)
    }

    @Test("dispose")
    func dispose() {
        let object = Box3Helper()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let helper = Box3Helper()
        #expect(helper.box.isEmpty())
        #expect(helper.geometry.index?.count == 24)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 24)
        #expect(helper.geometry.boundingSphere != nil)
        if let material = helper.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xffff00))
            #expect(!material.toneMapped)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }

    @Test("updateMatrixWorld")
    func updateMatrixWorld() {
        var box = Box3()
        box.setFromCenterAndSize(Vector3(1, 1, 1), Vector3(2, 1, 3))
        let helper = Box3Helper(box)
        helper.updateMatrixWorld()
        expectClose(helper.position, Vector3(1, 1, 1))
        expectClose(helper.scale, Vector3(1, 0.5, 1.5))
        #expect(helper.matrixWorld.determinant() != 0)
    }

    @Test("empty box skips update")
    func emptyBox() {
        let helper = Box3Helper()
        helper.position.set(4, 5, 6)
        helper.updateMatrixWorld()
        expectClose(helper.position, Vector3(4, 5, 6))
        expectClose(helper.scale, Vector3(1, 1, 1))
    }

    @Test("color")
    func color() {
        var box = Box3()
        box.setFromCenterAndSize(Vector3(0, 0, 0), Vector3(1, 1, 1))
        let helper = Box3Helper(box, 0xff0000)
        if let material = helper.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }
}
