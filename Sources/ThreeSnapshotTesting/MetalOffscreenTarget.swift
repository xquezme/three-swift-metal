import Metal

/// Errors raised while capturing pixels from Metal textures.
public enum MetalSnapshotError: Error, CustomStringConvertible, Sendable {
    /// No Metal device is available on this host.
    case noDevice
    /// The offscreen texture could not be created for the requested dimensions or format.
    case textureCreationFailed
    /// A command buffer or render encoder could not be created or failed to complete.
    case commandBufferFailed
    /// The texture could not be blitted into a CPU-readable buffer or has an unsupported format.
    case readbackFailed

    public var description: String {
        switch self {
        case .noDevice:
            return "Metal snapshot: no Metal device available"
        case .textureCreationFailed:
            return "Metal snapshot: failed to create offscreen texture"
        case .commandBufferFailed:
            return "Metal snapshot: command buffer failed"
        case .readbackFailed:
            return "Metal snapshot: texture readback failed"
        }
    }
}

/// Linear RGBA clear color values for an offscreen Metal pass.
public typealias MetalClearColor = MTLClearColor

/// Owns an offscreen Metal texture and command queue for clear-pass rendering and readback.
@MainActor
public final class MetalOffscreenTarget {
    /// The Metal device used to create all resources.
    public let device: MTLDevice
    /// The offscreen color texture rendered into and read back from.
    public let texture: MTLTexture
    /// The command queue that submits clear and readback work.
    public let commandQueue: MTLCommandQueue
    /// Texture width in pixels.
    public let width: Int
    /// Texture height in pixels.
    public let height: Int
    /// Pixel format of the offscreen texture and its readback.
    public let pixelFormat: MTLPixelFormat

    /// Creates an offscreen render target.
    ///
    /// Uses `MTLCreateSystemDefaultDevice()` when `device` is nil. The texture defaults to
    /// `.bgra8Unorm_srgb` with render-target usage and private storage.
    /// Throws `MetalSnapshotError.noDevice` when no device is available,
    /// `MetalSnapshotError.textureCreationFailed` for non-positive dimensions or texture allocation
    /// failure, and `MetalSnapshotError.commandBufferFailed` when the command queue cannot be created.
    public init(
        width: Int,
        height: Int,
        device: MTLDevice? = nil,
        pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
    ) throws {
        guard let resolvedDevice = device ?? MTLCreateSystemDefaultDevice() else {
            throw MetalSnapshotError.noDevice
        }
        guard let commandQueue = resolvedDevice.makeCommandQueue() else {
            throw MetalSnapshotError.commandBufferFailed
        }
        guard width > 0, height > 0 else {
            throw MetalSnapshotError.textureCreationFailed
        }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: pixelFormat,
            width: width,
            height: height,
            mipmapped: false,
        )
        descriptor.usage = .renderTarget
        descriptor.storageMode = .private
        guard let texture = resolvedDevice.makeTexture(descriptor: descriptor) else {
            throw MetalSnapshotError.textureCreationFailed
        }

        self.device = resolvedDevice
        self.texture = texture
        self.commandQueue = commandQueue
        self.width = width
        self.height = height
        self.pixelFormat = pixelFormat
    }

    /// Builds a render pass descriptor that clears this target's texture to `clearColor`.
    public func makeRenderPassDescriptor(clearColor: MetalClearColor) -> MTLRenderPassDescriptor {
        let descriptor = MTLRenderPassDescriptor()
        let attachment = descriptor.colorAttachments[0]
        attachment?.texture = texture
        attachment?.loadAction = .clear
        attachment?.storeAction = .store
        attachment?.clearColor = clearColor
        return descriptor
    }

    /// Encodes and submits a render pass that clears the offscreen texture, then waits for completion.
    ///
    /// Throws `MetalSnapshotError.commandBufferFailed` when the command buffer or render encoder
    /// cannot be created or the pass does not complete successfully.
    public func renderClearPass(clearColor: MetalClearColor) throws {
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw MetalSnapshotError.commandBufferFailed
        }
        let descriptor = makeRenderPassDescriptor(clearColor: clearColor)
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            throw MetalSnapshotError.commandBufferFailed
        }
        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed, commandBuffer.error == nil else {
            throw MetalSnapshotError.commandBufferFailed
        }
    }

    /// Reads the offscreen texture back as an RGBA8 premultiplied sRGB bitmap.
    public func readPixels() throws -> SnapshotBitmap {
        try readPixels(from: texture)
    }

    /// Reads `texture` back as an RGBA8 premultiplied sRGB bitmap.
    ///
    /// Blits the texture into a 256-byte-row-aligned shared buffer, copies the used rows, and
    /// converts BGRA or RGBA texel ordering into RGBA channel order. Supports `.bgra8Unorm`,
    /// `.bgra8Unorm_srgb`, `.rgba8Unorm`, and `.rgba8Unorm_srgb`; other formats throw
    /// `MetalSnapshotError.readbackFailed`. Resource or blit failures also throw
    /// `MetalSnapshotError.readbackFailed`, while command-buffer allocation failure throws
    /// `MetalSnapshotError.commandBufferFailed`.
    public func readPixels(from texture: MTLTexture) throws -> SnapshotBitmap {
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else {
            throw MetalSnapshotError.readbackFailed
        }

        let isBGRA: Bool
        switch texture.pixelFormat {
        case .bgra8Unorm, .bgra8Unorm_srgb:
            isBGRA = true
        case .rgba8Unorm, .rgba8Unorm_srgb:
            isBGRA = false
        default:
            throw MetalSnapshotError.readbackFailed
        }

        let bytesPerRow = ((width * 4 + 255) / 256) * 256
        let byteCount = bytesPerRow * height
        guard let buffer = device.makeBuffer(length: byteCount, options: .storageModeShared) else {
            throw MetalSnapshotError.readbackFailed
        }
        guard let commandBuffer = commandQueue.makeCommandBuffer() else {
            throw MetalSnapshotError.commandBufferFailed
        }
        guard let blitEncoder = commandBuffer.makeBlitCommandEncoder() else {
            throw MetalSnapshotError.readbackFailed
        }
        blitEncoder.copy(
            from: texture,
            sourceSlice: 0,
            sourceLevel: 0,
            sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            sourceSize: MTLSize(width: width, height: height, depth: 1),
            to: buffer,
            destinationOffset: 0,
            destinationBytesPerRow: bytesPerRow,
            destinationBytesPerImage: byteCount,
        )
        blitEncoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed, commandBuffer.error == nil else {
            throw MetalSnapshotError.readbackFailed
        }

        let bytes = buffer.contents().bindMemory(to: UInt8.self, capacity: byteCount)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        for y in 0..<height {
            let sourceRow = y * bytesPerRow
            let destinationRow = y * width * 4
            for x in 0..<width {
                let source = sourceRow + x * 4
                let destination = destinationRow + x * 4
                if isBGRA {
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
        return SnapshotBitmap(width: width, height: height, pixels: pixels)
    }
}
