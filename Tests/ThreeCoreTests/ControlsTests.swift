import CoreGraphics
import Foundation
import Testing

@testable import ThreeCore

@MainActor
private final class TestControls: Controls {
    var disconnectCount = 0
    var disposeCount = 0
    var lastDelta: CGFloat?

    override func disconnect() {
        disconnectCount += 1
    }

    override func dispose() {
        disposeCount += 1
    }

    override func update(_ delta: CGFloat = 0) {
        lastDelta = delta
    }
}

@MainActor
@Suite("Controls")
struct ControlsTests {
    @Test("Instancing")
    func instancing() {
        let object = Object3D()
        let controls = Controls(object)
        let base: EventDispatcher = controls
        #expect(base === controls)
        #expect(controls.object === object)
        #expect(controls.domElement == nil)
        #expect(controls.enabled)
        #expect(controls.state == -1)
        #expect(controls.keys.isEmpty)
        #expect(controls.mouseButtons.LEFT == nil)
        #expect(controls.mouseButtons.MIDDLE == nil)
        #expect(controls.mouseButtons.RIGHT == nil)
        #expect(controls.touches.ONE == nil)
        #expect(controls.touches.TWO == nil)
    }

    @Test("connect/disconnect/dispose/update")
    func lifecycle() {
        let object = Object3D()
        let controls = TestControls(object)
        let first = TestDOMElement()
        let second = TestDOMElement()

        controls.connect(first)
        #expect(controls.domElement === first)

        controls.connect(second)
        #expect(controls.domElement === second)
        #expect(controls.disconnectCount == 1)

        controls.update(0.5)
        #expect(controls.lastDelta == 0.5)

        controls.dispose()
        #expect(controls.disposeCount == 1)
    }
}

private final class TestDOMElement {}
