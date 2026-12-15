import Testing

@testable import ThreeCore

@MainActor
@Suite("InstancedInterleavedBuffer")
struct InstancedInterleavedBufferTests {
    @Test("Extending")
    func extending() {
        let object = InstancedInterleavedBuffer()
        let base: InterleavedBuffer = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let array = TypedArray([1, 2, 3, 7, 8, 9], kind: .float32)
        let instance = InstancedInterleavedBuffer(array, 3)

        #expect(instance.meshPerAttribute == 1)
    }

    @Test("isInstancedInterleavedBuffer")
    func isInstancedInterleavedBuffer() {
        let object = InstancedInterleavedBuffer()
        #expect(object.isInstancedInterleavedBuffer)
    }

    @Test("copy")
    func copy() {
        let array = TypedArray([1, 2, 3, 7, 8, 9], kind: .float32)
        let instance = InstancedInterleavedBuffer(array, 3)
        let copiedInstance = instance.copy(instance)

        #expect(copiedInstance.meshPerAttribute == 1)
    }

    @Test("meshPerAttribute copy/clone/toJSON")
    func meshPerAttribute() {
        let array = TypedArray([1, 2, 3, 7, 8, 9], kind: .float32)
        let instance = InstancedInterleavedBuffer(array, 3, 5)
        #expect(instance.meshPerAttribute == 5)

        let copy = InstancedInterleavedBuffer().copy(instance)
        #expect(copy.meshPerAttribute == 5)

        let clone = instance.clone()
        #expect(type(of: clone) == InstancedInterleavedBuffer.self)
        #expect(clone.meshPerAttribute == 5)

        var context = InterleavedBuffer.CloneData()
        let shared = instance.clone(&context)
        #expect(type(of: shared) == InstancedInterleavedBuffer.self)

        let json = instance.toJSON()
        #expect(json["isInstancedInterleavedBuffer"] as? Bool == true)
        #expect(json["meshPerAttribute"] as? Int == 5)
    }
}
