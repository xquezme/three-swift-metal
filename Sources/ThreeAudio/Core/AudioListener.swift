import AVFoundation
import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// A virtual listener for positional and non-positional audio in the scene.
///
/// A listener is usually added as a child of the camera so the camera transform drives
/// the listening position and orientation. It is a required constructor argument for
/// `Audio` and `PositionalAudio`.
///
/// ```js
/// const listener = new THREE.AudioListener();
/// camera.add( listener );
/// ```
///
/// ```swift
/// let listener = AudioListener()
/// camera.add(listener)
/// ```
@MainActor
open class AudioListener: Object3D {
    /// The audio context shared with the listener's audio sources.
    public let context: AudioContext

    /// The mixer node used for master volume control.
    public let gain: AVAudioMixerNode

    /// The optional filter inserted between the gain node and the destination.
    public private(set) var filter: AVAudioNode?

    /// The time delta in seconds measured by the most recent `updateMatrixWorld(_:)` call.
    public private(set) var timeDelta: CGFloat = 0

    private let timer = ThreeCore.Timer()
    private var listenerPosition = Vector3()
    private var listenerForward = Vector3(0, 0, -1)
    private var listenerUp = Vector3(0, 1, 0)

    private struct WeakPanner {
        weak var node: AVAudioEnvironmentNode?
    }

    private var panners: [WeakPanner] = []

    /// Creates a listener connected to the shared audio context destination.
    public required init() {
        let context = AudioContext.getContext()
        self.context = context
        self.gain = context.makeMixerNode()
        super.init()
        type = "AudioListener"
        context.connect(gain, to: context.destination)
    }

    /// Returns the listener's input node.
    public func getInput() -> AVAudioMixerNode {
        gain
    }

    /// Removes the current filter from the listener.
    @discardableResult
    public func removeFilter() -> Self {
        if let filter {
            context.disconnectOutput(gain)
            context.disconnectOutput(filter)
            context.connect(gain, to: context.destination)
            self.filter = nil
        }
        return self
    }

    /// Returns the current listener filter.
    public func getFilter() -> AVAudioNode? {
        filter
    }

    /// Inserts a filter between the listener gain and the context destination.
    @discardableResult
    public func setFilter(_ value: AVAudioNode) -> Self {
        context.attach(value)
        if let filter {
            context.disconnectOutput(gain)
            context.disconnectOutput(filter)
        } else {
            context.disconnectOutput(gain)
        }
        filter = value
        context.connect(gain, to: value)
        context.connect(value, to: context.destination)
        return self
    }

    /// Returns the application master volume.
    public func getMasterVolume() -> CGFloat {
        CGFloat(gain.outputVolume)
    }

    /// Sets the application master volume, affecting all audio nodes in the scene.
    @discardableResult
    public func setMasterVolume(_ value: CGFloat) -> Self {
        gain.outputVolume = Float(value)
        return self
    }

    /// Updates the listener transform and applies it to registered positional panners.
    open override func updateMatrixWorld(_ force: Bool = false) {
        super.updateMatrixWorld(force)
        timer.update()
        timeDelta = timer.getDelta()

        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3()
        matrixWorld.decompose(&position, &quaternion, &scale)

        var forward = Vector3(0, 0, -1)
        forward.applyQuaternion(quaternion)
        var up = Vector3(0, 1, 0)
        up.applyQuaternion(quaternion)

        listenerPosition = position
        listenerForward = forward
        listenerUp = up

        panners.removeAll { $0.node == nil }
        for panner in panners {
            if let node = panner.node {
                applyListenerTransform(to: node)
            }
        }
    }

    func registerPanner(_ panner: AVAudioEnvironmentNode) {
        panners.removeAll { $0.node == nil || $0.node === panner }
        panners.append(WeakPanner(node: panner))
        applyListenerTransform(to: panner)
    }

    private func applyListenerTransform(to panner: AVAudioEnvironmentNode) {
        panner.listenerPosition = AVAudio3DPoint(
            x: Float(listenerPosition.x),
            y: Float(listenerPosition.y),
            z: Float(listenerPosition.z),
        )
        panner.listenerVectorOrientation = AVAudio3DVectorOrientation(
            forward: AVAudio3DVector(
                x: Float(listenerForward.x),
                y: Float(listenerForward.y),
                z: Float(listenerForward.z),
            ),
            up: AVAudio3DVector(x: Float(listenerUp.x), y: Float(listenerUp.y), z: Float(listenerUp.z)),
        )
    }
}
