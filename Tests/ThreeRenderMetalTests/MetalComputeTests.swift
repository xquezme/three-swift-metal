#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeMath
    import ThreeNodes
    import ThreeObjects
    import ThreeRenderMetal

    @MainActor
    @Suite("Metal compute", .enabled(if: MTLCreateSystemDefaultDevice() != nil))
    struct MetalComputeTests {
        private func withRenderer(_ body: @MainActor (MetalRenderer) async throws -> Void) async throws {
            let renderer = try MetalRenderer(offscreenWidth: 1, offscreenHeight: 1)
            defer { renderer.dispose() }
            try await body(renderer)
        }

        private func voidNode() -> Node {
            ConstNode(0, nodeType: "void")
        }

        @Test("Builds a compute program with storage, builtin, and subgroup bindings")
        func buildsComputeProgram() throws {
            let counter = instancedArray(1, "uint").toAtomic()
            let kernel = Fn("programKernel", returnType: "void") { _, builder in
                _ = builder.build(atomicAdd(counter.element(uint(0)), instanceIndex), "void")
                return self.voidNode()
            }.compute(64, [8])
            let program = try kernel.buildComputeProgram()
            #expect(program.source.contains("kernel void nodeComputeKernel("))
            #expect(program.source.contains("device atomic_uint *nodeStorage0 [[buffer(0)]]"))
            #expect(program.source.contains("nodeGlobalId [[thread_position_in_grid]]"))
            #expect(program.storageBuffers.count == 1)
            #expect(program.workgroupSize == [8, 1, 1])
            #expect(program.dispatchSize == [8, 1, 1])
            #expect(program.gridSize == [64, 1, 1])
        }

        @Test("Runs storage buffer atomics across multiple workgroups on Metal")
        func metalStorageAtomics() async throws {
            try await withRenderer { renderer in
                let dispatchCount = 64
                let workgroupSize = 8
                let counter = instancedArray(1, "uint").toAtomic()
                let kernel = Fn("metalAtomicAdd", returnType: "void") { _, builder in
                    _ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try await renderer.computeAsync(kernel)
                #expect(counter.value.uint32Values()[0] == UInt32(dispatchCount))

                let output = instancedArray(dispatchCount, "uint")
                let loadKernel = Fn("metalAtomicLoad", returnType: "void") { _, builder in
                    _ = builder.build(
                        output.element(instanceIndex).assign(atomicLoad(counter.element(uint(0)))),
                        "void",
                    )
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try renderer.compute(loadKernel)
                for value in output.value.uint32Values() {
                    #expect(value == UInt32(dispatchCount))
                }
            }
        }

        @Test("Runs workgroup arrays, barriers, and atomics on Metal")
        func metalWorkgroupMemory() async throws {
            try await withRenderer { renderer in
                let workgroupSize = 8
                let dispatchCount = 32
                let output = instancedArray(dispatchCount, "uint")
                let kernel = Fn("metalWorkgroupAtomic", returnType: "void") { _, builder in
                    let counter = workgroupArray("uint", 1).toAtomic()
                    _ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
                    _ = builder.build(workgroupBarrier(), "void")
                    _ = builder.build(
                        output.element(instanceIndex).assign(atomicLoad(counter.element(uint(0)))),
                        "void",
                    )
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try await renderer.computeAsync(kernel)
                for value in output.value.uint32Values() {
                    #expect(value == UInt32(workgroupSize))
                }

                let shared = instancedArray(dispatchCount, "uint")
                let neighborOutput = instancedArray(dispatchCount, "uint")
                let sharedKernel = Fn("metalWorkgroupArray", returnType: "void") { _, builder in
                    let array = workgroupArray("uint", workgroupSize)
                    _ = builder.build(
                        array.element(invocationLocalIndex).assign(invocationLocalIndex.add(uint(1))),
                        "void",
                    )
                    _ = builder.build(workgroupBarrier(), "void")
                    let neighbor = invocationLocalIndex.add(uint(1)).mod(uint(workgroupSize))
                    _ = builder.build(
                        neighborOutput.element(instanceIndex).assign(array.element(neighbor)),
                        "void",
                    )
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try renderer.compute(sharedKernel)
                _ = shared
                let data = neighborOutput.value.uint32Values()
                for index in 0..<dispatchCount {
                    let local = index % workgroupSize
                    #expect(data[index] == UInt32(((local + 1) % workgroupSize) + 1))
                }
            }
        }

        @Test("Runs storage texture writes and texture barriers on Metal")
        func metalStorageTextureBarrier() async throws {
            try await withRenderer { renderer in
                let width = 4
                let storageTex = StorageTexture(width, 1)
                storageTex.type = FloatType
                let output = instancedArray(1, "float")
                let kernel = Fn("metalTextureBarrier", returnType: "void") { _, builder in
                    let coord = uvec2(instanceIndex, uint(0))
                    _ = builder.build(
                        textureStore(
                            storageTex,
                            coord,
                            vec4(float(instanceIndex).add(1), float(0), float(0), float(1)),
                        ).toReadWrite(),
                        "void",
                    )
                    _ = builder.build(textureBarrier(), "void")
                    let readAll = If(instanceIndex.equal(uint(0))) { inner in
                        var sum: Node = storageTexture(storageTex, uvec2(uint(0), uint(0)))
                            .setSampler(false)
                            .toReadWrite()
                            .r
                        for index in 1..<width {
                            sum = sum.add(
                                storageTexture(storageTex, uvec2(uint(index), uint(0)))
                                    .setSampler(false)
                                    .toReadWrite()
                                    .r
                            )
                        }
                        _ = inner.build(output.element(uint(0)).assign(sum), "void")
                    }
                    _ = builder.build(readAll, "void")
                    return self.voidNode()
                }.compute(width, [width])
                try renderer.compute(kernel)
                #expect(output.value.float32Values()[0] == 10)
            }
        }

        @Test("Runs compute kernels with function arguments on Metal")
        func metalComputeFunctionArguments() async throws {
            try await withRenderer { renderer in
                let input = instancedArray(4, "uint")
                for index in 0..<4 {
                    input.value.writeWord(at: index, UInt32((index + 1) * 3))
                }
                let output = instancedArray(4, "uint")
                let function = Fn(
                    "metalScaleValues",
                    inputs: [("factor", "uint"), ("offset", "uint")],
                    returnType: "void",
                ) { args, builder in
                    let value = input.element(instanceIndex).mul(args[0]).add(args[1])
                    _ = builder.build(output.element(instanceIndex).assign(value), "void")
                    return self.voidNode()
                }
                let kernel = function.call(uint(2), uint(5)).compute(4, [4])
                try await renderer.computeAsync(kernel)
                #expect(output.value.uint32Values() == [11, 17, 23, 29])
            }
        }

        @Test("Inlines nested compute function calls with storage access on Metal")
        func metalNestedComputeFunctionArguments() async throws {
            try await withRenderer { renderer in
                let input = instancedArray(4, "uint")
                for index in 0..<4 {
                    input.value.writeWord(at: index, UInt32(index + 1))
                }
                let output = instancedArray(4, "uint")
                let helper = Fn(
                    "writeScaled",
                    inputs: [("index", "uint"), ("factor", "uint")],
                    returnType: "void",
                ) { args, builder in
                    _ = builder.build(
                        output.element(args[0]).assign(input.element(args[0]).mul(args[1])),
                        "void",
                    )
                    return self.voidNode()
                }
                let kernel = Fn("nestedKernel", returnType: "void") { _, builder in
                    _ = builder.build(helper.call(instanceIndex, uint(3)), "void")
                    return self.voidNode()
                }.compute(4, [4])
                try renderer.compute(kernel)
                #expect(output.value.uint32Values() == [3, 6, 9, 12])
            }
        }

        @Test("Dispatches scheduled compute nodes once per render frame")
        func metalScheduledComputeRenderFrame() async throws {
            try await withRenderer { renderer in
                let counter = instancedArray(1, "uint").toAtomic()
                var initCount = 0
                let kernel = Fn("scheduledIncrement", returnType: "void") { _, builder in
                    _ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
                    return self.voidNode()
                }.compute(4, [4]).onInit {
                    initCount += 1
                }
                renderer.addComputeNode(kernel)
                renderer.addComputeNode(kernel)
                #expect(renderer.scheduledComputeNodes.count == 1)

                let scene = Scene()
                let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
                renderer.render(scene, camera)
                #expect(counter.value.uint32Values()[0] == 4)
                #expect(initCount == 1)

                renderer.render(scene, camera)
                #expect(counter.value.uint32Values()[0] == 8)
                #expect(initCount == 1)

                renderer.removeComputeNode(kernel)
                #expect(renderer.scheduledComputeNodes.isEmpty)
                renderer.render(scene, camera)
                #expect(counter.value.uint32Values()[0] == 8)
            }
        }

        @Test("Dispatches compute nodes from node frame updates")
        func metalComputeNodeFrameDispatch() async throws {
            try await withRenderer { renderer in
                let counter = instancedArray(1, "uint").toAtomic()
                let kernel = Fn("frameIncrement", returnType: "void") { _, builder in
                    _ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
                    return self.voidNode()
                }.compute(4, [4])
                let frame = NodeFrame()
                frame.renderer = WebGLNodeRendererAdapter(rendererObject: renderer)
                frame.update()
                frame.updateBeforeNode(kernel)
                #expect(counter.value.uint32Values()[0] == 4)

                frame.updateBeforeNode(kernel)
                #expect(counter.value.uint32Values()[0] == 4)

                frame.update()
                frame.updateBeforeNode(kernel)
                #expect(counter.value.uint32Values()[0] == 8)
            }
        }

        @Test("Runs compute builtins and subgroup operations on Metal")
        func metalSubgroupOperations() async throws {
            try await withRenderer { renderer in
                let workgroupSize = 64
                let workgroupCount = 4
                let count = workgroupSize * workgroupCount
                let dispatchSize = [workgroupCount, 1, 1]
                let groupSizeOut = instancedArray(count, "uint")
                let sumOut = instancedArray(count, "uint")
                let broadcastOut = instancedArray(count, "uint")
                let globalOut = instancedArray(count, "uint")
                let kernel = Fn("metalSubgroup", returnType: "void") { _, builder in
                    let laneValue = invocationSubgroupIndex.add(uint(1))
                    _ = builder.build(groupSizeOut.element(instanceIndex).assign(subgroupSize), "void")
                    _ = builder.build(sumOut.element(instanceIndex).assign(subgroupAdd(laneValue)), "void")
                    _ = builder.build(
                        broadcastOut.element(instanceIndex).assign(subgroupBroadcastFirst(laneValue)),
                        "void",
                    )
                    _ = builder.build(globalOut.element(instanceIndex).assign(globalId.x), "void")
                    return self.voidNode()
                }.compute(dispatchSize, [workgroupSize])
                try await renderer.computeAsync(kernel)

                let sizes = groupSizeOut.value.uint32Values()
                let sums = sumOut.value.uint32Values()
                let broadcasts = broadcastOut.value.uint32Values()
                let globals = globalOut.value.uint32Values()
                for index in 0..<count {
                    let size = sizes[index]
                    #expect(size >= 1 && size <= 128)
                    #expect(sums[index] == size * (size + 1) / 2)
                    #expect(broadcasts[index] == 1)
                    #expect(globals[index] == UInt32(index))
                }
            }
        }
    }
#endif
