import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeNodes

@MainActor
extension MetalRenderer {
    /// The compute nodes dispatched automatically during each render frame.
    ///
    /// The renderer dispatches each scheduled node once per ``render(_:_:)`` call, before the
    /// scene draw. Adding the same node more than once has no effect.
    ///
    /// ```js
    /// const kernel = Fn( () => {
    ///     storageBuffer.element( instanceIndex ).assign( instanceIndex );
    /// } )().compute( 64 );
    /// // ComputeNode.updateBefore() dispatches the kernel during the render frame.
    /// ```
    ///
    /// ```swift
    /// let kernel = Fn("writeIndices", returnType: "void") { _, builder in
    ///     _ = builder.build(storageBuffer.element(instanceIndex).assign(instanceIndex), "void")
    ///     return ConstNode(0, nodeType: "void")
    /// }.compute(64)
    /// renderer.scheduledComputeNodes = [kernel]
    /// ```
    public var scheduledComputeNodes: [ComputeNode] {
        get { scheduledComputeNodesStorage }
        set {
            scheduledComputeNodesStorage = []
            for node in newValue where !scheduledComputeNodesStorage.contains(where: { $0 === node }) {
                scheduledComputeNodesStorage.append(node)
            }
        }
    }

    /// Adds a compute node to the automatic render-frame dispatch queue.
    ///
    /// The renderer dispatches the node once per render call until it is removed.
    ///
    /// ```js
    /// const kernel = Fn( () => { /* body */ } )().compute( 64 );
    /// renderer.compute( kernel );
    /// ```
    ///
    /// ```swift
    /// let kernel = Fn("update", returnType: "void") { _, builder in
    ///     return ConstNode(0, nodeType: "void")
    /// }.compute(64)
    /// renderer.addComputeNode(kernel)
    /// ```
    ///
    /// - Parameter computeNode: The compute node to dispatch each render frame.
    public func addComputeNode(_ computeNode: ComputeNode) {
        guard !scheduledComputeNodesStorage.contains(where: { $0 === computeNode }) else { return }
        scheduledComputeNodesStorage.append(computeNode)
    }

    /// Removes a compute node from the automatic render-frame dispatch queue.
    ///
    /// ```js
    /// // Stop dispatching the kernel during render frames.
    /// ```
    ///
    /// ```swift
    /// renderer.removeComputeNode(kernel)
    /// ```
    ///
    /// - Parameter computeNode: The compute node to remove.
    public func removeComputeNode(_ computeNode: ComputeNode) {
        scheduledComputeNodesStorage.removeAll { $0 === computeNode }
    }

    /// Removes every compute node from the automatic render-frame dispatch queue.
    ///
    /// ```js
    /// // Stop dispatching all kernels during render frames.
    /// ```
    ///
    /// ```swift
    /// renderer.removeAllComputeNodes()
    /// ```
    public func removeAllComputeNodes() {
        scheduledComputeNodesStorage.removeAll()
    }

    /// The error from the most recent failing compute dispatch.
    ///
    /// Explicit ``compute(_:)`` and ``computeAsync(_:)`` calls throw the same error.
    /// Automatic render-frame dispatches record the error here and continue rendering.
    ///
    /// ```js
    /// renderer.compute( kernel );
    /// ```
    ///
    /// ```swift
    /// try? renderer.compute(kernel)
    /// let error = renderer.lastComputeError
    /// ```
    public var lastComputeError: (any Error)? {
        lastComputeErrorStorage
    }

    /// Compiles and runs a TSL compute node on the Metal GPU.
    ///
    /// The dispatch updates the storage buffers and storage textures attached to the node.
    /// This synchronous entry point is intended for tools and tests.
    public func compute(_ computeNode: ComputeNode) throws {
        do {
            prepareComputeNode(computeNode)
            let plan = try makeComputePlan(computeNode)
            try encodeAndWait(plan)
            try readBack(plan)
            lastComputeErrorStorage = nil
        } catch {
            lastComputeErrorStorage = error
            throw error
        }
    }

    /// Compiles and runs a TSL compute node on the Metal GPU without blocking the main actor.
    ///
    /// The dispatch updates the storage buffers and storage textures attached to the node.
    public func computeAsync(_ computeNode: ComputeNode) async throws {
        do {
            prepareComputeNode(computeNode)
            let plan = try makeComputePlan(computeNode)
            try await encodeAndWaitAsync(plan)
            try readBack(plan)
            lastComputeErrorStorage = nil
        } catch {
            lastComputeErrorStorage = error
            throw error
        }
    }

    @MainActor
    private func prepareComputeNode(_ computeNode: ComputeNode) {
        guard initializedComputeNodeIDs.insert(ObjectIdentifier(computeNode)).inserted else { return }
        computeNode.onInitFunction?()
    }

    @MainActor
    private func makeComputePlan(_ computeNode: ComputeNode) throws -> MetalComputePlan {
        let program = try computeNode.buildComputeProgram()
        let device = context.device

        let library: any MTLLibrary
        do {
            library = try device.makeLibrary(source: program.source, options: nil)
        } catch {
            throw MetalRenderError.shaderCompilation(
                "compute \(computeNode.name)\nmessage: \(error.localizedDescription)\nSOURCE:\n\(program.source)"
            )
        }
        guard let function = library.makeFunction(name: program.functionName) else {
            throw MetalRenderError.pipelineCreation(
                "compute function '\(program.functionName)' was not found"
            )
        }
        let pipeline: any MTLComputePipelineState
        do {
            pipeline = try device.makeComputePipelineState(function: function)
        } catch {
            throw MetalRenderError.pipelineCreation(
                "compute pipeline creation failed: \(error.localizedDescription)"
            )
        }

        var buffers: [(binding: NodeComputeStorageBufferBinding, buffer: any MTLBuffer)] = []
        for binding in program.storageBuffers {
            let bytes = binding.node.value.bytes
            let length = max(1, bytes.count)
            let buffer: any MTLBuffer
            if bytes.isEmpty {
                guard let created = device.makeBuffer(length: length, options: .storageModeShared) else {
                    throw MetalRenderError.bufferCreation
                }
                buffer = created
            } else {
                guard
                    let created = bytes.withUnsafeBytes({ raw -> (any MTLBuffer)? in
                        device.makeBuffer(bytes: raw.baseAddress!, length: bytes.count, options: .storageModeShared)
                    })
                else {
                    throw MetalRenderError.bufferCreation
                }
                buffer = created
            }
            buffers.append((binding, buffer))
        }

        var uniformBuffer: (any MTLBuffer)?
        if !program.uniforms.isEmpty {
            let packed = program.packUniformBytes()
            guard
                let buffer = packed.withUnsafeBytes({ raw -> (any MTLBuffer)? in
                    device.makeBuffer(
                        bytes: raw.baseAddress!,
                        length: max(1, packed.count),
                        options: .storageModeShared,
                    )
                })
            else {
                throw MetalRenderError.bufferCreation
            }
            uniformBuffer = buffer
        }

        var textures: [(binding: NodeComputeStorageTextureBinding, texture: any MTLTexture)] = []
        for binding in program.storageTextures {
            guard let storageTexture = binding.node.storageTexture else {
                throw MetalRenderError.invalidRenderTarget("storage texture is missing")
            }
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: Self.pixelFormat(for: storageTexture.type),
                width: max(1, storageTexture.storageWidth),
                height: max(1, storageTexture.storageHeight),
                mipmapped: false,
            )
            descriptor.usage = [.shaderRead, .shaderWrite]
            descriptor.storageMode = .shared
            guard let texture = device.makeTexture(descriptor: descriptor) else {
                throw MetalRenderError.textureCreation
            }
            let region = MTLRegionMake2D(
                0,
                0,
                max(1, storageTexture.storageWidth),
                max(1, storageTexture.storageHeight),
            )
            let width = texture.width
            let height = texture.height
            let bytesPerRow = width * 4 * MemoryLayout<CGFloat>.stride
            var upload = [CGFloat](repeating: 0, count: width * height * 4)
            let count = min(upload.count, storageTexture.texels.count)
            if count > 0 {
                upload.replaceSubrange(0..<count, with: storageTexture.texels[0..<count].map { CGFloat($0) })
            }
            upload.withUnsafeBytes { raw in
                texture.replace(region: region, mipmapLevel: 0, withBytes: raw.baseAddress!, bytesPerRow: bytesPerRow)
            }
            textures.append((binding, texture))
        }

        return MetalComputePlan(
            program: program,
            pipeline: pipeline,
            buffers: buffers,
            uniformBuffer: uniformBuffer,
            uniformIndex: program.storageBuffers.count,
            textures: textures,
        )
    }

    @MainActor
    private func encodeAndWait(_ plan: MetalComputePlan) throws {
        let commandBuffer = try context.makeCommandBuffer()
        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MetalRenderError.commandBuffer
        }
        encode(plan, into: encoder)
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            throw MetalRenderError.commandBuffer
        }
    }

    @MainActor
    private func encodeAndWaitAsync(_ plan: MetalComputePlan) async throws {
        let commandBuffer = try context.makeCommandBuffer()
        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MetalRenderError.commandBuffer
        }
        encode(plan, into: encoder)
        encoder.endEncoding()
        nonisolated(unsafe) let buffer = commandBuffer
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            buffer.addCompletedHandler { completed in
                if completed.status == .completed {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: MetalRenderError.commandBuffer)
                }
            }
            buffer.commit()
        }
    }

    @MainActor
    private func encode(_ plan: MetalComputePlan, into encoder: any MTLComputeCommandEncoder) {
        encoder.setComputePipelineState(plan.pipeline)
        for entry in plan.buffers {
            encoder.setBuffer(entry.buffer, offset: 0, index: entry.binding.index)
        }
        if let uniformBuffer = plan.uniformBuffer {
            encoder.setBuffer(uniformBuffer, offset: 0, index: plan.uniformIndex)
        }
        for entry in plan.textures {
            encoder.setTexture(entry.texture, index: entry.binding.index)
        }
        let workgroup = plan.program.workgroupSize
        let dispatch = plan.program.dispatchSize
        encoder.dispatchThreadgroups(
            MTLSize(width: dispatch[0], height: dispatch[1], depth: dispatch[2]),
            threadsPerThreadgroup: MTLSize(width: workgroup[0], height: workgroup[1], depth: workgroup[2]),
        )
    }

    @MainActor
    private func readBack(_ plan: MetalComputePlan) throws {
        for entry in plan.buffers {
            let length = entry.binding.node.value.bytes.count
            guard length > 0 else { continue }
            guard
                let contents = entry.buffer.contents().bindMemory(
                    to: UInt8.self,
                    capacity: length,
                ) as UnsafeMutablePointer<UInt8>?
            else {
                throw MetalRenderError.readbackFailed
            }
            let bytes = Array(UnsafeBufferPointer(start: contents, count: length))
            entry.binding.node.value.replaceBytes(bytes)
        }
        for entry in plan.textures {
            guard let storageTexture = entry.binding.node.storageTexture else { continue }
            let width = entry.texture.width
            let height = entry.texture.height
            let region = MTLRegionMake2D(0, 0, width, height)
            switch entry.texture.pixelFormat {
            case .rgba32Float:
                var values = [CGFloat](repeating: 0, count: width * height * 4)
                values.withUnsafeMutableBytes { raw in
                    entry.texture.getBytes(
                        raw.baseAddress!,
                        bytesPerRow: width * 4 * MemoryLayout<CGFloat>.stride,
                        from: region,
                        mipmapLevel: 0,
                    )
                }
                storageTexture.texels = values.map { CGFloat($0) }
            case .rgba16Float:
                var halves = [UInt16](repeating: 0, count: width * height * 4)
                halves.withUnsafeMutableBytes { raw in
                    entry.texture.getBytes(
                        raw.baseAddress!,
                        bytesPerRow: width * 4 * MemoryLayout<UInt16>.stride,
                        from: region,
                        mipmapLevel: 0,
                    )
                }
                storageTexture.texels = halves.map { CGFloat(Self.float(fromHalf: $0)) }
            default:
                var bytes = [UInt8](repeating: 0, count: width * height * 4)
                bytes.withUnsafeMutableBytes { raw in
                    entry.texture.getBytes(
                        raw.baseAddress!,
                        bytesPerRow: width * 4,
                        from: region,
                        mipmapLevel: 0,
                    )
                }
                storageTexture.texels = bytes.map { CGFloat($0) / 255 }
            }
        }
    }

    private static func pixelFormat(for type: TextureDataType) -> MTLPixelFormat {
        if type == FloatType { return .rgba32Float }
        if type == HalfFloatType { return .rgba16Float }
        return .rgba8Unorm
    }

    private static func float(fromHalf bits: UInt16) -> CGFloat {
        let sign = UInt32(bits >> 15) << 31
        let exponent = UInt32((bits >> 10) & 0x1F)
        let fraction = UInt32(bits & 0x03FF)
        if exponent == 0 {
            if fraction == 0 { return CGFloat(floatBits: sign) }
            var value = CGFloat(fraction) / 1024
            value *= CGFloat(1.0 / 16384.0)
            return sign == 0 ? value : -value
        }
        if exponent == 31 {
            return sign == 0 ? .infinity : -.infinity
        }
        let floatExponent = exponent + (127 - 15)
        return CGFloat(floatBits: sign | (floatExponent << 23) | (fraction << 13))
    }
}

@MainActor
private struct MetalComputePlan {
    let program: NodeComputeProgram
    let pipeline: any MTLComputePipelineState
    let buffers: [(binding: NodeComputeStorageBufferBinding, buffer: any MTLBuffer)]
    let uniformBuffer: (any MTLBuffer)?
    let uniformIndex: Int
    let textures: [(binding: NodeComputeStorageTextureBinding, texture: any MTLTexture)]
}

@MainActor
extension MetalRenderer: NodeComputeScheduler {}
