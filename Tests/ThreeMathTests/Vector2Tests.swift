import CoreGraphics
import Testing

@testable import ThreeMath

@Suite("Vector2")
struct Vector2Tests {
    @Test("Instancing")
    func instancing() {
        var a = Vector2()
        #expect(a.x == 0)
        #expect(a.y == 0)

        a = Vector2(x, y)
        #expect(a.x == x)
        #expect(a.y == y)
    }

    @Test("properties")
    func properties() {
        var a = Vector2(0, 0)
        let width: CGFloat = 100
        let height: CGFloat = 200

        a.width = width
        a.height = height
        a.set(width, height)
        #expect(a.width == width)
        #expect(a.height == height)
    }

    @Test("isVector2")
    func isVector2() {
        let object = Vector2()
        #expect(object.isVector2)
    }

    @Test("set")
    func set() {
        var a = Vector2()
        #expect(a.x == 0)
        #expect(a.y == 0)

        a.set(x, y)
        #expect(a.x == x)
        #expect(a.y == y)
    }

    @Test("copy")
    func copy() {
        let a = Vector2(x, y)
        var b = Vector2()
        b.copy(a)
        #expect(b.x == x)
        #expect(b.y == y)

        var c = a
        c.x = 0
        c.y = -1
        #expect(b.x == x)
        #expect(b.y == y)
    }

    @Test("add")
    func add() {
        var a = Vector2(x, y)
        let b = Vector2(-x, -y)

        a.add(b)
        #expect(a.x == 0)
        #expect(a.y == 0)

        let c = withValue(Vector2()) { $0.addVectors(b, b) }
        #expect(c.x == -2 * x)
        #expect(c.y == -2 * y)
    }

    @Test("addScaledVector")
    func addScaledVector() {
        var a = Vector2(x, y)
        let b = Vector2(2, 3)
        let s: CGFloat = 3

        a.addScaledVector(b, s)
        #expect(a.x == x + b.x * s)
        #expect(a.y == y + b.y * s)
    }

    @Test("sub")
    func sub() {
        var a = Vector2(x, y)
        let b = Vector2(-x, -y)

        a.sub(b)
        #expect(a.x == 2 * x)
        #expect(a.y == 2 * y)

        let c = withValue(Vector2()) { $0.subVectors(a, a) }
        #expect(c.x == 0)
        #expect(c.y == 0)
    }

    @Test("applyMatrix3")
    func applyMatrix3() {
        var a = Vector2(x, y)
        let m = withValue(Matrix3()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23) }

        a.applyMatrix3(m)
        #expect(a.x == 18)
        #expect(a.y == 60)
    }

    @Test("negate")
    func negate() {
        var a = Vector2(x, y)
        a.negate()
        #expect(a.x == -x)
        #expect(a.y == -y)
    }

    @Test("dot")
    func dot() {
        let a = Vector2(x, y)
        let b = Vector2(-x, -y)
        let c = Vector2()

        #expect(a.dot(b) == (-x * x - y * y))
        #expect(a.dot(c) == 0)
    }

    @Test("cross")
    func cross() {
        let a = Vector2(x, y)
        let b = Vector2(2 * x, -y)
        let answer: CGFloat = -18
        let crossed = a.cross(b)
        #expect(abs(answer - crossed) <= eps)
    }

    @Test("manhattanLength")
    func manhattanLength() {
        let a = Vector2(x, 0)
        let b = Vector2(0, -y)
        let c = Vector2()

        #expect(a.manhattanLength() == x)
        #expect(b.manhattanLength() == y)
        #expect(c.manhattanLength() == 0)

        var d = Vector2(x, y)
        #expect(d.manhattanLength() == abs(x) + abs(y))
        d.set(x, y)
    }

    @Test("normalize")
    func normalize() {
        var a = Vector2(x, 0)
        var b = Vector2(0, -y)

        a.normalize()
        expectClose(a.length(), 1)
        #expect(a.x == 1)

        b.normalize()
        expectClose(b.length(), 1)
        #expect(b.y == -1)
    }

    @Test("angleTo")
    func angleTo() {
        let a = Vector2(-0.18851655680720186, 0.9820700116639124)
        let b = Vector2(0.18851655680720186, -0.9820700116639124)

        expectClose(a.angleTo(a), 0)
        expectClose(a.angleTo(b), .pi)

        let vx = Vector2(1, 0)
        let vy = Vector2(0, 1)

        expectClose(vx.angleTo(vy), .pi / 2)
        expectClose(vy.angleTo(vx), .pi / 2)
        expectClose(vx.angleTo(Vector2(1, 1)), .pi / 4)
    }

    @Test("angle")
    func angle() {
        expectClose(Vector2(1, 0).angle(), 0)
        expectClose(Vector2(0, 1).angle(), .pi / 2)
        expectClose(Vector2(-1, 0).angle(), .pi)
        expectClose(Vector2(0, -1).angle(), 3 * .pi / 2)
    }

    @Test("setLength")
    func setLength() {
        var a = Vector2(x, 0)

        #expect(a.length() == x)
        a.setLength(y)
        #expect(a.length() == y)

        a = Vector2(0, 0)
        #expect(a.length() == 0)
        a.setLength(y)
        #expect(a.length() == 0)
        a.setLength()
        #expect(a.length().isNaN)
    }

    @Test("equals")
    func equals() {
        let a = Vector2(x, 0)
        let b = Vector2(0, -y)

        #expect(a.x != b.x)
        #expect(a.y != b.y)
        #expect(!a.equals(b))
        #expect(!b.equals(a))

        var c = a
        c.copy(b)
        #expect(c.x == b.x)
        #expect(c.y == b.y)
        #expect(c.equals(b))
        #expect(b.equals(c))
    }

    @Test("fromArray")
    func fromArray() {
        var a = Vector2()
        let array: [CGFloat] = [1, 2, 3, 4]

        a.fromArray(array)
        #expect(a.x == 1)
        #expect(a.y == 2)

        a.fromArray(array, 2)
        #expect(a.x == 3)
        #expect(a.y == 4)
    }

    @Test("toArray")
    func toArray() {
        let a = Vector2(x, y)

        var array = a.toArray()
        #expect(array[0] == x)
        #expect(array[1] == y)

        array = []
        a.toArray(&array)
        #expect(array[0] == x)
        #expect(array[1] == y)

        array = []
        a.toArray(&array, 1)
        #expect(array.count == 3)
        #expect(array[0] == 0)
        #expect(array[1] == x)
        #expect(array[2] == y)
    }

    @Test("fromBufferAttribute")
    func fromBufferAttribute() {
        var a = Vector2()
        let attr = TestBufferAttribute([1, 2, 3, 4], 2)

        a.fromBufferAttribute(attr, 0)
        #expect(a.x == 1)
        #expect(a.y == 2)

        a.fromBufferAttribute(attr, 1)
        #expect(a.x == 3)
        #expect(a.y == 4)
    }

    @Test("setX,setY")
    func setXSetY() {
        var a = Vector2()
        #expect(a.x == 0)
        #expect(a.y == 0)

        a.setX(x)
        a.setY(y)
        #expect(a.x == x)
        #expect(a.y == y)
    }

    @Test("setComponent,getComponent")
    func setGetComponent() throws {
        var a = Vector2()
        #expect(a.x == 0)
        #expect(a.y == 0)

        try a.setComponent(0, 1)
        try a.setComponent(1, 2)
        #expect(try a.getComponent(0) == 1)
        #expect(try a.getComponent(1) == 2)
    }

    @Test("multiply/divide")
    func multiplyDivideScalar() {
        var a = Vector2(x, y)
        var b = Vector2(-x, -y)

        a.multiplyScalar(-2)
        #expect(a.x == x * -2)
        #expect(a.y == y * -2)

        b.multiplyScalar(-2)
        #expect(b.x == 2 * x)
        #expect(b.y == 2 * y)

        a.divideScalar(-2)
        #expect(a.x == x)
        #expect(a.y == y)

        b.divideScalar(-2)
        #expect(b.x == -x)
        #expect(b.y == -y)
    }

    @Test("min/max/clamp")
    func minMaxClamp() {
        let a = Vector2(x, y)
        let b = Vector2(-x, -y)
        var c = Vector2()

        c.copy(a)
        c.min(b)
        #expect(c.x == -x)
        #expect(c.y == -y)

        c.copy(a)
        c.max(b)
        #expect(c.x == x)
        #expect(c.y == y)

        c.set(-2 * x, 2 * y)
        c.clamp(b, a)
        #expect(c.x == -x)
        #expect(c.y == y)

        c.set(-2 * x, 2 * x)
        c.clampScalar(-x, x)
        #expect(c.x == -x)
        #expect(c.y == x)
    }

    @Test("clampLength")
    func clampLength() {
        var a = Vector2(3, 4)
        a.clampLength(1, 2)
        expectClose(a.length(), 2)
        expectClose(a.x, 1.2)
        expectClose(a.y, 1.6)
    }

    @Test("rounding")
    func rounding() {
        #expect(withValue(Vector2(-0.1, 0.1)) { $0.floor() } == Vector2(-1, 0))
        #expect(withValue(Vector2(-0.5, 0.5)) { $0.floor() } == Vector2(-1, 0))
        #expect(withValue(Vector2(-0.9, 0.9)) { $0.floor() } == Vector2(-1, 0))

        #expect(withValue(Vector2(-0.1, 0.1)) { $0.ceil() } == Vector2(0, 1))
        #expect(withValue(Vector2(-0.5, 0.5)) { $0.ceil() } == Vector2(0, 1))
        #expect(withValue(Vector2(-0.9, 0.9)) { $0.ceil() } == Vector2(0, 1))

        #expect(withValue(Vector2(-0.1, 0.1)) { $0.round() } == Vector2(0, 0))
        #expect(withValue(Vector2(-0.5, 0.5)) { $0.round() } == Vector2(0, 1))
        #expect(withValue(Vector2(-0.9, 0.9)) { $0.round() } == Vector2(-1, 1))

        #expect(withValue(Vector2(-0.1, 0.1)) { $0.roundToZero() } == Vector2(0, 0))
        #expect(withValue(Vector2(-0.5, 0.5)) { $0.roundToZero() } == Vector2(0, 0))
        #expect(withValue(Vector2(-0.9, 0.9)) { $0.roundToZero() } == Vector2(0, 0))
        #expect(withValue(Vector2(-1.1, 1.1)) { $0.roundToZero() } == Vector2(-1, 1))
        #expect(withValue(Vector2(-1.5, 1.5)) { $0.roundToZero() } == Vector2(-1, 1))
        #expect(withValue(Vector2(-1.9, 1.9)) { $0.roundToZero() } == Vector2(-1, 1))
    }

    @Test("length/lengthSq")
    func lengthLengthSq() {
        let a = Vector2(x, 0)
        let b = Vector2(0, -y)
        let c = Vector2()

        #expect(a.length() == x)
        #expect(a.lengthSq() == x * x)
        #expect(b.length() == y)
        #expect(b.lengthSq() == y * y)
        #expect(c.length() == 0)
        #expect(c.lengthSq() == 0)

        var d = Vector2(x, y)
        expectClose(d.length(), CGFloat(13).squareRoot())
        #expect(d.lengthSq() == x * x + y * y)
        d.set(x, y)
    }

    @Test("distanceTo/distanceToSquared")
    func distanceTo() {
        let a = Vector2(x, 0)
        let b = Vector2(0, -y)
        let c = Vector2()

        #expect(a.distanceTo(c) == x)
        #expect(a.distanceToSquared(c) == x * x)
        #expect(b.distanceTo(c) == y)
        #expect(b.distanceToSquared(c) == y * y)
        #expect(a.manhattanDistanceTo(b) == x + y)
    }

    @Test("lerp/clone")
    func lerpClone() {
        var a = Vector2(x, 0)
        let b = Vector2(0, -y)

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

        var toB1 = a.clone()
        toB1.lerp(b, 1)
        #expect(toB1.equals(b))

        var c = Vector2()
        c.lerpVectors(a, b, 0.5)
        #expect(c.x == x * 0.5)
        #expect(c.y == -y * 0.5)
        a = Vector2(x, 0)
    }

    @Test("setComponent/getComponent exceptions")
    func componentExceptions() {
        var a = Vector2(0, 0)

        expectThrows("index is out of range") {
            try a.setComponent(2, 0)
        }
        expectThrows("index is out of range") {
            _ = try a.getComponent(2)
        }
    }

    @Test("setScalar/addScalar/subScalar")
    func scalarArithmetic() {
        var a = Vector2(1, 1)
        let s: CGFloat = 3

        a.setScalar(s)
        #expect(a.x == s)
        #expect(a.y == s)

        a.addScalar(s)
        #expect(a.x == 2 * s)
        #expect(a.y == 2 * s)

        a.subScalar(2 * s)
        #expect(a.x == 0)
        #expect(a.y == 0)
    }

    @Test("multiply/divide")
    func multiplyDivide() {
        var a = Vector2(x, y)
        var b = Vector2(2 * x, 2 * y)
        let c = Vector2(4 * x, 4 * y)

        a.multiply(b)
        #expect(a.x == x * b.x)
        #expect(a.y == y * b.y)

        b.divide(c)
        #expect(b.x == 0.5)
        #expect(b.y == 0.5)
    }

    @Test("rotateAround")
    func rotateAround() {
        var a = Vector2(2, 0)
        a.rotateAround(Vector2(0, 0), .pi / 2)
        expectClose(a.x, 0)
        expectClose(a.y, 2)
    }

    @Test("random")
    func random() {
        var a = Vector2()
        a.random()
        #expect(a.x >= 0 && a.x < 1)
        #expect(a.y >= 0 && a.y < 1)
    }

    @Test("iterable")
    func iterable() {
        let v = Vector2(0, 1)
        let array = Array(v)
        #expect(array.count == 2)
        #expect(array[0] == 0)
        #expect(array[1] == 1)
    }
}
