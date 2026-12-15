import Metal

/// A snapshot of the capabilities exposed by the renderer's Metal device.
///
/// The values are gathered once from the active `MTLDevice` and can be used to choose
/// optional rendering paths such as multisampling, argument buffers, or GPU frame capture.
public struct MetalDeviceCapabilities: Sendable, Equatable {
    /// The marketing name of the Metal device.
    public let name: String
    /// Whether the device uses unified memory shared with the CPU.
    public let hasUnifiedMemory: Bool
    /// The recommended maximum working set size in bytes.
    public let recommendedMaxWorkingSetSize: UInt64
    /// The largest buffer length, in bytes, that the device can allocate.
    public let maxBufferLength: Int
    /// The maximum threads per threadgroup along each axis.
    public let maxThreadsPerThreadgroup: MetalThreadgroupSize
    /// The highest argument buffers tier supported by the device.
    public let argumentBuffersTier: Int
    /// The highest read-write texture tier supported by the device.
    public let readWriteTextureTier: Int
    /// The multisample sample counts supported by the device.
    public let supportedSampleCounts: [Int]
    /// Whether the device supports Apple GPU family 7 features.
    public let supportsApple7: Bool
    /// Whether the device supports Apple GPU family 8 features.
    public let supportsApple8: Bool
    /// Whether the device supports Apple GPU family 9 features.
    public let supportsApple9: Bool
    /// Whether the device supports Mac family 2 features.
    public let supportsMac2: Bool
    /// Whether the device supports hardware ray tracing.
    public let supportsRaytracing: Bool
    /// Whether the device supports ray tracing or intersection work from render encoders.
    public let supportsRaytracingFromRender: Bool
    /// Whether the device supports function pointers.
    public let supportsFunctionPointers: Bool
    /// Whether the device supports function pointers from render encoders.
    public let supportsFunctionPointersFromRender: Bool
    /// Whether the device supports dynamic shader libraries.
    public let supportsDynamicLibraries: Bool

    /// Threadgroup dimensions represented as plain integers.
    public struct MetalThreadgroupSize: Sendable, Equatable {
        /// The maximum threadgroup width.
        public let width: Int
        /// The maximum threadgroup height.
        public let height: Int
        /// The maximum threadgroup depth.
        public let depth: Int
    }

    init(device: any MTLDevice) {
        name = device.name
        hasUnifiedMemory = device.hasUnifiedMemory
        recommendedMaxWorkingSetSize = device.recommendedMaxWorkingSetSize
        maxBufferLength = device.maxBufferLength
        let threads = device.maxThreadsPerThreadgroup
        maxThreadsPerThreadgroup = MetalThreadgroupSize(
            width: threads.width,
            height: threads.height,
            depth: threads.depth,
        )
        argumentBuffersTier = Int(device.argumentBuffersSupport.rawValue)
        readWriteTextureTier = Int(device.readWriteTextureSupport.rawValue)
        supportedSampleCounts = [2, 4, 8].filter { device.supportsTextureSampleCount($0) }
        supportsApple7 = device.supportsFamily(.apple7)
        supportsApple8 = device.supportsFamily(.apple8)
        supportsApple9 = device.supportsFamily(.apple9)
        supportsMac2 = device.supportsFamily(.mac2)
        supportsRaytracing = device.supportsRaytracing
        supportsRaytracingFromRender = device.supportsRaytracingFromRender
        supportsFunctionPointers = device.supportsFunctionPointers
        supportsFunctionPointersFromRender = device.supportsFunctionPointersFromRender
        supportsDynamicLibraries = device.supportsDynamicLibraries
    }
}

/// Errors raised by Metal GPU frame capture.
public enum MetalCaptureError: Error, CustomStringConvertible, Sendable, Equatable {
    /// A capture session is already running.
    case alreadyCapturing
    /// The requested capture destination is not supported in this process.
    case unsupportedDestination
    /// The system reported no available capture device.
    case unavailable
    /// Starting a capture session failed with the provided diagnostic message.
    case startFailed(String)

    public var description: String {
        switch self {
        case .alreadyCapturing:
            return "a Metal capture session is already running"
        case .unsupportedDestination:
            return "the Metal capture destination is not supported in this process"
        case .unavailable:
            return "Metal frame capture is unavailable"
        case .startFailed(let message):
            return "Metal frame capture failed to start: \(message)"
        }
    }
}
