import Testing
import ThreeNodes

@MainActor
@Suite("TSL compute API")
struct TSLComputeAPITests {
    @Test("ComputeNode normalizes workgroup size and exposes dispatch and grid sizes")
    func computeNodeGridConfiguration() {
        let counter = instancedArray(1, "uint")
        let fn = Fn("gridShape", returnType: "void") { _, builder in
            _ = builder.build(counter.element(uint(0)).assign(instanceIndex), "void")
            return ConstNode(0, nodeType: "void")
        }
        let kernel = fn.compute(64, [8])
        #expect(kernel.workgroupSize == [8, 1, 1])
        #expect(kernel.dispatchWorkgroups == [8, 1, 1])
        #expect(kernel.gridSize == [64, 1, 1])
        #expect(kernel.count == 64)
        #expect(kernel.dispatchSize == nil)

        kernel.gridSize = [16, 2, 1]
        #expect(kernel.dispatchSize == [2, 2, 1])
        #expect(kernel.workgroupSize == [8, 1, 1])
        #expect(kernel.gridSize == [16, 2, 1])
        #expect(kernel.count == nil)
    }

    @Test("StorageBufferAttribute preserves exact 32-bit words")
    func storageBufferAttributeWords() {
        let attribute = StorageBufferAttribute(count: 2, type: "uint")
        attribute.writeWord(at: 0, 0xffff_ffff)
        attribute.writeWord(at: 1, 0x8000_0001)
        #expect(attribute.uint32Values() == [0xffff_ffff, 0x8000_0001])
        #expect(attribute.int32Values() == [-1, Int32(bitPattern: 0x8000_0001)])
    }

    @Test("Providing storageTexture load and store nodes builds a compute program")
    func storageTextureProgram() throws {
        let texture = StorageTexture(4, 1)
        let output = instancedArray(1, "float")
        let kernel = Fn("textureProgram", returnType: "void") { _, builder in
            _ = builder.build(
                textureStore(texture, uvec2(uint(0), uint(0)), vec4(float(1), float(0), float(0), float(1))),
                "void",
            )
            _ = builder.build(textureBarrier(), "void")
            let value = storageTexture(texture, uvec2(uint(0), uint(0))).toReadOnly().r
            _ = builder.build(output.element(uint(0)).assign(value), "void")
            return ConstNode(0, nodeType: "void")
        }.compute(1, [1])
        let program = try kernel.buildComputeProgram()
        #expect(program.storageTextures.count == 1)
        #expect(program.storageTextures[0].access == "read_write")
        #expect(program.source.contains("texture2d<float, access::read_write> nodeStorageTexture0"))
        #expect(program.source.contains("threadgroup_barrier(mem_flags::mem_texture)"))
    }

    @Test("ComputeNode rejects atomic operations on non-integer storage buffers")
    func atomicTypeValidation() {
        let buffer = instancedArray(1, "float").toAtomic()
        let kernel = Fn("badAtomic", returnType: "void") { _, builder in
            _ = builder.build(atomicAdd(buffer.element(0), float(1)), "void")
            return ConstNode(0, nodeType: "void")
        }.compute(1, [1])
        #expect(throws: NodeError.self) {
            _ = try kernel.buildComputeProgram()
        }
    }

    @Test("Compute kernels with function arguments build programs and execute on CPU")
    func computeFunctionArguments() throws {
        let input = instancedArray(4, "uint")
        for index in 0..<4 {
            input.value.writeWord(at: index, UInt32((index + 1) * 3))
        }
        let output = instancedArray(4, "uint")
        let function = Fn(
            "scaleValues",
            inputs: [("factor", "uint"), ("offset", "uint")],
            returnType: "void",
        ) { args, builder in
            let value = input.element(instanceIndex).mul(args[0]).add(args[1])
            _ = builder.build(output.element(instanceIndex).assign(value), "void")
            return ConstNode(0, nodeType: "void")
        }
        let kernel = function.call(uint(2), uint(5)).compute(4, [4])
        let program = try kernel.buildComputeProgram()
        #expect(program.storageBuffers.count == 2)
        #expect(program.source.contains("10u") == false)
        #expect(program.source.contains("2u"))
        #expect(program.source.contains("5u"))
        try kernel.executeCPU()
        #expect(output.value.uint32Values() == [11, 17, 23, 29])
    }

    @Test("Compute function calls with mismatched argument counts report a build error")
    func computeFunctionArgumentMismatch() {
        let output = instancedArray(1, "uint")
        let function = Fn(
            "missingArgument",
            inputs: [("factor", "uint"), ("offset", "uint")],
            returnType: "void",
        ) { args, builder in
            _ = builder.build(
                output.element(uint(0)).assign(args[0].add(args[1])),
                "void",
            )
            return ConstNode(0, nodeType: "void")
        }
        let kernel = function.call(uint(2)).compute(1, [1])
        #expect(throws: NodeError.self) {
            _ = try kernel.buildComputeProgram()
        }
    }
}
