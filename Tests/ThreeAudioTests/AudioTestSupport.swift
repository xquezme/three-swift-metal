import AVFoundation
import CoreGraphics
import Foundation
import Testing
import ThreeAudio
import ThreeCore

@MainActor
final class TestClock {
    var now: CGFloat = 0
}

enum AudioTestEnvironment {
    static let supportsOfflineRendering: Bool = {
        let engine = AVAudioEngine()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2) else {
            return false
        }
        do {
            try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 1024)
            engine.prepare()
            try engine.start()
            engine.stop()
            engine.disableManualRenderingMode()
            return true
        } catch {
            return false
        }
    }()
}

@MainActor
@discardableResult
func makeAudioContext(
    format: AVAudioFormat? = nil,
    now: @escaping @MainActor () -> CGFloat = { 0 },
) -> AudioContext {
    let context = AudioContext(format: format, now: now)
    AudioContext.setContext(context)
    return context
}

func makeFormat(
    sampleRate: Double = 44_100,
    channels: AVAudioChannelCount = 1,
) -> AVAudioFormat {
    AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: channels)!
}

func makeSineBuffer(
    sampleRate: Double = 44_100,
    channels: AVAudioChannelCount = 1,
    frameCount: AVAudioFrameCount = 1024,
    frequency: Double = 440,
    amplitude: CGFloat = 0.5,
) -> AVAudioPCMBuffer {
    let format = makeFormat(sampleRate: sampleRate, channels: channels)
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
    buffer.frameLength = frameCount
    if let channelData = buffer.floatChannelData {
        for channel in 0..<Int(channels) {
            for frame in 0..<Int(frameCount) {
                let phase = 2 * Double.pi * frequency * Double(frame) / sampleRate
                channelData[channel][frame] = Float(amplitude * CGFloat(sin(phase)))
            }
        }
    }
    return buffer
}

func makeSilenceBuffer(
    sampleRate: Double = 44_100,
    channels: AVAudioChannelCount = 1,
    frameCount: AVAudioFrameCount = 1024,
) -> AVAudioPCMBuffer {
    let format = makeFormat(sampleRate: sampleRate, channels: channels)
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
    buffer.frameLength = frameCount
    return buffer
}

func expectClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-5) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
