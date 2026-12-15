import AVFoundation
import CoreGraphics
import Foundation

/// Errors thrown when the AVFoundation audio context cannot be created, started, or rendered.
public enum AudioContextError: Error, Sendable, Equatable, LocalizedError {
    /// No audio output hardware is available on this device.
    case audioHardwareUnavailable

    /// The requested PCM format cannot be used for audio rendering.
    case invalidAudioFormat

    /// The underlying audio engine failed to start.
    case engineStartFailed(String)

    /// Offline manual rendering is not active on this context.
    case manualRenderingUnavailable

    /// The requested offline render length is zero or exceeds the configured maximum frame count.
    case offlineRenderBufferTooLarge

    /// AVAudioEngine returned a failure status while rendering offline.
    case offlineRenderFailed(Int)

    /// A localized description of the error.
    public var errorDescription: String? {
        switch self {
        case .audioHardwareUnavailable:
            return "No audio output hardware is available."
        case .invalidAudioFormat:
            return "The requested audio format is invalid."
        case .engineStartFailed(let message):
            return "The audio engine failed to start: \(message)"
        case .manualRenderingUnavailable:
            return "Offline audio rendering is not active."
        case .offlineRenderBufferTooLarge:
            return "The offline render request exceeds the configured maximum frame count."
        case .offlineRenderFailed(let status):
            return "Offline audio rendering failed with status \(status)."
        }
    }
}

/// Manages the shared AVFoundation audio context used by the audio classes.
///
/// The context wraps an `AVAudioEngine` and exposes offline manual rendering for
/// deterministic analysis and testing without audio output hardware.
///
/// ```js
/// const context = THREE.AudioContext.getContext();
/// THREE.AudioContext.setContext( context );
/// ```
///
/// ```swift
/// let context = AudioContext.getContext()
/// AudioContext.setContext(context)
/// ```
@MainActor
public final class AudioContext {
    private static var _context: AudioContext?

    /// Returns the shared audio context, creating it on first access.
    public static func getContext() -> AudioContext {
        if let _context { return _context }
        let context = AudioContext()
        _context = context
        return context
    }

    /// Replaces the shared audio context.
    public static func setContext(_ value: AudioContext) {
        _context = value
    }

    /// The underlying AVAudioEngine instance.
    public let engine: AVAudioEngine

    /// The mixer node that receives audio from listeners and other graph nodes.
    public let destination: AVAudioMixerNode

    /// The PCM format used for graph connections unless a source buffer specifies another format.
    public let processingFormat: AVAudioFormat

    private let now: @MainActor () -> CGFloat
    private let startTime: CGFloat
    private var offlineRendering = false

    /// Creates an audio context with an engine, processing format, and monotonic clock.
    ///
    /// - Parameters:
    ///   - format: The PCM format used for graph connections. Defaults to 44.1 kHz stereo float PCM.
    ///   - now: A clock returning elapsed seconds. Defaults to the system uptime.
    public init(
        format: AVAudioFormat? = nil,
        now: @escaping @MainActor () -> CGFloat = { CGFloat(ProcessInfo.processInfo.systemUptime) },
    ) {
        let format = format ?? AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!
        let engine = AVAudioEngine()
        let destination = AVAudioMixerNode()
        self.engine = engine
        self.processingFormat = format
        self.destination = destination
        self.now = now
        self.startTime = now()
        engine.attach(destination)
    }

    /// The current context time in seconds, measured from context creation.
    public var currentTime: CGFloat {
        max(0, now() - startTime)
    }

    /// The sample rate of the processing format.
    public var sampleRate: Double {
        processingFormat.sampleRate
    }

    /// Whether the underlying audio engine is running.
    public var isRunning: Bool {
        engine.isRunning
    }

    /// Whether the context was started for offline manual rendering.
    public var isOfflineRendering: Bool {
        offlineRendering
    }

    /// Attaches a node to the underlying engine if it is not already attached.
    public func attach(_ node: AVAudioNode) {
        if !engine.attachedNodes.contains(node) {
            engine.attach(node)
        }
    }

    /// Starts the audio engine for real-time output.
    ///
    /// Call this before or during playback when audio output is expected. On iOS, this
    /// activates the shared `AVAudioSession` for playback before starting the engine.
    /// Throws a typed `AudioContextError` when no output hardware or usable format is available.
    public func start() throws {
        guard !engine.isRunning else { return }
        #if os(iOS)
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playback, mode: .default)
                try session.setActive(true)
            } catch {
                throw AudioContextError.engineStartFailed(error.localizedDescription)
            }
        #endif
        let outputFormat = engine.outputNode.outputFormat(forBus: 0)
        guard outputFormat.sampleRate > 0, outputFormat.channelCount > 0 else {
            throw AudioContextError.audioHardwareUnavailable
        }
        if offlineRendering {
            engine.disableManualRenderingMode()
            offlineRendering = false
        }
        connect(destination, to: engine.mainMixerNode, format: processingFormat)
        engine.prepare()
        do {
            try engine.start()
        } catch {
            throw AudioContextError.engineStartFailed(error.localizedDescription)
        }
    }

    /// Starts the audio engine in offline manual rendering mode.
    ///
    /// Offline rendering requires no audio output hardware and advances only when
    /// `renderOffline(_:)` is called.
    ///
    /// - Parameters:
    ///   - format: The rendering PCM format. Defaults to `processingFormat`.
    ///   - maximumFrameCount: The largest buffer that `renderOffline(_:)` accepts.
    public func startOffline(
        format: AVAudioFormat? = nil,
        maximumFrameCount: AVAudioFrameCount = 4096,
    ) throws {
        guard !engine.isRunning else { return }
        guard maximumFrameCount > 0 else {
            throw AudioContextError.invalidAudioFormat
        }
        let renderFormat = format ?? processingFormat
        guard renderFormat.sampleRate > 0, renderFormat.channelCount > 0 else {
            throw AudioContextError.invalidAudioFormat
        }
        connect(destination, to: engine.mainMixerNode, format: renderFormat)
        do {
            try engine.enableManualRenderingMode(
                .offline,
                format: renderFormat,
                maximumFrameCount: maximumFrameCount,
            )
            engine.prepare()
            try engine.start()
        } catch {
            throw AudioContextError.engineStartFailed(error.localizedDescription)
        }
        offlineRendering = true
    }

    /// Renders the next block of offline audio into a new PCM buffer.
    ///
    /// - Parameter frameCount: The number of frames to render.
    /// - Returns: A buffer with `frameCount` frames in the engine's manual rendering format.
    public func renderOffline(_ frameCount: AVAudioFrameCount) throws -> AVAudioPCMBuffer {
        guard offlineRendering, engine.isRunning else {
            throw AudioContextError.manualRenderingUnavailable
        }
        guard frameCount > 0, frameCount <= engine.manualRenderingMaximumFrameCount else {
            throw AudioContextError.offlineRenderBufferTooLarge
        }
        let format = engine.manualRenderingFormat
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            throw AudioContextError.invalidAudioFormat
        }
        do {
            let status = try engine.renderOffline(frameCount, to: buffer)
            switch status {
            case .success:
                return buffer
            case .insufficientDataFromInputNode, .cannotDoInCurrentContext, .error:
                throw AudioContextError.offlineRenderFailed(status.rawValue)
            @unknown default:
                throw AudioContextError.offlineRenderFailed(status.rawValue)
            }
        } catch let error as AudioContextError {
            throw error
        } catch {
            throw AudioContextError.offlineRenderFailed((error as NSError).code)
        }
    }

    /// Stops the audio engine and leaves offline manual rendering mode.
    public func stop() {
        engine.stop()
        if offlineRendering {
            engine.disableManualRenderingMode()
            offlineRendering = false
        }
    }

    func makeMixerNode() -> AVAudioMixerNode {
        let node = AVAudioMixerNode()
        attach(node)
        return node
    }

    func makeEnvironmentNode() -> AVAudioEnvironmentNode {
        let node = AVAudioEnvironmentNode()
        attach(node)
        return node
    }

    func connect(_ source: AVAudioNode, to target: AVAudioNode, format: AVAudioFormat? = nil) {
        attach(source)
        attach(target)
        engine.connect(source, to: target, format: format ?? processingFormat)
    }

    func disconnectOutput(_ node: AVAudioNode) {
        engine.disconnectNodeOutput(node)
    }

    func detach(_ node: AVAudioNode) {
        if engine.attachedNodes.contains(node) {
            engine.detach(node)
        }
    }
}
