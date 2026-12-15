import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWAudioListener)
@MainActor
public final class TSWAudioListener: TSWObject3D {
    private var listener: AudioListener { object as! AudioListener }
    public override init() {
        super.init(object: AudioListener())
    }
    @objc public func getMasterVolume() -> CGFloat { listener.getMasterVolume() }
    @objc(setMasterVolume:) public func setMasterVolume(_ value: CGFloat) { listener.setMasterVolume(value) }
}

@objc(TSWAudio)
@MainActor
public class TSWAudio: TSWObject3D {
    var audio: Audio { object as! Audio }
    public override init() {
        super.init(object: Audio())
    }
    init(audio: Audio) {
        super.init(object: audio)
    }
    @objc public var autoplay: Bool {
        get { audio.autoplay }
        set { audio.autoplay = newValue }
    }
    @objc public var detune: CGFloat {
        get { audio.detune }
        set { audio.detune = newValue }
    }
    @objc public var loop: Bool {
        get { audio.loop }
        set { audio.loop = newValue }
    }
    @objc public var loopStart: CGFloat {
        get { audio.loopStart }
        set { audio.loopStart = newValue }
    }
    @objc public var loopEnd: CGFloat {
        get { audio.loopEnd }
        set { audio.loopEnd = newValue }
    }
    @objc public var offset: CGFloat {
        get { audio.offset }
        set { audio.offset = newValue }
    }
    @objc public var playbackRate: CGFloat {
        get { audio.playbackRate }
        set { audio.playbackRate = newValue }
    }
    @objc public var volume: CGFloat {
        get { audio.volume }
        set { audio.volume = newValue }
    }
    @objc public var duration: CGFloat {
        get { audio.duration ?? 0 }
        set { audio.duration = newValue }
    }
    @objc public func play() { audio.play(0) }
    @objc public func pause() { audio.pause() }
    @objc public func stop() { audio.stop(0) }
    @objc public func getFilters() -> [AnyObject] { audio.getFilters() }
    @objc public func onEnded() { audio.onEnded() }
}

@objc(TSWPositionalAudio)
@MainActor
public final class TSWPositionalAudio: TSWAudio {
    private var positional: PositionalAudio { object as! PositionalAudio }
    public override init() {
        super.init(audio: PositionalAudio())
    }
    @objc public func getRefDistance() -> CGFloat { positional.getRefDistance() }
    @objc(setRefDistance:) public func setRefDistance(_ value: CGFloat) { positional.setRefDistance(value) }
    @objc public func getRolloffFactor() -> CGFloat { positional.getRolloffFactor() }
    @objc(setRolloffFactor:) public func setRolloffFactor(_ value: CGFloat) { positional.setRolloffFactor(value) }
    @objc public func getMaxDistance() -> CGFloat { positional.getMaxDistance() }
    @objc(setMaxDistance:) public func setMaxDistance(_ value: CGFloat) { positional.setMaxDistance(value) }
    @objc public func getConeInnerAngle() -> CGFloat { positional.getConeInnerAngle() }
    @objc public func getConeOuterAngle() -> CGFloat { positional.getConeOuterAngle() }
    @objc public func getConeOuterGain() -> CGFloat { positional.getConeOuterGain() }
    @objc(setDirectionalConeWithInnerAngle:outerAngle:outerGain:) public func setDirectionalCone(
        _ innerAngle: CGFloat,
        _ outerAngle: CGFloat,
        _ outerGain: CGFloat,
    ) {
        positional.setDirectionalCone(innerAngle, outerAngle, outerGain)
    }
}

@objc(TSWAudioAnalyser)
@MainActor
public final class TSWAudioAnalyser: NSObject {
    let analyser: AudioAnalyser
    @objc(initWithAudio:fftSize:)
    public init(audio: TSWAudio, fftSize: Int) {
        analyser = AudioAnalyser(audio.audio, fftSize)
        super.init()
    }
    @objc public var fftSize: Int {
        get { analyser.fftSize }
        set { analyser.fftSize = newValue }
    }
    @objc public var frequencyBinCount: Int { analyser.frequencyBinCount }
    @objc public var smoothingTimeConstant: CGFloat {
        get { analyser.smoothingTimeConstant }
        set { analyser.smoothingTimeConstant = newValue }
    }
    @objc public func getFrequencyData() -> [UInt8] { analyser.getFrequencyData() }
    @objc public func getAverageFrequency() -> CGFloat { analyser.getAverageFrequency() }
    @objc public func getByteFrequencyData() -> [UInt8] { analyser.getByteFrequencyData() }
    @objc public func getFloatFrequencyData() -> [CGFloat] { analyser.getFloatFrequencyData() }
    @objc public func getTimeDomainData() -> [CGFloat] { analyser.getTimeDomainData() }
}
