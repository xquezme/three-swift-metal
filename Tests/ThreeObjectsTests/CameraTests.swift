import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Camera")
struct CameraTests {
    @Test("Extending")
    func extending() {
        let object = Camera()
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Camera()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Camera()
        #expect(object.type == "Camera")
    }

    @Test("isCamera")
    func isCamera() {
        let object = Camera()
        #expect(object.isCamera)
    }

    @Test("defaults")
    func defaults() {
        let camera = Camera()
        #expect(camera.matrixWorldInverse.equals(Matrix4()))
        #expect(camera.projectionMatrix.equals(Matrix4()))
        #expect(camera.projectionMatrixInverse.equals(Matrix4()))
        #expect(camera.coordinateSystem == WebGLCoordinateSystem)
        #expect(camera.reversedDepth == false)
    }

    @Test("clone")
    func clone() {
        let cam = Camera()
        cam.matrixWorldInverse.set(
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12,
            13,
            14,
            15,
            16,
        )
        cam.projectionMatrix.set(
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12,
            13,
            14,
            15,
            16,
        )
        let clonedCam = cam.clone()
        #expect(cam.matrixWorldInverse.equals(clonedCam.matrixWorldInverse))
        #expect(cam.projectionMatrix.equals(clonedCam.projectionMatrix))
    }

    @Test("lookAt")
    func lookAt() {
        let cam = Camera()
        cam.lookAt(Vector3(0, 1, -1))
        expectClose(cam.rotation.x * (180 / .pi), 45, tolerance: 1e-3)
    }

    @Test("updateMatrixWorld")
    func updateMatrixWorld() {
        let camera = Camera()
        camera.position.set(1, 2, 3)
        camera.updateMatrixWorld(true)
        var expected = camera.matrixWorld
        expected.invert()
        expectMatrixClose(camera.matrixWorldInverse, expected)

        var direction = Vector3()
        camera.getWorldDirection(&direction)
        expectClose(direction, Vector3(0, 0, -1))

        camera.scale.set(2, 2, 2)
        camera.updateMatrixWorld(true)
        expectMatrixClose(camera.matrixWorldInverse, translationMatrix(-1, -2, -3))
    }

    @Test("project/unproject")
    func projectUnproject() {
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        camera.updateMatrixWorld(true)
        var point = Vector3(1, 2, 0)
        point.project(camera)
        #expect(point.z > -1 && point.z < 1)
        point.unproject(camera)
        expectClose(point, Vector3(1, 2, 0), tolerance: 1e-3)
    }
}
