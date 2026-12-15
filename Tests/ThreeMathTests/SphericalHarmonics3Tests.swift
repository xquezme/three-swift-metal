import CoreGraphics
import Testing

@testable import ThreeMath

@Suite("SphericalHarmonics3")
struct SphericalHarmonics3Tests {
    @Test("Instancing")
    func instancing() {
        let object = SphericalHarmonics3()
        #expect(object.coefficients.count == 9)
        #expect(object.coefficients.allSatisfy { $0.equals(zero3) })
    }

    @Test("isSphericalHarmonics3")
    func isSphericalHarmonics3() {
        let object = SphericalHarmonics3()
        #expect(object.isSphericalHarmonics3)
    }

    @Test("set/zero")
    func setZero() {
        var sh = SphericalHarmonics3()
        let coefficients = (0..<9).map { Vector3(CGFloat($0), CGFloat($0 + 1), CGFloat($0 + 2)) }
        sh.set(coefficients)
        #expect(sh.coefficients == coefficients)

        sh.zero()
        #expect(sh.coefficients.allSatisfy { $0.equals(zero3) })
    }

    @Test("getAt/getIrradianceAt")
    func getAtGetIrradianceAt() {
        var sh = SphericalHarmonics3()
        sh.coefficients[0] = Vector3(1, 2, 3)
        var target = Vector3()
        let normal = Vector3(0, 1, 0)

        sh.getAt(normal, &target)
        expectClose(target, withValue(Vector3(1, 2, 3)) { $0.multiplyScalar(0.282095) })

        sh.coefficients[1] = Vector3(1, 0, 0)
        sh.getAt(normal, &target)
        expectClose(target.x, 0.282095 + 0.488603)
        expectClose(target.y, 2 * 0.282095)
        expectClose(target.z, 3 * 0.282095)

        var simple = SphericalHarmonics3()
        simple.coefficients[0] = Vector3(1, 0, 0)
        simple.getIrradianceAt(normal, &target)
        expectClose(target.x, 0.886227)
    }

    @Test("add/addScaledSH/scale/lerp")
    func addAddScaledScaleLerp() {
        var a = SphericalHarmonics3()
        var b = SphericalHarmonics3()
        a.coefficients[0] = Vector3(1, 2, 3)
        b.coefficients[0] = Vector3(2, 3, 4)

        a.add(b)
        #expect(a.coefficients[0].equals(Vector3(3, 5, 7)))

        a.addScaledSH(b, 2)
        #expect(a.coefficients[0].equals(Vector3(7, 11, 15)))

        a.scale(0.5)
        #expect(a.coefficients[0].equals(Vector3(3.5, 5.5, 7.5)))

        var c = SphericalHarmonics3()
        c.coefficients[0] = Vector3(0, 10, 0)
        a.lerp(c, 0.5)
        #expect(a.coefficients[0].equals(Vector3(1.75, 7.75, 3.75)))
    }

    @Test("copy/clone/equals")
    func copyCloneEquals() {
        var sh = SphericalHarmonics3()
        sh.coefficients[8] = Vector3(1, 2, 3)

        let clone = sh.clone()
        #expect(clone.equals(sh))
        #expect(clone == sh)

        var copy = SphericalHarmonics3()
        copy.copy(sh)
        #expect(copy.equals(sh))

        copy.coefficients[0] = Vector3(1, 0, 0)
        #expect(!copy.equals(sh))
        #expect(!sh.equals(copy))
    }

    @Test("fromArray/toArray")
    func fromArrayToArray() {
        var sh = SphericalHarmonics3()
        let array = (0..<27).map { CGFloat($0) }
        sh.fromArray(array)
        #expect(sh.coefficients[0].equals(Vector3(0, 1, 2)))
        #expect(sh.coefficients[3].equals(Vector3(9, 10, 11)))
        #expect(sh.coefficients[8].equals(Vector3(24, 25, 26)))

        let result = sh.toArray()
        #expect(result == array)

        var target: [CGFloat] = [9, 9]
        sh.toArray(&target, 2)
        #expect(target[2] == 0)
        #expect(target[3] == 1)
        #expect(target[28] == 26)
    }

    @Test("getBasisAt")
    func getBasisAt() {
        var basis: [CGFloat] = []
        SphericalHarmonics3.getBasisAt(Vector3(0, 1, 0), &basis)
        #expect(basis.count == 9)
        expectClose(basis[0], 0.282095)
        expectClose(basis[1], 0.488603)
        #expect(basis[2] == 0)
        #expect(basis[3] == 0)
        #expect(basis[4] == 0)
        #expect(basis[5] == 0)
        expectClose(basis[6], -0.315392)
        #expect(basis[7] == 0)
        expectClose(basis[8], -0.546274)
    }
}
