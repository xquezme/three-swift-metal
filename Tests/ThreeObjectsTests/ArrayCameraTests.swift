import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ArrayCamera")
struct ArrayCameraTests {
    @Test("Extending")
    func extending() {
        let object = ArrayCamera()
        let base: PerspectiveCamera = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ArrayCamera()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("isArrayCamera")
    func isArrayCamera() {
        let object = ArrayCamera()
        #expect(object.isArrayCamera)
    }

    @Test("defaults")
    func defaults() {
        let camera = ArrayCamera()
        #expect(camera.type == "ArrayCamera")
        #expect(camera.cameras.isEmpty)
        #expect(camera.subCameras.isEmpty)
        #expect(camera.isMultiViewCamera == false)
        #expect(camera.perCameraFrustumCulled == false)
        #expect(camera.isPerspectiveCamera)
    }

    @Test("cameras")
    func cameras() {
        let left = PerspectiveCamera(60, 1, 0.1, 100)
        let right = PerspectiveCamera(60, 1, 0.1, 100)
        let camera = ArrayCamera([left, right])
        #expect(camera.cameras.count == 2)
        #expect(camera.cameras[0] === left)
        #expect(camera.subCameras[1] === right)

        let replacement = PerspectiveCamera()
        camera.subCameras = [replacement]
        #expect(camera.cameras.count == 1)
        #expect(camera.cameras[0] === replacement)
    }

    @Test("frustumArray")
    func frustumArray() {
        let left = PerspectiveCamera(60, 1, 0.1, 100)
        left.updateMatrixWorld(true)
        left.updateProjectionMatrix()
        let right = PerspectiveCamera(60, 1, 0.1, 100)
        right.position.set(1, 0, 0)
        right.updateMatrixWorld(true)
        right.position.set(0, 0, 0)
        right.updateProjectionMatrix()

        let array = ArrayCamera([left])
        var frustumArray = FrustumArray()
        frustumArray.setFromArrayCamera(array)
        #expect(frustumArray.getFrustum(0) != nil)
        #expect(frustumArray.intersectsSphere(Sphere(Vector3(0, 0, -5), 1)))
        #expect(!frustumArray.intersectsSphere(Sphere(Vector3(100, 100, 100), 1)))
    }
}
