import Testing
import ThreeCore
import ThreeObjects

@MainActor
@Suite("Bone")
struct BoneTests {
    @Test("Extending")
    func extending() {
        let bone = Bone()
        let base: Object3D = bone
        #expect(base === bone)
    }

    @Test("Instancing")
    func instancing() {
        let object = Bone()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Bone()
        #expect(object.type == "Bone")
    }

    @Test("isBone")
    func isBone() {
        let object = Bone()
        #expect(object.isBone)
    }
}
