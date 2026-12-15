import AVFoundation
import Testing
import ThreeAudio

@MainActor
@Suite("AudioContext", .serialized)
struct AudioContextTests {
    @Test("getContext")
    func getContext() {
        let previous = AudioContext.getContext()
        defer { AudioContext.setContext(previous) }
        let first = AudioContext.getContext()
        let second = AudioContext.getContext()
        #expect(first === second)
        #expect(!first.isRunning)
        #expect(first.currentTime >= 0)
    }

    @Test("setContext")
    func setContext() {
        let previous = AudioContext.getContext()
        defer { AudioContext.setContext(previous) }
        let context = AudioContext(now: { 0 })
        AudioContext.setContext(context)
        #expect(AudioContext.getContext() === context)
    }

    @Test("defaults")
    func defaults() {
        let format = makeFormat(sampleRate: 48_000, channels: 2)
        let context = AudioContext(format: format)
        #expect(context.processingFormat === format)
        #expect(context.sampleRate == 48_000)
        #expect(context.destination.engine === context.engine)
        #expect(context.engine.attachedNodes.contains(context.destination))
        #expect(!context.isRunning)
        #expect(!context.isOfflineRendering)
    }

    @Test("currentTime")
    func currentTime() {
        let clock = TestClock()
        let context = AudioContext(now: { clock.now })
        #expect(context.currentTime == 0)
        clock.now = 2.5
        expectClose(context.currentTime, 2.5)
    }

    @Test("renderOffline requires offline mode")
    func renderOfflineRequiresOfflineMode() {
        let context = AudioContext(now: { 0 })
        #expect(throws: AudioContextError.manualRenderingUnavailable) {
            _ = try context.renderOffline(64)
        }
    }

    @Test("startOffline renders silence", .enabled(if: AudioTestEnvironment.supportsOfflineRendering))
    func startOfflineRendersSilence() throws {
        let format = makeFormat(sampleRate: 44_100, channels: 2)
        let context = AudioContext(format: format, now: { 0 })
        try context.startOffline(format: format, maximumFrameCount: 1024)
        defer { context.stop() }
        #expect(context.isRunning)
        #expect(context.isOfflineRendering)
        let rendered = try context.renderOffline(64)
        #expect(rendered.frameLength == 64)
        #expect(rendered.format.sampleRate == 44_100)
        if let channels = rendered.floatChannelData {
            for frame in 0..<Int(rendered.frameLength) {
                #expect(channels[0][frame] == 0)
            }
        }
        #expect(throws: AudioContextError.offlineRenderBufferTooLarge) {
            _ = try context.renderOffline(1025)
        }
    }

    @Test("stop leaves offline mode", .enabled(if: AudioTestEnvironment.supportsOfflineRendering))
    func stopLeavesOfflineMode() throws {
        let format = makeFormat(sampleRate: 44_100, channels: 2)
        let context = AudioContext(format: format, now: { 0 })
        try context.startOffline(format: format, maximumFrameCount: 1024)
        context.stop()
        #expect(!context.isRunning)
        #expect(!context.isOfflineRendering)
    }

    @Test("attach is idempotent")
    func attachIsIdempotent() {
        let context = AudioContext(now: { 0 })
        let node = AVAudioMixerNode()
        context.attach(node)
        context.attach(node)
        #expect(context.engine.attachedNodes.contains(node))
    }

    @Test("error descriptions")
    func errorDescriptions() {
        #expect(AudioContextError.audioHardwareUnavailable.errorDescription != nil)
        #expect(AudioContextError.invalidAudioFormat.errorDescription != nil)
        #expect(AudioContextError.engineStartFailed("reason").errorDescription?.contains("reason") == true)
        #expect(AudioContextError.manualRenderingUnavailable.errorDescription != nil)
        #expect(AudioContextError.offlineRenderBufferTooLarge.errorDescription != nil)
        #expect(AudioContextError.offlineRenderFailed(1).errorDescription != nil)
    }
}
