import Testing
import ThreeCore
import ThreeObjects

@MainActor
@Suite("LineLoop")
struct LineLoopTests {
    @Test("Extending")
    func extending() {
        let lineLoop = LineLoop()
        let root: Object3D = lineLoop
        let line: Line = lineLoop
        #expect(root === lineLoop)
        #expect(line === lineLoop)
    }

    @Test("Instancing")
    func instancing() {
        let object = LineLoop()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = LineLoop()
        #expect(object.type == "LineLoop")
    }

    @Test("isLineLoop")
    func isLineLoop() {
        let object = LineLoop()
        #expect(object.isLineLoop)
    }
}
