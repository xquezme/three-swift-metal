import CoreGraphics
import Testing
import ThreeNodes

/// Tests TSL conditional selection behavior on the Swift TSL backends.
@MainActor
@Suite("TSLConditionalSelect")
struct TSLConditionalSelectTests {
    private func component(_ node: Node, _ name: String) throws -> CGFloat {
        try TSLTestGPU.float(float(node.split(name)))
    }

    @Test("select() with a scalar condition selects a vector value wholesale")
    func scalarConditionVectorValue() throws {
        expectClose(
            try TSLTestGPU.vector3(
                select(int(5).greaterThan(int(3)), vec3(1, 2, 3), vec3(10, 20, 30))
            ),
            SIMD3<Double>(1, 2, 3),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(
                select(int(5).lessThan(int(3)), vec3(1, 2, 3), vec3(10, 20, 30))
            ),
            SIMD3<Double>(10, 20, 30),
            1e-6,
        )
    }

    @Test("the chained .select() method form selects a scalar value")
    func chainedSelect() throws {
        let condition = int(5).greaterThan(int(3))
        let result = condition.select(float(10), float(20))
        expectClose(try TSLTestGPU.float(result), 10, 1e-6)
        let falseCondition = int(5).lessThan(int(3))
        expectClose(try TSLTestGPU.float(falseCondition.select(float(10), float(20))), 20, 1e-6)
    }

    @Test("select() with a scalar condition does not require an explicit else value")
    func scalarConditionWithoutElse() throws {
        expectClose(
            try TSLTestGPU.float(select(int(5).greaterThan(int(3)), float(7))),
            7,
            1e-6,
        )
        expectClose(
            try TSLTestGPU.float(select(int(5).lessThan(int(3)), float(7))),
            0,
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(select(int(5).lessThan(int(3)), vec3(1, 2, 3))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
    }

    @Test("select() with a vector condition selects per-component")
    func vectorConditionVectorValue() throws {
        let cond = vec4(1, 0, 1, 0).greaterThan(float(0.5))
        let result = select(cond, vec4(1, 2, 3, 4), vec4(10, 20, 30, 40))
        expectClose(try TSLTestGPU.vector4(result), SIMD4<Double>(1, 20, 3, 40), 1e-6)

        expectClose(
            try TSLTestGPU.vector2(select(vec2(1, 0).greaterThan(float(0.5)), vec2(1, 2), vec2(10, 20))),
            SIMD2<Double>(1, 20),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(select(vec3(1, 0, 1).greaterThan(float(0.5)), vec3(1, 2, 3), vec3(10, 20, 30))),
            SIMD3<Double>(1, 20, 3),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector4(
                select(vec4(0, 1, 0, 1).greaterThan(float(0.5)), vec4(1, 2, 3, 4), vec4(10, 20, 30, 40))
            ),
            SIMD4<Double>(10, 2, 30, 4),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(select(vec3(1, 0, 1).greaterThan(float(0.5)), vec3(1, 2, 3), float(0))),
            SIMD3<Double>(1, 0, 3),
            1e-6,
        )
    }

    @Test("the chained .select() method form selects per-component for a vector condition")
    func chainedVectorSelect() throws {
        let cond = vec3(-1, 2, -3).toVar().greaterThan(float(0))
        let result = cond.select(vec3(10, 20, 30), vec3(1, 2, 3))
        expectClose(try TSLTestGPU.vector3(result), SIMD3<Double>(1, 20, 3), 1e-6)
    }

    @Test("a reused vector select is formatted for each requested output type")
    func reusedVectorSelectFormatting() throws {
        let result = select(
            vec3(1, 0, 1).greaterThan(float(0.5)),
            vec3(1, 2, 3),
            vec3(10, 20, 30),
        )
        expectClose(try TSLTestGPU.vector3(result), SIMD3<Double>(1, 20, 3), 1e-6)
        expectClose(try TSLTestGPU.vector4(vec4(result)), SIMD4<Double>(1, 20, 3, 1), 1e-6)
    }

    @Test("per-component select() works for integer and unsigned vector types")
    func vectorSelectIntegerTypes() throws {
        let i2 = select(vec2(1, 0).greaterThan(float(0.5)), ivec2(1, 2), ivec2(-10, -20))
        expectClose(try component(i2, "x"), 1, 1e-6)
        expectClose(try component(i2, "y"), -20, 1e-6)

        let i3 = select(vec3(0, 1, 0).greaterThan(float(0.5)), ivec3(1, 2, 3), ivec3(-10, -20, -30))
        expectClose(try component(i3, "x"), -10, 1e-6)
        expectClose(try component(i3, "y"), 2, 1e-6)
        expectClose(try component(i3, "z"), -30, 1e-6)

        let i4 = select(vec4(1, 0, 1, 0).greaterThan(float(0.5)), ivec4(1, 2, 3, 4), ivec4(-10, -20, -30, -40))
        expectClose(try component(i4, "x"), 1, 1e-6)
        expectClose(try component(i4, "y"), -20, 1e-6)
        expectClose(try component(i4, "z"), 3, 1e-6)
        expectClose(try component(i4, "w"), -40, 1e-6)

        let u2 = select(vec2(0, 1).greaterThan(float(0.5)), uvec2(1, 2), uvec2(10, 20))
        expectClose(try component(u2, "x"), 10, 1e-6)
        expectClose(try component(u2, "y"), 2, 1e-6)

        let u3 = select(vec3(1, 0, 1).greaterThan(float(0.5)), uvec3(1, 2, 3), uvec3(10, 20, 30))
        expectClose(try component(u3, "x"), 1, 1e-6)
        expectClose(try component(u3, "y"), 20, 1e-6)
        expectClose(try component(u3, "z"), 3, 1e-6)

        let u4 = select(
            vec4(0, 1, 0, 1).greaterThan(float(0.5)),
            uvec4(6, 2, 3, 4),
            uvec4(4_294_967_290, 20, 30, 40),
        )
        expectClose(try component(u4, "y"), 2, 1e-6)
        expectClose(try component(u4, "z"), 30, 1e-6)
        expectClose(try component(u4, "w"), 4, 1e-6)
        let wideLane = u4.x.equal(uint(4_294_967_290))
        expectClose(try TSLTestGPU.float(float(wideLane)), 1, 1e-6)
    }

    @Test("per-component select() works for boolean vector types")
    func vectorSelectBooleanTypes() throws {
        let result4 = select(
            vec4(1, 0, 1, 0).greaterThan(float(0.5)),
            bvec4(true, true, true, true),
            bvec4(false, false, true, false),
        )
        expectClose(try component(result4, "x"), 1, 1e-6)
        expectClose(try component(result4, "y"), 0, 1e-6)
        expectClose(try component(result4, "z"), 1, 1e-6)
        expectClose(try component(result4, "w"), 0, 1e-6)

        let result2 = select(vec2(0, 1).greaterThan(float(0.5)), bvec2(false, true), bvec2(true, false))
        expectClose(try component(result2, "x"), 1, 1e-6)
        expectClose(try component(result2, "y"), 1, 1e-6)

        let result3 = select(
            vec3(1, 0, 1).greaterThan(float(0.5)),
            bvec3(true, false, true),
            bvec3(false, true, false),
        )
        expectClose(try component(result3, "x"), 1, 1e-6)
        expectClose(try component(result3, "y"), 1, 1e-6)
        expectClose(try component(result3, "z"), 1, 1e-6)
    }

    @Test("select() with a vector condition does not require an explicit else value")
    func vectorConditionWithoutElse() throws {
        expectClose(
            try TSLTestGPU.vector3(select(vec3(1, 0, 1).greaterThan(float(0.5)), vec3(1, 2, 3))),
            SIMD3<Double>(1, 0, 3),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector2(select(vec2(0, 1).greaterThan(float(0.5)), vec2(5, 6))),
            SIMD2<Double>(0, 6),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(select(vec3(1, 1, 1).greaterThan(float(0.5)), vec3(1, 2, 3))),
            SIMD3<Double>(1, 2, 3),
            1e-6,
        )
    }
}
