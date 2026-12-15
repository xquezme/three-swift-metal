import AVFoundation
import CoreGraphics
import Foundation
import ThreeCore

/// The audio source types tracked by `Audio.sourceType`.
public enum AudioSourceType: String, Sendable, Hashable, CaseIterable {
    /// No source has been assigned.
    case empty

    /// The source is an external audio node assigned through `setNodeSource(_:)`.
    case audioNode

    /// The source is a browser media element.
    case mediaNode

    /// The source is a browser media stream.
    case mediaStreamNode

    /// The source is a PCM buffer assigned through `setBuffer(_:)`.
    case buffer
}

/// A non-positional audio object.
///
/// Playback is backed by `AVAudioPlayerNode` and `AVAudioPCMBuffer`. Call
/// `AudioContext.start()` before expecting audible output from the audio engine.
///
/// ```js
/// const listener = new THREE.AudioListener();
/// const sound = new THREE.Audio( listener );
/// sound.setBuffer( buffer );
/// sound.setLoop( true );
/// sound.setVolume( 0.5 );
/// sound.play();
/// ```
///
/// ```swift
/// let listener = AudioListener()
/// let sound = Audio(listener)
/// sound.setBuffer(buffer)
/// sound.setLoop(true)
/// sound.setVolume(0.5)
/// sound.play()
/// ```
@MainActor
open class Audio: Object3D {
    /// The global audio listener.
    public let listener: AudioListener

    /// The audio context.
    public let context: AudioContext

    /// The mixer node used for volume control.
    public let gain: AVAudioMixerNode

    /// Whether to start playback automatically when a buffer is assigned.
    public var autoplay = false

    /// The PCM buffer assigned through `setBuffer(_:)`.
    public var buffer: AVAudioPCMBuffer?

    /// The pitch modification in cents.
    public var detune: CGFloat = 0

    /// Whether the audio should loop.
    public var loop = false

    /// Where in the buffer the replay starts, in seconds.
    public var loopStart: CGFloat = 0

    /// Where in the buffer the replay stops, in seconds.
    public var loopEnd: CGFloat = 0

    /// An offset within the buffer at which playback begins, in seconds.
    public var offset: CGFloat = 0

    /// An optional duration override for playback, in seconds.
    public var duration: CGFloat?

    /// The playback speed.
    public var playbackRate: CGFloat = 1

    /// Whether the audio is currently playing.
    public private(set) var isPlaying = false

    /// Whether the audio supports playback control methods.
    public private(set) var hasPlaybackControl = true

    /// The current audio source node.
    public private(set) var source: AVAudioNode?

    /// The type of the current audio source.
    public private(set) var sourceType: AudioSourceType = .empty

    /// The filters inserted between the source and the output node.
    public private(set) var filters: [AVAudioNode] = []

    /// A convenience view of `getVolume()` and `setVolume(_:)`.
    public var volume: CGFloat {
        get { getVolume() }
        set { setVolume(newValue) }
    }

    private var _startedAt: CGFloat = 0
    private var _progress: CGFloat = 0
    private var _connected = false
    private var playbackGeneration = 0
    private var player: AVAudioPlayerNode?
    private var timePitch: AVAudioUnitTimePitch?
    private var connectionFormat: AVAudioFormat

    /// Creates an audio object with a standalone listener.
    public required convenience init() {
        self.init(AudioListener())
    }

    /// Creates an audio object attached to the given listener.
    public required init(_ listener: AudioListener) {
        self.listener = listener
        self.context = listener.context
        self.connectionFormat = listener.context.processingFormat
        self.gain = listener.context.makeMixerNode()
        super.init()
        type = "Audio"
        context.connect(gain, to: listener.getInput())
    }

    /// Returns the output audio node.
    open func getOutput() -> AVAudioNode {
        gain
    }

    /// Sets an external audio node as the source of this instance.
    ///
    /// `sourceType` becomes `.audioNode` and `hasPlaybackControl` becomes `false`.
    @discardableResult
    public func setNodeSource(_ audioNode: AVAudioNode) -> Self {
        playbackGeneration += 1
        player?.stop()
        if let source, source !== audioNode {
            context.disconnectOutput(source)
        }
        hasPlaybackControl = false
        sourceType = .audioNode
        source = audioNode
        context.attach(audioNode)
        connectionFormat = context.processingFormat
        _connected = false
        connect()
        return self
    }

    /// Sets a PCM buffer as the source of this instance.
    ///
    /// `sourceType` becomes `.buffer` and playback starts immediately when `autoplay` is enabled.
    @discardableResult
    public func setBuffer(_ audioBuffer: AVAudioPCMBuffer) -> Self {
        buffer = audioBuffer
        sourceType = .buffer
        if autoplay {
            play()
        }
        return self
    }

    /// Starts playback of the audio.
    ///
    /// - Parameter delay: The delay in seconds at which playback should start.
    /// - Returns: A reference to this instance.
    @discardableResult
    open func play(_ delay: CGFloat = 0) -> Self {
        if isPlaying {
            audioWarn("Audio: Audio is already playing.")
            return self
        }
        if !hasPlaybackControl {
            audioWarn("Audio: this Audio has no playback control.")
            return self
        }

        _startedAt = context.currentTime + delay
        playbackGeneration += 1
        let generation = playbackGeneration

        if let oldPlayer = player {
            oldPlayer.stop()
            if source === oldPlayer {
                context.disconnectOutput(oldPlayer)
            }
            context.detach(oldPlayer)
            player = nil
        }

        let player = AVAudioPlayerNode()
        context.attach(player)
        let timePitch = ensureTimePitch()
        timePitch.rate = Float(playbackRate)
        timePitch.pitch = Float(detune)
        self.player = player
        self.source = player
        connectionFormat = buffer?.format ?? context.processingFormat
        isPlaying = true
        connect()

        if let buffer {
            schedulePlayback(
                on: player,
                buffer: buffer,
                delay: delay,
                generation: generation,
            )
        }
        player.play()
        return self
    }

    /// Pauses playback and updates the current progress.
    @discardableResult
    open func pause() -> Self {
        if !hasPlaybackControl {
            audioWarn("Audio: this Audio has no playback control.")
            return self
        }
        if isPlaying {
            _progress += max(context.currentTime - _startedAt, 0) * playbackRate
            if loop {
                let bufferDuration = buffer.map { AudioPCM.duration(of: $0) } ?? 0
                let loopDuration = (duration ?? 0) > 0 ? duration! : bufferDuration
                if loopDuration > 0 {
                    _progress = _progress.truncatingRemainder(dividingBy: loopDuration)
                } else {
                    _progress = 0
                }
            }
            playbackGeneration += 1
            player?.stop()
            isPlaying = false
        }
        return self
    }

    /// Stops playback and resets progress.
    ///
    /// - Parameter delay: The delay in seconds at which the audio node should stop.
    @discardableResult
    open func stop(_ delay: CGFloat = 0) -> Self {
        if !hasPlaybackControl {
            audioWarn("Audio: this Audio has no playback control.")
            return self
        }
        _progress = 0
        playbackGeneration += 1
        let generation = playbackGeneration
        if let player {
            if delay > 0 {
                Task { @MainActor [weak self] in
                    try? await Task.sleep(for: .seconds(Double(delay)))
                    guard let self, self.playbackGeneration == generation else { return }
                    self.player?.stop()
                }
            } else {
                player.stop()
            }
        }
        isPlaying = false
        return self
    }

    /// Connects the source through the filters to the output node.
    @discardableResult
    open func connect() -> Self {
        guard let source else { return self }
        let output = getOutput()
        let chain = connectionChain(for: source)
        if let first = chain.first {
            context.connect(source, to: first, format: connectionFormat)
            for index in 0..<(chain.count - 1) {
                context.connect(chain[index], to: chain[index + 1], format: connectionFormat)
            }
            context.connect(chain[chain.count - 1], to: output, format: connectionFormat)
        } else {
            context.connect(source, to: output, format: connectionFormat)
        }
        _connected = true
        return self
    }

    /// Disconnects the source and filters from the output node.
    @discardableResult
    open func disconnect() -> Self {
        guard _connected else { return self }
        if let source {
            context.disconnectOutput(source)
        }
        for filter in filters {
            context.disconnectOutput(filter)
        }
        if source === player, let timePitch {
            context.disconnectOutput(timePitch)
        }
        _connected = false
        return self
    }

    /// Returns the current filters.
    public func getFilters() -> [AVAudioNode] {
        filters
    }

    /// Replaces the filters and reconnects them when the graph is connected.
    @discardableResult
    public func setFilters(_ value: [AVAudioNode] = []) -> Self {
        if _connected {
            disconnect()
            filters = value
            connect()
        } else {
            filters = value
        }
        return self
    }

    /// Sets the detuning in cents.
    @discardableResult
    public func setDetune(_ value: CGFloat) -> Self {
        detune = value
        if isPlaying {
            timePitch?.pitch = Float(value)
        }
        return self
    }

    /// Returns the detuning in cents.
    public func getDetune() -> CGFloat {
        detune
    }

    /// Returns the first filter, if any.
    public func getFilter() -> AVAudioNode? {
        filters.first
    }

    /// Applies a single filter, or clears filters when `nil` is passed.
    @discardableResult
    public func setFilter(_ filter: AVAudioNode? = nil) -> Self {
        setFilters(filter.map { [$0] } ?? [])
    }

    /// Sets the playback rate.
    @discardableResult
    public func setPlaybackRate(_ value: CGFloat) -> Self {
        if !hasPlaybackControl {
            audioWarn("Audio: this Audio has no playback control.")
            return self
        }
        playbackRate = value
        if isPlaying {
            timePitch?.rate = Float(value)
        }
        return self
    }

    /// Returns the playback rate.
    public func getPlaybackRate() -> CGFloat {
        playbackRate
    }

    /// Called when playback finishes.
    public func onEnded() {
        isPlaying = false
        _progress = 0
    }

    /// Returns the loop flag.
    public func getLoop() -> Bool {
        if !hasPlaybackControl {
            audioWarn("Audio: this Audio has no playback control.")
            return false
        }
        return loop
    }

    /// Sets the loop flag.
    @discardableResult
    public func setLoop(_ value: Bool) -> Self {
        if !hasPlaybackControl {
            audioWarn("Audio: this Audio has no playback control.")
            return self
        }
        loop = value
        return self
    }

    /// Sets the loop start time in seconds.
    @discardableResult
    public func setLoopStart(_ value: CGFloat) -> Self {
        loopStart = value
        return self
    }

    /// Sets the loop end time in seconds.
    @discardableResult
    public func setLoopEnd(_ value: CGFloat) -> Self {
        loopEnd = value
        return self
    }

    /// Returns the volume.
    public func getVolume() -> CGFloat {
        CGFloat(gain.outputVolume)
    }

    /// Sets the volume.
    @discardableResult
    public func setVolume(_ value: CGFloat) -> Self {
        gain.outputVolume = Float(value)
        return self
    }

    /// Copies the source audio values into this instance.
    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        guard let source = source as? Audio else { return self }
        if source.sourceType != .buffer {
            audioWarn("Audio: Audio source type cannot be copied.")
            return self
        }
        autoplay = source.autoplay
        buffer = source.buffer
        detune = source.detune
        loop = source.loop
        loopStart = source.loopStart
        loopEnd = source.loopEnd
        offset = source.offset
        duration = source.duration
        playbackRate = source.playbackRate
        hasPlaybackControl = source.hasPlaybackControl
        sourceType = source.sourceType
        filters = source.filters
        return self
    }

    /// Returns a new audio object with copied values.
    open override func clone(_ recursive: Bool = true) -> Self {
        Self(listener).copy(self, recursive: recursive)
    }

    private func ensureTimePitch() -> AVAudioUnitTimePitch {
        if let timePitch { return timePitch }
        let node = AVAudioUnitTimePitch()
        context.attach(node)
        timePitch = node
        return node
    }

    private func connectionChain(for source: AVAudioNode) -> [AVAudioNode] {
        var chain: [AVAudioNode] = []
        if source === player, let timePitch {
            chain.append(timePitch)
        }
        chain.append(contentsOf: filters)
        return chain
    }

    private func schedulePlayback(
        on player: AVAudioPlayerNode,
        buffer: AVAudioPCMBuffer,
        delay: CGFloat,
        generation: Int,
    ) {
        let bufferDuration = AudioPCM.duration(of: buffer)
        guard bufferDuration > 0 else { return }
        let sampleRate = buffer.format.sampleRate
        let frameCount = Int(buffer.frameLength)
        let startTime = min(max(_progress + offset, 0), bufferDuration)
        let startFrame = min(frameCount, Int(startTime * CGFloat(sampleRate)))
        var needsDelayTime = true

        func scheduledTime() -> AVAudioTime? {
            guard needsDelayTime, delay > 0 else { return nil }
            needsDelayTime = false
            let frames = AVAudioFramePosition(Double(delay) * sampleRate)
            return AVAudioTime(sampleTime: frames, atRate: sampleRate)
        }

        if loop {
            var regionStart = max(0, min(loopStart, bufferDuration))
            var regionEnd = loopEnd > 0 ? max(0, min(loopEnd, bufferDuration)) : bufferDuration
            if regionEnd <= regionStart {
                regionStart = 0
                regionEnd = bufferDuration
            }
            var startOffset = startTime
            if startOffset >= regionEnd {
                startOffset = regionStart
            }
            let regionStartFrame = min(frameCount, Int(regionStart * CGFloat(sampleRate)))
            let regionEndFrame = min(frameCount, Int(regionEnd * CGFloat(sampleRate)))
            let startRegionFrame = min(frameCount, Int(startOffset * CGFloat(sampleRate)))

            if startRegionFrame > regionStartFrame, startRegionFrame < regionEndFrame,
                let initial = AudioPCM.slice(buffer, from: startRegionFrame, to: regionEndFrame)
            {
                player.scheduleBuffer(initial, at: scheduledTime(), options: [], completionHandler: nil)
            }
            if let loopBuffer = AudioPCM.slice(buffer, from: regionStartFrame, to: regionEndFrame) {
                player.scheduleBuffer(
                    loopBuffer,
                    at: scheduledTime(),
                    options: [.loops],
                    completionHandler: nil,
                )
            }
            return
        }

        var endTime = bufferDuration
        if let duration {
            endTime = min(startTime + max(duration, 0), bufferDuration)
        }
        let endFrame = min(frameCount, Int(endTime * CGFloat(sampleRate)))
        guard endFrame > startFrame,
            let segment = AudioPCM.slice(buffer, from: startFrame, to: endFrame)
        else {
            return
        }
        player.scheduleBuffer(
            segment,
            at: scheduledTime(),
            options: [],
            completionCallbackType: .dataPlayedBack,
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.playbackDidComplete(generation)
            }
        }
    }

    private func playbackDidComplete(_ generation: Int) {
        guard generation == playbackGeneration, isPlaying, !loop else { return }
        onEnded()
    }
}
