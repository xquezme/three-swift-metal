import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("OrthographicCamera")
struct OrthographicCameraTests {
    @Test("Extending")
    func extending() {
        let object = OrthographicCamera()
        let base: Camera = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = OrthographicCamera()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = OrthographicCamera()
        #expect(object.type == "OrthographicCamera")
    }

    @Test("isOrthographicCamera")
    func isOrthographicCamera() {
        let object = OrthographicCamera()
        #expect(object.isOrthographicCamera)
        #expect(!object.isPerspectiveCamera)
    }

    @Test("defaults")
    func defaults() {
        let camera = OrthographicCamera()
        #expect(camera.left == -1)
        #expect(camera.right == 1)
        #expect(camera.top == 1)
        #expect(camera.bottom == -1)
        #expect(camera.near == 0.1)
        #expect(camera.far == 2000)
        #expect(camera.zoom == 1)
        #expect(camera.view == nil)
    }

    @Test("updateProjectionMatrix")
    func updateProjectionMatrix() {
        let left: CGFloat = -1
        let right: CGFloat = 1
        let top: CGFloat = 1
        let bottom: CGFloat = -1
        let near: CGFloat = 1
        let far: CGFloat = 3
        let cam = OrthographicCamera(left, right, top, bottom, near, far)
        let pMatrix = cam.projectionMatrix.elements
        #expect(pMatrix[0] == 2 / (right - left))
        #expect(pMatrix[5] == 2 / (top - bottom))
        #expect(pMatrix[10] == -2 / (far - near))
        #expect(pMatrix[12] == -((right + left) / (right - left)))
        #expect(pMatrix[13] == -((top + bottom) / (top - bottom)))
        #expect(pMatrix[14] == -((far + near) / (far - near)))
    }

    @Test("clone")
    func clone() {
        let left: CGFloat = -1.5
        let right: CGFloat = 1.5
        let top: CGFloat = 1
        let bottom: CGFloat = -1
        let near: CGFloat = 0.1
        let far: CGFloat = 42
        let cam = OrthographicCamera(left, right, top, bottom, near, far)
        let clonedCam = cam.clone()
        #expect(cam.left == clonedCam.left)
        #expect(cam.right == clonedCam.right)
        #expect(cam.top == clonedCam.top)
        #expect(cam.bottom == clonedCam.bottom)
        #expect(cam.near == clonedCam.near)
        #expect(cam.far == clonedCam.far)
        #expect(cam.zoom == clonedCam.zoom)
        #expect(cam.projectionMatrix.equals(clonedCam.projectionMatrix))
    }

    @Test("zoom")
    func zoom() {
        let camera = OrthographicCamera(-2, 2, 2, -2, 0.1, 100)
        let projection = camera.projectionMatrix
        camera.zoom = 2
        camera.updateProjectionMatrix()
        #expect(!camera.projectionMatrix.equals(projection))
        expectClose(camera.projectionMatrix.elements[0], 1)
    }

    @Test("viewOffset")
    func viewOffset() {
        let camera = OrthographicCamera(-2, 2, 2, -2, 0.1, 100)
        let defaultProjection = camera.projectionMatrix
        camera.setViewOffset(100, 100, 0, 0, 50, 100)
        #expect(camera.view?.enabled == true)
        #expect(!camera.projectionMatrix.equals(defaultProjection))
        camera.clearViewOffset()
        #expect(camera.view?.enabled == false)
        #expect(camera.projectionMatrix.equals(defaultProjection))
    }

    @Test("copy")
    func copy() {
        let source = OrthographicCamera(-2, 2, 3, -3, 0.5, 500)
        source.zoom = 2
        source.setViewOffset(100, 100, 10, 20, 50, 25)
        let copy = OrthographicCamera()
        copy.copy(source)
        #expect(copy.left == -2)
        #expect(copy.right == 2)
        #expect(copy.top == 3)
        #expect(copy.bottom == -3)
        #expect(copy.near == 0.5)
        #expect(copy.far == 500)
        #expect(copy.zoom == 2)
        #expect(copy.view == source.view)
    }

    @Test("raycasterCamera")
    func raycasterCamera() {
        let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
        let raycaster = Raycaster()
        raycaster.setFromCamera(Vector2(0, 0), camera)
        expectClose(raycaster.ray.origin, Vector3(0, 0, 0))
        expectClose(raycaster.ray.direction, Vector3(0, 0, -1))
        #expect((raycaster.camera as? OrthographicCamera) === camera)
    }
}
