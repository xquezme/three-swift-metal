import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL vector and matrix operations.
@MainActor
@Suite("TSLVectorMatrix")
struct TSLVectorMatrixTests {
    @Test("dot/cross/length/distance with hand-computed values")
    func vectorFunctions() throws {
        expectClose(try TSLTestGPU.float(dot(vec3(1, 2, 3), vec3(4, 5, 6))), 32, 1e-5)
        expectClose(try TSLTestGPU.float(length(vec3(3, 4, 0))), 5, 1e-5)
        expectClose(try TSLTestGPU.float(vec3(3, 4, 0).length()), 5, 1e-5)
        expectClose(try TSLTestGPU.float(distance(vec3(0, 0, 0), vec3(3, 4, 0))), 5, 1e-5)

        let x = vec3(1, 0, 0)
        let y = vec3(0, 1, 0)
        let c = cross(x, y)
        expectClose(try TSLTestGPU.vector3(c), SIMD3<Double>(0, 0, 1), 1e-5)
        expectClose(try TSLTestGPU.float(dot(c, x)), 0, 1e-5)
        expectClose(try TSLTestGPU.float(dot(c, y)), 0, 1e-5)
    }

    @Test("normalize produces a unit vector pointing the same direction")
    func normalizeVector() throws {
        expectClose(
            try TSLTestGPU.vector3(normalize(vec3(5, 0, 0))),
            SIMD3<Double>(1, 0, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(length(normalize(vec3(3, -4, 12)))),
            1,
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(length(normalize(vec3(1e-6, 0, 0)))),
            1,
            1e-3,
        )
    }

    @Test("reflect and refract off axis-aligned and grazing planes")
    func reflectAndRefract() throws {
        expectClose(
            try TSLTestGPU.vector3(reflect(vec3(1, -1, 0), vec3(0, 1, 0))),
            SIMD3<Double>(1, 1, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(refract(vec3(0, -1, 0), vec3(0, 1, 0), float(0.9))),
            SIMD3<Double>(0, -1, 0),
            1e-4,
        )
        let grazing = normalize(vec3(0.99, -0.1411, 0))
        expectClose(
            try TSLTestGPU.vector3(refract(grazing, vec3(0, 1, 0), float(1.5))),
            SIMD3<Double>(0, 0, 0),
            1e-5,
        )
    }

    @Test("mat3 nine-scalar constructor takes row-major arguments")
    func mat3RowMajor() throws {
        var matrix = Matrix3()
        matrix.set(1, 2, 3, 4, 5, 6, 7, 8, 9)
        let m = mat3(matrix)
        expectClose(try TSLTestGPU.vector3(m.mul(vec3(1, 0, 0))), SIMD3<Double>(1, 4, 7), 1e-5)
        expectClose(try TSLTestGPU.vector3(m.mul(vec3(0, 1, 0))), SIMD3<Double>(2, 5, 8), 1e-5)
        expectClose(try TSLTestGPU.vector3(m.mul(vec3(0, 0, 1))), SIMD3<Double>(3, 6, 9), 1e-5)
    }

    @Test("mat3 transpose of a known non-symmetric matrix")
    func mat3Transpose() throws {
        var matrix = Matrix3()
        matrix.set(1, 2, 3, 4, 5, 6, 7, 8, 9)
        let t = transpose(mat3(matrix))
        expectClose(try TSLTestGPU.vector3(t.mul(vec3(1, 0, 0))), SIMD3<Double>(1, 2, 3), 1e-5)
        expectClose(try TSLTestGPU.vector3(t.mul(vec3(0, 1, 0))), SIMD3<Double>(4, 5, 6), 1e-5)
        expectClose(try TSLTestGPU.vector3(t.mul(vec3(0, 0, 1))), SIMD3<Double>(7, 8, 9), 1e-5)
    }

    @Test("mat3 inverse of a diagonal scale matrix has reciprocal diagonal entries")
    func mat3Inverse() throws {
        var matrix = Matrix3()
        matrix.set(2, 0, 0, 0, 4, 0, 0, 0, 5)
        let inv = inverse(mat3(matrix))
        expectClose(try TSLTestGPU.vector3(inv.mul(vec3(1, 0, 0))), SIMD3<Double>(0.5, 0, 0), 1e-5)
        expectClose(try TSLTestGPU.vector3(inv.mul(vec3(0, 1, 0))), SIMD3<Double>(0, 0.25, 0), 1e-5)
        expectClose(try TSLTestGPU.vector3(inv.mul(vec3(0, 0, 1))), SIMD3<Double>(0, 0, 0.2), 1e-5)
    }

    @Test("mat4 M * inverse(M) recovers the identity")
    func mat4Inverse() throws {
        var matrix = Matrix4()
        matrix.set(
            1,
            0,
            0,
            0,
            0.5,
            1,
            0,
            0,
            0,
            0.25,
            1,
            0,
            3,
            -2,
            1,
            1,
        )
        let product = mul(mat4(matrix), inverse(mat4(matrix)))
        expectClose(
            try TSLTestGPU.vector4(product.mul(vec4(1, 0, 0, 0))),
            SIMD4<Double>(1, 0, 0, 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector4(product.mul(vec4(0, 1, 0, 0))),
            SIMD4<Double>(0, 1, 0, 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector4(product.mul(vec4(0, 0, 1, 0))),
            SIMD4<Double>(0, 0, 1, 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector4(product.mul(vec4(0, 0, 0, 1))),
            SIMD4<Double>(0, 0, 0, 1),
            1e-4,
        )
    }

    @Test("mat3 times vec3 transforms using known column data")
    func mat3TimesVector() throws {
        var matrix = Matrix3()
        matrix.set(1, 0, 0, 0, 2, 0, 0, 0, 3)
        expectClose(
            try TSLTestGPU.vector3(mat3(matrix).mul(vec3(1, 1, 1))),
            SIMD3<Double>(1, 2, 3),
            1e-5,
        )
    }

    @Test("mat3(vec3, vec3, vec3) is column-major")
    func mat3ColumnConstructor() throws {
        let m = mat3(vec3(1, 2, 3), vec3(4, 5, 6), vec3(7, 8, 9))
        expectClose(
            try TSLTestGPU.vector3(m.mul(vec3(1, 0, 0))),
            SIMD3<Double>(1, 2, 3),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(mul(m, vec3(1, 0, 0))),
            SIMD3<Double>(1, 2, 3),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(mul(m, vec3(0, 1, 0))),
            SIMD3<Double>(4, 5, 6),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(transpose(m).mul(vec3(1, 0, 0))),
            SIMD3<Double>(1, 4, 7),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(transpose(m).mul(vec3(0, 1, 0))),
            SIMD3<Double>(2, 5, 8),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(transpose(m).mul(vec3(0, 0, 1))),
            SIMD3<Double>(3, 6, 9),
            1e-5,
        )
    }
}
