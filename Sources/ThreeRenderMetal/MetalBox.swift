import Metal

/// Audited container for the Metal objects owned by a renderer context.
///
/// `MetalBox` is the only type in the package declared `@unchecked Sendable`.
/// The unchecked conformance is sound for the way the box is used: `MTLDevice`,
/// `MTLCommandQueue`, libraries, pipeline states, textures, and buffers are immutable or
/// internally synchronized for the operations exposed here, and every caller reaches the box
/// from the main actor through `MetalContext` or from the single serial command queue owned
/// by the renderer. No mutable state is shared across threads.
final class MetalBox: @unchecked Sendable {
    let device: any MTLDevice
    let commandQueue: any MTLCommandQueue

    init(device: any MTLDevice) throws {
        guard let commandQueue = device.makeCommandQueue() else {
            throw MetalRenderError.commandBuffer
        }
        self.device = device
        self.commandQueue = commandQueue
    }

    func makeLibrary(source: String, options: MTLCompileOptions? = nil) throws -> any MTLLibrary {
        try device.makeLibrary(source: source, options: options)
    }

    func makeRenderPipelineState(descriptor: MTLRenderPipelineDescriptor) throws -> any MTLRenderPipelineState {
        try device.makeRenderPipelineState(descriptor: descriptor)
    }

    func makeTexture(descriptor: MTLTextureDescriptor) throws -> any MTLTexture {
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            throw MetalRenderError.textureCreation
        }
        return texture
    }

    func makeBuffer(length: Int, options: MTLResourceOptions) throws -> any MTLBuffer {
        guard length > 0 else { throw MetalRenderError.bufferCreation }
        guard let buffer = device.makeBuffer(length: length, options: options) else {
            throw MetalRenderError.bufferCreation
        }
        return buffer
    }

    func makeBuffer(bytes: UnsafeRawPointer, length: Int, options: MTLResourceOptions) throws -> any MTLBuffer {
        guard length > 0 else { throw MetalRenderError.bufferCreation }
        guard let buffer = device.makeBuffer(bytes: bytes, length: length, options: options) else {
            throw MetalRenderError.bufferCreation
        }
        return buffer
    }

    func makeCommandBuffer() -> (any MTLCommandBuffer)? {
        commandQueue.makeCommandBuffer()
    }
}
