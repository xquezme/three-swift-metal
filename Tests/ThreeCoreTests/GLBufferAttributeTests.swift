import Foundation
import Testing

@testable import ThreeCore

@MainActor
@Suite("GLBufferAttribute")
struct GLBufferAttributeTests {
    @Test("Instancing")
    func instancing() {
        let object = GLBufferAttribute()
        #expect(object.itemSize == 1)
        #expect(object.count == 0)
        #expect(object.normalized == false)
    }

    @Test("isGLBufferAttribute")
    func isGLBufferAttribute() {
        let object = GLBufferAttribute()
        #expect(object.isGLBufferAttribute)
    }

    @Test("setters and needsUpdate")
    func setters() {
        let handle = TestBufferHandle()
        let object = GLBufferAttribute(handle, 5126, 3, 4, 12, true)
        #expect(object.buffer === handle)
        #expect(object.type == 5126)
        #expect(object.itemSize == 3)
        #expect(object.elementSize == 4)
        #expect(object.count == 12)
        #expect(object.normalized)

        #expect(object.setType(5123, 2) === object)
        #expect(object.type == 5123)
        #expect(object.elementSize == 2)
        #expect(object.setItemSize(4) === object)
        #expect(object.itemSize == 4)
        #expect(object.setCount(24) === object)
        #expect(object.count == 24)

        let replacement = TestBufferHandle()
        #expect(object.setBuffer(replacement) === object)
        #expect(object.buffer === replacement)

        object.needsUpdate = true
        #expect(object.version == 1)
        object.needsUpdate = false
        #expect(object.version == 1)
    }
}

private final class TestBufferHandle {}
