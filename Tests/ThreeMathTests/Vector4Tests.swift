import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("Vector4")
struct Vector4Tests {
    @Test("Instancing")
    func instancing() {
        var a = Vector4()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 1)

        a = Vector4(x, y, z, w)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)
    }

    @Test("isVector4")
    func isVector4() {
        let object = Vector4()
        #expect(object.isVector4)
    }

    @Test("set")
    func set() {
        var a = Vector4()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 1)

        a.set(x, y, z, w)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)
    }

    @Test("setX")
    func setX() {
        var a = Vector4()
        #expect(a.x == 0)
        a.setX(x)
        #expect(a.x == x)
    }

    @Test("setY")
    func setY() {
        var a = Vector4()
        #expect(a.y == 0)
        a.setY(y)
        #expect(a.y == y)
    }

    @Test("setZ")
    func setZ() {
        var a = Vector4()
        #expect(a.z == 0)
        a.setZ(z)
        #expect(a.z == z)
    }

    @Test("setW")
    func setW() {
        var a = Vector4()
        #expect(a.w == 1)
        a.setW(w)
        #expect(a.w == w)
    }

    @Test("copy")
    func copy() {
        let a = Vector4(x, y, z, w)
        var b = Vector4()
        b.copy(a)
        #expect(b.x == x)
        #expect(b.y == y)
        #expect(b.z == z)
        #expect(b.w == w)

        var c = a
        c.x = 0
        c.y = -1
        c.z = -2
        c.w = -3
        #expect(b.x == x)
        #expect(b.y == y)
        #expect(b.z == z)
        #expect(b.w == w)

        var d = Vector4()
        d.copy(Vector3(1, 2, 3))
        #expect(d == Vector4(1, 2, 3, 1))
    }

    @Test("add")
    func add() {
        var a = Vector4(x, y, z, w)
        let b = Vector4(-x, -y, -z, -w)

        a.add(b)
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 0)
    }

    @Test("addVectors")
    func addVectors() {
        let b = Vector4(-x, -y, -z, -w)
        let c = withValue(Vector4()) { $0.addVectors(b, b) }

        #expect(c.x == -2 * x)
        #expect(c.y == -2 * y)
        #expect(c.z == -2 * z)
        #expect(c.w == -2 * w)
    }

    @Test("addScaledVector")
    func addScaledVector() {
        var a = Vector4(x, y, z, w)
        let b = Vector4(6, 7, 8, 9)
        let s: CGFloat = 3

        a.addScaledVector(b, s)
        #expect(a.x == x + b.x * s)
        #expect(a.y == y + b.y * s)
        #expect(a.z == z + b.z * s)
        #expect(a.w == w + b.w * s)

        var c = Vector4()
        c.addScaledVector(Vector3(1, 2, 3), 2)
        #expect(c == Vector4(2, 4, 6, 1))
    }

    @Test("sub")
    func sub() {
        var a = Vector4(x, y, z, w)
        let b = Vector4(-x, -y, -z, -w)

        a.sub(b)
        #expect(a.x == 2 * x)
        #expect(a.y == 2 * y)
        #expect(a.z == 2 * z)
        #expect(a.w == 2 * w)
    }

    @Test("subVectors")
    func subVectors() {
        let a = Vector4(x, y, z, w)
        let c = withValue(Vector4()) { $0.subVectors(a, a) }
        #expect(c.x == 0)
        #expect(c.y == 0)
        #expect(c.z == 0)
        #expect(c.w == 0)
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        var a = Vector4(x, y, z, w)
        var m = withValue(Matrix4()) { $0.makeRotationX(.pi) }
        var expected = Vector4(2, -3, -4, 5)

        a.applyMatrix4(m)
        expectClose(a, expected, tolerance: eps)

        a.set(x, y, z, w)
        m.makeTranslation(5, 7, 11)
        expected.set(27, 38, 59, 5)

        a.applyMatrix4(m)
        expectClose(a, expected, tolerance: eps)

        a.set(x, y, z, w)
        m.set(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0)
        expected.set(2, 3, 4, 4)

        a.applyMatrix4(m)
        expectClose(a, expected, tolerance: eps)

        a.set(x, y, z, w)
        m.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53)
        expected.set(68, 224, 442, 664)

        a.applyMatrix4(m)
        expectClose(a, expected, tolerance: eps)
    }

    @Test("divide")
    func divide() {
        var a = Vector4(7, 8, 9, 0)
        let b = Vector4(2, 2, 3, 4)

        a.divide(b)
        #expect(a.x == 3.5)
        #expect(a.y == 4.0)
        #expect(a.z == 3.0)
        #expect(a.w == 0.0)
    }

    @Test("setFromMatrixPosition")
    func setFromMatrixPosition() {
        var a = Vector4()
        let m = withValue(Matrix4()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53) }

        a.setFromMatrixPosition(m)
        #expect(a.x == 7)
        #expect(a.y == 19)
        #expect(a.z == 37)
        #expect(a.w == 53)
    }

    @Test("setAxisAngleFromQuaternion")
    func setAxisAngleFromQuaternion() {
        var q = Quaternion()
        q.setFromAxisAngle(Vector3(0, 1, 0), .pi / 2)
        var a = Vector4()
        a.setAxisAngleFromQuaternion(q)
        expectClose(a.x, 0)
        expectClose(a.y, 1)
        expectClose(a.z, 0)
        expectClose(a.w, .pi / 2)
    }

    @Test("setAxisAngleFromRotationMatrix")
    func setAxisAngleFromRotationMatrix() {
        let m = withValue(Matrix4()) { $0.makeRotationY(.pi / 2) }
        var a = Vector4()
        a.setAxisAngleFromRotationMatrix(m)
        expectClose(a.x, 0)
        expectClose(abs(a.y), 1)
        expectClose(a.z, 0)
        expectClose(a.w, .pi / 2)
    }

    @Test("clampScalar")
    func clampScalar() {
        var a = Vector4(-0.1, 0.01, 0.5, 1.5)
        let clamped = Vector4(0.1, 0.1, 0.5, 1.0)

        a.clampScalar(0.1, 1.0)
        expectClose(a.x, clamped.x, tolerance: eps)
        expectClose(a.y, clamped.y, tolerance: eps)
        expectClose(a.z, clamped.z, tolerance: eps)
        expectClose(a.w, clamped.w, tolerance: eps)
    }

    @Test("negate")
    func negate() {
        var a = Vector4(x, y, z, w)
        a.negate()
        #expect(a.x == -x)
        #expect(a.y == -y)
        #expect(a.z == -z)
        #expect(a.w == -w)
    }

    @Test("dot")
    func dot() {
        let a = Vector4(x, y, z, w)
        let b = Vector4(-x, -y, -z, -w)
        let c = Vector4(0, 0, 0, 0)

        #expect(a.dot(b) == (-x * x - y * y - z * z - w * w))
        #expect(a.dot(c) == 0)
    }

    @Test("manhattanLength")
    func manhattanLength() {
        let a = Vector4(x, 0, 0, 0)
        let b = Vector4(0, -y, 0, 0)
        let c = Vector4(0, 0, z, 0)
        let d = Vector4(0, 0, 0, w)
        let e = Vector4(0, 0, 0, 0)

        #expect(a.manhattanLength() == x)
        #expect(b.manhattanLength() == y)
        #expect(c.manhattanLength() == z)
        #expect(d.manhattanLength() == w)
        #expect(e.manhattanLength() == 0)

        var f = Vector4(x, y, z, w)
        #expect(f.manhattanLength() == abs(x) + abs(y) + abs(z) + abs(w))
        f.set(x, y, z, w)
    }

    @Test("normalize")
    func normalize() {
        var a = Vector4(x, 0, 0, 0)
        var b = Vector4(0, -y, 0, 0)
        var c = Vector4(0, 0, z, 0)
        var d = Vector4(0, 0, 0, -w)

        a.normalize()
        expectClose(a.length(), 1)
        #expect(a.x == 1)

        b.normalize()
        expectClose(b.length(), 1)
        #expect(b.y == -1)

        c.normalize()
        expectClose(c.length(), 1)
        #expect(c.z == 1)

        d.normalize()
        expectClose(d.length(), 1)
        #expect(d.w == -1)
    }

    @Test("setLength")
    func setLength() {
        var a = Vector4(x, 0, 0, 0)

        #expect(a.length() == x)
        a.setLength(y)
        #expect(a.length() == y)

        a = Vector4(0, 0, 0, 0)
        #expect(a.length() == 0)
        a.setLength(y)
        #expect(a.length() == 0)
        a.setLength()
        #expect(a.length().isNaN)
    }

    @Test("equals")
    func equals() {
        let a = Vector4(x, 0, z, 0)
        let b = Vector4(0, -y, 0, -w)

        #expect(a.x != b.x)
        #expect(a.y != b.y)
        #expect(a.z != b.z)
        #expect(a.w != b.w)
        #expect(!a.equals(b))
        #expect(!b.equals(a))

        var c = a
        c.copy(b)
        #expect(c.x == b.x)
        #expect(c.y == b.y)
        #expect(c.z == b.z)
        #expect(c.w == b.w)
        #expect(c.equals(b))
        #expect(b.equals(c))
    }

    @Test("fromArray")
    func fromArray() {
        var a = Vector4()
        let array: [CGFloat] = [1, 2, 3, 4, 5, 6, 7, 8]

        a.fromArray(array)
        #expect(a.x == 1)
        #expect(a.y == 2)
        #expect(a.z == 3)
        #expect(a.w == 4)

        a.fromArray(array, 4)
        #expect(a.x == 5)
        #expect(a.y == 6)
        #expect(a.z == 7)
        #expect(a.w == 8)
    }

    @Test("toArray")
    func toArray() {
        let a = Vector4(x, y, z, w)

        var array = a.toArray()
        #expect(array[0] == x)
        #expect(array[1] == y)
        #expect(array[2] == z)
        #expect(array[3] == w)

        array = []
        a.toArray(&array)
        #expect(array[0] == x)
        #expect(array[1] == y)
        #expect(array[2] == z)
        #expect(array[3] == w)

        array = []
        a.toArray(&array, 1)
        #expect(array.count == 5)
        #expect(array[0] == 0)
        #expect(array[1] == x)
        #expect(array[2] == y)
        #expect(array[3] == z)
        #expect(array[4] == w)
    }

    @Test("fromBufferAttribute")
    func fromBufferAttribute() {
        var a = Vector4()
        let attr = TestBufferAttribute([1, 2, 3, 4, 5, 6, 7, 8], 4)

        a.fromBufferAttribute(attr, 0)
        #expect(a.x == 1)
        #expect(a.y == 2)
        #expect(a.z == 3)
        #expect(a.w == 4)

        a.fromBufferAttribute(attr, 1)
        #expect(a.x == 5)
        #expect(a.y == 6)
        #expect(a.z == 7)
        #expect(a.w == 8)
    }

    @Test("setX,setY,setZ,setW")
    func setXYZW() {
        var a = Vector4()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 1)

        a.setX(x)
        a.setY(y)
        a.setZ(z)
        a.setW(w)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)
    }

    @Test("setComponent,getComponent")
    func setGetComponent() throws {
        var a = Vector4()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 1)

        try a.setComponent(0, 1)
        try a.setComponent(1, 2)
        try a.setComponent(2, 3)
        try a.setComponent(3, 4)
        #expect(try a.getComponent(0) == 1)
        #expect(try a.getComponent(1) == 2)
        #expect(try a.getComponent(2) == 3)
        #expect(try a.getComponent(3) == 4)
    }

    @Test("setComponent/getComponent exceptions")
    func componentExceptions() {
        var a = Vector4()
        expectThrows("index is out of range") {
            try a.setComponent(4, 0)
        }
        expectThrows("index is out of range") {
            _ = try a.getComponent(4)
        }
    }

    @Test("setScalar/addScalar/subScalar")
    func scalarArithmetic() {
        var a = Vector4()
        let s: CGFloat = 3

        a.setScalar(s)
        #expect(a.x == s)
        #expect(a.y == s)
        #expect(a.z == s)
        #expect(a.w == s)

        a.addScalar(s)
        #expect(a.x == 2 * s)
        #expect(a.y == 2 * s)
        #expect(a.z == 2 * s)
        #expect(a.w == 2 * s)

        a.subScalar(2 * s)
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 0)
    }

    @Test("multiplyScalar/divideScalar")
    func multiplyDivideScalar() {
        var a = Vector4(x, y, z, w)
        var b = Vector4(-x, -y, -z, -w)

        a.multiplyScalar(-2)
        #expect(a.x == x * -2)
        #expect(a.y == y * -2)
        #expect(a.z == z * -2)
        #expect(a.w == w * -2)

        b.multiplyScalar(-2)
        #expect(b.x == 2 * x)
        #expect(b.y == 2 * y)
        #expect(b.z == 2 * z)
        #expect(b.w == 2 * w)

        a.divideScalar(-2)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)

        b.divideScalar(-2)
        #expect(b.x == -x)
        #expect(b.y == -y)
        #expect(b.z == -z)
        #expect(b.w == -w)
    }

    @Test("min/max/clamp")
    func minMaxClamp() {
        let a = Vector4(x, y, z, w)
        let b = Vector4(-x, -y, -z, -w)
        var c = Vector4()

        c.copy(a)
        c.min(b)
        #expect(c.x == -x)
        #expect(c.y == -y)
        #expect(c.z == -z)
        #expect(c.w == -w)

        c.copy(a)
        c.max(b)
        #expect(c.x == x)
        #expect(c.y == y)
        #expect(c.z == z)
        #expect(c.w == w)

        c.set(-2 * x, 2 * y, -2 * z, 2 * w)
        c.clamp(b, a)
        #expect(c.x == -x)
        #expect(c.y == y)
        #expect(c.z == -z)
        #expect(c.w == w)
    }

    @Test("clampLength")
    func clampLength() {
        var a = Vector4(3, 4, 0, 0)
        a.clampLength(1, 2)
        expectClose(a.length(), 2)
    }

    @Test("length/lengthSq")
    func lengthLengthSq() {
        let a = Vector4(x, 0, 0, 0)
        let b = Vector4(0, -y, 0, 0)
        let c = Vector4(0, 0, z, 0)
        let d = Vector4(0, 0, 0, w)
        let e = Vector4(0, 0, 0, 0)

        #expect(a.length() == x)
        #expect(a.lengthSq() == x * x)
        #expect(b.length() == y)
        #expect(b.lengthSq() == y * y)
        #expect(c.length() == z)
        #expect(c.lengthSq() == z * z)
        #expect(d.length() == w)
        #expect(d.lengthSq() == w * w)
        #expect(e.length() == 0)
        #expect(e.lengthSq() == 0)

        var f = Vector4(x, y, z, w)
        expectClose(f.length(), CGFloat(x * x + y * y + z * z + w * w).squareRoot())
        #expect(f.lengthSq() == x * x + y * y + z * z + w * w)
        f.set(x, y, z, w)
    }

    @Test("lerp/clone")
    func lerpClone() {
        var a = Vector4(x, 0, z, 0)
        let b = Vector4(0, -y, 0, -w)

        var zeroLerp = a
        zeroLerp.lerp(a, 0)
        var halfLerp = a
        halfLerp.lerp(a, 0.5)
        #expect(zeroLerp.equals(halfLerp))
        var oneLerp = a
        oneLerp.lerp(a, 1)
        #expect(zeroLerp.equals(oneLerp))

        var toB0 = a.clone()
        toB0.lerp(b, 0)
        #expect(toB0.equals(a))

        var toBHalf = a.clone()
        toBHalf.lerp(b, 0.5)
        #expect(toBHalf.x == x * 0.5)
        #expect(toBHalf.y == -y * 0.5)
        #expect(toBHalf.z == z * 0.5)
        #expect(toBHalf.w == -w * 0.5)

        var toB1 = a.clone()
        toB1.lerp(b, 1)
        #expect(toB1.equals(b))
        a = Vector4(x, 0, z, 0)
    }

    @Test("iterable")
    func iterable() {
        let v = Vector4(0, 0.3, 0.7, 1)
        let array = Array(v)
        #expect(array[0] == 0)
        #expect(array[1] == 0.3)
        #expect(array[2] == 0.7)
        #expect(array[3] == 1)
    }
}
