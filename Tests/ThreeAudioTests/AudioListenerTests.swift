import AVFoundation
import Foundation
import Testing
import ThreeAudio
import ThreeCore
import ThreeMath

@MainActor
@Suite("AudioListener", .serialized)
struct AudioListenerTests {
    @Test("Extending")
    func extending() {
        _ = makeAudioContext()
        let object = AudioListener()
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        _ = makeAudioContext()
        let object = AudioListener()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        _ = makeAudioContext()
        let object = AudioListener()
        #expect(object.type == "AudioListener")
    }

    @Test("defaults")
    func defaults() {
        let context = makeAudioContext()
        let listener = AudioListener()
        #expect(listener.context === context)
        #expect(listener.getInput() === listener.gain)
        #expect(listener.getFilter() == nil)
        #expect(listener.timeDelta == 0)
        #expect(listener.getMasterVolume() == 1)
        #expect(listener.gain.engine === context.engine)
    }

    @Test("master volume")
    func masterVolume() {
        _ = makeAudioContext()
        let listener = AudioListener()
        listener.setMasterVolume(0.25)
        #expect(listener.getMasterVolume() == 0.25)
        listener.setMasterVolume(1)
        #expect(listener.getMasterVolume() == 1)
    }

    @Test("filters")
    func filters() {
        let context = makeAudioContext()
        let listener = AudioListener()
        let filter = AVAudioMixerNode()
        listener.setFilter(filter)
        #expect(listener.getFilter() === filter)
        #expect(context.engine.attachedNodes.contains(filter))

        listener.removeFilter()
        #expect(listener.getFilter() == nil)

        let replacement = AVAudioMixerNode()
        listener.setFilter(filter)
        listener.setFilter(replacement)
        #expect(listener.getFilter() === replacement)

        listener.removeFilter()
        #expect(listener.getFilter() == nil)
    }

    @Test("updateMatrixWorld updates timeDelta")
    func updateMatrixWorldUpdatesTimeDelta() {
        _ = makeAudioContext()
        let listener = AudioListener()
        listener.position.set(1, 2, 3)
        listener.updateMatrixWorld(true)
        #expect(listener.timeDelta >= 0)
        expectClose(listener.matrixWorld.elements[12], 1)
        expectClose(listener.matrixWorld.elements[13], 2)
        expectClose(listener.matrixWorld.elements[14], 3)
    }

    @Test("children and hierarchy")
    func childrenAndHierarchy() {
        _ = makeAudioContext()
        let root = Object3D()
        let listener = AudioListener()
        root.add(listener)
        root.position.set(5, 0, 0)
        listener.position.set(1, 0, 0)
        #expect(listener.parent === root)
        #expect(root.children.contains { $0 === listener })
        listener.updateMatrixWorld(true)
        expectClose(listener.getWorldPosition().x, 6)
    }
}
