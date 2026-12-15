import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("OculusHandModel")
struct OculusHandModelTests {
    @Test("Tracks the pointer joint and intersects a box button")
    func pointerAndButton() {
        let controller = WebXRControllerSpace()
        let tip = WebXRControllerSpace()
        tip.visible = true
        tip.position.set(0.5, 0.5, 0.5)
        tip.jointName = OculusHandModel.pointingJoint
        controller.joints[OculusHandModel.pointingJoint] = tip
        let bone = Bone()
        bone.jointName = "wrist"
        let mesh = XRHandMeshModel(handModel: Object3D(), controller: controller, bones: [bone])
        let hand = OculusHandModel(controller: controller, meshModel: mesh)
        #expect(hand.getPointerPosition()?.x == 0.5)
        #expect(hand.motionController === mesh)
        let box = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
        box.updateMatrixWorld(true)
        #expect(hand.intersectBoxObject(box))
        var pressed = 0
        var cleared = 0
        var held = 0
        hand.checkButton(
            box,
            onPress: { pressed += 1 },
            onClear: { cleared += 1 },
            isPressed: { true },
            whilePressed: { held += 1 },
        )
        #expect(pressed == 1)
        #expect(cleared == 0)
        #expect(held == 1)
        tip.position.set(10, 10, 10)
        #expect(!hand.intersectBoxObject(box))
        hand.checkButton(
            box,
            onPress: { pressed += 1 },
            onClear: { cleared += 1 },
            isPressed: { false },
            whilePressed: { held += 1 },
        )
        #expect(pressed == 1)
        #expect(cleared == 1)
        #expect(held == 1)
        hand.updateMatrixWorld(true)
        controller.joints.removeValue(forKey: OculusHandModel.pointingJoint)
        #expect(hand.getPointerPosition() == nil)
    }
}
