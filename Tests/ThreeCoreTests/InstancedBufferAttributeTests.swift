import Testing

@testable import ThreeCore

@MainActor
@Suite("InstancedBufferAttribute")
struct InstancedBufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = InstancedBufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        var instance = InstancedBufferAttribute(TypedArray(kind: .float32, length: 10), 2)
        #expect(instance.meshPerAttribute == 1)

        instance = InstancedBufferAttribute(
            TypedArray(kind: .float32, length: 10),
            2,
            false,
            123,
        )
        #expect(instance.meshPerAttribute == 123)
    }

    @Test("isInstancedBufferAttribute")
    func isInstancedBufferAttribute() {
        let object = InstancedBufferAttribute()
        #expect(object.isInstancedBufferAttribute)
    }

    @Test("copy")
    func copy() {
        let array = TypedArray([1, 2, 3, 7, 8, 9], kind: .float32)
        let instance = InstancedBufferAttribute(array, 2, true, 123)
        let copiedInstance = instance.copy(instance)

        #expect(type(of: copiedInstance) == InstancedBufferAttribute.self)
        #expect(copiedInstance.itemSize == 2)
        #expect(copiedInstance.normalized == true)
        #expect(copiedInstance.meshPerAttribute == 123)

        for index in 0..<array.length {
            #expect(copiedInstance.array[index] == array[index])
        }
    }

    @Test("clone and toJSON")
    func cloneAndJSON() {
        let array = TypedArray([1, 2, 3, 4], kind: .float32)
        let instance = InstancedBufferAttribute(array, 2, false, 4)
        let clone = instance.clone()
        #expect(type(of: clone) == InstancedBufferAttribute.self)
        #expect(clone !== instance)
        #expect(clone.meshPerAttribute == 4)

        let json = instance.toJSON()
        #expect(json["isInstancedBufferAttribute"] as? Bool == true)
        #expect(json["meshPerAttribute"] as? Int == 4)
        #expect(json["itemSize"] as? Int == 2)
    }
}
