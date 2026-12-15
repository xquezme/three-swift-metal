import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PerspectiveCamera")
struct PerspectiveCameraTests {
    @Test("Extending")
    func extending() {
        let object = PerspectiveCamera()
        let base: Camera = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = PerspectiveCamera()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = PerspectiveCamera()
        #expect(object.type == "PerspectiveCamera")
    }

    @Test("isPerspectiveCamera")
    func isPerspectiveCamera() {
        let object = PerspectiveCamera()
        #expect(object.isPerspectiveCamera)
        #expect(!object.isOrthographicCamera)
    }

    @Test("defaults")
    func defaults() {
        let camera = PerspectiveCamera()
        #expect(camera.fov == 50)
        #expect(camera.aspect == 1)
        #expect(camera.near == 0.1)
        #expect(camera.far == 2000)
        #expect(camera.zoom == 1)
        #expect(camera.focus == 10)
        #expect(camera.view == nil)
        #expect(camera.filmGauge == 35)
        #expect(camera.filmOffset == 0)
        #expect(camera.coordinateSystem == WebGLCoordinateSystem)
        #expect(camera.reversedDepth == false)
        var direction = Vector3()
        camera.getWorldDirection(&direction)
        expectClose(direction, Vector3(0, 0, -1))
    }

    @Test("updateProjectionMatrix")
    func updateProjectionMatrix() {
        let cam = PerspectiveCamera(75, 16 / 9, 0.1, 300.0)
        let m = cam.projectionMatrix
        var reference = Matrix4()
        reference.set(
            0.7330642938613892,
            0,
            0,
            0,
            0,
            1.3032253980636597,
            0,
            0,
            0,
            0,
            -1.000666856765747,
            -0.2000666856765747,
            0,
            0,
            -1,
            0,
        )
        expectMatrixClose(reference, m, tolerance: 1e-5)
        var inverse = cam.projectionMatrix
        inverse.invert()
        expectMatrixClose(cam.projectionMatrixInverse, inverse, tolerance: 1e-4)
    }

    @Test("clone")
    func clone() {
        let near: CGFloat = 1
        let far: CGFloat = 3
        let aspect: CGFloat = 16 / 9
        let fov: CGFloat = 90
        let cam = PerspectiveCamera(fov, aspect, near, far)
        let clonedCam = cam.clone()
        #expect(cam.fov == clonedCam.fov)
        #expect(cam.aspect == clonedCam.aspect)
        #expect(cam.near == clonedCam.near)
        #expect(cam.far == clonedCam.far)
        #expect(cam.zoom == clonedCam.zoom)
        #expect(cam.projectionMatrix.equals(clonedCam.projectionMatrix))
    }

    @Test("copy")
    func copy() {
        let source = PerspectiveCamera(60, 2, 0.5, 500)
        source.zoom = 2
        source.focus = 20
        source.filmGauge = 40
        source.filmOffset = 3
        source.view = CameraView(
            enabled: true,
            fullWidth: 100,
            fullHeight: 50,
            offsetX: 1,
            offsetY: 2,
            width: 25,
            height: 25,
        )
        let copy = PerspectiveCamera()
        copy.copy(source)
        #expect(copy.fov == 60)
        #expect(copy.aspect == 2)
        #expect(copy.near == 0.5)
        #expect(copy.far == 500)
        #expect(copy.zoom == 2)
        #expect(copy.focus == 20)
        #expect(copy.filmGauge == 40)
        #expect(copy.filmOffset == 3)
        #expect(copy.view == source.view)
    }

    @Test("focalLength")
    func focalLength() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        camera.setFocalLength(35)
        expectClose(camera.fov, 53.130104, tolerance: 1e-4)
        expectClose(camera.getFocalLength(), 35, tolerance: 1e-3)
        expectClose(camera.getFilmWidth(), 35)
        expectClose(camera.getFilmHeight(), 35)
        camera.aspect = 2
        expectClose(camera.getFilmWidth(), 35)
        expectClose(camera.getFilmHeight(), 17.5)
    }

    @Test("effectiveFOV")
    func effectiveFOV() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        expectClose(camera.getEffectiveFOV(), 50)
        camera.zoom = 2
        expectClose(camera.getEffectiveFOV(), 26.24854, tolerance: 1e-3)
    }

    @Test("viewOffset")
    func viewOffset() {
        let camera = PerspectiveCamera(50, 1, 0.1, 1000)
        let defaultProjection = camera.projectionMatrix
        camera.setViewOffset(1920, 1080, 0, 0, 960, 540)
        expectClose(camera.aspect, CGFloat(1920) / CGFloat(1080))
        guard let view = camera.view else {
            Issue.record("missing view")
            return
        }
        #expect(view.enabled)
        #expect(view.fullWidth == 1920)
        #expect(view.fullHeight == 1080)
        #expect(view.width == 960)
        #expect(view.height == 540)
        #expect(!camera.projectionMatrix.equals(defaultProjection))

        camera.clearViewOffset()
        #expect(camera.view?.enabled == false)
    }

    @Test("viewBounds")
    func viewBounds() {
        let camera = PerspectiveCamera(90, 1, 1, 100)
        var minTarget = Vector2()
        var maxTarget = Vector2()
        camera.getViewBounds(10, &minTarget, &maxTarget)
        expectClose(minTarget, Vector2(-10, -10), tolerance: 1e-3)
        expectClose(maxTarget, Vector2(10, 10), tolerance: 1e-3)
        var size = Vector2()
        camera.getViewSize(10, &size)
        expectClose(size, Vector2(20, 20), tolerance: 1e-3)
    }

    @Test("coordinateSystem/reversedDepth")
    func coordinateSystemReversedDepth() {
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        let webGL = camera.projectionMatrix
        camera.coordinateSystem = WebGPUCoordinateSystem
        camera.updateProjectionMatrix()
        #expect(!camera.projectionMatrix.equals(webGL))
        #expect(camera.projectionMatrix.elements[10] < 0)

        camera.reversedDepth = true
        camera.updateProjectionMatrix()
        #expect(camera.projectionMatrix.elements[10] > 0)
    }

    @Test("toJSON")
    func toJSON() {
        let camera = PerspectiveCamera(60, 2, 0.5, 500)
        camera.setViewOffset(100, 50, 0, 0, 50, 50)
        let json = camera.toJSON()
        guard let object = json["object"] as? [String: Any] else {
            Issue.record("missing object")
            return
        }
        #expect(object["type"] as? String == "PerspectiveCamera")
        #expect(object["fov"] as? CGFloat == 60)
        #expect(object["aspect"] as? CGFloat == 2)
        #expect(object["view"] is [String: Any])
    }

    @Test("raycasterCamera")
    func raycasterCamera() {
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        let raycaster = Raycaster()
        raycaster.setFromCamera(Vector2(0, 0), camera)
        expectClose(raycaster.ray.origin, Vector3(0, 0, 0))
        expectClose(raycaster.ray.direction, Vector3(0, 0, -1))
        #expect((raycaster.camera as? PerspectiveCamera) === camera)
    }
}
