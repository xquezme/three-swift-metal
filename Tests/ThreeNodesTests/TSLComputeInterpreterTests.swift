import CoreGraphics
import Testing
import ThreeMath
import ThreeNodes

/// Covers the CPU compute reference interpreter for loops, nested functions, aggregate values,
/// and divergent barrier and subgroup control flow.
@MainActor
@Suite("TSL compute interpreter")
struct TSLComputeInterpreterTests {
    @Test("count loops execute every iteration and update mutable variables")
    func countLoop() throws {
        let output = instancedArray(4, "uint")
        let kernel = Fn("countLoop", returnType: "void") { _, builder in
            let sum = uint(0).toVar("sum")
            _ = builder.build(sum, "void")
            let loop = Loop(4) { index, loopBuilder in
                let term = uint(index).add(instanceIndex)
                _ = loopBuilder.build(sum.addAssign(term), "void")
            }
            _ = builder.build(loop, "void")
            _ = builder.build(output.element(instanceIndex).assign(sum), "void")
            return computeVoidNode()
        }.compute(4, [4])
        try kernel.executeCPU()
        let values = output.value.uint32Values()
        #expect(values == [6, 10, 14, 18])
    }

    @Test("range and while loops honor their bounds")
    func rangeAndWhileLoops() throws {
        let rangeOut = instancedArray(2, "uint")
        let whileOut = instancedArray(2, "uint")
        let kernel = Fn("rangeWhileLoops", returnType: "void") { _, builder in
            let rangeSum = uint(0).toVar("rangeSum")
            _ = builder.build(rangeSum, "void")
            let rangeLoop = Loop(start: 2, end: 5) { index, loopBuilder in
                _ = loopBuilder.build(rangeSum.addAssign(uint(index)), "void")
            }
            _ = builder.build(rangeLoop, "void")
            _ = builder.build(rangeOut.element(instanceIndex).assign(rangeSum), "void")

            let counter = int(0).toVar("counter")
            let whileSum = uint(0).toVar("whileSum")
            _ = builder.build(counter, "void")
            _ = builder.build(whileSum, "void")
            let whileLoop = Loop(while: counter.lessThan(int(5))) { loopBuilder in
                _ = loopBuilder.build(whileSum.addAssign(uint(counter)), "void")
                _ = loopBuilder.build(counter.addAssign(int(1)), "void")
            }
            _ = builder.build(whileLoop, "void")
            _ = builder.build(whileOut.element(instanceIndex).assign(whileSum), "void")
            return computeVoidNode()
        }.compute(2, [2])
        try kernel.executeCPU()
        #expect(rangeOut.value.uint32Values() == [9, 9])
        #expect(whileOut.value.uint32Values() == [10, 10])
    }

    @Test("nested function calls evaluate arguments, local variables, loops, and return values")
    func nestedFunctionCalls() throws {
        let output = instancedArray(4, "uint")
        let scale = Fn("scale", inputs: [("x", "float")], returnType: "float") { args, _ in
            args[0].mul(2)
        }
        let accumulate = Fn(
            "accumulate",
            inputs: [("base", "float")],
            returnType: "float",
        ) { args, builder in
            let total = float(0).toVar("total")
            _ = builder.build(total, "void")
            let loop = Loop(3) { index, loopBuilder in
                let term = args[0].add(scale.call(float(index)))
                _ = loopBuilder.build(total.addAssign(term), "void")
            }
            _ = builder.build(loop, "void")
            return total
        }
        let writeValue = Fn(
            "writeValue",
            inputs: [("slot", "uint"), ("value", "uint")],
            returnType: "void",
        ) { args, builder in
            _ = builder.build(output.element(args[0]).assign(args[1]), "void")
            return computeVoidNode()
        }
        let kernel = Fn("nestedFunctionKernel", returnType: "void") { _, builder in
            let base = float(instanceIndex)
            let value = accumulate.call(base).toUint()
            _ = builder.build(writeValue.call(instanceIndex, value), "void")
            return computeVoidNode()
        }.compute(4, [4])
        try kernel.executeCPU()
        // base i; terms are (i + 0), (i + 2), (i + 4) -> 3i + 6.
        #expect(output.value.uint32Values() == [6, 9, 12, 15])
    }

    @Test("mat3 and mat4 constants support constructors, products, transpose, determinant, and inverse")
    func matrixValues() throws {
        var matrix3 = Matrix3()
        matrix3.set(
            2,
            1,
            0,
            0,
            3,
            0,
            0,
            0,
            4,
        )
        var matrix4 = Matrix4()
        matrix4.set(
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

        let outputVec = instancedArray(2, "vec3")
        let outputTranspose = instancedArray(2, "vec3")
        let outputInverse = instancedArray(2, "vec3")
        let outputConstructor = instancedArray(2, "vec3")
        let outputColumn = instancedArray(2, "vec3")
        let outputDet = instancedArray(2, "float")
        let outputMat4 = instancedArray(2, "vec4")

        let kernel = Fn("matrixKernel", returnType: "void") { _, builder in
            let vector = vec3(float(instanceIndex).add(1), float(2), float(3))
            let m3 = mat3(matrix3)
            let m3T = transpose(m3)
            let product = m3.mul(vector)
            let inverseProduct = inverse(m3).mul(product)
            let constructor = mat3(vec3(1, 0, 0), vec3(0, 2, 0), vec3(0, 0, 3))
            let scaled = constructor.mul(vec3(1, 2, 3))
            let column = m3.element(0)

            let m4 = mat4(matrix4)
            let vector4 = vec4(vector, 1)
            let inverse4 = inverse(m4).mul(m4.mul(vector4))

            _ = builder.build(outputVec.element(instanceIndex).assign(product), "void")
            _ = builder.build(outputTranspose.element(instanceIndex).assign(m3T.mul(vector)), "void")
            _ = builder.build(outputInverse.element(instanceIndex).assign(inverseProduct), "void")
            _ = builder.build(outputConstructor.element(instanceIndex).assign(scaled), "void")
            _ = builder.build(outputColumn.element(instanceIndex).assign(column), "void")
            _ = builder.build(outputDet.element(instanceIndex).assign(determinant(m3)), "void")
            _ = builder.build(outputMat4.element(instanceIndex).assign(inverse4), "void")
            return computeVoidNode()
        }.compute(2, [2])
        try kernel.executeCPU()

        let product = outputVec.value.float32Values()
        let transposeProduct = outputTranspose.value.float32Values()
        let inverseProduct = outputInverse.value.float32Values()
        let constructorProduct = outputConstructor.value.float32Values()
        let column = outputColumn.value.float32Values()
        let det = outputDet.value.float32Values()
        let mat4Product = outputMat4.value.float32Values()

        for lane in 0..<2 {
            // Storage elements of a vec3 use a 16-byte stride (four 32-bit words).
            let base = lane * 4
            let x = CGFloat(lane + 1)
            // m3 * (x, 2, 3) = (2x + 2, 6, 12)
            #expect(product[base] == 2 * x + 2)
            #expect(product[base + 1] == 6)
            #expect(product[base + 2] == 12)
            // transpose(m3) * (x, 2, 3) = (2x, x + 6, 12)
            #expect(transposeProduct[base] == 2 * x)
            #expect(transposeProduct[base + 1] == x + 6)
            #expect(transposeProduct[base + 2] == 12)
            // inverse(m3) * m3 * v == v
            #expect(abs(inverseProduct[base] - x) < 1e-5)
            #expect(abs(inverseProduct[base + 1] - 2) < 1e-5)
            #expect(abs(inverseProduct[base + 2] - 3) < 1e-5)
            #expect(constructorProduct[base] == 1)
            #expect(constructorProduct[base + 1] == 4)
            #expect(constructorProduct[base + 2] == 9)
            #expect(column[base] == 2)
            #expect(column[base + 1] == 0)
            #expect(column[base + 2] == 0)
            #expect(abs(det[lane] - 24) < 1e-4)
            let base4 = lane * 4
            #expect(abs(mat4Product[base4] - x) < 1e-4)
            #expect(abs(mat4Product[base4 + 1] - 2) < 1e-4)
            #expect(abs(mat4Product[base4 + 2] - 3) < 1e-4)
            #expect(abs(mat4Product[base4 + 3] - 1) < 1e-4)
        }
    }

    @Test("struct values support member reads and variable member assignments")
    func structValues() throws {
        let type = StructTypeNode(
            [
                .init(name: "position", type: "vec3"),
                .init(name: "weight", type: "float"),
            ],
            name: "InterpreterParticle",
        )
        let outputPosition = instancedArray(4, "vec3")
        let outputWeight = instancedArray(4, "float")
        let outputUpdated = instancedArray(4, "float")

        let kernel = Fn("structKernel", returnType: "void") { _, builder in
            let position = vec3(float(instanceIndex).add(1), float(2), float(3))
            let particle = structValue(
                type,
                [
                    "position": position,
                    "weight": float(instanceIndex).add(0.5),
                ],
            ).toVar("particle")
            _ = builder.build(particle, "void")
            _ = builder.build(
                outputPosition.element(instanceIndex).assign(particle.get("position")),
                "void",
            )
            _ = builder.build(
                outputWeight.element(instanceIndex).assign(particle.get("weight")),
                "void",
            )
            _ = builder.build(particle.get("weight").assign(float(7)), "void")
            _ = builder.build(
                outputUpdated.element(instanceIndex).assign(particle.get("weight")),
                "void",
            )
            return computeVoidNode()
        }.compute(4, [4])
        try kernel.executeCPU()

        let positions = outputPosition.value.float32Values()
        let weights = outputWeight.value.float32Values()
        let updated = outputUpdated.value.float32Values()
        for lane in 0..<4 {
            let base = lane * 4
            #expect(positions[base] == CGFloat(lane + 1))
            #expect(positions[base + 1] == 2)
            #expect(positions[base + 2] == 3)
            #expect(weights[lane] == CGFloat(lane) + 0.5)
            #expect(updated[lane] == 7)
        }
    }

    @Test("workgroup barriers inside loops order shared writes on every iteration")
    func barrierInLoop() throws {
        let workgroupSize = 4
        let shared = workgroupArray("uint", workgroupSize)
        let output = instancedArray(workgroupSize, "uint")
        let kernel = Fn("barrierLoopKernel", returnType: "void") { _, builder in
            let total = uint(0).toVar("total")
            _ = builder.build(total, "void")
            let loop = Loop(2) { round, loopBuilder in
                _ = loopBuilder.build(
                    shared.element(invocationLocalIndex).assign(uint(round).add(uint(1))),
                    "void",
                )
                _ = loopBuilder.build(workgroupBarrier(), "void")
                let neighbor = invocationLocalIndex.add(uint(1)).mod(uint(workgroupSize))
                _ = loopBuilder.build(
                    total.addAssign(shared.element(neighbor)),
                    "void",
                )
                _ = loopBuilder.build(workgroupBarrier(), "void")
            }
            _ = builder.build(loop, "void")
            _ = builder.build(output.element(instanceIndex).assign(total), "void")
            return computeVoidNode()
        }.compute(workgroupSize, [workgroupSize])
        try kernel.executeCPU()
        // Every lane reads a peer's value: 1 in the first round and 2 in the second.
        #expect(output.value.uint32Values() == [3, 3, 3, 3])
    }

    @Test("divergent if and else branches both reach a workgroup barrier")
    func divergentBranchBarrier() throws {
        let workgroupSize = 8
        let shared = workgroupArray("uint", workgroupSize)
        let output = instancedArray(workgroupSize, "uint")
        let kernel = Fn("divergentBranchBarrierKernel", returnType: "void") { _, builder in
            _ = builder.build(
                shared.element(invocationLocalIndex).assign(invocationLocalIndex.add(uint(1))),
                "void",
            )
            let branch = If(invocationLocalIndex.lessThan(uint(4))) { inner in
                _ = inner.build(workgroupBarrier(), "void")
            } else: { inner in
                _ = inner.build(workgroupBarrier(), "void")
            }
            _ = builder.build(branch, "void")
            let neighbor = invocationLocalIndex.add(uint(1)).mod(uint(workgroupSize))
            _ = builder.build(
                output.element(instanceIndex).assign(shared.element(neighbor)),
                "void",
            )
            return computeVoidNode()
        }.compute(workgroupSize, [workgroupSize])
        try kernel.executeCPU()
        let values = output.value.uint32Values()
        for index in 0..<workgroupSize {
            #expect(values[index] == UInt32((index + 1) % workgroupSize) + 1)
        }
    }

    @Test("a barrier reached by a subset of lanes completes when other lanes exit")
    func subsetBarrier() throws {
        let workgroupSize = 8
        let shared = workgroupArray("uint", workgroupSize)
        let output = instancedArray(workgroupSize, "uint")
        let kernel = Fn("subsetBarrierKernel", returnType: "void") { _, builder in
            _ = builder.build(
                shared.element(invocationLocalIndex).assign(invocationLocalIndex.add(uint(1))),
                "void",
            )
            let branch = If(invocationLocalIndex.lessThan(uint(4))) { inner in
                _ = inner.build(workgroupBarrier(), "void")
                _ = inner.build(
                    output.element(instanceIndex).assign(
                        shared.element(
                            invocationLocalIndex.add(uint(3)).mod(uint(workgroupSize))
                        )
                    ),
                    "void",
                )
            }
            _ = builder.build(branch, "void")
            return computeVoidNode()
        }.compute(workgroupSize, [workgroupSize])
        try kernel.executeCPU()
        let values = output.value.uint32Values()
        for index in 0..<4 {
            let neighbor = (index + 3) % workgroupSize
            #expect(values[index] == UInt32(neighbor + 1))
        }
        for index in 4..<workgroupSize {
            #expect(values[index] == 0)
        }
    }

    @Test("divergent subgroup operations use the active lane mask at each program point")
    func divergentSubgroupMask() throws {
        let workgroupSize = 8
        let sumOut = instancedArray(workgroupSize, "uint")
        let electOut = instancedArray(workgroupSize, "uint")
        let kernel = Fn("divergentSubgroupKernel", returnType: "void") { _, builder in
            let value = invocationSubgroupIndex.add(uint(1))
            let branch = If(invocationLocalIndex.lessThan(uint(4))) { inner in
                _ = inner.build(
                    sumOut.element(instanceIndex).assign(subgroupAdd(value)),
                    "void",
                )
                _ = inner.build(
                    electOut.element(instanceIndex).assign(
                        subgroupElect().select(uint(1), uint(0))
                    ),
                    "void",
                )
            } else: { inner in
                _ = inner.build(
                    sumOut.element(instanceIndex).assign(subgroupAdd(value)),
                    "void",
                )
                _ = inner.build(
                    electOut.element(instanceIndex).assign(
                        subgroupElect().select(uint(1), uint(0))
                    ),
                    "void",
                )
            }
            _ = builder.build(branch, "void")
            return computeVoidNode()
        }.compute(workgroupSize, [workgroupSize])
        try kernel.executeCPU()

        let sums = sumOut.value.uint32Values()
        let elects = electOut.value.uint32Values()
        for index in 0..<4 {
            #expect(sums[index] == 10)
            #expect(elects[index] == (index == 0 ? 1 : 0))
        }
        for index in 4..<8 {
            #expect(sums[index] == 26)
            #expect(elects[index] == (index == 4 ? 1 : 0))
        }
    }
}
