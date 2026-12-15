import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PlaneHelper")
struct PlaneHelperTests {
    @Test("Extending")
    func extending() {
        let object = PlaneHelper()
        let base: Line = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = PlaneHelper()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = PlaneHelper()
        #expect(object.type == "PlaneHelper")
    }

    @Test("isPlaneHelper")
    func isPlaneHelper() {
        let object = PlaneHelper()
        #expect(object.isPlaneHelper)
    }

    @Test("dispose")
    func dispose() {
        let object = PlaneHelper()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let helper = PlaneHelper()
        #expect(helper.plane.equals(Plane()))
        #expect(helper.size == 1)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 24)
        #expect(helper.geometry.boundingSphere != nil)
        #expect(helper.children.count == 1)
        if let material = helper.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xffff00))
            #expect(!material.toneMapped)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
        guard let mesh = helper.children.first as? Mesh else {
            Issue.record("child should be a Mesh")
            return
        }
        #expect(geometryAttributeValues(mesh.geometry, "position").count == 18)
        #expect(mesh.geometry.boundingSphere != nil)
        if let material = mesh.material as? MeshBasicMaterial {
            expectColorClose(material.color, Color(0xffff00))
            #expect(material.opacity == 0.2)
            #expect(material.transparent)
            #expect(!material.depthWrite)
            #expect(!material.toneMapped)
        } else {
            Issue.record("child material should be MeshBasicMaterial")
        }
    }

    @Test("constructor parameters")
    func constructorParameters() {
        let plane = Plane(Vector3(1, 0, 0), 3)
        let helper = PlaneHelper(plane, 4, 0xff0000)
        #expect(helper.plane.equals(plane))
        #expect(helper.size == 4)
        if let material = helper.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        if let mesh = helper.children.first as? Mesh,
            let material = mesh.material as? MeshBasicMaterial
        {
            expectColorClose(material.color, Color(0xff0000))
        }
    }

    @Test("updateMatrixWorld")
    func updateMatrixWorld() {
        let plane = Plane(Vector3(1, 0, 0), 3)
        let helper = PlaneHelper(plane, 4)
        helper.updateMatrixWorld()
        expectClose(helper.scale, Vector3(2, 2, 1))
        expectClose(helper.position, Vector3(-3, 0, 0), tolerance: 1e-4)
        #expect(helper.matrixWorld.determinant() != 0)
    }
}
