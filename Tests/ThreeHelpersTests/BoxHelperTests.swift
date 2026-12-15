import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("BoxHelper")
struct BoxHelperTests {
    private func makeGeometries() -> [BufferGeometry] {
        let boxGeometry = BoxGeometry()
        let box = Mesh(boxGeometry)
        let boxHelper = BoxHelper(box)

        let sphereGeometry = SphereGeometry()
        let sphere = Mesh(sphereGeometry)
        let sphereBoxHelper = BoxHelper(sphere)

        return [boxHelper.geometry, sphereBoxHelper.geometry]
    }

    @Test("Extending")
    func extending() {
        let object = BoxHelper()
        let base: LineSegments = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = BoxHelper()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = BoxHelper()
        #expect(object.type == "BoxHelper")
    }

    @Test("isBoxHelper")
    func isBoxHelper() {
        let object = BoxHelper()
        #expect(object.isBoxHelper)
    }

    @Test("dispose")
    func dispose() {
        let object = BoxHelper()
        object.dispose()
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        runStandardGeometryTests(makeGeometries())
    }

    @Test("defaults")
    func defaults() {
        let helper = BoxHelper()
        #expect(helper.object == nil)
        #expect(!helper.matrixAutoUpdate)
        #expect(helper.geometry.index?.count == 24)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 24)
        #expect(helper.geometry.boundingSphere == nil)
        if let material = helper.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xffff00))
            #expect(!material.toneMapped)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }

    @Test("update bounds")
    func updateBounds() {
        let geometry = BoxGeometry(2, 4, 6)
        let mesh = Mesh(geometry)
        mesh.position.set(1, 2, 3)
        let helper = BoxHelper(mesh, 0xffff00)
        #expect(helper.object === mesh)
        #expect(
            geometryAttributeValues(helper.geometry, "position") == [
                2, 4, 6,
                0, 4, 6,
                0, 0, 6,
                2, 0, 6,
                2, 4, 0,
                0, 4, 0,
                0, 0, 0,
                2, 0, 0,
            ]
        )
        #expect(helper.geometry.boundingSphere != nil)

        mesh.position.set(2, 2, 2)
        mesh.updateMatrixWorld(true)
        helper.update()
        #expect(
            geometryAttributeValues(helper.geometry, "position") == [
                3, 4, 5,
                1, 4, 5,
                1, 0, 5,
                3, 0, 5,
                3, 4, -1,
                1, 4, -1,
                1, 0, -1,
                3, 0, -1,
            ]
        )
    }

    @Test("setFromObject")
    func setFromObject() {
        let box = Mesh(BoxGeometry(2, 2, 2))
        let helper = BoxHelper()
        let result = helper.setFromObject(box)
        #expect(result === helper)
        #expect(helper.object === box)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 24)
        let positions = geometryAttributeValues(helper.geometry, "position")
        expectAttributeClose(Array(positions.prefix(3)), [1, 1, 1])
        expectAttributeClose(Array(positions.suffix(3)), [1, -1, -1])
    }

    @Test("color")
    func color() {
        let box = Mesh(BoxGeometry())
        let helper = BoxHelper(box, 0xff0000)
        if let material = helper.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }

    @Test("copy")
    func copy() {
        let box = Mesh(BoxGeometry())
        let source = BoxHelper(box, 0xff0000)
        let copy = source.clone()
        #expect(copy !== source)
        #expect(copy.object === source.object)
        expectClose(copy.position, source.position)
    }
}
