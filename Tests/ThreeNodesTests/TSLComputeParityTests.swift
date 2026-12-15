import Foundation
import Testing
import ThreeCore
import ThreeNodes

/// Tests compute kernels, atomics, barriers, builtins, and subgroup operations on CPU and Metal backends.
///
/// Each case runs on the CPU reference interpreter and, when Metal is available, on the Metal compute backend.
@MainActor
@Suite("TSL compute parity")
struct TSLComputeParityTests {
    // MARK: Atomics and storage

    @Test("atomicAdd: concurrent adds across multiple workgroups sum exactly once each")
    func atomicAddStorageBuffer() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 64
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            let kernel = Fn("atomicAddStorage", returnType: "void") { _, builder in
                _ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            #expect(counter.value.uint32Values()[0] == UInt32(dispatchCount))
        }
    }

    @Test("atomicSub: concurrent subs across multiple workgroups drain exactly once each")
    func atomicSubStorageBuffer() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 64
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            try await seedAtomicCounter(harness, counter, UInt(dispatchCount))
            let kernel = Fn("atomicSubStorage", returnType: "void") { _, builder in
                _ = builder.build(atomicSub(counter.element(uint(0)), uint(1)), "void")
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            #expect(counter.value.uint32Values()[0] == 0)
        }
    }

    @Test("atomicMax: concurrent max across multiple workgroups converges to the true maximum")
    func atomicMaxStorageBuffer() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 37
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            try await seedAtomicCounter(harness, counter, 0)
            let kernel = Fn("atomicMaxStorage", returnType: "void") { _, builder in
                _ = builder.build(atomicMax(counter.element(uint(0)), instanceIndex), "void")
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            #expect(counter.value.uint32Values()[0] == UInt32(dispatchCount - 1))
        }
    }

    @Test("atomicMin: concurrent min across multiple workgroups converges to the true minimum")
    func atomicMinStorageBuffer() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 37
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            try await seedAtomicCounter(harness, counter, UInt(0xffff_ffff))
            let kernel = Fn("atomicMinStorage", returnType: "void") { _, builder in
                _ = builder.build(atomicMin(counter.element(uint(0)), instanceIndex), "void")
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            #expect(counter.value.uint32Values()[0] == 0)
        }
    }

    @Test("atomicAnd: each invocation clears one distinct bit, all clears land")
    func atomicAndStorageBuffer() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 32
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            try await seedAtomicCounter(harness, counter, UInt(0xffff_ffff))
            let kernel = Fn("atomicAndStorage", returnType: "void") { _, builder in
                let bit = shiftLeft(uint(1), instanceIndex)
                _ = builder.build(atomicAnd(counter.element(uint(0)), bitNot(bit)), "void")
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            #expect(counter.value.uint32Values()[0] == 0)
        }
    }

    @Test("atomicOr: each invocation sets one distinct bit, all sets land")
    func atomicOrStorageBuffer() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 32
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            try await seedAtomicCounter(harness, counter, 0)
            let kernel = Fn("atomicOrStorage", returnType: "void") { _, builder in
                let bit = shiftLeft(uint(1), instanceIndex)
                _ = builder.build(atomicOr(counter.element(uint(0)), bit), "void")
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            #expect(counter.value.uint32Values()[0] == 0xffff_ffff)
        }
    }

    @Test("atomicXor: each invocation flips one distinct bit, all flips land")
    func atomicXorStorageBuffer() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 32
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            try await seedAtomicCounter(harness, counter, 0)
            let kernel = Fn("atomicXorStorage", returnType: "void") { _, builder in
                let bit = shiftLeft(uint(1), instanceIndex)
                _ = builder.build(atomicXor(counter.element(uint(0)), bit), "void")
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            #expect(counter.value.uint32Values()[0] == 0xffff_ffff)
        }
    }

    @Test("atomicStore + atomicLoad: a store from one dispatch is visible to a later dispatch's loads")
    func atomicStoreAndLoad() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let dispatchCount = 16
            let workgroupSize = 8
            let counter = instancedArray(1, "uint").toAtomic()
            let output = instancedArray(dispatchCount, "uint")
            try await seedAtomicCounter(harness, counter, 424242)
            let kernel = Fn("atomicLoadStorage", returnType: "void") { _, builder in
                _ = builder.build(
                    output.element(instanceIndex).assign(atomicLoad(counter.element(uint(0)))),
                    "void",
                )
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            let data = output.value.uint32Values()
            #expect(data.count == dispatchCount)
            for value in data {
                #expect(value == 424242)
            }
        }
    }

    // MARK: Barriers

    @Test("storageBarrier: a workgroup-mate's storage write is visible after the barrier")
    func storageBarrierVisibility() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let workgroupSize = 8
            let dispatchCount = 32
            let shared = instancedArray(dispatchCount, "uint")
            let output = instancedArray(dispatchCount, "uint")
            let kernel = Fn("storageBarrierKernel", returnType: "void") { _, builder in
                _ = builder.build(
                    shared.element(instanceIndex).assign(invocationLocalIndex),
                    "void",
                )
                _ = builder.build(storageBarrier(), "void")
                let neighborLocalId =
                    invocationLocalIndex
                    .add(uint(workgroupSize - 1))
                    .mod(uint(workgroupSize))
                let neighborGlobalSlot =
                    instanceIndex
                    .sub(invocationLocalIndex)
                    .add(neighborLocalId)
                _ = builder.build(
                    output.element(instanceIndex).assign(shared.element(neighborGlobalSlot)),
                    "void",
                )
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            let data = output.value.uint32Values()
            for index in 0..<dispatchCount {
                let localId = index % workgroupSize
                let expected = UInt32((localId + workgroupSize - 1) % workgroupSize)
                #expect(data[index] == expected)
            }
        }
    }

    @Test("textureBarrier: a workgroup-mate's storage-texture write is visible after the barrier")
    func textureBarrierVisibility() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let width = 4
            let storageTex = StorageTexture(width, 1)
            storageTex.type = FloatType
            let output = instancedArray(1, "float")
            let kernel = Fn("textureBarrierKernel", returnType: "void") { _, builder in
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
                return computeVoidNode()
            }.compute(width, [width])
            try await harness.run(kernel)
            let data = output.value.float32Values()
            #expect(data[0] == 10)
        }
    }

    // MARK: Compute builtins

    @Test("localId, workgroupId, globalId and numWorkgroups match their WGSL definitions")
    func computeBuiltinsMatchDefinitions() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let workgroupSize = 8
            let workgroupCount = 5
            let dispatchCount = workgroupSize * workgroupCount
            let localIdOut = instancedArray(dispatchCount, "uint")
            let workgroupIdOut = instancedArray(dispatchCount, "uint")
            let globalIdOut = instancedArray(dispatchCount, "uint")
            let numWorkgroupsOut = instancedArray(dispatchCount, "uint")
            let kernel = Fn("computeBuiltinsKernel", returnType: "void") { _, builder in
                _ = builder.build(
                    localIdOut.element(instanceIndex).assign(localId.x),
                    "void",
                )
                _ = builder.build(
                    workgroupIdOut.element(instanceIndex).assign(workgroupId.x),
                    "void",
                )
                _ = builder.build(
                    globalIdOut.element(instanceIndex).assign(globalId.x),
                    "void",
                )
                _ = builder.build(
                    numWorkgroupsOut.element(instanceIndex).assign(numWorkgroups.x),
                    "void",
                )
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            let localIdData = localIdOut.value.uint32Values()
            let workgroupIdData = workgroupIdOut.value.uint32Values()
            let globalIdData = globalIdOut.value.uint32Values()
            let numWorkgroupsData = numWorkgroupsOut.value.uint32Values()
            for index in 0..<dispatchCount {
                #expect(localIdData[index] == UInt32(index % workgroupSize))
                #expect(workgroupIdData[index] == UInt32(index / workgroupSize))
                #expect(globalIdData[index] == UInt32(index))
                #expect(numWorkgroupsData[index] == UInt32(workgroupCount))
            }
        }
    }

    @Test("workgroupId spans all three dimensions for a multi-dimensional dispatch")
    func workgroupIdThreeDimensions() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let gridX = 3
            let gridY = 3
            let count = gridX * gridY
            let xOut = instancedArray(count, "uint")
            let yOut = instancedArray(count, "uint")
            let zOut = instancedArray(count, "uint")
            let kernel = Fn("workgroupIdGridKernel", returnType: "void") { _, builder in
                let slot = workgroupId.y.mul(uint(gridX)).add(workgroupId.x)
                _ = builder.build(xOut.element(slot).assign(workgroupId.x), "void")
                _ = builder.build(yOut.element(slot).assign(workgroupId.y), "void")
                _ = builder.build(zOut.element(slot).assign(workgroupId.z), "void")
                return computeVoidNode()
            }.compute([gridX, gridY, 1], [1, 1, 1])
            try await harness.run(kernel)
            let xData = xOut.value.uint32Values()
            let yData = yOut.value.uint32Values()
            let zData = zOut.value.uint32Values()
            for gy in 0..<gridY {
                for gx in 0..<gridX {
                    let slot = gy * gridX + gx
                    #expect(xData[slot] == UInt32(gx))
                    #expect(yData[slot] == UInt32(gy))
                    #expect(zData[slot] == 0)
                }
            }
        }
    }

    // MARK: Subgroups

    private static let subgroupWorkgroupSize = 64
    private static let subgroupWorkgroupCount = 4
    private static let subgroupDispatchCount = 256
    private static let subgroupDispatchSize = [4, 1, 1]

    @Test("subgroupSize is a plausible, non-skipped value")
    func subgroupSizePlausible() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let output = instancedArray(Self.subgroupDispatchCount, "uint")
            let kernel = Fn("subgroupSizeKernel", returnType: "void") { _, builder in
                _ = builder.build(
                    output.element(instanceIndex).assign(subgroupSize),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            for value in output.value.uint32Values() {
                #expect(value >= 1 && value <= 128)
            }
        }
    }

    @Test("subgroupAdd, subgroupMin, subgroupMax reduce across the whole subgroup")
    func subgroupReductions() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let count = Self.subgroupDispatchCount
            let laneIdOut = instancedArray(count, "uint")
            let groupSizeOut = instancedArray(count, "uint")
            let addOut = instancedArray(count, "uint")
            let minOut = instancedArray(count, "uint")
            let maxOut = instancedArray(count, "uint")
            let kernel = Fn("subgroupReduceKernel", returnType: "void") { _, builder in
                let value = invocationSubgroupIndex.add(uint(1))
                _ = builder.build(laneIdOut.element(instanceIndex).assign(invocationSubgroupIndex), "void")
                _ = builder.build(groupSizeOut.element(instanceIndex).assign(subgroupSize), "void")
                _ = builder.build(addOut.element(instanceIndex).assign(subgroupAdd(value)), "void")
                _ = builder.build(minOut.element(instanceIndex).assign(subgroupMin(value)), "void")
                _ = builder.build(maxOut.element(instanceIndex).assign(subgroupMax(value)), "void")
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            let groupSizeData = groupSizeOut.value.uint32Values()
            let addData = addOut.value.uint32Values()
            let minData = minOut.value.uint32Values()
            let maxData = maxOut.value.uint32Values()
            for index in 0..<count {
                let n = groupSizeData[index]
                let expectedSum = n * (n + 1) / 2
                #expect(addData[index] == expectedSum)
                #expect(minData[index] == 1)
                #expect(maxData[index] == n)
            }
        }
    }

    @Test("subgroupMul multiplies contributions from exactly two lanes")
    func subgroupMulReduction() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let output = instancedArray(Self.subgroupDispatchCount, "uint")
            let kernel = Fn("subgroupMulKernel", returnType: "void") { _, builder in
                let value =
                    invocationSubgroupIndex
                    .equal(uint(0))
                    .select(uint(2), invocationSubgroupIndex.equal(uint(1)).select(uint(3), uint(1)))
                _ = builder.build(
                    output.element(instanceIndex).assign(subgroupMul(value)),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            for value in output.value.uint32Values() {
                #expect(value == 6)
            }
        }
    }

    @Test("subgroupAnd, subgroupOr, subgroupXor combine one distinguishing bit per lane")
    func subgroupBitwiseReductions() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let count = Self.subgroupDispatchCount
            let groupSizeOut = instancedArray(count, "uint")
            let andOut = instancedArray(count, "uint")
            let orOut = instancedArray(count, "uint")
            let xorOut = instancedArray(count, "uint")
            let kernel = Fn("subgroupBitwiseKernel", returnType: "void") { _, builder in
                let bit = shiftLeft(uint(1), invocationSubgroupIndex.mod(uint(32)))
                _ = builder.build(groupSizeOut.element(instanceIndex).assign(subgroupSize), "void")
                _ = builder.build(
                    andOut.element(instanceIndex).assign(subgroupAnd(bit.bitNot())),
                    "void",
                )
                _ = builder.build(orOut.element(instanceIndex).assign(subgroupOr(bit)), "void")
                _ = builder.build(xorOut.element(instanceIndex).assign(subgroupXor(bit)), "void")
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            let groupSizeData = groupSizeOut.value.uint32Values()
            let andData = andOut.value.uint32Values()
            let orData = orOut.value.uint32Values()
            let xorData = xorOut.value.uint32Values()
            for index in 0..<count {
                let n = groupSizeData[index]
                var expectedOr: UInt32 = 0
                var expectedXor: UInt32 = 0
                for lane in 0..<n {
                    let bit = UInt32(1) << (lane % 32)
                    expectedOr |= bit
                    expectedXor ^= bit
                }
                let expectedAnd = ~expectedOr
                #expect(andData[index] == expectedAnd)
                #expect(orData[index] == expectedOr)
                #expect(xorData[index] == expectedXor)
            }
        }
    }

    @Test("subgroupInclusiveAdd and subgroupExclusiveAdd compute correct prefix sums")
    func subgroupPrefixSums() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let count = Self.subgroupDispatchCount
            let laneIdOut = instancedArray(count, "uint")
            let inclusiveOut = instancedArray(count, "uint")
            let exclusiveOut = instancedArray(count, "uint")
            let kernel = Fn("subgroupPrefixKernel", returnType: "void") { _, builder in
                let value = invocationSubgroupIndex.add(uint(1))
                _ = builder.build(laneIdOut.element(instanceIndex).assign(invocationSubgroupIndex), "void")
                _ = builder.build(
                    inclusiveOut.element(instanceIndex).assign(subgroupInclusiveAdd(value)),
                    "void",
                )
                _ = builder.build(
                    exclusiveOut.element(instanceIndex).assign(subgroupExclusiveAdd(value)),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            let laneIdData = laneIdOut.value.uint32Values()
            let inclusiveData = inclusiveOut.value.uint32Values()
            let exclusiveData = exclusiveOut.value.uint32Values()
            for index in 0..<count {
                let lane = laneIdData[index]
                #expect(inclusiveData[index] == (lane + 1) * (lane + 2) / 2)
                #expect(exclusiveData[index] == lane * (lane + 1) / 2)
            }
        }
    }

    @Test("subgroupElect is true for exactly lane 0")
    func subgroupElectLaneZero() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let count = Self.subgroupDispatchCount
            let laneIdOut = instancedArray(count, "uint")
            let electOut = instancedArray(count, "uint")
            let kernel = Fn("subgroupElectKernel", returnType: "void") { _, builder in
                _ = builder.build(laneIdOut.element(instanceIndex).assign(invocationSubgroupIndex), "void")
                _ = builder.build(
                    electOut.element(instanceIndex).assign(subgroupElect().select(uint(1), uint(0))),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            let laneIdData = laneIdOut.value.uint32Values()
            let electData = electOut.value.uint32Values()
            for index in 0..<count {
                #expect(electData[index] == (laneIdData[index] == 0 ? 1 : 0))
            }
        }
    }

    @Test("subgroupBallot sets exactly bits [0, groupSize) for an always-true predicate")
    func subgroupBallotTrue() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let count = Self.subgroupDispatchCount
            let groupSizeOut = instancedArray(count, "uint")
            let ballotXOut = instancedArray(count, "uint")
            let ballotYOut = instancedArray(count, "uint")
            let kernel = Fn("subgroupBallotKernel", returnType: "void") { _, builder in
                let ballot = subgroupBallot(bool(true))
                _ = builder.build(groupSizeOut.element(instanceIndex).assign(subgroupSize), "void")
                _ = builder.build(ballotXOut.element(instanceIndex).assign(ballot.x), "void")
                _ = builder.build(ballotYOut.element(instanceIndex).assign(ballot.y), "void")
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            let groupSizeData = groupSizeOut.value.uint32Values()
            let ballotXData = ballotXOut.value.uint32Values()
            let ballotYData = ballotYOut.value.uint32Values()
            for index in 0..<count {
                let n = groupSizeData[index]
                #expect(n <= 32)
                let expectedX: UInt32 = n >= 32 ? 0xffff_ffff : ((UInt32(1) << n) - 1)
                #expect(ballotXData[index] == expectedX)
                #expect(ballotYData[index] == 0)
            }
        }
    }

    @Test("subgroupBroadcast reads a specific lane's value")
    func subgroupBroadcastLane() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let output = instancedArray(Self.subgroupDispatchCount, "uint")
            let kernel = Fn("subgroupBroadcastKernel", returnType: "void") { _, builder in
                let value = invocationSubgroupIndex.add(uint(100))
                _ = builder.build(
                    output.element(instanceIndex).assign(subgroupBroadcast(value, uint(0))),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            for value in output.value.uint32Values() {
                #expect(value == 100)
            }
        }
    }

    @Test("subgroupShuffle reverses lane order within the subgroup")
    func subgroupShuffleMirror() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let count = Self.subgroupDispatchCount
            let laneIdOut = instancedArray(count, "uint")
            let groupSizeOut = instancedArray(count, "uint")
            let shuffledOut = instancedArray(count, "int")
            let kernel = Fn("subgroupShuffleKernel", returnType: "void") { _, builder in
                let laneId = invocationSubgroupIndex
                let targetLane = subgroupSize.sub(uint(1)).sub(laneId)
                _ = builder.build(laneIdOut.element(instanceIndex).assign(laneId), "void")
                _ = builder.build(groupSizeOut.element(instanceIndex).assign(subgroupSize), "void")
                _ = builder.build(
                    shuffledOut.element(instanceIndex).assign(
                        subgroupShuffle(laneId.toInt(), targetLane)
                    ),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            let laneIdData = laneIdOut.value.uint32Values()
            let groupSizeData = groupSizeOut.value.uint32Values()
            let shuffledData = shuffledOut.value.int32Values()
            for index in 0..<count {
                let laneId = laneIdData[index]
                let n = groupSizeData[index]
                #expect(shuffledData[index] == Int32(n - 1 - laneId))
            }
        }
    }

    // MARK: Subgroup all and any

    @Test("subgroupAll and subgroupAny reflect a lane-0-only predicate")
    func subgroupAllAndAny() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let count = Self.subgroupDispatchCount
            let allOut = instancedArray(count, "uint")
            let anyOut = instancedArray(count, "uint")
            let kernel = Fn("subgroupAllAnyKernel", returnType: "void") { _, builder in
                let isLaneZero = invocationSubgroupIndex.equal(uint(0))
                _ = builder.build(
                    allOut.element(instanceIndex).assign(
                        subgroupAll(bool(isLaneZero.not())).select(uint(1), uint(0))
                    ),
                    "void",
                )
                _ = builder.build(
                    anyOut.element(instanceIndex).assign(
                        subgroupAny(bool(isLaneZero)).select(uint(1), uint(0))
                    ),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            for value in allOut.value.uint32Values() {
                #expect(value == 0)
            }
            for value in anyOut.value.uint32Values() {
                #expect(value == 1)
            }
        }
    }

    // MARK: Subgroup broadcast

    @Test("subgroupBroadcastFirst reads the first active lane's value")
    func subgroupBroadcastFirstLane() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let output = instancedArray(Self.subgroupDispatchCount, "uint")
            let kernel = Fn("subgroupBroadcastFirstKernel", returnType: "void") { _, builder in
                let value = invocationSubgroupIndex.add(uint(100))
                _ = builder.build(
                    output.element(instanceIndex).assign(subgroupBroadcastFirst(value)),
                    "void",
                )
                return computeVoidNode()
            }.compute(Self.subgroupDispatchSize, [Self.subgroupWorkgroupSize])
            try await harness.run(kernel)
            for value in output.value.uint32Values() {
                #expect(value == 100)
            }
        }
    }

    // MARK: Workgroup atomics

    @Test("workgroupArray: plain (non-atomic) shared read/write survives a barrier")
    func workgroupArrayBarrier() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let workgroupSize = 8
            let dispatchCount = 32
            let output = instancedArray(dispatchCount, "uint")
            let kernel = Fn("workgroupArrayKernel", returnType: "void") { _, builder in
                let shared = workgroupArray("uint", workgroupSize)
                _ = builder.build(
                    shared.element(invocationLocalIndex).assign(invocationLocalIndex.add(uint(1))),
                    "void",
                )
                _ = builder.build(workgroupBarrier(), "void")
                let neighborLocalIndex = invocationLocalIndex.add(uint(1)).mod(uint(workgroupSize))
                _ = builder.build(
                    output.element(instanceIndex).assign(shared.element(neighborLocalIndex)),
                    "void",
                )
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            let data = output.value.uint32Values()
            for index in 0..<dispatchCount {
                let localIndex = index % workgroupSize
                let expected = UInt32(((localIndex + 1) % workgroupSize) + 1)
                #expect(data[index] == expected)
            }
        }
    }

    @Test("workgroupArray.toAtomic(): concurrent atomicAdd sums exactly once per invocation, per workgroup")
    func workgroupArrayAtomic() async throws {
        try await ComputeTestHarness.runOnAllBackends { harness in
            let workgroupSize = 8
            let workgroupCount = 4
            let dispatchCount = workgroupSize * workgroupCount
            let output = instancedArray(dispatchCount, "uint")
            let kernel = Fn("workgroupAtomicKernel", returnType: "void") { _, builder in
                let counter = workgroupArray("uint", 1).toAtomic()
                _ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
                _ = builder.build(workgroupBarrier(), "void")
                _ = builder.build(
                    output.element(instanceIndex).assign(atomicLoad(counter.element(uint(0)))),
                    "void",
                )
                return computeVoidNode()
            }.compute(dispatchCount, [workgroupSize])
            try await harness.run(kernel)
            for value in output.value.uint32Values() {
                #expect(value == UInt32(workgroupSize))
            }
        }
    }
}
