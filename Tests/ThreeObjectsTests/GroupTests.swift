import Testing
import ThreeCore
import ThreeObjects

@MainActor
@Suite("Group")
struct GroupTests {
    @Test("Extending")
    func extending() {
        let group = Group()
        let base: Object3D = group
        #expect(base === group)
    }

    @Test("Instancing")
    func instancing() {
        let object = Group()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Group()
        #expect(object.type == "Group")
    }

    @Test("isGroup")
    func isGroup() {
        let object = Group()
        #expect(object.isGroup)
    }
}
