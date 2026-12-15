import CoreGraphics
import Testing

@testable import ThreeCore

@MainActor
@Suite("InterleavedBuffer")
struct InterleavedBufferTests {
    private func checkInstanceAgainstCopy(
        _ instance: InterleavedBuffer,
        _ copiedInstance: InterleavedBuffer,
    ) {
        #expect(type(of: copiedInstance) == InterleavedBuffer.self)

        for index in 0..<instance.array.length {
            #expect(copiedInstance.array[index] == instance.array[index])
        }

        #expect(copiedInstance.stride == instance.stride)
        #expect(copiedInstance.usage == DynamicDrawUsage)
    }

    @Test("Instancing")
    func instancing() {
        let object = InterleavedBuffer()
        #expect(object.count == 0)
        #expect(object.stride == 1)
        #expect(object.usage == StaticDrawUsage)
    }

    @Test("needsUpdate")
    func needsUpdate() {
        let a = InterleavedBuffer(TypedArray([1, 2, 3, 4], kind: .float32), 2)
        a.needsUpdate = true

        #expect(a.version == 1)
    }

    @Test("isInterleavedBuffer")
    func isInterleavedBuffer() {
        let object = InterleavedBuffer()
        #expect(object.isInterleavedBuffer)
    }

    @Test("setUsage")
    func setUsage() {
        let instance = InterleavedBuffer()
        instance.setUsage(DynamicDrawUsage)

        #expect(instance.usage == DynamicDrawUsage)
    }

    @Test("copy")
    func copy() {
        let array = TypedArray([1, 2, 3, 7, 8, 9], kind: .float32)
        let instance = InterleavedBuffer(array, 3)
        instance.setUsage(DynamicDrawUsage)

        checkInstanceAgainstCopy(instance, instance.copy(instance))
    }

    @Test("copyAt")
    func copyAt() {
        let a = InterleavedBuffer(TypedArray([1, 2, 3, 4, 5, 6, 7, 8, 9], kind: .float32), 3)
        let b = InterleavedBuffer(TypedArray(kind: .float32, length: 9), 3)
        let expected: [CGFloat] = [4, 5, 6, 7, 8, 9, 1, 2, 3]

        b.copyAt(1, a, 2)
        b.copyAt(0, a, 1)
        b.copyAt(2, a, 0)

        expectElementsClose(b.array.toArray(), expected)
    }

    @Test("set")
    func set() {
        let instance = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)

        instance.set([0, -1])
        #expect(instance.array[0] == 0 && instance.array[1] == -1)
    }

    @Test("clone")
    func clone() {
        let instance = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)
        instance.setUsage(DynamicDrawUsage)

        checkInstanceAgainstCopy(instance, instance.clone())
    }

    @Test("clone (views into a shared array buffer)")
    func cloneSharedViews() {
        let buffer = TypedArrayBuffer([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], kind: .float32)
        let a = InterleavedBuffer(TypedArray(buffer: buffer, kind: .float32, byteOffset: 0, length: 4), 2)
        let b = InterleavedBuffer(TypedArray(buffer: buffer, kind: .float32, byteOffset: 16, length: 8), 4)
        let c = InterleavedBuffer(TypedArray(buffer: buffer, kind: .float32, byteOffset: 16, length: 8), 2)

        var data = InterleavedBuffer.CloneData()
        let clonedA = a.clone(&data)
        let clonedB = b.clone(&data)
        let clonedC = c.clone(&data)

        #expect(clonedA.array.toArray() == [1, 2, 3, 4])
        #expect(clonedB.array.toArray() == [5, 6, 7, 8, 9, 10, 11, 12])
        #expect(clonedA.array.buffer != buffer)
        #expect(clonedB.array.buffer.byteLength == 32)
        #expect(clonedB.array.buffer == clonedC.array.buffer)
    }

    @Test("onUpload")
    func onUpload() {
        let a = InterleavedBuffer()
        var called = false
        a.onUpload { called = true }
        a.onUploadCallback?()
        #expect(called)
    }

    @Test("count")
    func count() {
        let instance = InterleavedBuffer(TypedArray([1, 2, 3, 7, 8, 9], kind: .float32), 3)

        #expect(instance.count == 2)
    }
}
