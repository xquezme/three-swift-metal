import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("StereoCamera")
struct StereoCameraTests {
    @Test("Instancing")
    func instancing() {
        let object = StereoCamera()
        #expect(object.type == "StereoCamera")
        #expect(object.aspect == 1)
        #expect(object.eyeSep == 0.064)
    }

    @Test("type")
    func type() {
        let object = StereoCamera()
        #expect(object.type == "StereoCamera")
    }

    @Test("defaults")
    func defaults() {
        let object = StereoCamera()
        #expect(object.cameraL.layers.isEnabled(1))
        #expect(!object.cameraL.layers.isEnabled(2))
        #expect(object.cameraR.layers.isEnabled(2))
        #expect(!object.cameraR.layers.isEnabled(1))
        #expect(object.cameraL.matrixAutoUpdate == false)
        #expect(object.cameraR.matrixAutoUpdate == false)
    }

    @Test("update")
    func update() {
        let stereo = StereoCamera()
        let camera = PerspectiveCamera(60, 16 / 9, 0.1, 1000)
        camera.position.set(1, 2, 3)
        camera.updateMatrixWorld()
        stereo.update(camera)

        #expect(!stereo.cameraL.projectionMatrix.equals(stereo.cameraR.projectionMatrix))
        #expect(!stereo.cameraL.projectionMatrix.equals(camera.projectionMatrix))
        #expect(stereo.cameraL.matrix != camera.matrixWorld)
        #expect(stereo.cameraL.matrixWorldNeedsUpdate)
        #expect(stereo.cameraR.matrixWorldNeedsUpdate)

        let leftProjection = stereo.cameraL.projectionMatrix
        stereo.aspect = 0.5
        stereo.update(camera)
        #expect(!stereo.cameraL.projectionMatrix.equals(leftProjection))
    }
}
