import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("InterleavedBufferAttribute")
struct InterleavedBufferAttributeTests {
    @Test("Instancing")
    func instancing() {
        let object = InterleavedBufferAttribute()
        #expect(object.isInterleavedBufferAttribute)
    }

    @Test("count")
    func count() {
        let buffer = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)
        let instance = InterleavedBufferAttribute(buffer, 2, 0)

        #expect(instance.count == 2)
    }

    @Test("isInterleavedBufferAttribute")
    func isInterleavedBufferAttribute() {
        let object = InterleavedBufferAttribute()
        #expect(object.isInterleavedBufferAttribute)
    }

    @Test("setX")
    func setX() {
        var buffer = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)
        var instance = InterleavedBufferAttribute(buffer, 2, 0)

        instance.setX(0, 123)
        instance.setX(1, 321)

        #expect(instance.data.array[0] == 123 && instance.data.array[3] == 321)

        buffer = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)
        instance = InterleavedBufferAttribute(buffer, 2, 1)

        instance.setX(0, 123)
        instance.setX(1, 321)

        #expect(instance.data.array[1] == 123 && instance.data.array[4] == 321)
    }

    @Test("get/set components with stride and offset")
    func getSetComponents() {
        let buffer = InterleavedBuffer(TypedArray(kind: .float32, length: 6), 3)
        let attr = InterleavedBufferAttribute(buffer, 2, 1)

        attr.setXY(0, 1, 2)
        attr.setXY(1, 3, 4)
        #expect(attr.getX(0) == 1)
        #expect(attr.getY(0) == 2)
        #expect(attr.getX(1) == 3)
        #expect(attr.getY(1) == 4)
        #expect(buffer.array[0] == 0)
        #expect(buffer.array[1] == 1)
        #expect(buffer.array[2] == 2)
        #expect(buffer.array[4] == 3)
    }

    @Test("setXYZ and setXYZW")
    func setVectors() {
        let buffer = InterleavedBuffer(TypedArray(kind: .float32, length: 8), 4)
        let attr = InterleavedBufferAttribute(buffer, 4, 0)

        attr.setXYZ(0, 1, 2, 3)
        #expect(attr.getX(0) == 1)
        #expect(attr.getY(0) == 2)
        #expect(attr.getZ(0) == 3)

        attr.setXYZW(1, 4, 5, 6, 7)
        #expect(attr.getX(1) == 4)
        #expect(attr.getY(1) == 5)
        #expect(attr.getZ(1) == 6)
        #expect(attr.getW(1) == 7)
    }

    @Test("clone de-interleaves")
    func cloneDeinterleaves() {
        let buffer = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)
        let attr = InterleavedBufferAttribute(buffer, 2, 0)

        let clone = attr.clone()
        #expect(type(of: clone) == BufferAttribute.self)
        #expect(clone.itemSize == 2)
        #expect(clone.toArray() == [1, 2, 7, 8])
    }

    @Test("clone retains shared interleaved buffer")
    func cloneShared() {
        let buffer = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)
        let attr = InterleavedBufferAttribute(buffer, 2, 0)

        var context = InterleavedBuffer.CloneData()
        let clone = attr.clone(&context)
        #expect(context.interleavedBuffers[attr.data.uuid] != nil)
        #expect(clone.data !== attr.data)
        #expect(clone.data.array.toArray() == buffer.array.toArray())
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        let buffer = InterleavedBuffer(TypedArray([1, 2, 3], kind: .float32), 3)
        let attr = InterleavedBufferAttribute(buffer, 3, 0)
        var matrix = Matrix4()
        matrix.makeTranslation(1, 2, 3)

        attr.applyMatrix4(matrix)

        #expect(attr.getX(0) == 2)
        #expect(attr.getY(0) == 4)
        #expect(attr.getZ(0) == 6)
    }

    @Test("normalized access")
    func normalizedAccess() {
        let buffer = InterleavedBuffer(TypedArray.uint8([0, 128, 255]), 1)
        let attr = InterleavedBufferAttribute(buffer, 1, 0, true)

        expectClose(attr.getX(0), 0, tolerance: 0.001)
        expectClose(attr.getX(1), 128 / 255, tolerance: 0.01)
        attr.setX(0, 1)
        #expect(buffer.array[0] == 255)
    }

    @Test("needsUpdate forwards to data")
    func needsUpdate() {
        let buffer = InterleavedBuffer(TypedArray([1, 2], kind: .float32), 1)
        let attr = InterleavedBufferAttribute(buffer, 1, 0)
        attr.needsUpdate = true
        #expect(buffer.version == 1)
    }
}
