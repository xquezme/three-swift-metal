import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CameraUtils")
struct CameraUtilsTests {
    @Test("Frames an arbitrary rectangle")
    func frameCorners() {
        let camera = PerspectiveCamera()
        camera.position.set(0, 0, 5)
        CameraUtils.frameCorners(
            camera,
            bottomLeftCorner: Vector3(-1, -1, 0),
            bottomRightCorner: Vector3(1, -1, 0),
            topLeftCorner: Vector3(-1, 1, 0),
        )
        #expect(abs(camera.projectionMatrix.elements[8]) < 1e-5)
        #expect(camera.projectionMatrix.elements[11] == -1)
        #expect(camera.projectionMatrix.elements[15] == 0)
        let before = camera.fov
        CameraUtils.frameCorners(
            camera,
            bottomLeftCorner: Vector3(-1, -1, 0),
            bottomRightCorner: Vector3(1, -1, 0),
            topLeftCorner: Vector3(-1, 1, 0),
            estimateViewFrustum: true,
        )
        #expect(camera.fov != before)
    }
}
