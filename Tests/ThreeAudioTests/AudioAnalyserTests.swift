import AVFoundation
import CoreGraphics
import Foundation
import Testing
import ThreeAudio
import ThreeCore

@MainActor
@Suite("AudioAnalyser", .serialized)
struct AudioAnalyserTests {
    @Test("defaults")
    func defaults() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let audio = Audio(listener)
        let analyser = AudioAnalyser(audio)
        #expect(analyser.analyser.fftSize == 2048)
        #expect(analyser.frequencyBinCount == 1024)
        #expect(analyser.data.count == 1024)
        #expect(analyser.fftSize == 2048)
        #expect(analyser.smoothingTimeConstant == 0.8)
        #expect(analyser.minDecibels == -100)
        #expect(analyser.maxDecibels == -30)
        #expect(analyser.getFrequencyData().count == 1024)
        #expect(analyser.data.allSatisfy { $0 == 0 })
        #expect(analyser.getAverageFrequency() == 0)
        #expect(analyser.getTimeDomainData().count == 2048)
        #expect(analyser.getByteTimeDomainData().count == 2048)
        #expect(analyser.getFloatFrequencyData().count == 1024)
    }

    @Test("custom fft size")
    func customFFTSize() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let audio = Audio(listener)
        let analyser = AudioAnalyser(audio, 256)
        #expect(analyser.fftSize == 256)
        #expect(analyser.analyser.fftSize == 256)
        #expect(analyser.frequencyBinCount == 128)
        #expect(analyser.data.count == 128)

        analyser.fftSize = 64
        #expect(analyser.fftSize == 64)
        #expect(analyser.frequencyBinCount == 32)
        #expect(analyser.data.count == 32)
        #expect(analyser.getFrequencyData().count == 32)
    }

    @Test("frequency analysis of a sine buffer")
    func frequencyAnalysisOfSineBuffer() throws {
        _ = makeAudioContext()
        let listener = AudioListener()
        let audio = Audio(listener)
        let analyser = AudioAnalyser(audio, 1024)
        analyser.smoothingTimeConstant = 0
        analyser.maxDecibels = 0

        let buffer = makeSineBuffer(
            sampleRate: 44_100,
            channels: 1,
            frameCount: 4096,
            frequency: 440,
            amplitude: 0.5,
        )
        analyser.process(buffer)

        let data = analyser.getFrequencyData()
        #expect(data.count == 1024 / 2)
        #expect(analyser.data.count == 1024 / 2)
        let peakIndex = try #require(data.indices.max { data[$0] < data[$1] })
        #expect((9...11).contains(peakIndex))
        #expect(data[peakIndex] > 0)
        #expect(analyser.getAverageFrequency() > 0)

        let floatData = analyser.getFloatFrequencyData()
        #expect(floatData.count == 1024 / 2)
        let maxDecibels = floatData.max() ?? -CGFloat.infinity
        #expect(maxDecibels > -10 && maxDecibels < -2)

        let byteData = analyser.getByteFrequencyData()
        #expect(byteData == data)
        let timeDomain = analyser.getTimeDomainData()
        #expect(timeDomain.count == 1024)
        #expect(timeDomain.contains { abs($0) > 0.01 })
    }

    @Test("time domain byte mapping")
    func timeDomainByteMapping() {
        let node = AnalyserNode(fftSize: 32)
        node.process([0, 0.5, -0.5, 1, -1], sampleRate: 44_100)
        let samples = node.getFloatTimeDomainData()
        #expect(samples.count == 32)
        expectClose(samples[27], 0)
        expectClose(samples[28], 0.5)
        expectClose(samples[29], -0.5)
        expectClose(samples[30], 1)
        expectClose(samples[31], -1)

        let bytes = node.getByteTimeDomainData()
        #expect(bytes[27] == 128)
        #expect(bytes[28] == 192)
        #expect(bytes[29] == 64)
        #expect(bytes[30] == 255)
        #expect(bytes[31] == 0)
    }

    @Test("frequency byte range")
    func frequencyByteRange() {
        let node = AnalyserNode(fftSize: 64)
        node.smoothingTimeConstant = 0
        node.minDecibels = -120
        node.maxDecibels = 0
        node.process((0..<256).map { sin(2 * CGFloat.pi * 8 * CGFloat($0) / 64) })
        let bytes = node.getByteFrequencyData()
        #expect(bytes.count == 32)
        #expect(bytes.contains { $0 > 0 })
        #expect(bytes.allSatisfy { $0 <= 255 })

        node.maxDecibels = -120
        node.minDecibels = -120
        #expect(node.getByteFrequencyData().allSatisfy { $0 == 0 })
    }

    @Test("smoothing retains prior magnitudes")
    func smoothingRetainsPriorMagnitudes() {
        let node = AnalyserNode(fftSize: 64)
        node.smoothingTimeConstant = 0
        node.process((0..<256).map { sin(2 * CGFloat.pi * 8 * CGFloat($0) / 64) })
        let immediate = node.getFloatFrequencyData()

        node.smoothingTimeConstant = 1
        node.process([CGFloat](repeating: 0, count: 64))
        let smoothed = node.getFloatFrequencyData()
        #expect(smoothed == immediate)
    }

    @Test("fft size change preserves latest samples")
    func fftSizeChangePreservesLatestSamples() {
        let node = AnalyserNode(fftSize: 32)
        node.process((0..<32).map { CGFloat($0) })
        node.fftSize = 64
        let samples = node.getFloatTimeDomainData()
        #expect(samples.count == 64)
        #expect(samples[0] == 0)
        expectClose(samples[32], 0)
        expectClose(samples[63], 31)
        node.fftSize = 32
        let shrunk = node.getFloatTimeDomainData()
        #expect(shrunk.count == 32)
        expectClose(shrunk[0], 0)
        expectClose(shrunk[31], 31)
    }

    @Test("offline rendered audio is analysed", .enabled(if: AudioTestEnvironment.supportsOfflineRendering))
    func offlineRenderedAudioIsAnalysed() throws {
        let format = try #require(AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1))
        let context = makeAudioContext(format: format)
        let listener = AudioListener()
        let audio = Audio(listener)
        try context.startOffline(format: format, maximumFrameCount: 4096)
        defer { context.stop() }

        audio.setBuffer(
            makeSineBuffer(
                sampleRate: 44_100,
                channels: 1,
                frameCount: 44_100,
                frequency: 440,
                amplitude: 0.5,
            )
        )
        let analyser = AudioAnalyser(audio, 1024)
        analyser.smoothingTimeConstant = 0
        analyser.maxDecibels = 0
        audio.play()

        var lastBuffer: AVAudioPCMBuffer?
        var signalDetected = false
        for _ in 0..<4 {
            let rendered = try context.renderOffline(4096)
            if let channels = rendered.floatChannelData {
                for frame in 0..<Int(rendered.frameLength) where abs(channels[0][frame]) > 0.01 {
                    signalDetected = true
                    break
                }
            }
            lastBuffer = rendered
        }
        #expect(signalDetected)
        audio.stop()
        if let lastBuffer {
            analyser.process(lastBuffer)
        }
        let data = analyser.getFrequencyData()
        let peak = data.indices.max { data[$0] < data[$1] } ?? 0
        #expect((9...11).contains(peak))
    }
}
