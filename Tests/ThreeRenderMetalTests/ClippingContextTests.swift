import CoreGraphics
import Testing
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

@MainActor
@Suite("ClippingContext")
struct ClippingContextTests {
    private func distance(_ point: Vector3, _ plane: Vector4) -> CGFloat {
        point.x * plane.x + point.y * plane.y + point.z * plane.z - plane.w
    }

    @Test("Updates union and intersection planes in world and view space")
    func updateGlobal() {
        let scene = Scene()
        let root = ClippingContext()
        let parent = ClippingGroup()
        var parentNormal = Vector3(1, 2, 3)
        parentNormal.normalize()
        parent.clippingPlanes = [Plane(parentNormal, -2)]
        let child = ClippingGroup()
        child.clipIntersection = true
        var childNormal = Vector3(-2, 1, 1)
        childNormal.normalize()
        child.clippingPlanes = [Plane(childNormal, 3)]
        let worldPoint = Vector3(4, -1, 2)
        let arrayCamera = ArrayCamera()
        arrayCamera.position.set(8, -4, 3)
        arrayCamera.rotation.set(0.4, 0.7, -0.2)
        arrayCamera.updateMatrixWorld()
        root.updateGlobal(scene, arrayCamera)
        let context = root.getGroupContext(parent).getGroupContext(child)
        #expect(
            abs(distance(worldPoint, context.unionPlanes[0]) + parent.clippingPlanes[0].distanceToPoint(worldPoint))
                < 1e-5
        )
        #expect(
            abs(
                distance(worldPoint, context.intersectionPlanes[0])
                    + child.clippingPlanes[0].distanceToPoint(worldPoint)
            ) < 1e-5
        )
        let camera = PerspectiveCamera()
        camera.position.set(-3, 7, 5)
        camera.rotation.set(0.5, -0.6, 0.2)
        camera.updateMatrixWorld()
        root.updateGlobal(scene, camera)
        var viewPoint = worldPoint.clone()
        viewPoint.applyMatrix4(camera.matrixWorldInverse)
        #expect(root.getGroupContext(parent).getGroupContext(child) === context)
        #expect(
            abs(distance(viewPoint, context.unionPlanes[0]) + parent.clippingPlanes[0].distanceToPoint(worldPoint))
                < 1e-5
        )
        #expect(
            abs(
                distance(viewPoint, context.intersectionPlanes[0]) + child.clippingPlanes[0].distanceToPoint(worldPoint)
            ) < 1e-5
        )
    }
}
