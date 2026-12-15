import CoreGraphics
import Testing

@testable import ThreeMath

private func toMatrix4(_ m3: Matrix3) -> Matrix4 {
    var result = Matrix4()
    let re = m3.elements
    var elements = result.elements
    elements[0] = re[0]
    elements[1] = re[1]
    elements[2] = re[2]
    elements[4] = re[3]
    elements[5] = re[4]
    elements[6] = re[5]
    elements[8] = re[6]
    elements[9] = re[7]
    elements[10] = re[8]
    result.elements = elements
    return result
}

@Suite("Matrix3")
struct Matrix3Tests {
    @Test("Instancing")
    func instancing() {
        let a = Matrix3()
        #expect(a.determinant() == 1)

        let b = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        #expect(b.elements[0] == 0)
        #expect(b.elements[1] == 3)
        #expect(b.elements[2] == 6)
        #expect(b.elements[3] == 1)
        #expect(b.elements[4] == 4)
        #expect(b.elements[5] == 7)
        #expect(b.elements[6] == 2)
        #expect(b.elements[7] == 5)
        #expect(b.elements[8] == 8)

        #expect(!a.equals(b))

        let c = Matrix3(0, 1, 2, 3, 4, 5, 6, 7, 8)
        #expect(c.elements == b.elements)
        #expect(!a.equals(c))
    }

    @Test("isMatrix3")
    func isMatrix3() {
        let a = Matrix3()
        #expect(a.isMatrix3)
        let b = Matrix4()
        #expect(!(b is Matrix3))
    }

    @Test("set")
    func set() {
        var b = Matrix3()
        #expect(b.determinant() == 1)

        b.set(0, 1, 2, 3, 4, 5, 6, 7, 8)
        #expect(b.elements == [0, 3, 6, 1, 4, 7, 2, 5, 8])
    }

    @Test("identity")
    func identity() {
        var b = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        let a = Matrix3()
        #expect(!a.equals(b))

        b.identity()
        #expect(a.equals(b))
    }

    @Test("clone")
    func clone() {
        var a = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        let b = a.clone()
        #expect(a.equals(b))

        a.elements[0] = 2
        #expect(!a.equals(b))
    }

    @Test("copy")
    func copy() {
        var a = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        let b = withValue(Matrix3()) { $0.copy(a) }
        #expect(a.equals(b))

        a.elements[0] = 2
        #expect(!a.equals(b))
    }

    @Test("setFromMatrix4")
    func setFromMatrix4() {
        let a = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        var b = Matrix3()
        let c = withValue(Matrix3()) { $0.set(0, 1, 2, 4, 5, 6, 8, 9, 10) }
        b.setFromMatrix4(a)
        #expect(b.equals(c))
    }

    @Test("multiply/premultiply")
    func multiplyPremultiply() {
        var a = withValue(Matrix3()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23) }
        let b = withValue(Matrix3()) { $0.set(29, 31, 37, 41, 43, 47, 53, 59, 61) }
        let expectedMultiply: [CGFloat] = [446, 1343, 2491, 486, 1457, 2701, 520, 1569, 2925]
        let expectedPremultiply: [CGFloat] = [904, 1182, 1556, 1131, 1489, 1967, 1399, 1845, 2435]

        a.multiply(b)
        #expect(a.elements == expectedMultiply)

        a.set(2, 3, 5, 7, 11, 13, 17, 19, 23)
        a.premultiply(b)
        #expect(a.elements == expectedPremultiply)
    }

    @Test("multiplyMatrices")
    func multiplyMatrices() {
        let lhs = withValue(Matrix3()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23) }
        let rhs = withValue(Matrix3()) { $0.set(29, 31, 37, 41, 43, 47, 53, 59, 61) }
        var ans = Matrix3()

        ans.multiplyMatrices(lhs, rhs)

        #expect(ans.elements[0] == 446)
        #expect(ans.elements[1] == 1343)
        #expect(ans.elements[2] == 2491)
        #expect(ans.elements[3] == 486)
        #expect(ans.elements[4] == 1457)
        #expect(ans.elements[5] == 2701)
        #expect(ans.elements[6] == 520)
        #expect(ans.elements[7] == 1569)
        #expect(ans.elements[8] == 2925)
    }

    @Test("multiplyScalar")
    func multiplyScalar() {
        var b = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        #expect(b.elements == [0, 3, 6, 1, 4, 7, 2, 5, 8])

        b.multiplyScalar(2)
        #expect(b.elements == [0, 6, 12, 2, 8, 14, 4, 10, 16])
    }

    @Test("determinant")
    func determinant() {
        var a = Matrix3()
        #expect(a.determinant() == 1)

        a.elements[0] = 2
        #expect(a.determinant() == 2)

        a.elements[0] = 0
        #expect(a.determinant() == 0)

        a.set(2, 3, 4, 5, 13, 7, 8, 9, 11)
        #expect(a.determinant() == -73)
    }

    @Test("invert")
    func invert() {
        let zero = withValue(Matrix3()) { $0.set(0, 0, 0, 0, 0, 0, 0, 0, 0) }
        let identity4 = Matrix4()
        let aStart = withValue(Matrix3()) { $0.set(0, 0, 0, 0, 0, 0, 0, 0, 0) }
        var b = Matrix3()

        b.copy(aStart)
        b.invert()
        expectMatrixClose(b, zero, tolerance: 0.0001)

        let testMatrices: [Matrix4] = [
            withValue(Matrix4()) { $0.makeRotationX(0.3) },
            withValue(Matrix4()) { $0.makeRotationX(-0.3) },
            withValue(Matrix4()) { $0.makeRotationY(0.3) },
            withValue(Matrix4()) { $0.makeRotationY(-0.3) },
            withValue(Matrix4()) { $0.makeRotationZ(0.3) },
            withValue(Matrix4()) { $0.makeRotationZ(-0.3) },
            withValue(Matrix4()) { $0.makeScale(1, 2, 3) },
            withValue(Matrix4()) { $0.makeScale(1 / 8, 1 / 2, 1 / 3) },
        ]

        var a = Matrix3()
        for m in testMatrices {
            a.setFromMatrix4(m)
            var mInverse3 = b
            mInverse3.copy(a)
            mInverse3.invert()

            let mInverse = toMatrix4(mInverse3)

            #expect(abs(a.determinant() * mInverse3.determinant() - 1) < 0.0001)
            #expect(abs(m.determinant() * mInverse.determinant() - 1) < 0.0001)

            let mProduct = withValue(Matrix4()) { $0.multiplyMatrices(m, mInverse) }
            #expect(abs(mProduct.determinant() - 1) < 0.0001)
            expectElementsClose(mProduct.elements, identity4.elements, tolerance: 0.0001)
        }
    }

    @Test("transpose")
    func transpose() {
        var a = Matrix3()
        var b = a.clone()
        b.transpose()
        expectMatrixClose(a, b)

        var c = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        let d = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        c.transpose()
        #expect(!c.equals(d))
        c.transpose()
        #expect(c.equals(d))
        a.elements[0] = 1
    }

    @Test("getNormalMatrix")
    func getNormalMatrix() {
        var a = Matrix3()
        let b = withValue(Matrix4()) {
            $0.set(
                2,
                3,
                5,
                7,
                11,
                13,
                17,
                19,
                23,
                29,
                31,
                37,
                41,
                43,
                47,
                57,
            )
        }
        let expected = withValue(Matrix3()) {
            $0.set(
                -1.2857142857142856,
                0.7142857142857143,
                0.2857142857142857,
                0.7428571428571429,
                -0.7571428571428571,
                0.15714285714285714,
                -0.19999999999999998,
                0.3,
                -0.09999999999999999,
            )
        }

        a.getNormalMatrix(b)
        expectMatrixClose(a, expected, tolerance: 0.0001)
    }

    @Test("transposeIntoArray")
    func transposeIntoArray() {
        var a = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        var b: [CGFloat] = []
        a.transposeIntoArray(&b)

        #expect(b[0] == 0)
        #expect(b[1] == 1)
        #expect(b[2] == 2)
        #expect(b[3] == 3)
        #expect(b[4] == 4)
        #expect(b[5] == 5)
        #expect(b[6] == 6)
        #expect(b[7] == 7)
        #expect(b[8] == 8)
    }

    @Test("setUvTransform")
    func setUvTransform() {
        var a = withValue(Matrix3()) {
            $0.set(
                0.1767766952966369,
                0.17677669529663687,
                0.32322330470336313,
                -0.17677669529663687,
                0.1767766952966369,
                0.5,
                0,
                0,
                1,
            )
        }
        let expected = withValue(Matrix3()) {
            $0.set(
                0.1785355940258599,
                0.17500011904519763,
                0.32323214346447127,
                -0.17500011904519763,
                0.1785355940258599,
                0.4982322625096689,
                0,
                0,
                1,
            )
        }

        a.setUvTransform(
            0,
            0,
            0.25,
            0.25,
            0.7753981633974483,
            0.5,
            0.5,
        )

        expectMatrixClose(a, expected, tolerance: 0.0001)
    }

    @Test("makeTranslation")
    func makeTranslation() {
        var a = Matrix3()
        let b = Vector2(1, 2)
        let c = withValue(Matrix3()) { $0.set(1, 0, 1, 0, 1, 2, 0, 0, 1) }

        a.makeTranslation(b.x, b.y)
        expectMatrixClose(a, c)

        var d = Matrix3()
        d.makeTranslation(b)
        expectMatrixClose(d, c)
    }

    @Test("makeRotation/makeScale")
    func makeRotationMakeScale() {
        let a = withValue(Matrix3()) { $0.makeRotation(.pi / 2) }
        let expected = withValue(Matrix3()) { $0.set(0, -1, 0, 1, 0, 0, 0, 0, 1) }
        expectMatrixClose(a, expected, tolerance: 0.0001)

        let b = withValue(Matrix3()) { $0.makeScale(2, 3) }
        let expectedScale = withValue(Matrix3()) { $0.set(2, 0, 0, 0, 3, 0, 0, 0, 1) }
        expectMatrixClose(b, expectedScale)
    }

    @Test("extractBasis")
    func extractBasis() {
        var m = withValue(Matrix3()) { $0.set(1, 0, 0, 0, 2, 0, 0, 0, 3) }
        var ax = Vector3()
        var ay = Vector3()
        var az = Vector3()
        m.extractBasis(&ax, &ay, &az)
        #expect(ax == Vector3(1, 0, 0))
        #expect(ay == Vector3(0, 2, 0))
        #expect(az == Vector3(0, 0, 3))
    }

    @Test("equals")
    func equals() {
        let a = withValue(Matrix3()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8) }
        let b = withValue(Matrix3()) { $0.set(0, -1, 2, 3, 4, 5, 6, 7, 8) }

        #expect(!a.equals(b))
        #expect(!b.equals(a))

        var c = a
        c.copy(b)
        #expect(c.equals(b))
        #expect(b.equals(c))
    }

    @Test("fromArray")
    func fromArray() {
        var b = Matrix3()
        b.fromArray([0, 1, 2, 3, 4, 5, 6, 7, 8])
        #expect(b.elements == [0, 1, 2, 3, 4, 5, 6, 7, 8])

        b = Matrix3()
        b.fromArray([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18], 10)
        #expect(b.elements == [10, 11, 12, 13, 14, 15, 16, 17, 18])
    }

    @Test("toArray")
    func toArray() {
        let a = withValue(Matrix3()) { $0.set(1, 2, 3, 4, 5, 6, 7, 8, 9) }
        let noOffset: [CGFloat] = [1, 4, 7, 2, 5, 8, 3, 6, 9]
        let withOffset: [CGFloat] = [0, 1, 4, 7, 2, 5, 8, 3, 6, 9]

        var array = a.toArray()
        #expect(array == noOffset)

        array = []
        a.toArray(&array)
        #expect(array == noOffset)

        array = []
        a.toArray(&array, 1)
        #expect(array == withOffset)
    }
}
