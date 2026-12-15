import Testing
import ThreeNodes

/// Tests TSL logic and bitwise operators.
@MainActor
@Suite("TSLLogicBitwise")
struct TSLLogicBitwiseTests {
    @Test("mixed-type equality is independent of operand order")
    func mixedTypeEquality() throws {
        expectClose(
            try TSLTestGPU.vector3(vec3(vec3(1.5, 1.5, 1.5).equal(ivec3(1, 1, 1)))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(vec3(ivec3(1, 1, 1).equal(vec3(1.5, 1.5, 1.5)))),
            SIMD3<Double>(0, 0, 0),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(vec3(vec3(1, 1, 1).equal(ivec3(1, 1, 1)))),
            SIMD3<Double>(1, 1, 1),
            1e-6,
        )
        expectClose(
            try TSLTestGPU.vector3(vec3(ivec3(1, 1, 1).equal(vec3(1, 1, 1)))),
            SIMD3<Double>(1, 1, 1),
            1e-6,
        )

        expectClose(try TSLTestGPU.float(float(float(1.5).equal(int(1)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(int(1).equal(float(1.5))))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(bool(true).equal(uint(1)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(uint(1).equal(bool(true)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(bool(true).equal(float(1.5)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(1.5).equal(bool(true)))), 0, 1e-6)
    }

    @Test("vector comparisons produce per-component boolean vectors")
    func vectorComparisons() throws {
        let comparison = vec3(1, -1, 1).greaterThan(vec3(0, 0, 0))
        let builder = NodeBuilder()
        #expect(comparison.getNodeType(builder) == "bvec3")
        expectClose(try TSLTestGPU.float(float(comparison.x)), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(comparison.y)), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(comparison.z)), 1, 1e-6)
        let negation = comparison.not()
        #expect(negation.getNodeType(builder) == "bvec3")
        expectClose(try TSLTestGPU.float(float(negation.x)), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(negation.y)), 1, 1e-6)
    }

    @Test("relational operators at and around the boundary")
    func relationalOperators() throws {
        expectClose(try TSLTestGPU.float(float(float(3).equal(float(3)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).equal(float(3.0001)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).notEqual(float(4)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).notEqual(float(3)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(2).lessThan(float(3)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).lessThan(float(3)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).greaterThan(float(2)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).greaterThan(float(3)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).lessThanEqual(float(3)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(4).lessThanEqual(float(3)))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(3).greaterThanEqual(float(3)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(float(2).greaterThanEqual(float(3)))), 0, 1e-6)
    }

    @Test("logical and/or/not/xor truth table")
    func logicalTruthTable() throws {
        let t = float(1).equal(float(1))
        let f = float(1).equal(float(0))
        expectClose(try TSLTestGPU.float(float(t.and(t))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(t.and(f))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(f.and(f))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(t.or(f))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(f.or(f))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(t.not())), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(f.not())), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(t.xor(t))), 0, 1e-6)
        expectClose(try TSLTestGPU.float(float(t.xor(f))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(f.xor(f))), 0, 1e-6)
    }

    @Test("select() picks its branch by condition")
    func selectBranch() throws {
        expectClose(
            try TSLTestGPU.float(select(float(1).equal(float(1)), float(10), float(20))),
            10,
            1e-6,
        )
        expectClose(
            try TSLTestGPU.float(select(float(1).equal(float(0)), float(10), float(20))),
            20,
            1e-6,
        )
    }

    @Test("bitAnd/bitOr/bitXor/bitNot on known bit patterns")
    func bitwiseOperators() throws {
        expectClose(try TSLTestGPU.float(float(int(6).bitAnd(int(3)))), 2, 1e-6)
        expectClose(try TSLTestGPU.float(float(int(6).bitOr(int(3)))), 7, 1e-6)
        expectClose(try TSLTestGPU.float(float(int(6).bitXor(int(3)))), 5, 1e-6)
        expectClose(try TSLTestGPU.float(float(int(0).bitNot())), -1, 1e-6)
        expectClose(try TSLTestGPU.float(float(int(5).bitNot())), -6, 1e-6)
    }

    @Test("shiftLeft/shiftRight match powers of two")
    func shifts() throws {
        expectClose(try TSLTestGPU.float(float(uint(1).shiftLeft(uint(4)))), 16, 1e-6)
        expectClose(try TSLTestGPU.float(float(uint(3).shiftLeft(uint(2)))), 12, 1e-6)
        expectClose(try TSLTestGPU.float(float(uint(16).shiftRight(uint(4)))), 1, 1e-6)
        expectClose(try TSLTestGPU.float(float(uint(255).shiftRight(uint(3)))), 31, 1e-6)
    }

    @Test(
        "increment()/decrement() return pre-mutation values and incrementBefore/decrementBefore return post-mutation values"
    )
    func incrementAndDecrement() throws {
        let postfix = Fn("postfixIncrements", returnType: "vec4") { _, builder in
            let a = int(5).toVar("a")
            let postfixResult = builder.build(increment(a), "int")
            let aAfter = builder.build(a, "int")
            let b = int(5).toVar("b")
            let decrementResult = builder.build(decrement(b), "int")
            let bAfter = builder.build(b, "int")
            return ExpressionNode(
                "float4(float(\(postfixResult)), float(\(aAfter)), float(\(decrementResult)), float(\(bAfter)))",
                type: "vec4",
            )
        }
        let postfixResult = try TSLTestGPU.vector4(postfix.call([]))
        expectClose(postfixResult, SIMD4<Double>(5, 6, 5, 4), 1e-6)

        let prefix = Fn("prefixIncrements", returnType: "vec4") { _, builder in
            let c = int(5).toVar("c")
            let incrementResult = builder.build(incrementBefore(c), "int")
            let cAfter = builder.build(c, "int")
            let d = int(5).toVar("d")
            let decrementResult = builder.build(decrementBefore(d), "int")
            let dAfter = builder.build(d, "int")
            return ExpressionNode(
                "float4(float(\(incrementResult)), float(\(cAfter)), float(\(decrementResult)), float(\(dAfter)))",
                type: "vec4",
            )
        }
        let prefixResult = try TSLTestGPU.vector4(prefix.call([]))
        expectClose(prefixResult, SIMD4<Double>(6, 6, 4, 4), 1e-6)
    }
}
