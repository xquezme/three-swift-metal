import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("Uniform")
struct UniformTests {
    @Test("Instancing")
    func instancing() {
        var a = Uniform(5)
        #expect(a.value as? Int == 5)

        let b = Vector3(x, y, z)
        a = Uniform(b)
        #expect((a.value as? Vector3)?.equals(b) == true)
    }

    @Test("clone")
    func clone() {
        var a = Uniform(23)
        var b = a.clone()
        #expect(b.value as? Int == a.value as? Int)

        a = Uniform(Vector3(1, 2, 3))
        b = a.clone()
        let original = a.value as? Vector3
        let copied = b.value as? Vector3
        #expect(copied?.equals(original ?? Vector3()) == true)
    }
}
