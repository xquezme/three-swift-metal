import AVFoundation
import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// The distance attenuation model used by positional audio.
public enum AudioDistanceModel: String, Sendable, Hashable, CaseIterable {
    /// Volume decreases linearly between the reference and maximum distances.
    case linear

    /// Volume decreases inversely with distance from the reference distance.
    case inverse

    /// Volume decreases exponentially from the reference distance.
    case exponential

    init(_ model: AVAudioEnvironmentDistanceAttenuationModel) {
        switch model {
        case .linear:
            self = .linear
        case .inverse:
            self = .inverse
        case .exponential:
            self = .exponential
        @unknown default:
            self = .inverse
        }
    }

    var avModel: AVAudioEnvironmentDistanceAttenuationModel {
        switch self {
        case .linear:
            return .linear
        case .inverse:
            return .inverse
        case .exponential:
            return .exponential
        }
    }
}

/// A positional audio object that is spatialized with an `AVAudioEnvironmentNode`.
///
/// ```js
/// const listener = new THREE.AudioListener();
/// const sound = new THREE.PositionalAudio( listener );
/// sound.setBuffer( buffer );
/// sound.setRefDistance( 20 );
/// sound.play();
/// ```
///
/// ```swift
/// let listener = AudioListener()
/// let sound = PositionalAudio(listener)
/// sound.setBuffer(buffer)
/// sound.setRefDistance(20)
/// sound.play()
/// ```
@MainActor
open class PositionalAudio: Audio {
    /// The environment node that spatializes the audio source.
    public let panner: AVAudioEnvironmentNode

    /// The inner angle of the directional cone, in degrees.
    ///
    /// AVAudioEnvironmentNode has no cone model; the value is retained for API parity.
    public private(set) var coneInnerAngle: CGFloat = 360

    /// The outer angle of the directional cone, in degrees.
    ///
    /// AVAudioEnvironmentNode has no cone model; the value is retained for API parity.
    public private(set) var coneOuterAngle: CGFloat = 360

    /// The gain outside the directional cone.
    ///
    /// AVAudioEnvironmentNode has no cone model; the value is retained for API parity.
    public private(set) var coneOuterGain: CGFloat = 0

    /// Creates a positional audio object with a standalone listener.
    public required convenience init() {
        self.init(AudioListener())
    }

    /// Creates a positional audio object attached to the given listener.
    public required init(_ listener: AudioListener) {
        let context = listener.context
        self.panner = context.makeEnvironmentNode()
        super.init(listener)
        panner.renderingAlgorithm = .HRTF
        let attenuation = panner.distanceAttenuationParameters
        attenuation.distanceAttenuationModel = .inverse
        attenuation.referenceDistance = 1
        attenuation.maximumDistance = 10_000
        attenuation.rolloffFactor = 1
        context.connect(panner, to: gain)
        listener.registerPanner(panner)
    }

    /// Connects the source through the filters to the positional panner and gain.
    @discardableResult
    open override func connect() -> Self {
        super.connect()
        context.connect(panner, to: gain)
        if let mixing = source as? AVAudioMixing {
            mixing.renderingAlgorithm = .HRTF
            applyPosition(to: mixing)
        }
        return self
    }

    /// Disconnects the panner from the gain node.
    @discardableResult
    open override func disconnect() -> Self {
        super.disconnect()
        context.disconnectOutput(panner)
        return self
    }

    /// Returns the positional panner node.
    open override func getOutput() -> AVAudioEnvironmentNode {
        panner
    }

    /// Returns the current reference distance.
    public func getRefDistance() -> CGFloat {
        CGFloat(panner.distanceAttenuationParameters.referenceDistance)
    }

    /// Sets the reference distance at which volume reduction starts.
    @discardableResult
    public func setRefDistance(_ value: CGFloat) -> Self {
        panner.distanceAttenuationParameters.referenceDistance = Float(value)
        return self
    }

    /// Returns the current rolloff factor.
    public func getRolloffFactor() -> CGFloat {
        CGFloat(panner.distanceAttenuationParameters.rolloffFactor)
    }

    /// Sets how quickly volume is reduced as the source moves away from the listener.
    @discardableResult
    public func setRolloffFactor(_ value: CGFloat) -> Self {
        panner.distanceAttenuationParameters.rolloffFactor = Float(value)
        return self
    }

    /// Returns the current distance model.
    public func getDistanceModel() -> AudioDistanceModel {
        AudioDistanceModel(panner.distanceAttenuationParameters.distanceAttenuationModel)
    }

    /// Sets the distance attenuation model.
    @discardableResult
    public func setDistanceModel(_ value: AudioDistanceModel) -> Self {
        panner.distanceAttenuationParameters.distanceAttenuationModel = value.avModel
        return self
    }

    /// Returns the current maximum distance.
    public func getMaxDistance() -> CGFloat {
        CGFloat(panner.distanceAttenuationParameters.maximumDistance)
    }

    /// Sets the maximum distance after which volume is not reduced further.
    @discardableResult
    public func setMaxDistance(_ value: CGFloat) -> Self {
        panner.distanceAttenuationParameters.maximumDistance = Float(value)
        return self
    }

    /// Sets the directional cone in which the audio can be heard.
    @discardableResult
    public func setDirectionalCone(
        _ coneInnerAngle: CGFloat,
        _ coneOuterAngle: CGFloat,
        _ coneOuterGain: CGFloat,
    ) -> Self {
        self.coneInnerAngle = coneInnerAngle
        self.coneOuterAngle = coneOuterAngle
        self.coneOuterGain = coneOuterGain
        return self
    }

    /// Returns the stored inner cone angle in degrees.
    public func getConeInnerAngle() -> CGFloat {
        coneInnerAngle
    }

    /// Returns the stored outer cone angle in degrees.
    public func getConeOuterAngle() -> CGFloat {
        coneOuterAngle
    }

    /// Returns the stored gain outside the cone.
    public func getConeOuterGain() -> CGFloat {
        coneOuterGain
    }

    /// Updates the source position in the audio environment.
    ///
    /// Position updates are skipped while playback is controlled and not playing.
    open override func updateMatrixWorld(_ force: Bool = false) {
        super.updateMatrixWorld(force)
        if hasPlaybackControl && !isPlaying { return }
        guard let mixing = source as? AVAudioMixing else { return }
        mixing.renderingAlgorithm = .HRTF
        applyPosition(to: mixing)
    }

    private func applyPosition(to mixing: AVAudioMixing) {
        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3()
        matrixWorld.decompose(&position, &quaternion, &scale)
        mixing.position = AVAudio3DPoint(x: Float(position.x), y: Float(position.y), z: Float(position.z))
    }
}
