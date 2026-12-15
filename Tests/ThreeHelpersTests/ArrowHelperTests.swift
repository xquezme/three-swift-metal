import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ArrowHelper")
struct ArrowHelperTests {
    @Test("Extending")
    func extending() {
        let object = ArrowHelper()
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ArrowHelper()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = ArrowHelper()
        #expect(object.type == "ArrowHelper")
    }

    @Test("isArrowHelper")
    func isArrowHelper() {
        let object = ArrowHelper()
        #expect(object.isArrowHelper)
    }

    @Test("dispose")
    func dispose() {
        let object = ArrowHelper()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let object = ArrowHelper()
        #expect(object.children.count == 2)
        #expect(object.line === object.children[0])
        #expect(object.cone === object.children[1])
        #expect(object.position == Vector3(0, 0, 0))
        #expect(!object.line.matrixAutoUpdate)
        #expect(!object.cone.matrixAutoUpdate)
        #expect(geometryAttributeValues(object.line.geometry, "position") == [0, 0, 0, 0, 1, 0])
        expectClose(object.line.scale, Vector3(1, 0.8, 1))
        expectClose(object.cone.scale, Vector3(0.04, 0.2, 0.04))
        expectClose(object.cone.position, Vector3(0, 1, 0))

        let lineMaterial = object.line.material as? LineBasicMaterial
        let coneMaterial = object.cone.material as? MeshBasicMaterial
        #expect(lineMaterial != nil)
        #expect(coneMaterial != nil)
        if let lineMaterial, let coneMaterial {
            expectColorClose(lineMaterial.color, Color(0xffff00))
            expectColorClose(coneMaterial.color, Color(0xffff00))
            #expect(!lineMaterial.toneMapped)
            #expect(!coneMaterial.toneMapped)
        }
    }

    @Test("shares line and cone geometries")
    func sharedGeometry() {
        let first = ArrowHelper()
        let second = ArrowHelper(Vector3(1, 0, 0), Vector3(0, 0, 0), 2, 0xff0000)
        #expect(first.line.geometry === second.line.geometry)
        #expect(first.cone.geometry === second.cone.geometry)
    }

    @Test("constructor parameters")
    func constructorParameters() {
        let dir = Vector3(0, 1, 0)
        let origin = Vector3(1, 2, 3)
        let helper = ArrowHelper(dir, origin, 4, 0xff0000, 1, 0.5)
        expectClose(helper.position, origin)
        expectClose(helper.quaternion, Quaternion(0, 0, 0, 1))
        expectClose(helper.line.scale, Vector3(1, 3, 1))
        expectClose(helper.cone.scale, Vector3(0.5, 1, 0.5))
        expectClose(helper.cone.position, Vector3(0, 4, 0))
        if let material = helper.line.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        } else {
            Issue.record("line material should be LineBasicMaterial")
        }
        if let material = helper.cone.material as? MeshBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        } else {
            Issue.record("cone material should be MeshBasicMaterial")
        }
    }

    @Test("setDirection")
    func setDirection() {
        let helper = ArrowHelper()

        helper.setDirection(Vector3(0, 1, 0))
        expectClose(helper.quaternion, Quaternion(0, 0, 0, 1))

        helper.setDirection(Vector3(0, -1, 0))
        expectClose(helper.quaternion, Quaternion(1, 0, 0, 0))

        helper.setDirection(Vector3(1, 0, 0))
        var up = Vector3(0, 1, 0)
        up.applyQuaternion(helper.quaternion)
        expectClose(up, Vector3(1, 0, 0), tolerance: 1e-4)

        helper.setDirection(Vector3(0, 0, 1))
        up = Vector3(0, 1, 0)
        up.applyQuaternion(helper.quaternion)
        expectClose(up, Vector3(0, 0, 1), tolerance: 1e-4)
    }

    @Test("setLength")
    func setLength() {
        let helper = ArrowHelper()
        helper.setLength(2)
        expectClose(helper.line.scale, Vector3(1, 1.6, 1))
        expectClose(helper.cone.scale, Vector3(0.08, 0.4, 0.08))
        expectClose(helper.cone.position, Vector3(0, 2, 0))

        helper.setLength(3, 1, 0.5)
        expectClose(helper.line.scale, Vector3(1, 2, 1))
        expectClose(helper.cone.scale, Vector3(0.5, 1, 0.5))
        expectClose(helper.cone.position, Vector3(0, 3, 0))

        helper.setLength(0.01, 0.5)
        expectClose(helper.line.scale.y, 0.0001)
    }

    @Test("setColor")
    func setColor() {
        let helper = ArrowHelper()
        helper.setColor(0xff0000)
        if let material = helper.line.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }
        if let material = helper.cone.material as? MeshBasicMaterial {
            expectColorClose(material.color, Color(0xff0000))
        }

        helper.setColor(Color(0x00ff00))
        if let material = helper.line.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0x00ff00))
        }
        if let material = helper.cone.material as? MeshBasicMaterial {
            expectColorClose(material.color, Color(0x00ff00))
        }
    }

    @Test("copy")
    func copy() {
        let source = ArrowHelper(Vector3(0, 1, 0), Vector3(1, 1, 1), 2, 0x123456, 0.5, 0.25)
        let copy = source.clone()
        #expect(copy !== source)
        #expect(copy.line !== source.line)
        #expect(copy.cone !== source.cone)
        #expect(copy.line.geometry === source.line.geometry)
        #expect(copy.line.material === source.line.material)
        #expect(copy.cone.geometry === source.cone.geometry)
        #expect(copy.cone.material === source.cone.material)
        expectClose(copy.position, source.position)
        expectClose(copy.quaternion, source.quaternion)
        expectClose(copy.line.scale, source.line.scale)
        expectClose(copy.cone.scale, source.cone.scale)
        #expect(copy.children.count == 2)
    }
}
