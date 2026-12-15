import CoreGraphics
import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath

@MainActor
@Suite("Gyroscope")
struct GyroscopeTests {
    @Test("Keeps local rotation while inheriting parent position")
    func keepsWorldOrientation() {
        let parent = Object3D()
        parent.position.set(5, 0, 0)
        parent.rotation.set(0, CGFloat.pi / 2, 0)
        let gyroscope = Gyroscope()
        gyroscope.position.set(1, 0, 0)
        gyroscope.rotation.set(0, 0, CGFloat.pi / 4)
        parent.add(gyroscope)
        parent.updateMatrixWorld(true)
        #expect(abs(gyroscope.matrixWorld.elements[12] - 5) < 1e-5)
        #expect(abs(gyroscope.matrixWorld.elements[13]) < 1e-5)
        #expect(abs(gyroscope.matrixWorld.elements[14] + 1) < 1e-5)
        var translation = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3()
        gyroscope.matrixWorld.decompose(&translation, &quaternion, &scale)
        #expect(abs(abs(quaternion.z) - 0.38268343) < 1e-5)
        #expect(abs(quaternion.x) < 1e-5)
        #expect(abs(quaternion.y) < 1e-5)
        #expect(abs(quaternion.w - 0.9238795) < 1e-5)
        #expect(abs(scale.z - 1) < 1e-5)
    }

    @Test("Updates children and works without a parent")
    func childrenAndRoot() {
        let gyroscope = Gyroscope()
        gyroscope.rotation.set(0, 0, CGFloat.pi / 2)
        let child = Object3D()
        child.position.set(0, 1, 0)
        gyroscope.add(child)
        gyroscope.updateMatrixWorld(true)
        #expect(abs(gyroscope.matrixWorld.elements[12]) < 1e-5)
        let childX = child.matrixWorld.elements[12]
        let childY = child.matrixWorld.elements[13]
        #expect(abs(childX + 1) < 1e-5)
        #expect(abs(childY) < 1e-5)
    }
}
