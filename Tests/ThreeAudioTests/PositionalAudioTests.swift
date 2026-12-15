import AVFoundation
import CoreGraphics
import Foundation
import Testing
import ThreeAudio
import ThreeCore
import ThreeMath

@MainActor
@Suite("PositionalAudio", .serialized)
struct PositionalAudioTests {
    @Test("Extending")
    func extending() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)
        let base: Audio = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("defaults")
    func defaults() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)
        #expect(object.type == "Audio")
        #expect(object.getOutput() === object.panner)
        let output: AVAudioEnvironmentNode = object.getOutput()
        #expect(output === object.panner)
        #expect(object.panner.renderingAlgorithm == .HRTF)
        #expect(object.getRefDistance() == 1)
        #expect(object.getRolloffFactor() == 1)
        #expect(object.getMaxDistance() == 10_000)
        #expect(object.getDistanceModel() == .inverse)
        #expect(object.coneInnerAngle == 360)
        #expect(object.coneOuterAngle == 360)
        #expect(object.coneOuterGain == 0)
        #expect(object.getConeInnerAngle() == 360)
        #expect(object.getConeOuterAngle() == 360)
        #expect(object.getConeOuterGain() == 0)
    }

    @Test("panner properties")
    func pannerProperties() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)

        object.setRefDistance(20)
        #expect(object.getRefDistance() == 20)
        #expect(object.panner.distanceAttenuationParameters.referenceDistance == 20)

        object.setRolloffFactor(2.5)
        #expect(object.getRolloffFactor() == 2.5)
        #expect(object.panner.distanceAttenuationParameters.rolloffFactor == 2.5)

        object.setMaxDistance(500)
        #expect(object.getMaxDistance() == 500)
        #expect(object.panner.distanceAttenuationParameters.maximumDistance == 500)

        object.setDistanceModel(.linear)
        #expect(object.getDistanceModel() == .linear)
        #expect(object.panner.distanceAttenuationParameters.distanceAttenuationModel == .linear)
        object.setDistanceModel(.exponential)
        #expect(object.getDistanceModel() == .exponential)
        object.setDistanceModel(.inverse)
        #expect(object.getDistanceModel() == .inverse)

        object.setDirectionalCone(90, 180, 0.5)
        #expect(object.coneInnerAngle == 90)
        #expect(object.coneOuterAngle == 180)
        #expect(object.coneOuterGain == 0.5)
        #expect(object.getConeInnerAngle() == 90)
        #expect(object.getConeOuterAngle() == 180)
        #expect(object.getConeOuterGain() == 0.5)
    }

    @Test("connect and disconnect")
    func connectAndDisconnect() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)
        let buffer = makeSineBuffer(frameCount: 256)
        object.setBuffer(buffer)
        object.play()
        #expect(object.isPlaying)
        object.connect()
        object.disconnect()
        object.connect()
        #expect(object.isPlaying)
        object.stop()
        #expect(!object.isPlaying)
    }

    @Test("updateMatrixWorld updates source position")
    func updateMatrixWorldUpdatesSourcePosition() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)
        object.setBuffer(makeSineBuffer(frameCount: 1024))
        object.play()
        let player = object.source as? AVAudioPlayerNode
        #expect(player != nil)

        object.position.set(2, 3, 4)
        object.updateMatrixWorld(true)
        #expect(player?.renderingAlgorithm == .HRTF)
        if let position = player?.position {
            expectClose(position.x, 2)
            expectClose(position.y, 3)
            expectClose(position.z, 4)
        }
        object.stop()
    }

    @Test("listener transform propagates to panner")
    func listenerTransformPropagatesToPanner() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)
        listener.position.set(1, 2, 3)
        listener.quaternion.setFromAxisAngle(Vector3(0, 1, 0), CGFloat.pi / 2)
        listener.updateMatrixWorld(true)

        let position = object.panner.listenerPosition
        expectClose(position.x, 1)
        expectClose(position.y, 2)
        expectClose(position.z, 3)
        let orientation = object.panner.listenerVectorOrientation
        expectClose(orientation.forward.x, -1)
        expectClose(orientation.forward.y, 0)
        expectClose(orientation.forward.z, 0)
        expectClose(orientation.up.x, 0)
        expectClose(orientation.up.y, 1)
        expectClose(orientation.up.z, 0)
    }

    @Test("copy and clone")
    func copyAndClone() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = PositionalAudio(listener)
        let buffer = makeSineBuffer(frameCount: 256)
        object.setBuffer(buffer)
        object.name = "positional"
        object.setRefDistance(20)
        object.setDirectionalCone(45, 90, 0.25)

        let clone = object.clone()
        #expect(clone !== object)
        #expect(clone.type == "Audio")
        #expect(clone.buffer === buffer)
        #expect(clone.name == "positional")
        #expect(clone.getRefDistance() == 1)
        #expect(clone.coneInnerAngle == 360)
    }
}
