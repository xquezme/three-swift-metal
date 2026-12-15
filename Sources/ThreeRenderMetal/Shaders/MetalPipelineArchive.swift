import Foundation
import Metal

/// Errors raised while building or serializing Metal binary archives.
public enum MetalBinaryArchiveError: Error, CustomStringConvertible, Sendable, Equatable {
    /// No Metal device is available.
    case noDevice
    /// Metal could not create the binary archive.
    case creationFailed
    /// Adding a pipeline to the archive failed with the provided diagnostic message.
    case pipelineAdditionFailed(String)
    /// Serializing the archive failed with the provided diagnostic message.
    case serializationFailed(String)

    public var description: String {
        switch self {
        case .noDevice:
            return "no Metal device is available"
        case .creationFailed:
            return "Metal binary archive creation failed"
        case .pipelineAdditionFailed(let message):
            return "Metal binary archive pipeline addition failed: \(message)"
        case .serializationFailed(let message):
            return "Metal binary archive serialization failed: \(message)"
        }
    }
}

/// A wrapper for compiling render, compute, and mesh pipeline functions into a reusable
/// `MTLBinaryArchive`.
///
/// Archives can be loaded from a URL to avoid shader compilation on launch, updated with new
/// pipeline descriptors, and serialized back to disk. The wrapper exposes the rendering, compute,
/// tile, and mesh pipeline additions supported by the platform SDK.
///
/// ```js
/// // Three.js has no binary shader archive API; this exposes native Metal pipeline archives.
/// ```
///
/// ```swift
/// let archive = try MetalPipelineArchive(url: cacheURL)
/// let descriptor = MTLRenderPipelineDescriptor()
/// // configure descriptor
/// try archive.addRenderPipeline(descriptor: descriptor)
/// try archive.serialize(to: cacheURL)
/// ```
@MainActor
public final class MetalPipelineArchive {
    /// The device that owns the archive.
    public let device: any MTLDevice

    /// The underlying Metal binary archive.
    public let archive: any MTLBinaryArchive

    /// Creates or loads a binary archive for a Metal device.
    ///
    /// - Parameters:
    ///   - url: An existing archive file to load, or `nil` to create an empty archive.
    ///   - device: The Metal device. Defaults to the system default device.
    /// - Throws: `MetalBinaryArchiveError.noDevice` when no device is available, or
    ///   `MetalBinaryArchiveError.creationFailed` when Metal rejects the descriptor.
    public init(url: URL? = nil, device: (any MTLDevice)? = nil) throws {
        guard let device = device ?? MTLCreateSystemDefaultDevice() else {
            throw MetalBinaryArchiveError.noDevice
        }
        let descriptor = MTLBinaryArchiveDescriptor()
        descriptor.url = url
        let archive: any MTLBinaryArchive
        do {
            archive = try device.makeBinaryArchive(descriptor: descriptor)
        } catch {
            throw MetalBinaryArchiveError.creationFailed
        }
        self.device = device
        self.archive = archive
    }

    /// A diagnostic label for the archive.
    public var label: String? {
        get { archive.label }
        set { archive.label = newValue }
    }

    /// Adds a render pipeline descriptor's functions to the archive.
    public func addRenderPipeline(descriptor: MTLRenderPipelineDescriptor) throws {
        do {
            try archive.addRenderPipelineFunctions(descriptor: descriptor)
        } catch {
            throw MetalBinaryArchiveError.pipelineAdditionFailed(error.localizedDescription)
        }
    }

    /// Adds a compute pipeline descriptor's functions to the archive.
    public func addComputePipeline(descriptor: MTLComputePipelineDescriptor) throws {
        do {
            try archive.addComputePipelineFunctions(descriptor: descriptor)
        } catch {
            throw MetalBinaryArchiveError.pipelineAdditionFailed(error.localizedDescription)
        }
    }

    /// Adds a mesh render pipeline descriptor's functions to the archive.
    public func addMeshRenderPipeline(descriptor: MTLMeshRenderPipelineDescriptor) throws {
        do {
            try archive.addMeshRenderPipelineFunctions(descriptor: descriptor)
        } catch {
            throw MetalBinaryArchiveError.pipelineAdditionFailed(error.localizedDescription)
        }
    }

    /// Adds a stitched library descriptor to the archive.
    public func addLibrary(descriptor: MTLStitchedLibraryDescriptor) throws {
        do {
            try archive.addLibrary(descriptor: descriptor)
        } catch {
            throw MetalBinaryArchiveError.pipelineAdditionFailed(error.localizedDescription)
        }
    }

    /// Serializes the archive to a file URL.
    public func serialize(to url: URL) throws {
        do {
            try archive.serialize(to: url)
        } catch {
            throw MetalBinaryArchiveError.serializationFailed(error.localizedDescription)
        }
    }
}
