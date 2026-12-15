import AVFoundation
import Foundation
import Testing
import ThreeAudio
import ThreeCore

@MainActor
@Suite("Audio", .serialized)
struct AudioTests {
    @Test("Extending")
    func extending() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        #expect(object.type == "Audio")
    }

    @Test("defaults")
    func defaults() {
        let context = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        #expect(object.listener === listener)
        #expect(object.context === context)
        #expect(object.getOutput() === object.gain)
        #expect(object.autoplay == false)
        #expect(object.buffer == nil)
        #expect(object.detune == 0)
        #expect(object.loop == false)
        #expect(object.loopStart == 0)
        #expect(object.loopEnd == 0)
        #expect(object.offset == 0)
        #expect(object.duration == nil)
        #expect(object.playbackRate == 1)
        #expect(object.isPlaying == false)
        #expect(object.hasPlaybackControl == true)
        #expect(object.source == nil)
        #expect(object.sourceType == .empty)
        #expect(object.getFilters().isEmpty)
        #expect(object.getFilter() == nil)
        #expect(object.getVolume() == 1)
        #expect(object.volume == 1)
        #expect(object.getDetune() == 0)
        #expect(object.getPlaybackRate() == 1)
        #expect(object.getLoop() == false)
    }

    @Test("setBuffer updates source state")
    func setBufferUpdatesSourceState() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        let buffer = makeSineBuffer(frameCount: 256)
        object.setBuffer(buffer)
        #expect(object.buffer === buffer)
        #expect(object.sourceType == .buffer)
        #expect(!object.isPlaying)
    }

    @Test("autoplay starts playback")
    func autoplayStartsPlayback() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        object.autoplay = true
        object.setBuffer(makeSineBuffer(frameCount: 256))
        #expect(object.isPlaying)
        #expect(object.source as? AVAudioPlayerNode != nil)
        object.stop()
        #expect(!object.isPlaying)
    }

    @Test("playback state transitions")
    func playbackStateTransitions() {
        let clock = TestClock()
        _ = makeAudioContext(now: { clock.now })
        let listener = AudioListener()
        let object = Audio(listener)
        object.setBuffer(makeSineBuffer(frameCount: 44_100))
        object.play()
        #expect(object.isPlaying)
        #expect(object.hasPlaybackControl)
        #expect(object.source as? AVAudioPlayerNode != nil)
        let firstSource = object.source

        object.play()
        #expect(object.source === firstSource)
        #expect(object.isPlaying)

        clock.now = 0.25
        object.pause()
        #expect(!object.isPlaying)
        object.pause()
        #expect(!object.isPlaying)

        object.play()
        #expect(object.isPlaying)
        #expect(object.source !== firstSource)

        object.stop()
        #expect(!object.isPlaying)

        object.play()
        #expect(object.isPlaying)
        object.onEnded()
        #expect(!object.isPlaying)
    }

    @Test("volume loop rate and detune")
    func volumeLoopRateAndDetune() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        object.setVolume(0.25)
        #expect(object.getVolume() == 0.25)
        object.volume = 0.75
        #expect(object.getVolume() == 0.75)

        object.setLoop(true)
        #expect(object.getLoop())
        object.setLoopStart(0.25)
        object.setLoopEnd(0.5)
        #expect(object.loopStart == 0.25)
        #expect(object.loopEnd == 0.5)

        object.setPlaybackRate(1.5)
        #expect(object.getPlaybackRate() == 1.5)
        object.setDetune(100)
        #expect(object.getDetune() == 100)

        object.setBuffer(makeSineBuffer(frameCount: 512))
        object.play()
        object.setPlaybackRate(2)
        object.setDetune(50)
        object.setLoop(false)
        #expect(object.getPlaybackRate() == 2)
        #expect(object.getDetune() == 50)
        #expect(!object.getLoop())
        object.stop()
    }

    @Test("filters")
    func filters() {
        let context = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        let first = AVAudioMixerNode()
        let second = AVAudioMixerNode()
        context.attach(first)
        context.attach(second)

        object.setFilter(first)
        #expect(object.getFilter() === first)
        #expect(object.getFilters().count == 1)

        object.setFilters([first, second])
        #expect(object.getFilters().count == 2)

        object.setBuffer(makeSineBuffer(frameCount: 256))
        object.play()
        object.setFilter(second)
        #expect(object.getFilter() === second)
        #expect(object.getFilters().count == 1)
        object.setFilters()
        #expect(object.getFilters().isEmpty)
        #expect(object.getFilter() == nil)
        object.disconnect()
        object.connect()
        object.stop()
    }

    @Test("setNodeSource disables playback control")
    func setNodeSourceDisablesPlaybackControl() {
        let context = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        let node = AVAudioMixerNode()
        object.setNodeSource(node)
        #expect(object.source === node)
        #expect(object.hasPlaybackControl == false)
        #expect(object.sourceType == .audioNode)
        #expect(context.engine.attachedNodes.contains(node))

        #expect(object.getLoop() == false)
        object.setLoop(true)
        #expect(object.loop == false)
        object.setPlaybackRate(2)
        #expect(object.playbackRate == 1)
        object.play()
        #expect(!object.isPlaying)
        object.pause()
        object.stop()
    }

    @Test("copy and clone")
    func copyAndClone() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let object = Audio(listener)
        let buffer = makeSineBuffer(frameCount: 512)
        object.name = "sound"
        object.setBuffer(buffer)
        object.autoplay = true
        object.detune = 25
        object.loop = true
        object.loopStart = 0.1
        object.loopEnd = 0.2
        object.offset = 0.05
        object.duration = 0.5
        object.playbackRate = 1.25
        let filter = AVAudioMixerNode()
        object.setFilter(filter)
        let child = Object3D()
        child.name = "child"
        object.add(child)

        let copy = Audio(listener)
        copy.copy(object)
        #expect(copy !== object)
        #expect(copy.listener === listener)
        #expect(copy.name == "sound")
        #expect(copy.autoplay == true)
        #expect(copy.buffer === buffer)
        #expect(copy.detune == 25)
        #expect(copy.loop == true)
        #expect(copy.loopStart == 0.1)
        #expect(copy.loopEnd == 0.2)
        #expect(copy.offset == 0.05)
        #expect(copy.duration == 0.5)
        #expect(copy.playbackRate == 1.25)
        #expect(copy.hasPlaybackControl == true)
        #expect(copy.sourceType == .buffer)
        #expect(copy.getFilters().count == 1)
        #expect(copy.getFilter() === filter)
        #expect(copy.children.count == 1)

        let shallow = object.clone(false)
        #expect(shallow !== object)
        #expect(shallow.children.isEmpty)
        #expect(shallow.buffer === buffer)

        let clone = object.clone()
        #expect(clone !== object)
        #expect(clone.listener === listener)
        #expect(clone.name == "sound")
        #expect(clone.buffer === buffer)
        #expect(clone.duration == 0.5)
        #expect(clone.children.count == 1)
    }

    @Test("copy ignores non-buffer sources")
    func copyIgnoresNonBufferSources() {
        _ = makeAudioContext()
        let listener = AudioListener()
        let source = Audio(listener)
        source.setNodeSource(AVAudioMixerNode())
        source.name = "external"
        let buffer = makeSineBuffer(frameCount: 128)
        let target = Audio(listener)
        target.setBuffer(buffer)
        target.copy(source)
        #expect(target.name == "external")
        #expect(target.sourceType == .buffer)
        #expect(target.buffer === buffer)
    }
}
