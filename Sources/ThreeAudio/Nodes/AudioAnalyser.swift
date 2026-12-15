import AVFoundation
import CoreGraphics
import Foundation

/// Analyses the output of an `Audio` source.
///
/// ```js
/// const listener = new THREE.AudioListener();
/// const sound = new THREE.Audio( listener );
/// sound.setBuffer( buffer );
/// const analyser = new THREE.AudioAnalyser( sound, 32 );
/// const data = analyser.getAverageFrequency();
/// ```
///
/// ```swift
/// let listener = AudioListener()
/// let sound = Audio(listener)
/// sound.setBuffer(buffer)
/// let analyser = AudioAnalyser(sound, 32)
/// let data = analyser.getAverageFrequency()
/// ```
@MainActor
public final class AudioAnalyser {
    /// The analysis node used to compute frequency and time-domain data.
    public let analyser: AnalyserNode

    /// The byte frequency data buffer, sized to `frequencyBinCount`.
    public var data: [UInt8]

    private let audio: Audio
    private var tapInstalled = false

    /// Creates an analyser for the given audio source.
    ///
    /// - Parameters:
    ///   - audio: The audio source to analyze.
    ///   - fftSize: The FFT window size in samples. Defaults to 2048.
    public init(_ audio: Audio, _ fftSize: Int = 2048) {
        self.audio = audio
        self.analyser = AnalyserNode(fftSize: fftSize)
        self.data = [UInt8](repeating: 0, count: fftSize / 2)
    }

    /// The FFT window size in samples.
    public var fftSize: Int {
        get { analyser.fftSize }
        set {
            analyser.fftSize = newValue
            data = [UInt8](repeating: 0, count: analyser.frequencyBinCount)
        }
    }

    /// Half the FFT size, matching the number of frequency bins.
    public var frequencyBinCount: Int {
        analyser.frequencyBinCount
    }

    /// The smoothing factor applied between consecutive frequency analyses.
    public var smoothingTimeConstant: CGFloat {
        get { analyser.smoothingTimeConstant }
        set { analyser.smoothingTimeConstant = newValue }
    }

    /// The minimum decibel value used when converting frequency data to bytes.
    public var minDecibels: CGFloat {
        get { analyser.minDecibels }
        set { analyser.minDecibels = newValue }
    }

    /// The maximum decibel value used when converting frequency data to bytes.
    public var maxDecibels: CGFloat {
        get { analyser.maxDecibels }
        set { analyser.maxDecibels = newValue }
    }

    /// Returns the byte frequency data of the audio.
    public func getFrequencyData() -> [UInt8] {
        installTapIfNeeded()
        if data.count != analyser.frequencyBinCount {
            data = [UInt8](repeating: 0, count: analyser.frequencyBinCount)
        }
        data = analyser.getByteFrequencyData()
        return data
    }

    /// Returns the average of the byte frequency data.
    public func getAverageFrequency() -> CGFloat {
        let data = getFrequencyData()
        guard !data.isEmpty else { return 0 }
        var value = 0
        for byte in data {
            value += Int(byte)
        }
        return CGFloat(value) / CGFloat(data.count)
    }

    /// Returns the byte frequency data, matching the Web Audio analysis method name.
    public func getByteFrequencyData() -> [UInt8] {
        getFrequencyData()
    }

    /// Returns floating-point frequency data in decibels.
    public func getFloatFrequencyData() -> [CGFloat] {
        analyser.getFloatFrequencyData()
    }

    /// Returns the most recent time-domain samples.
    public func getTimeDomainData() -> [CGFloat] {
        analyser.getFloatTimeDomainData()
    }

    /// Returns byte time-domain data.
    public func getByteTimeDomainData() -> [UInt8] {
        analyser.getByteTimeDomainData()
    }

    /// Processes a PCM buffer directly for offline analysis.
    public func process(_ buffer: AVAudioPCMBuffer) {
        analyser.process(buffer)
    }

    /// Processes mono samples directly for offline analysis.
    public func process(_ samples: [CGFloat], sampleRate: Double = 44_100) {
        analyser.process(samples, sampleRate: sampleRate)
    }

    private func installTapIfNeeded() {
        guard !tapInstalled, audio.context.isRunning, !audio.context.isOfflineRendering else {
            return
        }
        let node = audio.getOutput()
        node.installTap(onBus: 0, bufferSize: 1024, format: nil) { [weak self] buffer, _ in
            guard let samples = AudioPCM.monoSamples(from: buffer) else { return }
            let sampleRate = buffer.format.sampleRate
            Task { @MainActor [weak self] in
                self?.analyser.process(samples, sampleRate: sampleRate)
            }
        }
        tapInstalled = true
    }
}
