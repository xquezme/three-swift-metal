import Metal

/// A Metal heap allocator for sub-allocating buffers and textures from shared device memory.
///
/// Heap allocation reduces per-resource driver overhead and improves locality for renderer
/// resources with matching storage and hazard-tracking modes.
///
/// ```js
/// // Three.js has no direct heap allocator API; this exposes native Metal sub-allocation.
/// ```
///
/// ```swift
/// let heap = try MetalHeapAllocator(size: 8 * 1024 * 1024, storageMode: .shared)
/// let buffer = try heap.makeBuffer(length: 1024, options: .storageModeShared)
/// ```
@MainActor
public struct MetalHeapAllocator {
    /// The device that owns the heap.
    public let device: any MTLDevice

    /// The underlying Metal heap.
    public let heap: any MTLHeap

    /// Creates a heap with the requested size and storage mode.
    ///
    /// - Parameters:
    ///   - device: The Metal device. Defaults to the system default device.
    ///   - size: The heap size in bytes.
    ///   - storageMode: The storage mode for allocations from the heap.
    /// - Throws: `MetalRenderError.noDevice` when no device is available, or
    ///   `MetalRenderError.bufferCreation` when the heap cannot be created.
    public init(
        device: (any MTLDevice)? = nil,
        size: Int = 16 * 1024 * 1024,
        storageMode: MTLStorageMode = .private,
    ) throws {
        guard let device = device ?? MTLCreateSystemDefaultDevice() else {
            throw MetalRenderError.noDevice
        }
        guard size > 0 else {
            throw MetalRenderError.bufferCreation
        }
        let descriptor = MTLHeapDescriptor()
        descriptor.size = size
        descriptor.storageMode = storageMode
        descriptor.hazardTrackingMode = .default
        guard let heap = device.makeHeap(descriptor: descriptor) else {
            throw MetalRenderError.bufferCreation
        }
        self.device = device
        self.heap = heap
    }

    /// The heap capacity in bytes.
    public var size: Int { heap.size }

    /// The number of bytes currently allocated from the heap.
    public var usedSize: Int { heap.usedSize }

    /// The currently committed heap size in bytes.
    public var currentAllocatedSize: Int { heap.currentAllocatedSize }

    /// The largest allocation the heap can currently satisfy with the given alignment.
    public func maxAvailableSize(alignment: Int = 256) -> Int {
        heap.maxAvailableSize(alignment: max(1, alignment))
    }

    /// Allocates a buffer from the heap.
    public func makeBuffer(
        length: Int,
        options: MTLResourceOptions? = nil,
    ) throws -> any MTLBuffer {
        guard length > 0 else {
            throw MetalRenderError.bufferCreation
        }
        guard
            let buffer = heap.makeBuffer(
                length: length,
                options: options ?? heap.resourceOptions,
            )
        else {
            throw MetalRenderError.bufferCreation
        }
        return buffer
    }

    /// Allocates a texture from the heap using a descriptor.
    public func makeTexture(descriptor: MTLTextureDescriptor) throws -> any MTLTexture {
        guard let texture = heap.makeTexture(descriptor: descriptor) else {
            throw MetalRenderError.textureCreation
        }
        return texture
    }

    /// Sets the purgeable state for the heap and returns the previous state.
    @discardableResult
    public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState {
        heap.setPurgeableState(state)
    }
}
