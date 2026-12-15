import Testing
import ThreeCore
import ThreeMath

@testable import ThreeObjects

@MainActor
@Suite("WebXRController")
struct WebXRControllerTests {
    @Test("Spaces are lazily created and stable")
    func spaces() {
        let controller = WebXRController()
        let targetRay = controller.getTargetRaySpace()
        let grip = controller.getGripSpace()
        let hand = controller.getHandSpace()
        #expect(controller.getTargetRaySpace() === targetRay)
        #expect(controller.getGripSpace() === grip)
        #expect(controller.getHandSpace() === hand)
        #expect(!targetRay.matrixAutoUpdate && !targetRay.visible)
        #expect(!grip.matrixAutoUpdate && !grip.visible)
        #expect(!hand.matrixAutoUpdate && !hand.visible)
    }

    @Test("connect and disconnect dispatch events")
    func connectDisconnect() {
        let controller = WebXRController()
        var connected = 0
        var disconnected = 0
        let targetRay = controller.getTargetRaySpace()
        targetRay.addEventListener("connected") { _ in connected += 1 }
        targetRay.addEventListener("disconnected") { _ in disconnected += 1 }

        let source = WebXRInputSource(handedness: "right")
        controller.connect(source)
        targetRay.visible = true
        controller.disconnect(source)
        #expect(connected == 1)
        #expect(disconnected == 1)
        #expect(!targetRay.visible)
    }

    @Test("update applies poses and dispatch move event")
    func updatePoses() {
        let controller = WebXRController()
        let targetRay = controller.getTargetRaySpace()
        let grip = controller.getGripSpace()
        var moves = 0
        var gripUpdates = 0
        targetRay.addEventListener("move") { _ in moves += 1 }
        grip.eventsEnabled = true
        grip.addEventListener("gripUpdated") { _ in gripUpdates += 1 }

        var matrix = Matrix4()
        matrix.makeTranslation(1, 2, 3)
        let source = WebXRInputSource(
            handedness: "right",
            targetRayPose: WebXRPose(
                transform: matrix,
                linearVelocity: Vector3(0.5, 0, 0),
                angularVelocity: Vector3(0, 0.25, 0),
            ),
            gripPose: WebXRPose(transform: matrix),
        )
        controller.update(source)
        #expect(targetRay.visible)
        #expect(grip.visible)
        #expect(targetRay.position.x == 1)
        #expect(targetRay.position.y == 2)
        #expect(targetRay.position.z == 3)
        #expect(targetRay.hasLinearVelocity)
        #expect(targetRay.linearVelocity.x == 0.5)
        #expect(targetRay.hasAngularVelocity)
        #expect(targetRay.angularVelocity.y == 0.25)
        #expect(moves == 1)
        #expect(gripUpdates == 1)
    }

    @Test("hand joints and pinch events")
    func handJoints() {
        let controller = WebXRController()
        let hand = controller.getHandSpace()
        var pinchStart = 0
        hand.addEventListener("pinchstart") { _ in pinchStart += 1 }

        var indexMatrix = Matrix4()
        indexMatrix.makeTranslation(0, 0, 0)
        var thumbMatrix = Matrix4()
        thumbMatrix.makeTranslation(0.01, 0, 0)
        let source = WebXRInputSource(
            handedness: "left",
            hasHand: true,
            jointPoses: [
                "index-finger-tip": WebXRPose(transform: indexMatrix, radius: 0.01),
                "thumb-tip": WebXRPose(transform: thumbMatrix, radius: 0.01),
            ],
        )
        controller.update(source)
        #expect(hand.visible)
        #expect(hand.joints.count == 2)
        #expect(hand.joints["index-finger-tip"]?.visible == true)
        #expect(pinchStart == 1)
        #expect(hand.inputState.pinching)
    }
}
