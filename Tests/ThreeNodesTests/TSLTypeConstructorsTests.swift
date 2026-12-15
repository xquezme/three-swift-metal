import CoreGraphics
import Testing
import ThreeMath
import ThreeNodes

/// Tests TSL type constructors.
@MainActor
@Suite("TSLTypeConstructors")
struct TSLTypeConstructorsTests {
    private func component(_ node: Node, _ name: String) throws -> CGFloat {
        try TSLTestGPU.float(float(node.split(name)))
    }

    @Test("mat2(a,b,c,d) four-scalar constructor is row-major")
    func mat2RowMajor() throws {
        var matrix = Matrix2()
        matrix.set(1, 2, 3, 4)
        #expect(matrix.elements == [1, 3, 2, 4])
        let node = mat2(matrix)
        let builder = NodeBuilder()
        #expect(node.getNodeType(builder) == "mat2")
        #expect(builder.build(node).contains("float2(1.0f, 3.0f)"))
        expectClose(
            try TSLTestGPU.vector2(node.mul(vec2(1, 0))),
            SIMD2<Double>(1, 3),
            1e-6,
        )
    }

    @Test("transpose(mat2(a,b,c,d)) confirms the row-major reading")
    func mat2Transpose() throws {
        var matrix = Matrix2()
        matrix.set(1, 2, 3, 4)
        let transposed = transpose(mat2(matrix))
        let builder = NodeBuilder()
        #expect(transposed.getNodeType(builder) == "mat2")
        #expect(builder.build(transposed).hasPrefix("transpose("))
        expectClose(
            try TSLTestGPU.vector2(transposed.mul(vec2(1, 0))),
            SIMD2<Double>(1, 2),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector2(transposed.mul(vec2(0, 1))),
            SIMD2<Double>(3, 4),
            1e-6,
        )
    }

    @Test("bool() converts numeric nodes to booleans")
    func boolConversion() throws {
        expectClose(try TSLTestGPU.float(float(bool(float(1)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(bool(float(0)))), 0, 1e-6)
        expectClose(
            try TSLTestGPU.float(select(bool(float(1)), float(10), float(20))),
            10,
            1e-6,
        )
        expectClose(
            try TSLTestGPU.float(select(bool(float(0)), float(10), float(20))),
            20,
            1e-6,
        )
    }

    @Test("ivec constructors broadcast a single scalar to every component")
    func ivecBroadcast() throws {
        expectClose(try component(ivec2(int(5)), "x"), 5, 1e-6)
        expectClose(try component(ivec2(int(5)), "y"), 5, 1e-6)
        expectClose(try component(ivec3(int(-2)), "z"), -2, 1e-6)
        expectClose(try component(ivec4(int(7)), "w"), 7, 1e-6)
    }

    @Test("ivec3(a,b,c) constructs component-wise from explicit scalars")
    func ivec3Components() throws {
        let value = ivec3(1, 2, 3)
        expectClose(try TSLTestGPU.float(value.x), 1, 1e-6)
        expectClose(try TSLTestGPU.float(value.y), 2, 1e-6)
        expectClose(try TSLTestGPU.float(value.z), 3, 1e-6)
    }

    @Test("uvec constructors broadcast a single scalar to every component")
    func uvecBroadcast() throws {
        expectClose(try component(uvec2(uint(3)), "x"), 3, 1e-6)
        expectClose(try component(uvec3(uint(4)), "y"), 4, 1e-6)
        expectClose(try component(uvec4(uint(9)), "w"), 9, 1e-6)
    }

    @Test("bvec constructors pack independently computed booleans component-wise")
    func bvecConstructors() throws {
        let comparison = vec3(5, 1, 5).greaterThan(vec3(2, 2, 2))
        let packed = bvec3(comparison.x, comparison.y, comparison.z)
        expectClose(try component(packed, "x"), 1, 1e-6)
        expectClose(try component(packed, "y"), 0, 1e-6)
        expectClose(try component(packed, "z"), 1, 1e-6)

        let pair = bvec2(bool(true), bool(false))
        expectClose(try component(pair, "x"), 1, 1e-6)
        expectClose(try component(pair, "y"), 0, 1e-6)
    }

    @Test("color(r,g,b) behaves as a plain three-component RGB node")
    func colorComponents() throws {
        let value = color(0.2, 0.4, 0.6)
        expectClose(try TSLTestGPU.float(value.r), 0.2, 1e-6)
        expectClose(try TSLTestGPU.float(value.g), 0.4, 1e-6)
        expectClose(try TSLTestGPU.float(value.b), 0.6, 1e-6)
        let builder = NodeBuilder()
        #expect(builder.build(value) == builder.build(vec3(0.2, 0.4, 0.6)))
        expectClose(
            try TSLTestGPU.vector3(value.add(color(0.1, 0.1, 0.1))),
            SIMD3<Double>(0.3, 0.5, 0.7),
            1e-6,
        )
    }
}
