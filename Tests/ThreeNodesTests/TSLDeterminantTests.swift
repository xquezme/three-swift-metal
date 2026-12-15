import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL determinant calculations.
@MainActor
@Suite("TSLDeterminant")
struct TSLDeterminantTests {
    @Test("determinant of identity matrices is 1")
    func identityMatrices() throws {
        expectClose(try TSLTestGPU.float(determinant(mat3(Matrix3()))), 1, 1e-5)
        expectClose(try TSLTestGPU.float(determinant(mat4(Matrix4()))), 1, 1e-5)
    }

    @Test("mat3 determinant of a diagonal scale matrix")
    func diagonalScale() throws {
        var scale = Matrix3()
        scale.set(2, 0, 0, 0, 3, 0, 0, 0, 4)
        expectClose(try TSLTestGPU.float(determinant(mat3(scale))), 24, 1e-4)
    }
}
