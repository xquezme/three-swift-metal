import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("UniformsGroup")
struct UniformsGroupTests {
    @Test("Extending")
    func extending() {
        let object = UniformsGroup()
        let base: EventDispatcher = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = UniformsGroup()
        #expect(object.uniforms.isEmpty)
        #expect(object.usage == StaticDrawUsage)
    }

    @Test("isUniformsGroup")
    func isUniformsGroup() {
        let object = UniformsGroup()
        #expect(object.isUniformsGroup)
    }

    @Test("dispose")
    func dispose() {
        let object = UniformsGroup()
        var disposed = false
        object.addEventListener("dispose") { _ in disposed = true }
        object.dispose()
        #expect(disposed)
    }

    @Test("add/remove/setName/setUsage")
    func addRemove() {
        let group = UniformsGroup()
        let uniform = Uniform(1.0)
        let other = Uniform(2.0)

        #expect(group.add(uniform) === group)
        #expect(group.remove(other) === group)
        #expect(group.uniforms.count == 1)
        #expect(group.remove(uniform) === group)
        #expect(group.uniforms.isEmpty)

        #expect(group.setName("values") === group)
        #expect(group.setUsage(DynamicDrawUsage) === group)
        #expect(group.name == "values")
        #expect(group.usage == DynamicDrawUsage)
    }

    @Test("copy and clone")
    func copyAndClone() {
        let group = UniformsGroup()
        group.setName("values").setUsage(DynamicDrawUsage).add(Uniform(Vector3(1, 2, 3)))

        let copied = UniformsGroup().copy(group)
        #expect(copied.name == "values")
        #expect(copied.usage == DynamicDrawUsage)
        #expect(copied.uniforms.count == 1)
        let original = group.uniforms[0].value as? Vector3
        let cloned = copied.uniforms[0].value as? Vector3
        #expect(cloned?.equals(original ?? Vector3()) == true)

        let clone = group.clone()
        #expect(clone !== group)
        #expect(clone.id != group.id)
    }
}
