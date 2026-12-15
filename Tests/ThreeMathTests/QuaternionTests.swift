import CoreGraphics
import Foundation
import Testing

@testable import ThreeMath

private let orders: [EulerOrder] = [.xyz, .yxz, .zxy, .zyx, .yzx, .xzy]
private let eulerAngles = Euler(0.1, -0.3, 0.25)

private func qSub(_ a: Quaternion, _ b: Quaternion) -> Quaternion {
    Quaternion(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w)
}

private func quaternionFromEuler(_ euler: Euler) -> Quaternion {
    withValue(Quaternion()) { $0.setFromEuler(euler) }
}

private func changeEulerOrder(_ euler: Euler, _ order: EulerOrder) -> Euler {
    Euler(euler.x, euler.y, euler.z, order)
}

private struct SlerpResult {
    let quaternion: Quaternion

    func equals(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, maxError: CGFloat = 1e-5) -> Bool {
        abs(x - quaternion.x) <= maxError
            && abs(y - quaternion.y) <= maxError
            && abs(z - quaternion.z) <= maxError
            && abs(w - quaternion.w) <= maxError
    }

    var length: CGFloat { quaternion.length() }
    var dotA: CGFloat { quaternion.dot(a) }
    var dotB: CGFloat { quaternion.dot(b) }
    private let a: Quaternion
    private let b: Quaternion

    init(_ quaternion: Quaternion, _ a: Quaternion, _ b: Quaternion) {
        self.quaternion = quaternion
        self.a = a
        self.b = b
    }
}

private func doSlerpObject(_ aArr: [CGFloat], _ bArr: [CGFloat], _ t: CGFloat) -> SlerpResult {
    let a = withValue(Quaternion()) { $0.fromArray(aArr) }
    let b = withValue(Quaternion()) { $0.fromArray(bArr) }
    var c = withValue(Quaternion()) { $0.fromArray(aArr) }
    c.slerp(b, t)
    return SlerpResult(c, a, b)
}

private func doSlerpArray(_ a: [CGFloat], _ b: [CGFloat], _ t: CGFloat) -> SlerpResult {
    var result = [0, 0, 0, 0] as [CGFloat]
    Quaternion.slerpFlat(&result, 0, a, 0, b, 0, t)
    let q = withValue(Quaternion()) { $0.fromArray(result) }
    let qa = withValue(Quaternion()) { $0.fromArray(a) }
    let qb = withValue(Quaternion()) { $0.fromArray(b) }
    return SlerpResult(q, qa, qb)
}

private func slerpTestSkeleton(_ doSlerp: ([CGFloat], [CGFloat], CGFloat) -> SlerpResult) {
    let a: [CGFloat] = [
        0.6753410084407496,
        0.4087830051091744,
        0.32856700410659473,
        0.5185120064806223,
    ]

    let b: [CGFloat] = [
        0.6602792107657797,
        0.43647413932562285,
        0.35119011210236006,
        0.5001871596632682,
    ]

    var result = doSlerp(a, b, 0)
    #expect(result.equals(a[0], a[1], a[2], a[3], maxError: 0))

    result = doSlerp(a, b, 1)
    #expect(result.equals(b[0], b[1], b[2], b[3], maxError: 0))

    result = doSlerp(a, b, 0.5)
    expectClose(result.dotA, result.dotB, tolerance: 1e-5)
    expectClose(result.length, 1, tolerance: 1e-5)

    result = doSlerp(a, b, 0.25)
    #expect(result.dotA > result.dotB)
    expectClose(result.length, 1, tolerance: 1e-5)

    result = doSlerp(a, b, 0.75)
    #expect(result.dotA < result.dotB)
    expectClose(result.length, 1, tolerance: 1e-5)

    let d = CGFloat(0.5).squareRoot()

    result = doSlerp([1, 0, 0, 0], [0, 0, 1, 0], 0.5)
    #expect(result.equals(d, 0, d, 0))
    expectClose(result.length, 1, tolerance: 1e-5)

    result = doSlerp([0, d, 0, d], [0, -d, 0, d], 0.5)
    #expect(result.equals(0, 0, 0, 1))
    expectClose(result.length, 1, tolerance: 1e-5)
}

@Suite("Quaternion")
struct QuaternionTests {
    @Test("Instancing")
    func instancing() {
        var a = Quaternion()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 1)

        a = Quaternion(x, y, z, w)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)
    }

    @Test("slerp")
    func slerp() {
        slerpTestSkeleton(doSlerpObject)
    }

    @Test("slerpFlat")
    func slerpFlat() {
        slerpTestSkeleton(doSlerpArray)
    }

    @Test("properties")
    func properties() {
        var a = Quaternion()
        a.x = x
        a.y = y
        a.z = z
        a.w = w

        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)
    }

    @Test("x")
    func xTest() {
        var a = Quaternion()
        #expect(a.x == 0)

        a = Quaternion(1, 2, 3)
        #expect(a.x == 1)

        a = Quaternion(4, 5, 6, 1)
        #expect(a.x == 4)

        a = Quaternion(7, 8, 9)
        a.x = 10
        #expect(a.x == 10)

        a = Quaternion(11, 12, 13)
        a.x = 14
        #expect(a.x == 14)
    }

    @Test("y")
    func yTest() {
        var a = Quaternion()
        #expect(a.y == 0)

        a = Quaternion(1, 2, 3)
        #expect(a.y == 2)

        a = Quaternion(4, 5, 6, 1)
        #expect(a.y == 5)

        a = Quaternion(7, 8, 9)
        a.y = 10
        #expect(a.y == 10)

        a = Quaternion(11, 12, 13)
        a.y = 14
        #expect(a.y == 14)
    }

    @Test("z")
    func zTest() {
        var a = Quaternion()
        #expect(a.z == 0)

        a = Quaternion(1, 2, 3)
        #expect(a.z == 3)

        a = Quaternion(4, 5, 6, 1)
        #expect(a.z == 6)

        a = Quaternion(7, 8, 9)
        a.z = 10
        #expect(a.z == 10)

        a = Quaternion(11, 12, 13)
        a.z = 14
        #expect(a.z == 14)
    }

    @Test("w")
    func wTest() {
        var a = Quaternion()
        #expect(a.w == 1)

        a = Quaternion(1, 2, 3)
        #expect(a.w == 1)

        a = Quaternion(4, 5, 6, 1)
        #expect(a.w == 1)

        a = Quaternion(7, 8, 9)
        a.w = 10
        #expect(a.w == 10)

        a = Quaternion(11, 12, 13)
        a.w = 14
        #expect(a.w == 14)
    }

    @Test("isQuaternion")
    func isQuaternion() {
        let object = Quaternion()
        #expect(object.isQuaternion)
    }

    @Test("set")
    func set() {
        var a = Quaternion()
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

    @Test("clone")
    func clone() {
        let a = Quaternion().clone()
        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 1)

        var b = a
        b.set(x, y, z, w)
        let c = b.clone()
        #expect(c.x == x)
        #expect(c.y == y)
        #expect(c.z == z)
        #expect(c.w == w)
    }

    @Test("copy")
    func copy() {
        let a = Quaternion(x, y, z, w)
        let b = withValue(Quaternion()) { $0.copy(a) }
        #expect(b.x == x)
        #expect(b.y == y)
        #expect(b.z == z)
        #expect(b.w == w)

        var c = a
        c.x = 0
        c.y = -1
        c.z = 0
        c.w = -1
        #expect(b.x == x)
        #expect(b.y == y)
    }

    @Test("setFromEuler/setFromQuaternion")
    func setFromEulerSetFromQuaternion() {
        let angles = [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]

        for order in orders {
            for angle in angles {
                let euler = Euler(angle.x, angle.y, angle.z, order)
                let q = quaternionFromEuler(euler)
                var euler2 = Euler()
                euler2.setFromQuaternion(q, order)
                let newAngle = Vector3(euler2.x, euler2.y, euler2.z)
                #expect(newAngle.distanceTo(angle) < 0.001)
            }
        }
    }

    @Test("setFromAxisAngle")
    func setFromAxisAngle() {
        let zero = Quaternion()

        var a = withValue(Quaternion()) { $0.setFromAxisAngle(Vector3(1, 0, 0), 0) }
        #expect(a.equals(zero))
        a = withValue(Quaternion()) { $0.setFromAxisAngle(Vector3(0, 1, 0), 0) }
        #expect(a.equals(zero))
        a = withValue(Quaternion()) { $0.setFromAxisAngle(Vector3(0, 0, 1), 0) }
        #expect(a.equals(zero))

        var b1 = withValue(Quaternion()) { $0.setFromAxisAngle(Vector3(1, 0, 0), .pi) }
        let b2 = withValue(Quaternion()) { $0.setFromAxisAngle(Vector3(1, 0, 0), -.pi) }
        #expect(!a.equals(b1))
        #expect(!a.equals(b2))

        b1.multiply(b2)
        #expect(a.equals(b1))
    }

    @Test("setFromEuler/setFromRotationMatrix")
    func setFromEulerSetFromRotationMatrix() {
        for order in orders {
            let euler = changeEulerOrder(eulerAngles, order)
            let q = quaternionFromEuler(euler)
            let m = withValue(Matrix4()) { $0.makeRotationFromEuler(euler) }
            let q2 = withValue(Quaternion()) { $0.setFromRotationMatrix(m) }
            #expect(qSub(q, q2).length() < 0.001)
        }
    }

    @Test("setFromRotationMatrix")
    func setFromRotationMatrix() {
        var a = Quaternion()
        var q = Quaternion(-9, -2, 3, -4)
        q.normalize()
        var m = withValue(Matrix4()) { $0.makeRotationFromQuaternion(q) }
        var expected = Vector4(0.8581163303210332, 0.19069251784911848, -0.2860387767736777, 0.38138503569823695)

        a.setFromRotationMatrix(m)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
        expectClose(a.w, expected.w, tolerance: eps)

        q = Quaternion(-1, -2, 1, -1)
        q.normalize()
        m.makeRotationFromQuaternion(q)
        expected = Vector4(0.37796447300922714, 0.7559289460184544, -0.37796447300922714, 0.37796447300922714)

        a.setFromRotationMatrix(m)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
        expectClose(a.w, expected.w, tolerance: eps)
    }

    @Test("setFromUnitVectors")
    func setFromUnitVectors() {
        var a = Quaternion()
        let b = Vector3(1, 0, 0)
        let c = Vector3(0, 1, 0)
        let expected = Quaternion(0, 0, CGFloat(2).squareRoot() / 2, CGFloat(2).squareRoot() / 2)

        a.setFromUnitVectors(b, c)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
        expectClose(a.w, expected.w, tolerance: eps)
    }

    @Test("angleTo")
    func angleTo() {
        let a = Quaternion()
        let b = quaternionFromEuler(Euler(0, .pi, 0))
        let c = quaternionFromEuler(Euler(0, .pi * 2, 0))

        expectClose(a.angleTo(a), 0)
        expectClose(a.angleTo(b), .pi)
        expectClose(a.angleTo(c), 0)
    }

    @Test("rotateTowards")
    func rotateTowards() {
        var a = Quaternion()
        let b = quaternionFromEuler(Euler(0, .pi, 0))
        let c = Quaternion()

        let halfPI = CGFloat.pi * 0.5

        a.rotateTowards(b, 0)
        #expect(a.equals(a))

        a.rotateTowards(b, .pi * 2)
        #expect(a.equals(b))

        a.set(0, 0, 0, 1)
        a.rotateTowards(b, halfPI)
        #expect(a.angleTo(c) - halfPI <= eps)
    }

    @Test("identity")
    func identity() {
        var a = Quaternion()

        a.set(x, y, z, w)
        a.identity()

        #expect(a.x == 0)
        #expect(a.y == 0)
        #expect(a.z == 0)
        #expect(a.w == 1)
    }

    @Test("invert/conjugate")
    func invertConjugate() {
        let a = Quaternion(x, y, z, w)

        var b = a.clone()
        b.conjugate()

        #expect(a.x == -b.x)
        #expect(a.y == -b.y)
        #expect(a.z == -b.z)
        #expect(a.w == b.w)

        var c = a.clone()
        c.invert()
        #expect(c == b)
    }

    @Test("dot")
    func dot() {
        var a = Quaternion()
        var b = Quaternion()

        #expect(a.dot(b) == 1)
        a = Quaternion(1, 2, 3, 1)
        b = Quaternion(3, 2, 1, 1)

        #expect(a.dot(b) == 11)
    }

    @Test("normalize/length/lengthSq")
    func normalizeLengthLengthSq() {
        var a = Quaternion(x, y, z, w)

        #expect(a.length() != 1)
        #expect(a.lengthSq() != 1)
        a.normalize()
        #expect(a.length() == 1)
        #expect(a.lengthSq() == 1)

        a.set(0, 0, 0, 0)
        #expect(a.lengthSq() == 0)
        #expect(a.length() == 0)
        a.normalize()
        #expect(a.lengthSq() == 1)
        #expect(a.length() == 1)
    }

    @Test("multiplyQuaternions/multiply")
    func multiplyQuaternionsMultiply() {
        let angles = [Euler(1, 0, 0), Euler(0, 1, 0), Euler(0, 0, 1)]

        let q1 = quaternionFromEuler(changeEulerOrder(angles[0], .xyz))
        let q2 = quaternionFromEuler(changeEulerOrder(angles[1], .xyz))
        let q3 = quaternionFromEuler(changeEulerOrder(angles[2], .xyz))

        var q = withValue(Quaternion()) { $0.multiplyQuaternions(q1, q2) }
        q.multiply(q3)

        let m1 = withValue(Matrix4()) { $0.makeRotationFromEuler(changeEulerOrder(angles[0], .xyz)) }
        let m2 = withValue(Matrix4()) { $0.makeRotationFromEuler(changeEulerOrder(angles[1], .xyz)) }
        let m3 = withValue(Matrix4()) { $0.makeRotationFromEuler(changeEulerOrder(angles[2], .xyz)) }

        let m = withValue(Matrix4()) { $0.multiplyMatrices(m1, m2) }
        var mm = m
        mm.multiply(m3)

        let qFromM = withValue(Quaternion()) { $0.setFromRotationMatrix(mm) }

        #expect(qSub(q, qFromM).length() < 0.001)
    }

    @Test("premultiply")
    func premultiply() {
        var a = Quaternion(x, y, z, w)
        let b = Quaternion(2 * x, -y, -2 * z, w)
        let expected = Quaternion(42, -32, -2, 58)

        a.premultiply(b)
        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
        expectClose(a.w, expected.w, tolerance: eps)
    }

    @Test("slerp")
    func slerpTest() {
        var a = Quaternion(x, y, z, w)
        a.normalize()
        var b = Quaternion(w, x, y, z)
        b.normalize()

        var c = a.clone()
        c.slerp(b, 0)
        var d = a.clone()
        d.slerp(b, 1)

        #expect(a.equals(c))
        #expect(b.equals(d))

        let diagonal = CGFloat(0.5).squareRoot()

        let e = Quaternion(1, 0, 0, 0)
        let f = Quaternion(0, 0, 1, 0)
        var expected = Quaternion(diagonal, 0, diagonal, 0)
        var result = e.clone()
        result.slerp(f, 0.5)
        expectClose(result.x, expected.x, tolerance: eps)
        expectClose(result.y, expected.y, tolerance: eps)
        expectClose(result.z, expected.z, tolerance: eps)
        expectClose(result.w, expected.w, tolerance: eps)

        let g = Quaternion(0, diagonal, 0, diagonal)
        let h = Quaternion(0, -diagonal, 0, diagonal)
        expected = Quaternion(0, 0, 0, 1)
        result = g.clone()
        result.slerp(h, 0.5)

        expectClose(result.x, expected.x, tolerance: eps)
        expectClose(result.y, expected.y, tolerance: eps)
        expectClose(result.z, expected.z, tolerance: eps)
        expectClose(result.w, expected.w, tolerance: eps)
    }

    @Test("slerpQuaternions")
    func slerpQuaternions() {
        let e = Quaternion(1, 0, 0, 0)
        let f = Quaternion(0, 0, 1, 0)
        let expected = Quaternion(CGFloat(0.5).squareRoot(), 0, CGFloat(0.5).squareRoot(), 0)

        var a = Quaternion()
        a.slerpQuaternions(e, f, 0.5)

        expectClose(a.x, expected.x, tolerance: eps)
        expectClose(a.y, expected.y, tolerance: eps)
        expectClose(a.z, expected.z, tolerance: eps)
        expectClose(a.w, expected.w, tolerance: eps)
    }

    @Test("random")
    func random() {
        var a = Quaternion()
        a.random()

        let identity = Quaternion()
        #expect(a != identity)
        expectClose(a.length(), 1, tolerance: 1e-5)
    }

    @Test("equals")
    func equals() {
        let a = Quaternion(x, y, z, w)
        let b = Quaternion(-x, -y, -z, -w)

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
        var a = Quaternion()
        a.fromArray([x, y, z, w])
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)

        a.fromArray([0, x, y, z, w, 0], 1)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.w == w)
    }

    @Test("toArray")
    func toArray() {
        let a = Quaternion(x, y, z, w)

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
        var a = Quaternion()
        let attribute = TestBufferAttribute(
            [
                0, 0, 0, 1,
                0.7, 0, 0, 0.7,
                0, 0.7, 0, 0.7,
            ],
            4,
        )

        a.fromBufferAttribute(attribute, 0)
        expectClose(a.x, 0)
        expectClose(a.y, 0)
        expectClose(a.z, 0)
        expectClose(a.w, 1)

        a.fromBufferAttribute(attribute, 1)
        expectClose(a.x, 0.7)
        expectClose(a.y, 0)
        expectClose(a.z, 0)
        expectClose(a.w, 0.7)

        a.fromBufferAttribute(attribute, 2)
        expectClose(a.x, 0)
        expectClose(a.y, 0.7)
        expectClose(a.z, 0)
        expectClose(a.w, 0.7)
    }

    @Test("multiplyVector3")
    func multiplyVector3() {
        let angles = [Euler(1, 0, 0), Euler(0, 1, 0), Euler(0, 0, 1)]

        for order in orders {
            for angle in angles {
                let euler = changeEulerOrder(angle, order)
                let q = quaternionFromEuler(euler)
                let m = withValue(Matrix4()) { $0.makeRotationFromEuler(euler) }

                let v0 = Vector3(1, 0, 0)
                var qv = v0.clone()
                qv.applyQuaternion(q)
                var mv = v0.clone()
                mv.applyMatrix4(m)

                #expect(qv.distanceTo(mv) < 0.001)
            }
        }
    }

    @Test("toJSON")
    func toJSON() {
        let q = Quaternion(0, 0.5, 0.7, 1)
        let array = q.toJSON()
        #expect(array[0] == 0)
        #expect(array[1] == 0.5)
        #expect(array[2] == 0.7)
        #expect(array[3] == 1)
    }

    @Test("iterable")
    func iterable() {
        let q = Quaternion(0, 0.5, 0.7, 1)
        let array = Array(q)
        #expect(array[0] == 0)
        #expect(array[1] == 0.5)
        #expect(array[2] == 0.7)
        #expect(array[3] == 1)
    }
}
