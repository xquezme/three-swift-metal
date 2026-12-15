import Foundation
import Metal

/// Errors raised while creating Metal resources or executing renderer work.
public enum MetalRenderError: Error, CustomStringConvertible, Sendable {
    /// No Metal device is available on this system.
    case noDevice
    /// Shader source failed to compile, with material, defines, and compiler diagnostics.
    case shaderCompilation(String)
    /// A texture could not be created.
    case textureCreation
    /// A buffer could not be created.
    case bufferCreation
    /// A render pipeline state could not be created, with the material and diagnostics.
    case pipelineCreation(String)
    /// A command buffer could not be created or did not complete.
    case commandBuffer
    /// A render pass descriptor could not be created for the current canvas.
    case renderPass
    /// Pixel data could not be read back from a render target.
    case readbackFailed
    /// A render target was requested with invalid dimensions, formats, or Metal device.
    case invalidRenderTarget(String)

    /// The localized error description.
    public var description: String {
        switch self {
        case .noDevice:
            return "no Metal device is available"
        case .shaderCompilation(let message):
            return "shader compilation failed: \(message)"
        case .textureCreation:
            return "Metal texture creation failed"
        case .bufferCreation:
            return "Metal buffer creation failed"
        case .pipelineCreation(let message):
            return "Metal render pipeline creation failed: \(message)"
        case .commandBuffer:
            return "Metal command buffer creation or execution failed"
        case .renderPass:
            return "Metal render pass descriptor could not be created"
        case .readbackFailed:
            return "Metal readback failed"
        case .invalidRenderTarget(let message):
            return "Metal render target error: \(message)"
        }
    }
}

/// Main-actor owner of the Metal device, command queue, and resource factory wrappers.
@MainActor
final class MetalContext {
    let box: MetalBox

    var device: any MTLDevice { box.device }
    var commandQueue: any MTLCommandQueue { box.commandQueue }

    init(device: (any MTLDevice)? = nil) throws {
        guard let device = device ?? MTLCreateSystemDefaultDevice() else {
            throw MetalRenderError.noDevice
        }
        self.box = try MetalBox(device: device)
    }

    func makeLibrary(
        source: String,
        material: String = "unnamed",
        defines: [String: String] = [:],
    ) throws -> any MTLLibrary {
        do {
            return try box.makeLibrary(source: source)
        } catch {
            var lines = ["material: \(material)"]
            if !defines.isEmpty {
                let entries = defines.keys.sorted().map { "\($0)=\(defines[$0] ?? "")" }
                lines.append("defines: \(entries.joined(separator: ", "))")
            }
            lines.append("message: \(error.localizedDescription)")
            throw MetalRenderError.shaderCompilation(lines.joined(separator: "\n"))
        }
    }

    func makeCommandBuffer() throws -> any MTLCommandBuffer {
        guard let commandBuffer = box.makeCommandBuffer() else {
            throw MetalRenderError.commandBuffer
        }
        return commandBuffer
    }

    func makeTexture(descriptor: MTLTextureDescriptor) throws -> any MTLTexture {
        try box.makeTexture(descriptor: descriptor)
    }

    func makeBuffer(length: Int, options: MTLResourceOptions = .storageModeShared) throws -> any MTLBuffer {
        try box.makeBuffer(length: length, options: options)
    }

    func makeBuffer(
        bytes: UnsafeRawPointer,
        length: Int,
        options: MTLResourceOptions = .storageModeShared,
    ) throws -> any MTLBuffer {
        try box.makeBuffer(bytes: bytes, length: length, options: options)
    }

    func makeRenderPipelineState(
        descriptor: MTLRenderPipelineDescriptor,
        material: String,
    ) throws -> any MTLRenderPipelineState {
        do {
            return try box.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            throw MetalRenderError.pipelineCreation(
                "material: \(material)\nmessage: \(error.localizedDescription)"
            )
        }
    }
}
