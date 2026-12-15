import CoreGraphics
import Testing

@testable import ThreeMath

private func eulerEquals(_ a: Euler, _ b: Euler, tolerance: CGFloat = 0.0001) -> Bool {
    let diff = abs(a.x - b.x) + abs(a.y - b.y) + abs(a.z - b.z)
    return diff < tolerance
}

@Suite("Matrix4")
struct Matrix4Tests {
    @Test("Instancing")
    func instancing() {
        let a = Matrix4()
        #expect(a.determinant() == 1)

        let b = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        #expect(b.elements[0] == 0)
        #expect(b.elements[1] == 4)
        #expect(b.elements[2] == 8)
        #expect(b.elements[3] == 12)
        #expect(b.elements[4] == 1)
        #expect(b.elements[5] == 5)
        #expect(b.elements[6] == 9)
        #expect(b.elements[7] == 13)
        #expect(b.elements[8] == 2)
        #expect(b.elements[9] == 6)
        #expect(b.elements[10] == 10)
        #expect(b.elements[11] == 14)
        #expect(b.elements[12] == 3)
        #expect(b.elements[13] == 7)
        #expect(b.elements[14] == 11)
        #expect(b.elements[15] == 15)

        #expect(!a.equals(b))

        let c = Matrix4(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)
        #expect(c.elements == b.elements)
        #expect(!a.equals(c))
    }

    @Test("layout")
    func layout() {
        #expect(MemoryLayout<Matrix4>.size == 128)
        #expect(MemoryLayout<Matrix4>.alignment == 16)
    }

    @Test("isMatrix4")
    func isMatrix4() {
        let a = Matrix4()
        #expect(a.isMatrix4)
        let b = Vector3()
        #expect(!(b is Matrix4))
    }

    @Test("set")
    func set() {
        var b = Matrix4()
        #expect(b.determinant() == 1)

        b.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)
        #expect(b.elements == [0, 4, 8, 12, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15])
    }

    @Test("identity")
    func identity() {
        var b = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        let a = Matrix4()
        #expect(!a.equals(b))

        b.identity()
        #expect(a.equals(b))
    }

    @Test("clone")
    func clone() {
        var a = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        let b = a.clone()
        #expect(a.equals(b))

        a.elements[0] = 2
        #expect(!a.equals(b))
    }

    @Test("copy")
    func copy() {
        var a = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        let b = withValue(Matrix4()) { $0.copy(a) }
        #expect(a.equals(b))

        a.elements[0] = 2
        #expect(!a.equals(b))
    }

    @Test("setFromMatrix3")
    func setFromMatrix3() {
        let a = withValue(Matrix3()) {
            $0.set(
                0,
                1,
                2,
                3,
                4,
                5,
                6,
                7,
                8,
            )
        }
        var b = Matrix4()
        let c = withValue(Matrix4()) {
            $0.set(
                0,
                1,
                2,
                0,
                3,
                4,
                5,
                0,
                6,
                7,
                8,
                0,
                0,
                0,
                0,
                1,
            )
        }
        b.setFromMatrix3(a)
        #expect(b.equals(c))
    }

    @Test("copyPosition")
    func copyPosition() {
        let a = withValue(Matrix4()) { $0.set(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16) }
        var b = withValue(Matrix4()) { $0.set(1, 2, 3, 0, 5, 6, 7, 0, 9, 10, 11, 0, 13, 14, 15, 16) }

        #expect(!a.equals(b))
        b.copyPosition(a)
        #expect(a.equals(b))
    }

    @Test("makeBasis/extractBasis")
    func makeBasisExtractBasis() {
        let identityBasis = [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]
        let a = withValue(Matrix4()) { $0.makeBasis(identityBasis[0], identityBasis[1], identityBasis[2]) }
        let identity = Matrix4()
        #expect(a.equals(identity))

        let testBases = [[Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1)]]
        for testBasis in testBases {
            var b = withValue(Matrix4()) { $0.makeBasis(testBasis[0], testBasis[1], testBasis[2]) }
            var outX = Vector3()
            var outY = Vector3()
            var outZ = Vector3()
            b.extractBasis(&outX, &outY, &outZ)
            var outBasis = [outX, outY, outZ]

            for j in 0..<outBasis.count {
                #expect(outBasis[j].equals(testBasis[j]))
            }

            for j in 0..<identityBasis.count {
                outBasis[j].copy(identityBasis[j])
                outBasis[j].applyMatrix4(b)
            }

            for j in 0..<outBasis.count {
                #expect(outBasis[j].equals(testBasis[j]))
            }
        }
    }

    @Test("makeRotationFromEuler/extractRotation")
    func makeRotationFromEulerExtractRotation() {
        let testValues = [
            Euler(0, 0, 0, .xyz),
            Euler(1, 0, 0, .xyz),
            Euler(0, 1, 0, .zyx),
            Euler(0, 0, 0.5, .yzx),
            Euler(0, 0, -0.5, .yzx),
        ]

        for v in testValues {
            let m = withValue(Matrix4()) { $0.makeRotationFromEuler(v) }

            var euler = Euler()
            euler.setFromRotationMatrix(m, v.order)
            let m2 = withValue(Matrix4()) { $0.makeRotationFromEuler(euler) }

            expectMatrixClose(m, m2, tolerance: eps)
            #expect(eulerEquals(v, euler, tolerance: eps))

            let m3 = withValue(Matrix4()) { $0.extractRotation(m2) }
            var euler3 = Euler()
            euler3.setFromRotationMatrix(m3, v.order)

            expectMatrixClose(m, m3, tolerance: eps)
            #expect(eulerEquals(v, euler3, tolerance: eps))
        }
    }

    @Test("lookAt")
    func lookAt() {
        var a = Matrix4()
        var expected = Matrix4()
        var eye = Vector3(0, 0, 0)
        var target = Vector3(0, 1, -1)
        let up = Vector3(0, 1, 0)

        a.lookAt(eye, target, up)
        let rotation = withValue(Euler()) { $0.setFromRotationMatrix(a) }
        expectClose(rotation.x * (180 / .pi), 45, tolerance: 0.0001)

        eye.copy(target)
        a.lookAt(eye, target, up)
        expected.identity()
        expectMatrixClose(a, expected, tolerance: 0.0001)

        eye.set(0, 1, 0)
        target.set(0, 0, 0)
        a.lookAt(eye, target, up)
        expected.set(
            1,
            0,
            0,
            0,
            0,
            0.0001,
            1,
            0,
            0,
            -1,
            0.0001,
            0,
            0,
            0,
            0,
            1,
        )
        expectMatrixClose(a, expected, tolerance: 0.0001)
    }

    @Test("multiply")
    func multiply() {
        var lhs = withValue(Matrix4()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53) }
        let rhs = withValue(Matrix4()) {
            $0.set(59, 61, 67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131)
        }

        lhs.multiply(rhs)

        let expected: [CGFloat] = [
            1585, 5318, 10514, 15894, 1655, 5562, 11006, 16634, 1787, 5980, 11840, 17888, 1861, 6246, 12378, 18710,
        ]
        #expect(lhs.elements == expected)
    }

    @Test("premultiply")
    func premultiply() {
        let lhs = withValue(Matrix4()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53) }
        var rhs = withValue(Matrix4()) {
            $0.set(59, 61, 67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131)
        }

        rhs.premultiply(lhs)

        let expected: [CGFloat] = [
            1585, 5318, 10514, 15894, 1655, 5562, 11006, 16634, 1787, 5980, 11840, 17888, 1861, 6246, 12378, 18710,
        ]
        #expect(rhs.elements == expected)
    }

    @Test("multiplyMatrices")
    func multiplyMatrices() {
        let lhs = withValue(Matrix4()) { $0.set(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53) }
        let rhs = withValue(Matrix4()) {
            $0.set(59, 61, 67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131)
        }
        var ans = Matrix4()

        ans.multiplyMatrices(lhs, rhs)

        let expected: [CGFloat] = [
            1585, 5318, 10514, 15894, 1655, 5562, 11006, 16634, 1787, 5980, 11840, 17888, 1861, 6246, 12378, 18710,
        ]
        #expect(ans.elements == expected)
    }

    @Test("multiplyScalar")
    func multiplyScalar() {
        var b = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        b.multiplyScalar(2)
        #expect(b.elements == [0, 8, 16, 24, 2, 10, 18, 26, 4, 12, 20, 28, 6, 14, 22, 30])
    }

    @Test("determinant")
    func determinant() {
        var a = Matrix4()
        #expect(a.determinant() == 1)

        a.elements[0] = 2
        #expect(a.determinant() == 2)

        a.elements[0] = 0
        #expect(a.determinant() == 0)

        a.set(2, 3, 4, 5, -1, -21, -3, -4, 6, 7, 8, 10, -8, -9, -10, -12)
        #expect(a.determinant() == 76)
    }

    @Test("determinantAffine")
    func determinantAffine() {
        var a = Matrix4()
        let position = Vector3(5, -2, 3)
        let quaternion = withValue(Quaternion()) { $0.setFromEuler(Euler(0.1, -0.7, 1.3)) }

        a.compose(position, quaternion, Vector3(2, 3, 0.5))
        #expect(abs(a.determinantAffine() - a.determinant()) <= eps)

        a.compose(position, quaternion, Vector3(2, 3, -0.5))
        #expect(a.determinantAffine() < 0)
        #expect(abs(a.determinantAffine() - a.determinant()) <= eps)

        let shear = withValue(Matrix4()) { $0.makeShear(0.5, 0, 0.2, 0, 0.7, 0) }
        a.multiply(shear)
        #expect(abs(a.determinantAffine() - a.determinant()) <= eps)
    }

    @Test("determinantAffine (projective matrix)")
    func determinantAffineProjective() {
        let a = withValue(Matrix4()) { $0.makePerspective(-1, 1, 1, -1, 1, 100) }
        #expect(abs(a.determinantAffine() - a.determinant()) > eps)
    }

    @Test("transpose")
    func transpose() {
        let a = Matrix4()
        var b = a.clone()
        b.transpose()
        #expect(a.equals(b))

        var c = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        let d = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        c.transpose()
        #expect(!c.equals(d))
        c.transpose()
        #expect(c.equals(d))
    }

    @Test("setPosition")
    func setPosition() {
        var a = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        let b = Vector3(-1, -2, -3)
        let c = withValue(Matrix4()) { $0.set(0, 1, 2, -1, 4, 5, 6, -2, 8, 9, 10, -3, 12, 13, 14, 15) }

        a.setPosition(b)
        #expect(a.equals(c))

        var d = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        let e = withValue(Matrix4()) { $0.set(0, 1, 2, -1, 4, 5, 6, -2, 8, 9, 10, -3, 12, 13, 14, 15) }

        d.setPosition(-1, -2, -3)
        #expect(d.equals(e))
    }

    @Test("invert")
    func invert() {
        let zero = withValue(Matrix4()) { $0.set(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) }
        let identity = Matrix4()
        var a = Matrix4()
        let b = withValue(Matrix4()) { $0.set(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0) }

        a.copy(b)
        a.invert()
        #expect(a.equals(zero))

        let testMatrices: [Matrix4] = [
            withValue(Matrix4()) { $0.makeRotationX(0.3) },
            withValue(Matrix4()) { $0.makeRotationX(-0.3) },
            withValue(Matrix4()) { $0.makeRotationY(0.3) },
            withValue(Matrix4()) { $0.makeRotationY(-0.3) },
            withValue(Matrix4()) { $0.makeRotationZ(0.3) },
            withValue(Matrix4()) { $0.makeRotationZ(-0.3) },
            withValue(Matrix4()) { $0.makeScale(1, 2, 3) },
            withValue(Matrix4()) { $0.makeScale(1 / 8, 1 / 2, 1 / 3) },
            withValue(Matrix4()) { $0.makePerspective(-1, 1, 1, -1, 1, 1000) },
            withValue(Matrix4()) { $0.makePerspective(-16, 16, 9, -9, 0.1, 10000) },
            withValue(Matrix4()) { $0.makeTranslation(1, 2, 3) },
        ]

        for m in testMatrices {
            var mInverse = m.clone()
            mInverse.invert()
            var mSelfInverse = m.clone()
            mSelfInverse.copy(mSelfInverse)
            mSelfInverse.invert()

            #expect(mSelfInverse.equals(mInverse))
            #expect(abs(m.determinant() * mInverse.determinant() - 1) < 0.0001)

            let mProduct = withValue(Matrix4()) { $0.multiplyMatrices(m, mInverse) }
            #expect(abs(mProduct.determinant() - 1) < 0.0001)
            expectMatrixClose(mProduct, identity, tolerance: 0.0001)
        }
    }

    @Test("scale")
    func scale() {
        var a = withValue(Matrix4()) { $0.set(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16) }
        let b = Vector3(2, 3, 4)
        let c = withValue(Matrix4()) { $0.set(2, 6, 12, 4, 10, 18, 28, 8, 18, 30, 44, 12, 26, 42, 60, 16) }

        a.scale(b)
        #expect(a.equals(c))
    }

    @Test("getMaxScaleOnAxis")
    func getMaxScaleOnAxis() {
        let a = withValue(Matrix4()) { $0.set(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16) }
        let expected = CGFloat(3 * 3 + 7 * 7 + 11 * 11).squareRoot()

        expectClose(a.getMaxScaleOnAxis(), expected, tolerance: eps)
    }

    @Test("makeTranslation")
    func makeTranslation() {
        var a = Matrix4()
        let b = Vector3(2, 3, 4)
        let c = withValue(Matrix4()) { $0.set(1, 0, 0, 2, 0, 1, 0, 3, 0, 0, 1, 4, 0, 0, 0, 1) }

        a.makeTranslation(b.x, b.y, b.z)
        #expect(a.equals(c))

        var d = Matrix4()
        d.makeTranslation(b)
        #expect(d.equals(c))
    }

    @Test("makeRotationX")
    func makeRotationX() {
        var a = Matrix4()
        let b = CGFloat(3).squareRoot() / 2
        let c = withValue(Matrix4()) { $0.set(1, 0, 0, 0, 0, b, -0.5, 0, 0, 0.5, b, 0, 0, 0, 0, 1) }

        a.makeRotationX(.pi / 6)
        expectMatrixClose(a, c, tolerance: 0.0001)
    }

    @Test("makeRotationY")
    func makeRotationY() {
        var a = Matrix4()
        let b = CGFloat(3).squareRoot() / 2
        let c = withValue(Matrix4()) { $0.set(b, 0, 0.5, 0, 0, 1, 0, 0, -0.5, 0, b, 0, 0, 0, 0, 1) }

        a.makeRotationY(.pi / 6)
        expectMatrixClose(a, c, tolerance: 0.0001)
    }

    @Test("makeRotationZ")
    func makeRotationZ() {
        var a = Matrix4()
        let b = CGFloat(3).squareRoot() / 2
        let c = withValue(Matrix4()) { $0.set(b, -0.5, 0, 0, 0.5, b, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }

        a.makeRotationZ(.pi / 6)
        expectMatrixClose(a, c, tolerance: 0.0001)
    }

    @Test("makeRotationAxis")
    func makeRotationAxis() {
        var axis = Vector3(1.5, 0.0, 1.0)
        axis.normalize()
        let radians = MathUtils.degToRad(45)
        var a = Matrix4()
        a.makeRotationAxis(axis, radians)

        let expected = withValue(Matrix4()) {
            $0.set(
                0.9098790095958609,
                -0.39223227027636803,
                0.13518148560620882,
                0,
                0.39223227027636803,
                0.7071067811865476,
                -0.588348405414552,
                0,
                0.13518148560620882,
                0.588348405414552,
                0.7972277715906868,
                0,
                0,
                0,
                0,
                1,
            )
        }

        expectMatrixClose(a, expected, tolerance: 0.0001)
    }

    @Test("makeScale")
    func makeScale() {
        var a = Matrix4()
        let c = withValue(Matrix4()) { $0.set(2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 4, 0, 0, 0, 0, 1) }

        a.makeScale(2, 3, 4)
        #expect(a.equals(c))
    }

    @Test("makeShear")
    func makeShear() {
        var a = Matrix4()
        let c = withValue(Matrix4()) { $0.set(1, 3, 5, 0, 1, 1, 6, 0, 2, 4, 1, 0, 0, 0, 0, 1) }

        a.makeShear(1, 2, 3, 4, 5, 6)
        #expect(a.equals(c))
    }

    @Test("compose/decompose")
    func composeDecompose() {
        let tValues = [
            Vector3(),
            Vector3(3, 0, 0),
            Vector3(0, 4, 0),
            Vector3(0, 0, 5),
            Vector3(-6, 0, 0),
            Vector3(0, -7, 0),
            Vector3(0, 0, -8),
            Vector3(-2, 5, -9),
            Vector3(-2, -5, -9),
        ]

        let sValues = [
            Vector3(1, 1, 1),
            Vector3(2, 2, 2),
            Vector3(1, -1, 1),
            Vector3(-1, 1, 1),
            Vector3(1, 1, -1),
            Vector3(2, -2, 1),
            Vector3(-1, 2, -2),
            Vector3(-1, -1, -1),
            Vector3(-2, -2, -2),
        ]

        let rValues = [
            Quaternion(),
            withValue(Quaternion()) { $0.setFromEuler(Euler(1, 1, 0)) },
            withValue(Quaternion()) { $0.setFromEuler(Euler(1, -1, 1)) },
            Quaternion(0, 0.9238795292366128, 0, 0.38268342717215614),
        ]

        for t in tValues {
            for s in sValues {
                for r in rValues {
                    var m = withValue(Matrix4()) { $0.compose(t, r, s) }
                    var t2 = Vector3()
                    var r2 = Quaternion()
                    var s2 = Vector3()

                    m.decompose(&t2, &r2, &s2)

                    let m2 = withValue(Matrix4()) { $0.compose(t2, r2, s2) }
                    expectMatrixClose(m, m2, tolerance: 0.0001)
                }
            }
        }
    }

    @Test("makePerspective")
    func makePerspective() {
        var a = Matrix4()
        a.makePerspective(-1, 1, -1, 1, 1, 100)
        let expected = withValue(Matrix4()) {
            $0.set(
                1,
                0,
                0,
                0,
                0,
                -1,
                0,
                0,
                0,
                0,
                -101.0 / 99.0,
                -200.0 / 99.0,
                0,
                0,
                -1,
                0,
            )
        }
        expectMatrixClose(a, expected, tolerance: 0.0001)
    }

    @Test("makeOrthographic")
    func makeOrthographic() {
        var a = Matrix4()
        a.makeOrthographic(-1, 1, -1, 1, 1, 100)
        let expected = withValue(Matrix4()) {
            $0.set(
                1,
                0,
                0,
                0,
                0,
                -1,
                0,
                0,
                0,
                0,
                -2.0 / 99.0,
                -101.0 / 99.0,
                0,
                0,
                0,
                1,
            )
        }
        expectMatrixClose(a, expected, tolerance: 0.0001)
    }

    @Test("equals")
    func equals() {
        let a = withValue(Matrix4()) { $0.set(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }
        let b = withValue(Matrix4()) { $0.set(0, -1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15) }

        #expect(!a.equals(b))
        #expect(!b.equals(a))

        var c = a
        c.copy(b)
        #expect(c.equals(b))
        #expect(b.equals(c))
    }

    @Test("fromArray")
    func fromArray() {
        var a = Matrix4()
        let b = withValue(Matrix4()) { $0.set(1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15, 4, 8, 12, 16) }

        a.fromArray([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16])
        #expect(a.equals(b))
    }

    @Test("toArray")
    func toArray() {
        let a = withValue(Matrix4()) { $0.set(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16) }
        let noOffset: [CGFloat] = [1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15, 4, 8, 12, 16]
        let withOffset: [CGFloat] = [0, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15, 4, 8, 12, 16]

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
