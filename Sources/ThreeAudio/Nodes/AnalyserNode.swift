import AVFoundation
import Accelerate
import CoreGraphics
import Foundation

/// An analysis node that provides FFT frequency and time-domain data for PCM audio.
///
/// The node mirrors the Web Audio `AnalyserNode` surface with an Accelerate vDSP FFT.
/// Feed it live audio through `AudioAnalyser` or offline PCM buffers through `process(_:)`.
///
/// ```js
/// const analyser = audioContext.createAnalyser();
/// analyser.fftSize = 1024;
/// analyser.getByteFrequencyData( data );
/// ```
///
/// ```swift
/// let analyser = AnalyserNode(fftSize: 1024)
/// analyser.process(buffer)
/// let data = analyser.getByteFrequencyData()
/// ```
@MainActor
public final class AnalyserNode {
    private var _fftSize: Int

    /// The FFT window size in samples. Must be a power of two between 32 and 32768.
    public var fftSize: Int {
        get { _fftSize }
        set {
            precondition(Self.isValidFFTSize(newValue), "fftSize must be a power of two between 32 and 32768")
            guard newValue != _fftSize else { return }
            _fftSize = newValue
            timeDomainSamples = Self.resizedHistory(timeDomainSamples, to: newValue)
            smoothedMagnitudes = [CGFloat](repeating: 0, count: newValue / 2)
        }
    }

    /// Half the FFT size, matching the number of frequency bins.
    public var frequencyBinCount: Int {
        _fftSize / 2
    }

    private var _smoothingTimeConstant: CGFloat = 0.8

    /// The smoothing factor applied between consecutive frequency analyses, clamped to 0...1.
    public var smoothingTimeConstant: CGFloat {
        get { _smoothingTimeConstant }
        set { _smoothingTimeConstant = min(max(newValue, 0), 1) }
    }

    /// The minimum decibel value used when converting frequency data to bytes.
    public var minDecibels: CGFloat = -100

    /// The maximum decibel value used when converting frequency data to bytes.
    public var maxDecibels: CGFloat = -30

    /// The sample rate of the most recently processed audio.
    public private(set) var sampleRate: Double = 44_100

    private var timeDomainSamples: [CGFloat]
    private var smoothedMagnitudes: [CGFloat]

    /// Creates an analysis node with the given FFT size.
    public init(fftSize: Int = 2048) {
        precondition(Self.isValidFFTSize(fftSize), "fftSize must be a power of two between 32 and 32768")
        self._fftSize = fftSize
        self.timeDomainSamples = [CGFloat](repeating: 0, count: fftSize)
        self.smoothedMagnitudes = [CGFloat](repeating: 0, count: fftSize / 2)
    }

    /// Processes a PCM buffer, mixing its channels to mono for analysis.
    public func process(_ buffer: AVAudioPCMBuffer) {
        guard buffer.format.sampleRate > 0, buffer.format.channelCount > 0 else { return }
        sampleRate = buffer.format.sampleRate
        guard let samples = AudioPCM.monoSamples(from: buffer) else { return }
        process(samples, sampleRate: buffer.format.sampleRate)
    }

    /// Processes mono samples for analysis.
    ///
    /// - Parameters:
    ///   - samples: Mono samples in the range -1...1.
    ///   - sampleRate: The sample rate of the samples.
    public func process(_ samples: [CGFloat], sampleRate: Double = 44_100) {
        guard sampleRate > 0 else { return }
        self.sampleRate = sampleRate
        guard !samples.isEmpty else { return }
        let size = _fftSize
        if samples.count >= size {
            timeDomainSamples = Array(samples.suffix(size))
        } else {
            timeDomainSamples.removeFirst(samples.count)
            timeDomainSamples.append(contentsOf: samples)
        }
    }

    /// Returns byte frequency data using the configured decibel range.
    public func getByteFrequencyData() -> [UInt8] {
        let magnitudes = updatedSmoothedMagnitudes()
        let range = maxDecibels - minDecibels
        guard range > 0 else {
            return [UInt8](repeating: 0, count: frequencyBinCount)
        }
        return magnitudes.map { magnitude in
            let decibels = 20 * log10(max(magnitude, 1e-12))
            let normalized = min(max((decibels - minDecibels) / range, 0), 1)
            return UInt8(clamping: Int((normalized * 255).rounded()))
        }
    }

    /// Returns floating-point frequency data in decibels.
    public func getFloatFrequencyData() -> [CGFloat] {
        updatedSmoothedMagnitudes().map { magnitude in
            20 * log10(max(magnitude, 1e-12))
        }
    }

    /// Returns byte time-domain data mapped from -1...1 to 0...255.
    public func getByteTimeDomainData() -> [UInt8] {
        timeDomainSamples.map { sample in
            let clamped = min(max(sample, -1), 1)
            return UInt8(clamping: Int(((clamped + 1) * 128).rounded()))
        }
    }

    /// Returns the most recent time-domain samples.
    public func getFloatTimeDomainData() -> [CGFloat] {
        timeDomainSamples
    }

    private func updatedSmoothedMagnitudes() -> [CGFloat] {
        let magnitudes = AudioFFT.magnitudes(samples: timeDomainSamples)
        guard magnitudes.count == smoothedMagnitudes.count else {
            return magnitudes
        }
        let smoothing = _smoothingTimeConstant
        let currentWeight = 1 - smoothing
        for index in magnitudes.indices {
            smoothedMagnitudes[index] = smoothing * smoothedMagnitudes[index] + currentWeight * magnitudes[index]
        }
        return smoothedMagnitudes
    }

    private static func isValidFFTSize(_ value: Int) -> Bool {
        value >= 32 && value <= 32_768 && (value & (value - 1)) == 0
    }

    private static func resizedHistory(_ samples: [CGFloat], to size: Int) -> [CGFloat] {
        if samples.count == size { return samples }
        if samples.count > size { return Array(samples.suffix(size)) }
        return [CGFloat](repeating: 0, count: size - samples.count) + samples
    }
}

enum AudioFFT {
    static func magnitudes(samples: [CGFloat]) -> [CGFloat] {
        let count = samples.count
        guard count >= 2, (count & (count - 1)) == 0 else { return [] }
        let half = count / 2
        let window = vDSP.window(
            ofType: Float.self,
            usingSequence: .hanningDenormalized,
            count: count,
            isHalfWindow: false,
        )
        let floatSamples = samples.map { Float($0) }
        var windowed = [Float](repeating: 0, count: count)
        vDSP.multiply(floatSamples, window, result: &windowed)

        var real = [Float](repeating: 0, count: half)
        var imaginary = [Float](repeating: 0, count: half)
        var magnitudes = [Float](repeating: 0, count: half)
        let log2n = vDSP_Length(log2(Double(count)))
        guard let setup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else {
            return [CGFloat](repeating: 0, count: half)
        }
        defer { vDSP_destroy_fftsetup(setup) }

        real.withUnsafeMutableBufferPointer { realBuffer in
            imaginary.withUnsafeMutableBufferPointer { imaginaryBuffer in
                var split = DSPSplitComplex(
                    realp: realBuffer.baseAddress!,
                    imagp: imaginaryBuffer.baseAddress!,
                )
                windowed.withUnsafeBytes { rawBuffer in
                    let complex = rawBuffer.bindMemory(to: DSPComplex.self)
                    vDSP_ctoz(complex.baseAddress!, 2, &split, 1, vDSP_Length(half))
                }
                vDSP_fft_zrip(setup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
                vDSP_zvmags(&split, 1, &magnitudes, 1, vDSP_Length(half))
            }
        }

        let scale = 2 / Float(count)
        return magnitudes.map { value in
            CGFloat(sqrt(max(value, 0)) * scale)
        }
    }
}
