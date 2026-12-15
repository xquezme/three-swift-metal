import CoreGraphics
import Metal

/// Reads RGBA8-compatible and RGBA16F Metal textures into tightly packed RGBA8 bytes.
@MainActor
enum MetalTextureReadback {
    struct Plan: Sendable {
        let bytesPerRow: Int
        let bytesPerPixel: Int
        let isBGRA: Bool
        let convertsHalfFloat: Bool
        let destinationRowBytes: Int
    }

    static func plan(width: Int, height: Int, pixelFormat: MTLPixelFormat) throws -> Plan {
        guard width > 0, height > 0 else {
            throw MetalRenderError.readbackFailed
        }
        let bytesPerPixel: Int
        let isBGRA: Bool
        let convertsHalfFloat: Bool
        switch pixelFormat {
        case .bgra8Unorm, .bgra8Unorm_srgb:
            bytesPerPixel = 4
            isBGRA = true
            convertsHalfFloat = false
        case .rgba8Unorm, .rgba8Unorm_srgb:
            bytesPerPixel = 4
            isBGRA = false
            convertsHalfFloat = false
        case .rgba16Float:
            bytesPerPixel = 8
            isBGRA = false
            convertsHalfFloat = true
        default:
            throw MetalRenderError.readbackFailed
        }
        let rowBytes = width * bytesPerPixel
        let bytesPerRow = (rowBytes + 255) / 256 * 256
        return Plan(
            bytesPerRow: bytesPerRow,
            bytesPerPixel: bytesPerPixel,
            isBGRA: isBGRA,
            convertsHalfFloat: convertsHalfFloat,
            destinationRowBytes: width * 4,
        )
    }

    static func makeCommand(
        texture: any MTLTexture,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat,
        using commandQueue: any MTLCommandQueue,
    ) throws -> (buffer: any MTLBuffer, commandBuffer: any MTLCommandBuffer, plan: Plan) {
        let plan = try plan(width: width, height: height, pixelFormat: pixelFormat)
        let dataLength = plan.bytesPerRow * height
        guard let buffer = texture.device.makeBuffer(length: dataLength, options: .storageModeShared) else {
            throw MetalRenderError.readbackFailed
        }
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw MetalRenderError.commandBuffer
        }
        guard let blit = commandBuffer.makeBlitCommandEncoder() else {
            throw MetalRenderError.commandBuffer
        }
        blit.copy(
            from: texture,
            sourceSlice: 0,
            sourceLevel: 0,
            sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            sourceSize: MTLSize(width: width, height: height, depth: 1),
            to: buffer,
            destinationOffset: 0,
            destinationBytesPerRow: plan.bytesPerRow,
            destinationBytesPerImage: dataLength,
        )
        blit.endEncoding()
        return (buffer, commandBuffer, plan)
    }

    nonisolated static func convert(
        buffer: any MTLBuffer,
        width: Int,
        height: Int,
        plan: Plan,
    ) -> [UInt8] {
        let bytes = buffer.contents().assumingMemoryBound(to: UInt8.self)
        var pixels = [UInt8](repeating: 0, count: plan.destinationRowBytes * height)
        for y in 0..<height {
            let sourceRow = y * plan.bytesPerRow
            let destinationRow = y * plan.destinationRowBytes
            for x in 0..<width {
                if plan.convertsHalfFloat {
                    let source = sourceRow + x * 8
                    let destination = destinationRow + x * 4
                    for channel in 0..<4 {
                        let low = UInt16(bytes[source + channel * 2])
                        let high = UInt16(bytes[source + channel * 2 + 1]) << 8
                        let value = CGFloat(Float16(bitPattern: low | high))
                        pixels[destination + channel] = UInt8(
                            (min(max(value, 0), 1) * 255).rounded()
                        )
                    }
                } else {
                    let source = sourceRow + x * 4
                    let destination = destinationRow + x * 4
                    if plan.isBGRA {
                        pixels[destination] = bytes[source + 2]
                        pixels[destination + 1] = bytes[source + 1]
                        pixels[destination + 2] = bytes[source]
                    } else {
                        pixels[destination] = bytes[source]
                        pixels[destination + 1] = bytes[source + 1]
                        pixels[destination + 2] = bytes[source + 2]
                    }
                    pixels[destination + 3] = bytes[source + 3]
                }
            }
        }
        return pixels
    }

    static func rgba8(
        texture: any MTLTexture,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat,
        using commandQueue: any MTLCommandQueue,
    ) throws -> [UInt8] {
        let (buffer, commandBuffer, plan) = try makeCommand(
            texture: texture,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            using: commandQueue,
        )
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            throw MetalRenderError.readbackFailed
        }
        return convert(buffer: buffer, width: width, height: height, plan: plan)
    }

    static func rgba8Async(
        texture: any MTLTexture,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat,
        using commandQueue: any MTLCommandQueue,
    ) async throws -> [UInt8] {
        let (buffer, commandBuffer, plan) = try makeCommand(
            texture: texture,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            using: commandQueue,
        )
        nonisolated(unsafe) let readbackBuffer = buffer
        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[UInt8], Error>) in
            commandBuffer.addCompletedHandler { completed in
                guard completed.status == .completed else {
                    continuation.resume(throwing: MetalRenderError.readbackFailed)
                    return
                }
                continuation.resume(
                    returning: Self.convert(
                        buffer: readbackBuffer,
                        width: width,
                        height: height,
                        plan: plan,
                    )
                )
            }
            commandBuffer.commit()
        }
    }
}
