import Foundation
import Metal

/// Starts and stops Metal GPU frame captures for profiling renderer workloads.
///
/// Capture uses `MTLCaptureManager` and writes a GPU trace document or sends the frame to the
/// developer tools capture destination, depending on the selected `Destination`.
@MainActor
public final class MetalFrameCapture {
    /// The destination for a captured frame.
    public enum Destination: Sendable, Equatable {
        /// Save a `.gputrace` document to disk. Requires an output URL.
        case gpuTrace
        /// Send the capture to the connected developer tools.
        case developerTools
    }

    private let device: any MTLDevice
    private let manager: MTLCaptureManager

    /// The URL of the most recently started trace document, if any.
    public private(set) var outputURL: URL?

    /// Whether a capture session is currently active.
    public var isCapturing: Bool { manager.isCapturing }

    init(device: any MTLDevice) {
        self.device = device
        self.manager = MTLCaptureManager.shared()
    }

    /// Starts capturing GPU work for the renderer's Metal device.
    ///
    /// - Parameters:
    ///   - destination: Where to deliver the capture.
    ///   - outputURL: The destination URL for `.gpuTrace` captures.
    /// - Throws: `MetalCaptureError.alreadyCapturing` when a session is already active,
    ///   `MetalCaptureError.unsupportedDestination` when the destination cannot be used, or
    ///   `MetalCaptureError.startFailed` when the system rejects the request.
    public func start(destination: Destination = .gpuTrace, outputURL: URL? = nil) throws {
        guard !manager.isCapturing else {
            throw MetalCaptureError.alreadyCapturing
        }
        guard manager.supportsDestination(map(destination)) else {
            throw MetalCaptureError.unsupportedDestination
        }
        let descriptor = MTLCaptureDescriptor()
        descriptor.captureObject = device
        descriptor.destination = map(destination)
        if destination == .gpuTrace {
            guard let outputURL else {
                throw MetalCaptureError.startFailed("gpuTrace captures require an output URL")
            }
            descriptor.outputURL = outputURL
        }
        do {
            try manager.startCapture(with: descriptor)
            self.outputURL = destination == .gpuTrace ? outputURL : nil
        } catch {
            throw MetalCaptureError.startFailed(error.localizedDescription)
        }
    }

    /// Stops the active capture session.
    public func stop() {
        guard manager.isCapturing else { return }
        manager.stopCapture()
    }

    private func map(_ destination: Destination) -> MTLCaptureDestination {
        switch destination {
        case .gpuTrace:
            return .gpuTraceDocument
        case .developerTools:
            return .developerTools
        }
    }
}
