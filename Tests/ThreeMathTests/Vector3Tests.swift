import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

@Suite("Vector3")
struct Vector3Tests {
    @Test("Instancing")
    func instancing() {
        var a = Vector3()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)

        a = Vector3(x, y, z)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
    }

    @Test("isVector3")
    func isVector3() {
        let object = Vector3()
        #expect(object.isVector3)
    }

    @Test("set")
    func set() {
        var a = Vector3()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)

        a.set(x, y, z)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)

        a.set(x, y)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
    }

    @Test("copy")
    func copy() {
        let a = Vector3(x, y, z)
        var b = Vector3()
        b.copy(a)
        #expect(b.x == x)
        #expect(b.y == y)
        #expect(b.z == z)

        var c = a
        c.x = 0
        c.y = -1
        c.z = -2
        #expect(b.x == x)
        #expect(b.y == y)
        #expect(b.z == z)
    }

    @Test("add")
    func add() {
        var a = Vector3(x, y, z)
        let b = Vector3(-x, -y, -z)

        a.add(b)
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)

        let c = withValue(Vector3()) { $0.addVectors(b, b) }
        #expect(c.x == -2 * x)
        #expect(c.y == -2 * y)
        #expect(c.z == -2 * z)
    }

    @Test("addScaledVector")
    func addScaledVector() {
        var a = Vector3(x, y, z)
        let b = Vector3(2, 3, 4)
        let s: CGFloat = 3

        a.addScaledVector(b, s)
        #expect(a.x == x + b.x * s)
        #expect(a.y == y + b.y * s)
        #expect(a.z == z + b.z * s)
    }

    @Test("sub")
    func sub() {
        var a = Vector3(x, y, z)
        let b = Vector3(-x, -y, -z)

        a.sub(b)
        #expect(a.x == 2 * x)
        #expect(a.y == 2 * y)
        #expect(a.z == 2 * z)

        let c = withValue(Vector3()) { $0.subVectors(a, a) }
        #expect(c.x == 0)
        #expect(c.y == 0)
        #expect(c.z == 0)
    }

    @Test("multiplyVectors")
    func multiplyVectors() {
        let a = Vector3(x, y, z)
        let b = Vector3(2, 3, -5)

        let c = withValue(Vector3()) { $0.multiplyVectors(a, b) }
        #expect(c.x == x * 2)
        #expect(c.y == y * 3)
        #expect(c.z == z * -5)
    }

    @Test("applyEuler")
    func applyEuler() {
        var a = Vector3(x, y, z)
        let euler = Euler(90, -45, 0)
        let expected = Vector3(-2.352970120501014, -4.7441750936226645, 0.9779234597246458)

        a.applyEuler(euler)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
    }

    @Test("applyAxisAngle")
    func applyAxisAngle() {
        var a = Vector3(x, y, z)
        let axis = Vector3(0, 1, 0)
        let angle = CGFloat.pi / 4
        let expected = Vector3(3 * CGFloat(2).squareRoot(), 3, CGFloat(2).squareRoot())

        a.applyAxisAngle(axis, angle)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
    }

    @Test("applyMatrix3")
    func applyMatrix3() {
        var a = Vector3(x, y, z)
        let m = withValue(Matrix3()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23) }

        a.applyMatrix3(m)
        #expect(a.x == 33)
        #expect(a.y == 99)
        #expect(a.z == 183)
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        var a = Vector3(x, y, z)
        var b = Vector4(x, y, z, 1)

        var m = withValue(Matrix4()) { $0.makeRotationX(.pi) }
        a.applyMatrix4(m)
        b.applyMatrix4(m)
        expectClose(a.x, b.x / b.w)
        expectClose(a.y, b.y / b.w)
        expectClose(a.z, b.z / b.w)

        m = withValue(Matrix4()) { $0.makeTranslation(3, 2, 1) }
        a.applyMatrix4(m)
        b.applyMatrix4(m)
        expectClose(a.x, b.x / b.w)
        expectClose(a.y, b.y / b.w)
        expectClose(a.z, b.z / b.w)

        var custom = Matrix4()
        custom.set(
            1,
            0,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            1,
            0,
        )
        a.applyMatrix4(custom)
        b.applyMatrix4(custom)
        expectClose(a.x, b.x / b.w)
        expectClose(a.y, b.y / b.w)
        expectClose(a.z, b.z / b.w)
    }

    @Test("applyQuaternion")
    func applyQuaternion() {
        var a = Vector3(x, y, z)

        a.applyQuaternion(Quaternion())
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
    }

    @Test("transformDirection")
    func transformDirection() {
        var a = Vector3(x, y, z)
        let m = Matrix4()
        let transformed = Vector3(0.3713906763541037, 0.5570860145311556, 0.7427813527082074)

        a.transformDirection(m)
        expectClose(a.x, transformed.x, tolerance: eps)
        expectClose(a.y, transformed.y, tolerance: eps)
        expectClose(a.z, transformed.z, tolerance: eps)
    }

    @Test("clampScalar")
    func clampScalar() {
        var a = Vector3(-0.01, 0.5, 1.5)
        let clamped = Vector3(0.1, 0.5, 1.0)

        a.clampScalar(0.1, 1.0)
        expectClose(a.x, clamped.x, tolerance: 0.001)
        expectClose(a.y, clamped.y, tolerance: 0.001)
        expectClose(a.z, clamped.z, tolerance: 0.001)
    }

    @Test("negate")
    func negate() {
        var a = Vector3(x, y, z)
        a.negate()
        #expect(a.x == -x)
        #expect(a.y == -y)
        #expect(a.z == -z)
    }

    @Test("dot")
    func dot() {
        let a = Vector3(x, y, z)
        let b = Vector3(-x, -y, -z)
        let c = Vector3()

        #expect(a.dot(b) == (-x * x - y * y - z * z))
        #expect(a.dot(c) == 0)
    }

    @Test("manhattanLength")
    func manhattanLength() {
        let a = Vector3(x, 0, 0)
        let b = Vector3(0, -y, 0)
        let c = Vector3(0, 0, z)
        let d = Vector3()

        #expect(a.manhattanLength() == x)
        #expect(b.manhattanLength() == y)
        #expect(c.manhattanLength() == z)
        #expect(d.manhattanLength() == 0)

        var e = Vector3(x, y, z)
        #expect(e.manhattanLength() == abs(x) + abs(y) + abs(z))
        e.set(x, y, z)
    }

    @Test("normalize")
    func normalize() {
        var a = Vector3(x, 0, 0)
        var b = Vector3(0, -y, 0)
        var c = Vector3(0, 0, z)

        a.normalize()
        expectClose(a.length(), 1)
        #expect(a.x == 1)

        b.normalize()
        expectClose(b.length(), 1)
        #expect(b.y == -1)

        c.normalize()
        expectClose(c.length(), 1)
        #expect(c.z == 1)
    }

    @Test("setLength")
    func setLength() {
        var a = Vector3(x, 0, 0)

        #expect(a.length() == x)
        a.setLength(y)
        #expect(a.length() == y)

        a = Vector3(0, 0, 0)
        #expect(a.length() == 0)
        a.setLength(y)
        #expect(a.length() == 0)
        a.setLength()
        #expect(a.length().isNaN)
    }

    @Test("cross")
    func cross() {
        var a = Vector3(x, y, z)
        let b = Vector3(2 * x, -y, 0.5 * z)
        let crossed = Vector3(18, 12, -18)

        a.cross(b)
        expectClose(a.x, crossed.x, tolerance: eps)
        expectClose(a.y, crossed.y, tolerance: eps)
        expectClose(a.z, crossed.z, tolerance: eps)
    }

    @Test("crossVectors")
    func crossVectors() {
        let a = Vector3(x, y, z)
        let b = Vector3(x, -y, z)
        let c = withValue(Vector3()) { $0.crossVectors(a, b) }
        let crossed = Vector3(24, 0, -12)

        expectClose(c.x, crossed.x, tolerance: eps)
        expectClose(c.y, crossed.y, tolerance: eps)
        expectClose(c.z, crossed.z, tolerance: eps)
    }

    @Test("projectOnVector")
    func projectOnVector() {
        var a = Vector3(1, 0, 0)
        let b = Vector3()
        let normal = Vector3(10, 0, 0)

        var result = b.clone()
        result.copy(a)
        result.projectOnVector(normal)
        #expect(result.equals(Vector3(1, 0, 0)))

        a.set(0, 1, 0)
        result = b.clone()
        result.copy(a)
        result.projectOnVector(normal)
        #expect(result.equals(Vector3(0, 0, 0)))

        a.set(0, 0, -1)
        result = b.clone()
        result.copy(a)
        result.projectOnVector(normal)
        #expect(result.equals(Vector3(0, 0, 0)))

        a.set(-1, 0, 0)
        result = b.clone()
        result.copy(a)
        result.projectOnVector(normal)
        #expect(result.equals(Vector3(-1, 0, 0)))
    }

    @Test("projectOnPlane")
    func projectOnPlane() {
        var a = Vector3(1, 0, 0)
        let normal = Vector3(1, 0, 0)

        var result = a.clone()
        result.projectOnPlane(normal)
        #expect(result.equals(Vector3(0, 0, 0)))

        a.set(0, 1, 0)
        result = a.clone()
        result.projectOnPlane(normal)
        #expect(result.equals(Vector3(0, 1, 0)))

        a.set(0, 0, -1)
        result = a.clone()
        result.projectOnPlane(normal)
        #expect(result.equals(Vector3(0, 0, -1)))

        a.set(-1, 0, 0)
        result = a.clone()
        result.projectOnPlane(normal)
        #expect(result.equals(Vector3(0, 0, 0)))
    }

    @Test("reflect")
    func reflect() {
        var a = Vector3()
        var normal = Vector3(0, 1, 0)

        a.set(0, -1, 0)
        var result = a.clone()
        result.reflect(normal)
        #expect(result.equals(Vector3(0, 1, 0)))

        a.set(1, -1, 0)
        result = a.clone()
        result.reflect(normal)
        #expect(result.equals(Vector3(1, 1, 0)))

        a.set(1, -1, 0)
        normal.set(0, -1, 0)
        result = a.clone()
        result.reflect(normal)
        #expect(result.equals(Vector3(1, 1, 0)))
    }

    @Test("angleTo")
    func angleTo() {
        let a = Vector3(0, -0.18851655680720186, 0.9820700116639124)
        let b = Vector3(0, 0.18851655680720186, -0.9820700116639124)

        expectClose(a.angleTo(a), 0)
        expectClose(a.angleTo(b), .pi)

        let vx = Vector3(1, 0, 0)
        let vy = Vector3(0, 1, 0)
        let vz = Vector3(0, 0, 1)

        expectClose(vx.angleTo(vy), .pi / 2)
        expectClose(vx.angleTo(vz), .pi / 2)
        expectClose(vz.angleTo(vx), .pi / 2)
        expectClose(vx.angleTo(Vector3(1, 1, 0)), .pi / 4)
    }

    @Test("setFromSpherical")
    func setFromSpherical() {
        var a = Vector3()
        let phi = acos(-0.5 as CGFloat)
        let theta = CGFloat.pi.squareRoot() * phi
        let sph = Spherical(10, phi, theta)
        let expected = Vector3(-4.677914006701843, -5, -7.288149322420796)

        a.setFromSpherical(sph)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
    }

    @Test("setFromCylindrical")
    func setFromCylindrical() {
        var a = Vector3()
        let cyl = Cylindrical(10, CGFloat.pi * 0.125, 20)
        let expected = Vector3(3.826834323650898, 20, 9.238795325112868)

        a.setFromCylindrical(cyl)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
    }

    @Test("setFromMatrixPosition")
    func setFromMatrixPosition() {
        var a = Vector3()
        let m = withValue(Matrix4()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53) }

        a.setFromMatrixPosition(m)
        #expect(a.x == 7)
        #expect(a.y == 19)
        #expect(a.z == 37)
    }

    @Test("setFromMatrixScale")
    func setFromMatrixScale() {
        var a = Vector3()
        let m = withValue(Matrix4()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53) }
        let expected = Vector3(25.573423705088842, 31.921779399024736, 35.70714214271425)

        a.setFromMatrixScale(m)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
    }

    @Test("setFromMatrixColumn")
    func setFromMatrixColumn() {
        var a = Vector3()
        let m = withValue(Matrix4()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53) }

        a.setFromMatrixColumn(m, 0)
        #expect(a.x == 2)
        #expect(a.y == 11)
        #expect(a.z == 23)

        a.setFromMatrixColumn(m, 2)
        #expect(a.x == 5)
        #expect(a.y == 17)
        #expect(a.z == 31)
    }

    @Test("setFromMatrix3Column")
    func setFromMatrix3Column() {
        var a = Vector3()
        let m = withValue(Matrix3()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23) }
        a.setFromMatrix3Column(m, 1)
        #expect(a.x == 3)
        #expect(a.y == 11)
        #expect(a.z == 19)
    }

    @Test("setFromEuler")
    func setFromEuler() {
        var a = Vector3()
        a.setFromEuler(Euler(1, 2, 3, .yxz))
        #expect(a == Vector3(1, 2, 3))
    }

    @Test("setFromColor")
    func setFromColor() {
        var a = Vector3()
        a.setFromColor(Color(0.25, 0.5, 0.75))
        #expect(a == Vector3(0.25, 0.5, 0.75))
    }

    @Test("equals")
    func equals() {
        let a = Vector3(x, 0, z)
        let b = Vector3(0, -y, 0)

        #expect(a.x != b.x)
        #expect(a.y != b.y)
        #expect(a.z != b.z)
        #expect(!a.equals(b))
        #expect(!b.equals(a))

        var c = a
        c.copy(b)
        #expect(c.x == b.x)
        #expect(c.y == b.y)
        #expect(c.z == b.z)
        #expect(c.equals(b))
        #expect(b.equals(c))
    }

    @Test("fromArray")
    func fromArray() {
        var a = Vector3()
        let array: [CGFloat] = [1, 2, 3, 4, 5, 6]

        a.fromArray(array)
        #expect(a.x == 1)
        #expect(a.y == 2)
        #expect(a.z == 3)

        a.fromArray(array, 3)
        #expect(a.x == 4)
        #expect(a.y == 5)
        #expect(a.z == 6)
    }

    @Test("toArray")
    func toArray() {
        let a = Vector3(x, y, z)

        var array = a.toArray()
        #expect(array[0] == x)
        #expect(array[1] == y)
        #expect(array[2] == z)

        array = []
        a.toArray(&array)
        #expect(array[0] == x)
        #expect(array[1] == y)
        #expect(array[2] == z)

        array = []
        a.toArray(&array, 1)
        #expect(array.count == 4)
        #expect(array[0] == 0)
        #expect(array[1] == x)
        #expect(array[2] == y)
        #expect(array[3] == z)
    }

    @Test("fromBufferAttribute")
    func fromBufferAttribute() {
        var a = Vector3()
        let attr = TestBufferAttribute([1, 2, 3, 4, 5, 6], 3)

        a.fromBufferAttribute(attr, 0)
        #expect(a.x == 1)
        #expect(a.y == 2)
        #expect(a.z == 3)

        a.fromBufferAttribute(attr, 1)
        #expect(a.x == 4)
        #expect(a.y == 5)
        #expect(a.z == 6)
    }

    @Test("randomDirection")
    func randomDirection() {
        var vec = Vector3()
        vec.randomDirection()
        #expect(vec != Vector3())
        expectClose(vec.length(), 1)
    }

    @Test("setX,setY,setZ")
    func setXSetYSetZ() {
        var a = Vector3()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)

        a.setX(x)
        a.setY(y)
        a.setZ(z)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
    }

    @Test("setComponent,getComponent")
    func setGetComponent() throws {
        var a = Vector3()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)

        try a.setComponent(0, 1)
        try a.setComponent(1, 2)
        try a.setComponent(2, 3)
        #expect(try a.getComponent(0) == 1)
        #expect(try a.getComponent(1) == 2)
        #expect(try a.getComponent(2) == 3)
    }

    @Test("setComponent/getComponent exceptions")
    func componentExceptions() {
        var a = Vector3()
        expectThrows("index is out of range") {
            try a.setComponent(3, 0)
        }
        expectThrows("index is out of range") {
            _ = try a.getComponent(3)
        }
    }

    @Test("min/max/clamp")
    func minMaxClamp() {
        let a = Vector3(x, y, z)
        let b = Vector3(-x, -y, -z)
        var c = Vector3()

        c.copy(a)
        c.min(b)
        #expect(c.x == -x)
        #expect(c.y == -y)
        #expect(c.z == -z)

        c.copy(a)
        c.max(b)
        #expect(c.x == x)
        #expect(c.y == y)
        #expect(c.z == z)

        c.set(-2 * x, 2 * y, -2 * z)
        c.clamp(b, a)
        #expect(c.x == -x)
        #expect(c.y == y)
        #expect(c.z == -z)
    }

    @Test("distanceTo/distanceToSquared")
    func distanceTo() {
        let a = Vector3(x, 0, 0)
        let b = Vector3(0, -y, 0)
        let c = Vector3(0, 0, z)
        let d = Vector3()

        #expect(a.distanceTo(d) == x)
        #expect(a.distanceToSquared(d) == x * x)
        #expect(b.distanceTo(d) == y)
        #expect(b.distanceToSquared(d) == y * y)
        #expect(c.distanceTo(d) == z)
        #expect(c.distanceToSquared(d) == z * z)
        #expect(a.manhattanDistanceTo(Vector3(0, -y, 0)) == x + y)
    }

    @Test("setScalar/addScalar/subScalar")
    func scalarArithmetic() {
        var a = Vector3()
        let s: CGFloat = 3

        a.setScalar(s)
        #expect(a.x == s)
        #expect(a.y == s)
        #expect(a.z == s)

        a.addScalar(s)
        #expect(a.x == 2 * s)
        #expect(a.y == 2 * s)
        #expect(a.z == 2 * s)

        a.subScalar(2 * s)
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
    }

    @Test("multiply/divide")
    func multiplyDivide() {
        var a = Vector3(x, y, z)
        var b = Vector3(2 * x, 2 * y, 2 * z)
        let c = Vector3(4 * x, 4 * y, 4 * z)

        a.multiply(b)
        #expect(a.x == x * b.x)
        #expect(a.y == y * b.y)
        #expect(a.z == z * b.z)

        b.divide(c)
        expectClose(b.x, 0.5, tolerance: eps)
        expectClose(b.y, 0.5, tolerance: eps)
        expectClose(b.z, 0.5, tolerance: eps)
    }

    @Test("multiply/divide")
    func multiplyDivideScalar() {
        var a = Vector3(x, y, z)
        var b = Vector3(-x, -y, -z)

        a.multiplyScalar(-2)
        #expect(a.x == x * -2)
        #expect(a.y == y * -2)
        #expect(a.z == z * -2)

        b.multiplyScalar(-2)
        #expect(b.x == 2 * x)
        #expect(b.y == 2 * y)
        #expect(b.z == 2 * z)

        a.divideScalar(-2)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)

        b.divideScalar(-2)
        #expect(b.x == -x)
        #expect(b.y == -y)
        #expect(b.z == -z)
    }

    @Test("project/unproject")
    func projectUnproject() {
        var a = Vector3(x, y, z)
        let camera = TestPerspectiveCamera(75, 16.0 / 9.0, 0.1, 300.0)
        let projected = Vector3(-0.36653213611158914, -0.9774190296309043, 1.0506835611870624)

        a.project(camera)
        expectClose(a.x, projected.x, tolerance: eps)
        expectClose(a.y, projected.y, tolerance: eps)
        expectClose(a.z, projected.z, tolerance: eps)

        a.unproject(camera)
        expectClose(a.x, x, tolerance: eps)
        expectClose(a.y, y, tolerance: eps)
        expectClose(a.z, z, tolerance: eps)
    }

    @Test("length/lengthSq")
    func lengthLengthSq() {
        let a = Vector3(x, 0, 0)
        let b = Vector3(0, -y, 0)
        let c = Vector3(0, 0, z)
        let d = Vector3()

        #expect(a.length() == x)
        #expect(a.lengthSq() == x * x)
        #expect(b.length() == y)
        #expect(b.lengthSq() == y * y)
        #expect(c.length() == z)
        #expect(c.lengthSq() == z * z)
        #expect(d.length() == 0)
        #expect(d.lengthSq() == 0)

        var e = Vector3(x, y, z)
        expectClose(e.length(), CGFloat(x * x + y * y + z * z).squareRoot())
        #expect(e.lengthSq() == x * x + y * y + z * z)
        e.set(x, y, z)
    }

    @Test("lerp/clone")
    func lerpClone() {
        var a = Vector3(x, 0, z)
        let b = Vector3(0, -y, 0)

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

        var toB1 = a.clone()
        toB1.lerp(b, 1)
        #expect(toB1.equals(b))
        a = Vector3(x, 0, z)
    }

    @Test("applyNormalMatrix")
    func applyNormalMatrix() {
        var a = Vector3(1, 2, 3)
        let m = withValue(Matrix3()) { $0.makeRotation(.pi / 2) }
        a.applyNormalMatrix(m)
        let expected = withValue(Vector3(-2, 1, 3)) { $0.normalize() }
        expectClose(a, expected)
    }

    @Test("iterable")
    func iterable() {
        let v = Vector3(0, 0.5, 1)
        let array = Array(v)
        #expect(array[0] == 0)
        #expect(array[1] == 0.5)
        #expect(array[2] == 1)
    }
}
