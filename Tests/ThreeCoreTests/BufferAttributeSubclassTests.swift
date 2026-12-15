import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCore

private func toHalfFloatArray(_ values: [CGFloat]) -> [UInt16] {
    values.map { Float16($0).bitPattern }
}

private func fromHalfFloatArray(_ values: TypedArray) -> [CGFloat] {
    (0..<values.length).map { index in
        let bits = UInt16(values[index])
        return CGFloat(Float16(bitPattern: bits))
    }
}

@MainActor
@Suite("Int8BufferAttribute")
struct Int8BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Int8BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Int8BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .int8)
        let values = Int8BufferAttribute([-128, 0, 127], 1)
        #expect(values.toArray() == [-128, 0, 127])
    }
}

@MainActor
@Suite("Uint8BufferAttribute")
struct Uint8BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Uint8BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Uint8BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .uint8)
        let values = Uint8BufferAttribute([0, 128, 255], 1)
        #expect(values.toArray() == [0, 128, 255])
    }
}

@MainActor
@Suite("Uint8ClampedBufferAttribute")
struct Uint8ClampedBufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Uint8ClampedBufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Uint8ClampedBufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .uint8Clamped)
        let values = Uint8ClampedBufferAttribute([-10, 127.5, 300], 1)
        #expect(values.toArray() == [0, 128, 255])
    }
}

@MainActor
@Suite("Int16BufferAttribute")
struct Int16BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Int16BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Int16BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .int16)
        let values = Int16BufferAttribute([-32768, 0, 32767], 1)
        #expect(values.toArray() == [-32768, 0, 32767])
    }
}

@MainActor
@Suite("Uint16BufferAttribute")
struct Uint16BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Uint16BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Uint16BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .uint16)
        let values = Uint16BufferAttribute([0, 40000, 65535], 1)
        #expect(values.toArray() == [0, 40000, 65535])
    }
}

@MainActor
@Suite("Int32BufferAttribute")
struct Int32BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Int32BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Int32BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .int32)
        let values = Int32BufferAttribute([-100000, 0, 100000], 1)
        #expect(values.toArray() == [-100000, 0, 100000])
    }
}

@MainActor
@Suite("Uint32BufferAttribute")
struct Uint32BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Uint32BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Uint32BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .uint32)
        let values = Uint32BufferAttribute([0, 4_000_000_000], 1)
        #expect(values.array[1] >= 3.99e9)
        values.array[1] = 4_000_000_000
        #expect(values.array[1] >= 3.99e9)

        let maxValue = Uint32BufferAttribute([UInt32.max], 1)
        #expect(maxValue.array[0] >= 4.2e9)
    }
}

@MainActor
@Suite("Float16BufferAttribute")
struct Float16BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Float16BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
        #expect(object.isFloat16BufferAttribute)
    }

    @Test("Instancing")
    func instancing() {
        let object = Float16BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .uint16)
    }

    @Test("set[X, Y, Z, W, XYZ, XYZW]/get[X, Y, Z, W]")
    func setGetComponents() {
        let f32a: [CGFloat] = [1, 2, 3, 4, 5, 6, 7, 8]
        let a = Float16BufferAttribute(toHalfFloatArray(f32a), 4, false)
        let expected: [CGFloat] = [1, 2, -3, -4, -5, -6, 7, 8]

        a.setX(1, a.getX(1) * -1)
        a.setY(1, a.getY(1) * -1)
        a.setZ(0, a.getZ(0) * -1)
        a.setW(0, a.getW(0) * -1)

        expectElementsClose(fromHalfFloatArray(a.array), expected)
    }

    @Test("setXY")
    func setXY() {
        let f32a: [CGFloat] = [1, 2, 3, 4]
        let a = Float16BufferAttribute(toHalfFloatArray(f32a), 2, false)
        let expected: [CGFloat] = [-1, -2, 3, 4]

        a.setXY(0, -1, -2)

        expectElementsClose(fromHalfFloatArray(a.array), expected)
    }

    @Test("setXYZ")
    func setXYZ() {
        let f32a: [CGFloat] = [1, 2, 3, 4, 5, 6]
        let a = Float16BufferAttribute(toHalfFloatArray(f32a), 3, false)
        let expected: [CGFloat] = [1, 2, 3, -4, -5, -6]

        a.setXYZ(1, -4, -5, -6)

        expectElementsClose(fromHalfFloatArray(a.array), expected)
    }

    @Test("setXYZW")
    func setXYZW() {
        let f32a: [CGFloat] = [1, 2, 3, 4]
        let a = Float16BufferAttribute(toHalfFloatArray(f32a), 4, false)
        let expected: [CGFloat] = [-1, -2, -3, -4]

        a.setXYZW(0, -1, -2, -3, -4)

        expectElementsClose(fromHalfFloatArray(a.array), expected)
    }
}

@MainActor
@Suite("Float32BufferAttribute")
struct Float32BufferAttributeTests {
    @Test("Extending")
    func extending() {
        let object = Float32BufferAttribute()
        let base: BufferAttribute = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Float32BufferAttribute()
        #expect(object.count == 0)
        #expect(object.array.kind == .float32)
        let values = Float32BufferAttribute([1.25, -2.5], 2)
        #expect(values.toArray() == [1.25, -2.5])
    }
}
