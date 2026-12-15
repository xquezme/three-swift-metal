import CoreGraphics
import ThreeControls
import ThreeCore
import ThreeMath

@MainActor
final class TestControlsHost: ControlsHost {
    var bounds: ControlsRect
    var cursor: String = "auto"
    var capturedPointers: [Int] = []
    var releasedPointers: [Int] = []
    var pointerLockRequests: [Bool] = []
    var exitPointerLockCalls = 0
    var isPointerLocked: Bool = false

    init(
        left: CGFloat = 0,
        top: CGFloat = 0,
        width: CGFloat = 800,
        height: CGFloat = 600,
    ) {
        bounds = ControlsRect(left: left, top: top, width: width, height: height)
    }

    func setCursor(_ cursor: String) {
        self.cursor = cursor
    }

    func setPointerCapture(_ pointerId: Int) {
        capturedPointers.append(pointerId)
    }

    func releasePointerCapture(_ pointerId: Int) {
        releasedPointers.append(pointerId)
    }

    func requestPointerLock(unadjustedMovement: Bool) {
        pointerLockRequests.append(unadjustedMovement)
        isPointerLocked = true
    }

    func exitPointerLock() {
        exitPointerLockCalls += 1
        isPointerLocked = false
    }
}

func closeTo(_ value: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 0.0001) -> Bool {
    abs(value - expected) <= tolerance * max(1, abs(value), abs(expected))
}

func closeTo(_ value: Vector3, _ expected: Vector3, tolerance: CGFloat = 0.0001) -> Bool {
    closeTo(value.x, expected.x, tolerance: tolerance)
        && closeTo(value.y, expected.y, tolerance: tolerance)
        && closeTo(value.z, expected.z, tolerance: tolerance)
}
