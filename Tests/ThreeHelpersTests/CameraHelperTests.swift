import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CameraHelper")
struct CameraHelperTests {
    private func point(_ helper: CameraHelper, _ name: String, _ at: Int = 0) -> Vector3 {
        guard let attribute = helper.geometry.attributes["position"] as? BufferAttribute,
            let indices = helper.pointMap[name],
            at < indices.count
        else { return Vector3() }
        let index = indices[at]
        return Vector3(attribute.getX(index), attribute.getY(index), attribute.getZ(index))
    }

    private func unproject(_ vector: Vector3, _ camera: Camera) -> Vector3 {
        var result = vector
        result.unproject(camera)
        return result
    }

    @Test("Extending")
    func extending() {
        let camera = PerspectiveCamera()
        let object = CameraHelper(camera)
        let base: LineSegments = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let camera = PerspectiveCamera()
        let object = CameraHelper(camera)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let camera = PerspectiveCamera()
        let object = CameraHelper(camera)
        #expect(object.type == "CameraHelper")
    }

    @Test("isCameraHelper")
    func isCameraHelper() {
        let object = CameraHelper(PerspectiveCamera())
        #expect(object.isCameraHelper)
    }

    @Test("dispose")
    func dispose() {
        let camera = PerspectiveCamera()
        let object = CameraHelper(camera)
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let camera = PerspectiveCamera()
        let helper = CameraHelper(camera)
        #expect(helper.camera === camera)
        #expect(!helper.matrixAutoUpdate)
        #expect(helper.matrix == camera.matrixWorld)
        #expect(helper.geometry.getAttribute("position")?.count == 50)
        #expect(helper.geometry.getAttribute("color")?.count == 50)
        #expect(helper.pointMap.count == 22)
        #expect(helper.pointMap["n1"]?.count == 4)
        #expect(helper.pointMap["n2"]?.count == 4)
        #expect(helper.pointMap["p"]?.count == 5)
        #expect(helper.pointMap["u1"]?.count == 2)
        #expect(helper.pointMap["t"]?.count == 1)
        if let material = helper.material as? LineBasicMaterial {
            expectColorClose(material.color, Color(0xffffff))
            #expect(material.vertexColors)
            #expect(!material.toneMapped)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }

    @Test("pointMap positions")
    func pointMapPositions() {
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        let helper = CameraHelper(camera)

        let expectedNear = unproject(Vector3(0, 0, -1), camera)
        let expectedFar = unproject(Vector3(0, 0, 1), camera)
        expectClose(point(helper, "c"), expectedNear, tolerance: 1e-4)
        expectClose(point(helper, "t"), expectedFar, tolerance: 1e-4)

        let expectedN1 = unproject(Vector3(-1, -1, -1), camera)
        for index in 0..<(helper.pointMap["n1"]?.count ?? 0) {
            expectClose(point(helper, "n1", index), expectedN1, tolerance: 1e-4)
        }
        let expectedF4 = unproject(Vector3(1, 1, 1), camera)
        expectClose(point(helper, "f4"), expectedF4, tolerance: 1e-4)
        let expectedU3 = unproject(Vector3(0, 2, -1), camera)
        expectClose(point(helper, "u3"), expectedU3, tolerance: 1e-4)
    }

    @Test("update after camera changes")
    func updateCamera() {
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        let helper = CameraHelper(camera)
        let original = point(helper, "n1")

        camera.fov = 90
        camera.updateProjectionMatrix()
        helper.update()
        let expected = unproject(Vector3(-1, -1, -1), camera)
        expectClose(point(helper, "n1"), expected, tolerance: 1e-4)
        #expect(abs(point(helper, "n1").x - original.x) > 0.01)

        camera.position.set(1, 2, 3)
        camera.updateMatrixWorld()
        helper.update()
        #expect(helper.matrix == camera.matrixWorld)
        helper.updateMatrixWorld(true)
        #expect(helper.matrixWorld == camera.matrixWorld)
    }

    @Test("coordinate systems and reversed depth")
    func coordinateSystems() {
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        camera.coordinateSystem = WebGPUCoordinateSystem
        camera.updateProjectionMatrix()
        let helper = CameraHelper(camera)
        expectClose(point(helper, "c"), unproject(Vector3(0, 0, 0), camera), tolerance: 1e-4)
        expectClose(point(helper, "t"), unproject(Vector3(0, 0, 1), camera), tolerance: 1e-4)

        camera.reversedDepth = true
        camera.updateProjectionMatrix()
        helper.update()
        expectClose(point(helper, "c"), unproject(Vector3(0, 0, 1), camera), tolerance: 1e-4)
        expectClose(point(helper, "t"), unproject(Vector3(0, 0, 0), camera), tolerance: 1e-4)
    }

    @Test("orthographic camera")
    func orthographicCamera() {
        let camera = OrthographicCamera(-2, 2, 1, -1, 0.1, 100)
        camera.updateProjectionMatrix()
        let helper = CameraHelper(camera)
        expectClose(point(helper, "c"), unproject(Vector3(0, 0, -1), camera), tolerance: 1e-4)
        expectClose(point(helper, "n1"), unproject(Vector3(-1, -1, -1), camera), tolerance: 1e-4)
    }

    @Test("setColors")
    func setColors() {
        let camera = PerspectiveCamera()
        let helper = CameraHelper(camera)
        let frustum = Color(0xff0000)
        let cone = Color(0x00ff00)
        let up = Color(0x0000ff)
        let target = Color(0xffff00)
        let cross = Color(0xffffff)
        let result = helper.setColors(frustum, cone, up, target, cross)
        #expect(result === helper)
        let colors = geometryAttributeValues(helper.geometry, "color")
        func vertex(_ index: Int) -> [CGFloat] {
            Array(colors[(index * 3)..<(index * 3 + 3)])
        }
        expectAttributeClose(vertex(0), [frustum.r, frustum.g, frustum.b])
        expectAttributeClose(vertex(23), [frustum.r, frustum.g, frustum.b])
        expectAttributeClose(vertex(24), [cone.r, cone.g, cone.b])
        expectAttributeClose(vertex(31), [cone.r, cone.g, cone.b])
        expectAttributeClose(vertex(32), [up.r, up.g, up.b])
        expectAttributeClose(vertex(37), [up.r, up.g, up.b])
        expectAttributeClose(vertex(38), [target.r, target.g, target.b])
        expectAttributeClose(vertex(39), [target.r, target.g, target.b])
        expectAttributeClose(vertex(40), [cross.r, cross.g, cross.b])
        expectAttributeClose(vertex(49), [cross.r, cross.g, cross.b])
    }
}
