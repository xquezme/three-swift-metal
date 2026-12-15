import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("OculusHandPointerModel")
struct OculusHandPointerModelTests {
    private func makeController(index: Vector3, thumb: Vector3) -> WebXRControllerSpace {
        let hand = WebXRControllerSpace()
        let indexJoint = WebXRControllerSpace()
        indexJoint.visible = true
        indexJoint.position.copy(index)
        hand.joints["index-finger-tip"] = indexJoint
        let thumbJoint = WebXRControllerSpace()
        thumbJoint.visible = true
        thumbJoint.position.copy(thumb)
        hand.joints["thumb-tip"] = thumbJoint
        return hand
    }

    @Test("Builds pointer geometry and updates pinch state, opacity, and ray")
    func pointer() {
        let hand = makeController(index: Vector3(0, 0, 0), thumb: Vector3(0.001, 0, 0))
        let controller = WebXRControllerSpace()
        controller.visible = true
        let model = OculusHandPointerModel(hand: hand, controller: controller)
        let geometry = model.pointerGeometry
        let mesh = model.pointerMesh
        let cursor = model.cursorObject
        #expect(geometry?.attributes["position"]?.count == 210)
        #expect(geometry?.index?.count == 1248)
        #expect(mesh?.material is MeshBasicMaterial)
        #expect(cursor?.geometry is SphereGeometry)
        #expect(model.pointerObject?.visible == false)
        model.updateMatrixWorld(true)
        #expect(model.pointerObject?.visible == true)
        #expect(model.isPinched())
        #expect(abs((mesh?.position.z ?? 0) - (-0.023)) < 1e-5)
        #expect(abs(((mesh?.material as? MeshBasicMaterial)?.opacity ?? 0) - 1) < 1e-5)
        #expect(abs(((cursor?.material as? MeshBasicMaterial)?.opacity ?? 0) - 1) < 1e-5)

        let farHand = makeController(index: Vector3(0, 0, 0), thumb: Vector3(0.1, 0, 0))
        let farModel = OculusHandPointerModel(hand: farHand, controller: controller)
        farModel.updateMatrixWorld(true)
        #expect(!farModel.isPinched())
        #expect(abs((farModel.pointerMesh?.position.z ?? 0) + 0.01) < 1e-5)
        #expect(
            abs(
                ((farModel.pointerMesh?.material as? MeshBasicMaterial)?.opacity ?? 0)
                    - OculusHandPointerModel.pointerOpacityMin
            ) < 1e-5
        )
        #expect(farModel.isAttached() == false)
        farModel.setAttached(true)
        #expect(farModel.isAttached())
        farModel.setCursor(-0.25)
        #expect(farModel.cursorObject?.position.z == 0)
        farModel.setAttached(false)
        farModel.setCursor(0.3)
        #expect(abs((farModel.cursorObject?.position.z ?? 0) + 0.3) < 1e-5)

        let handAtOrigin = makeController(index: Vector3(0.02, 0, 0), thumb: Vector3(-0.02, 0, 0))
        let rayModel = OculusHandPointerModel(hand: handAtOrigin, controller: controller)
        let box = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        box.position.set(0, 0, -1)
        rayModel.updateMatrixWorld(true)
        box.updateMatrixWorld(true)
        let hits = rayModel.intersectObject(box)
        #expect(!hits.isEmpty)
        rayModel.checkIntersections([box])
        #expect(rayModel.cursorObject?.position.z ?? 0 < 0)
        rayModel.checkIntersections([])
        #expect(abs((rayModel.cursorObject?.position.z ?? 0) + OculusHandPointerModel.cursorMaxDistance) < 1e-4)
        rayModel.dispose()
        #expect(rayModel.pointerGeometry == nil)
    }
}
