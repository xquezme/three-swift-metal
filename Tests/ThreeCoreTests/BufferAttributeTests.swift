import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("BufferAttribute")
struct BufferAttributeTests {
    @Test("Instancing")
    func instancing() throws {
        let object = BufferAttribute()
        #expect(object.isBufferAttribute)
        #expect(object.array.length == 0)
        #expect(object.itemSize == 1)
        #expect(object.count == 0)
    }

    @Test("isBufferAttribute")
    func isBufferAttribute() {
        let object = BufferAttribute()
        #expect(object.isBufferAttribute)
    }

    @Test("setUsage")
    func setUsage() {
        let attr = BufferAttribute()
        attr.setUsage(DynamicDrawUsage)
        #expect(attr.usage == DynamicDrawUsage)
    }

    @Test("copy")
    func copy() {
        let attr = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3)
        attr.setUsage(DynamicDrawUsage)
        attr.needsUpdate = true

        let attrCopy = BufferAttribute().copy(attr)

        #expect(attr.count == attrCopy.count)
        #expect(attr.itemSize == attrCopy.itemSize)
        #expect(attr.usage == attrCopy.usage)
        #expect(attr.array.length == attrCopy.array.length)
        #expect(attr.version == 1 && attrCopy.version == 0)
        #expect(attr.array == attrCopy.array)
    }

    @Test("copyAt")
    func copyAt() {
        let attr = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6, 7, 8, 9], kind: .float32), 3)
        let attr2 = BufferAttribute(TypedArray(kind: .float32, length: 9), 3)

        attr2.copyAt(1, attr, 2)
        attr2.copyAt(0, attr, 1)
        attr2.copyAt(2, attr, 0)

        let i = attr.toArray()
        let i2 = attr2.toArray()

        #expect(i2[0] == i[3] && i2[1] == i[4] && i2[2] == i[5])
        #expect(i2[3] == i[6] && i2[4] == i[7] && i2[5] == i[8])
        #expect(i2[6] == i[0] && i2[7] == i[1] && i2[8] == i[2])
    }

    @Test("copyArray")
    func copyArray() {
        let f32a = TypedArray([5, 6, 7, 8], kind: .float32)
        let a = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2, false)

        a.copyArray(f32a)

        #expect(a.array == f32a)
        #expect(a.toArray() == [5, 6, 7, 8])
    }

    @Test("set")
    func set() {
        let a = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2, false)

        a.set([9], offset: 0)
        a.set([8], offset: 2)

        #expect(a.toArray() == [9, 2, 8, 4])
    }

    @Test("set[X, Y, Z, W, XYZ, XYZW]/get[X, Y, Z, W]")
    func setGetComponents() {
        let a = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6, 7, 8], kind: .float32), 4, false)

        a.setX(1, a.getX(1) * -1)
        a.setY(1, a.getY(1) * -1)
        a.setZ(0, a.getZ(0) * -1)
        a.setW(0, a.getW(0) * -1)

        expectElementsClose(a.toArray(), [1, 2, -3, -4, -5, -6, 7, 8])
    }

    @Test("setXY")
    func setXY() {
        let a = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2, false)

        a.setXY(0, -1, -2)

        expectElementsClose(a.toArray(), [-1, -2, 3, 4])
    }

    @Test("setXYZ")
    func setXYZ() {
        let a = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3, false)

        a.setXYZ(1, -4, -5, -6)

        expectElementsClose(a.toArray(), [1, 2, 3, -4, -5, -6])
    }

    @Test("setXYZW")
    func setXYZW() {
        let a = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 4, false)

        a.setXYZW(0, -1, -2, -3, -4)

        expectElementsClose(a.toArray(), [-1, -2, -3, -4])
    }

    @Test("onUpload")
    func onUpload() {
        let a = BufferAttribute()
        var called = false

        a.onUpload { called = true }

        a.onUploadCallback?()
        #expect(called)
    }

    @Test("clone")
    func clone() {
        let attr = BufferAttribute(TypedArray([1, 2, 3, 4, 0.12, -12], kind: .float32), 2)
        let attrCopy = attr.clone()

        #expect(attr.array.length == attrCopy.array.length)
        for index in 0..<attr.array.length {
            #expect(attr.array[index] == attrCopy.array[index])
        }
        #expect(attrCopy !== attr)
    }

    @Test("toJSON")
    func toJSON() {
        let attr = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3)
        let json = attr.toJSON()
        #expect(json["itemSize"] as? Int == 3)
        #expect(json["type"] as? String == "Float32Array")
        #expect((json["array"] as? [CGFloat]) == [1, 2, 3, 4, 5, 6])
        #expect(json["normalized"] as? Bool == false)
        #expect(json["name"] as? String == "")
        #expect(json["usage"] as? Int == StaticDrawUsage.rawValue)
        #expect(json["gpuType"] as? Int == FloatType.rawValue)

        let attr2 = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3, true)
        attr2.name = "attributeName"
        attr2.setUsage(DynamicDrawUsage)
        attr2.addUpdateRange(1, 2)
        let json2 = attr2.toJSON()
        #expect(json2["normalized"] as? Bool == true)
        #expect(json2["name"] as? String == "attributeName")
        #expect(json2["usage"] as? Int == DynamicDrawUsage.rawValue)
        #expect(json2["gpuType"] as? Int == FloatType.rawValue)
    }

    @Test("count")
    func count() {
        #expect(BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3).count == 2)
    }

    @Test("fromArray/toArray")
    func fromArrayToArray() {
        let attr = BufferAttribute(TypedArray(kind: .float32, length: 4), 2)
        attr.fromArray([1, 2, 3, 4])
        #expect(attr.toArray() == [1, 2, 3, 4])

        var target: [CGFloat] = []
        attr.toArray(&target, 2)
        #expect(target == [0, 0, 1, 2, 3, 4])
    }

    @Test("equals")
    func equals() {
        let a = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2)
        let b = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2)
        let c = BufferAttribute(TypedArray([1, 2, 3, 5], kind: .float32), 2)
        let normalized = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2, true)

        #expect(a.equals(b))
        #expect(!a.equals(c))
        #expect(!a.equals(normalized))
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        let attr = BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3)
        var matrix = Matrix4()
        matrix.makeTranslation(10, 20, 30)

        attr.applyMatrix4(matrix)

        expectElementsClose(attr.toArray(), [11, 22, 33, 14, 25, 36])
    }

    @Test("applyMatrix3")
    func applyMatrix3() {
        let attr = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2)
        var matrix = Matrix3()
        matrix.set(2, 0, 1, 0, 3, 1, 0, 0, 1)

        attr.applyMatrix3(matrix)

        expectElementsClose(attr.toArray(), [3, 7, 7, 13])
    }

    @Test("applyNormalMatrix")
    func applyNormalMatrix() {
        let attr = BufferAttribute(TypedArray([1, 0, 0], kind: .float32), 3)
        var matrix = Matrix3()
        matrix.set(0, -1, 0, 1, 0, 0, 0, 0, 1)

        attr.applyNormalMatrix(matrix)

        expectElementsClose(attr.toArray(), [0, 1, 0], tolerance: 0.001)
    }

    @Test("transformDirection")
    func transformDirection() {
        let attr = BufferAttribute(TypedArray([1, 0, 0], kind: .float32), 3)
        var matrix = Matrix4()
        matrix.makeRotationZ(.pi / 2)

        attr.transformDirection(matrix)

        expectElementsClose(attr.toArray(), [0, 1, 0], tolerance: 0.001)
    }

    @Test("applyMatrix4 with Float16BufferAttribute")
    func applyMatrix4Float16() {
        let values: [UInt16] = [0x3C00, 0x4000, 0x4200]  // 1, 2, 3
        let attr = Float16BufferAttribute(values, 3)
        var matrix = Matrix4()
        matrix.makeTranslation(1, 2, 3)
        attr.applyMatrix4(matrix)
        expectClose(attr.getX(0), 2, tolerance: 0.001)
        expectClose(attr.getY(0), 4, tolerance: 0.001)
        expectClose(attr.getZ(0), 6, tolerance: 0.001)
    }

    @Test("TypedArray storage kinds")
    func typedArrayStorageKinds() {
        let floatAttr = Float32BufferAttribute([1.5, -2.25], 2)
        #expect(floatAttr.array.kind == .float32)
        #expect(floatAttr.toArray() == [1.5, -2.25])

        let uint8Attr = Uint8BufferAttribute([1, 200, 255], 1)
        #expect(uint8Attr.array.kind == .uint8)
        #expect(uint8Attr.array[1] == 200)

        let uint16Attr = Uint16BufferAttribute([1, 40000, 65535], 1)
        #expect(uint16Attr.array.kind == .uint16)
        #expect(uint16Attr.array[2] == 65535)

        let uint32Attr = Uint32BufferAttribute([1, 70000, 4_294_967_295], 1)
        #expect(uint32Attr.array.kind == .uint32)
        #expect(uint32Attr.array[1] == 70000)

        let clamped = Uint8ClampedBufferAttribute([0, 300], 1)
        #expect(clamped.array[1] == 255)

        let int16 = Int16BufferAttribute([-1, 1234], 1)
        #expect(int16.array[0] == -1)
        #expect(int16.getX(1) == 1234)

        let int32 = Int32BufferAttribute([-123456], 1)
        #expect(int32.getX(0) == -123456)
    }

    @Test("normalized access")
    func normalizedAccess() {
        let attr = BufferAttribute(TypedArray.uint8([0, 128, 255]), 1, true)
        expectClose(attr.getX(0), 0, tolerance: 0.001)
        expectClose(attr.getX(1), 128 / 255, tolerance: 0.01)
        expectClose(attr.getX(2), 1, tolerance: 0.001)

        attr.setX(0, 1)
        #expect(attr.array[0] == 255)
        attr.setY(0, 0)
        #expect(attr.getY(0) == 0)
    }

    @Test("update ranges")
    func updateRanges() {
        let attr = BufferAttribute()
        attr.addUpdateRange(1, 2)
        #expect(attr.updateRanges == [UpdateRange(start: 1, count: 2)])
        attr.clearUpdateRanges()
        #expect(attr.updateRanges.isEmpty)
    }

    @Test("needsUpdate increments version")
    func needsUpdateVersion() {
        let attr = BufferAttribute()
        attr.needsUpdate = true
        #expect(attr.version == 1)
        attr.needsUpdate = false
        #expect(attr.version == 1)
    }

    @Test("dispose event")
    func disposeEvent() {
        let attr = BufferAttribute()
        var disposed = false
        attr.addEventListener("dispose") { _ in disposed = true }
        attr.dispose()
        #expect(disposed)
    }
}
