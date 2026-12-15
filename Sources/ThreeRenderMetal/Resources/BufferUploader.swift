import Foundation
import Metal
import simd

/// A shared-storage Metal buffer together with its byte length and optional cache identifier.
@MainActor
final class MetalBufferHandle {
    let buffer: any MTLBuffer
    let length: Int
    let identifier: String?

    init(buffer: any MTLBuffer, length: Int, identifier: String? = nil) {
        self.buffer = buffer
        self.length = length
        self.identifier = identifier
    }

    /// The CPU-visible base address of the shared buffer.
    var contents: UnsafeMutableRawPointer {
        buffer.contents()
    }
}

/// Creates shared-storage Metal buffers from Swift data and caches them by optional identifier.
@MainActor
final class BufferUploader {
    private let device: any MTLDevice
    private var cache: [String: MetalBufferHandle] = [:]

    init(device: any MTLDevice) {
        self.device = device
    }

    var cachedCount: Int { cache.count }

    /// Uploads raw bytes into a shared storage buffer.
    func upload(_ data: Data, identifier: String? = nil) throws -> MetalBufferHandle {
        if let identifier, let cached = cache[identifier] {
            return cached
        }
        guard !data.isEmpty else {
            throw MetalRenderError.bufferCreation
        }
        let length = data.count
        let handle = try data.withUnsafeBytes { raw -> MetalBufferHandle in
            guard let baseAddress = raw.baseAddress else {
                throw MetalRenderError.bufferCreation
            }
            let buffer = try makeBuffer(copying: baseAddress, length: length)
            return MetalBufferHandle(buffer: buffer, length: length, identifier: identifier)
        }
        if let identifier {
            cache[identifier] = handle
        }
        return handle
    }

    /// Uploads an array of trivial values using their in-memory stride.
    func upload<T>(_ values: [T], identifier: String? = nil) throws -> MetalBufferHandle {
        if let identifier, let cached = cache[identifier] {
            return cached
        }
        guard !values.isEmpty else {
            throw MetalRenderError.bufferCreation
        }
        let length = values.count * MemoryLayout<T>.stride
        let handle = try values.withUnsafeBufferPointer { storage -> MetalBufferHandle in
            guard let baseAddress = storage.baseAddress else {
                throw MetalRenderError.bufferCreation
            }
            let buffer = try makeBuffer(copying: UnsafeRawPointer(baseAddress), length: length)
            return MetalBufferHandle(buffer: buffer, length: length, identifier: identifier)
        }
        if let identifier {
            cache[identifier] = handle
        }
        return handle
    }

    /// Returns a cached buffer for `identifier`, if one was uploaded earlier.
    func handle(for identifier: String) -> MetalBufferHandle? {
        cache[identifier]
    }

    /// Removes a single cached buffer.
    func invalidate(identifier: String) {
        cache.removeValue(forKey: identifier)
    }

    /// Removes every cached buffer.
    func invalidateAll() {
        cache.removeAll()
    }

    private func makeBuffer(copying bytes: UnsafeRawPointer, length: Int) throws -> any MTLBuffer {
        guard length > 0 else {
            throw MetalRenderError.bufferCreation
        }
        guard let buffer = device.makeBuffer(bytes: bytes, length: length, options: .storageModeShared) else {
            throw MetalRenderError.bufferCreation
        }
        return buffer
    }
}
