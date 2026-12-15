import Metal
import Testing
import ThreeNodes
import ThreeRenderMetal

/// Runs compute kernels on the CPU reference interpreter and, when Metal is available, on the GPU.
@MainActor
enum ComputeTestHarness {
    case cpu
    case metal(MetalRenderer)

    func run(_ kernel: ComputeNode) async throws {
        switch self {
        case .cpu:
            try kernel.executeCPU()
        case .metal(let renderer):
            try await renderer.computeAsync(kernel)
        }
    }

    static func runOnAllBackends(
        _ body: @escaping @MainActor (ComputeTestHarness) async throws -> Void
    ) async throws {
        try await body(.cpu)
        if ProcessInfo.processInfo.environment["TSL_COMPUTE_SKIP_METAL"] != "1",
            MTLCreateSystemDefaultDevice() != nil
        {
            let renderer = try MetalRenderer(offscreenWidth: 1, offscreenHeight: 1)
            defer { renderer.dispose() }
            try await body(.metal(renderer))
        }
    }
}

@MainActor
func computeVoidNode() -> Node {
    ConstNode(0, nodeType: "void")
}

@MainActor
func seedAtomicCounter(
    _ harness: ComputeTestHarness,
    _ counter: StorageBufferNode,
    _ value: UInt,
) async throws {
    let kernel = Fn("seedAtomicCounter", returnType: "void") { _, builder in
        _ = builder.build(atomicStore(counter.element(uint(0)), uint(value)), "void")
        return computeVoidNode()
    }.compute(1)
    try await harness.run(kernel)
}
