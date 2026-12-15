---
title: "Audio"
sidebar_label: "Audio"
description: "A non-positional audio object."
---

```swift title="Declaration"
open class Audio: Object3D
```

A non-positional audio object.

Playback is backed by `AVAudioPlayerNode` and `AVAudioPCMBuffer`. Call
`AudioContext.start()` before expecting audible output from the audio engine.

```js
const listener = new THREE.AudioListener();
const sound = new THREE.Audio( listener );
sound.setBuffer( buffer );
sound.setLoop( true );
sound.setVolume( 0.5 );
sound.play();
```

```swift
let listener = AudioListener()
let sound = Audio(listener)
sound.setBuffer(buffer)
sound.setLoop(true)
sound.setVolume(0.5)
sound.play()
```

## Initializers

### init

```swift title="Declaration"
public required convenience init()
```

Creates an audio object with a standalone listener.

### init (2)

```swift title="Declaration"
public required init(_ listener: AudioListener)
```

Creates an audio object attached to the given listener.

## Properties

### listener

```swift title="Declaration"
public let listener: AudioListener
```

The global audio listener.

### context

```swift title="Declaration"
public let context: AudioContext
```

The audio context.

### gain

```swift title="Declaration"
public let gain: AVAudioMixerNode
```

The mixer node used for volume control.

### autoplay

```swift title="Declaration"
public var autoplay = false
```

Whether to start playback automatically when a buffer is assigned.

### buffer

```swift title="Declaration"
public var buffer: AVAudioPCMBuffer?
```

The PCM buffer assigned through `setBuffer(_:)`.

### detune

```swift title="Declaration"
public var detune: CGFloat = 0
```

The pitch modification in cents.

### loop

```swift title="Declaration"
public var loop = false
```

Whether the audio should loop.

### loopStart

```swift title="Declaration"
public var loopStart: CGFloat = 0
```

Where in the buffer the replay starts, in seconds.

### loopEnd

```swift title="Declaration"
public var loopEnd: CGFloat = 0
```

Where in the buffer the replay stops, in seconds.

### offset

```swift title="Declaration"
public var offset: CGFloat = 0
```

An offset within the buffer at which playback begins, in seconds.

### duration

```swift title="Declaration"
public var duration: CGFloat?
```

An optional duration override for playback, in seconds.

### playbackRate

```swift title="Declaration"
public var playbackRate: CGFloat = 1
```

The playback speed.

### isPlaying

```swift title="Declaration"
public private(set) var isPlaying = false
```

Whether the audio is currently playing.

### hasPlaybackControl

```swift title="Declaration"
public private(set) var hasPlaybackControl = true
```

Whether the audio supports playback control methods.

### source

```swift title="Declaration"
public private(set) var source: AVAudioNode?
```

The current audio source node.

### sourceType

```swift title="Declaration"
public private(set) var sourceType: AudioSourceType = .empty
```

The type of the current audio source.

### filters

```swift title="Declaration"
public private(set) var filters: [AVAudioNode] = []
```

The filters inserted between the source and the output node.

### volume

```swift title="Declaration"
public var volume: CGFloat
```

A convenience view of `getVolume()` and `setVolume(_:)`.

## Methods

### getOutput

```swift title="Declaration"
open func getOutput() -> AVAudioNode
```

Returns the output audio node.

### setNodeSource

```swift title="Declaration"
public func setNodeSource(_ audioNode: AVAudioNode) -> Self
```

Sets an external audio node as the source of this instance.

`sourceType` becomes `.audioNode` and `hasPlaybackControl` becomes `false`.

### setBuffer

```swift title="Declaration"
public func setBuffer(_ audioBuffer: AVAudioPCMBuffer) -> Self
```

Sets a PCM buffer as the source of this instance.

`sourceType` becomes `.buffer` and playback starts immediately when `autoplay` is enabled.

### play

```swift title="Declaration"
open func play(_ delay: CGFloat = 0) -> Self
```

Starts playback of the audio.

- Parameter delay: The delay in seconds at which playback should start.
- Returns: A reference to this instance.

### pause

```swift title="Declaration"
open func pause() -> Self
```

Pauses playback and updates the current progress.

### stop

```swift title="Declaration"
open func stop(_ delay: CGFloat = 0) -> Self
```

Stops playback and resets progress.

- Parameter delay: The delay in seconds at which the audio node should stop.

### connect

```swift title="Declaration"
open func connect() -> Self
```

Connects the source through the filters to the output node.

### disconnect

```swift title="Declaration"
open func disconnect() -> Self
```

Disconnects the source and filters from the output node.

### getFilters

```swift title="Declaration"
public func getFilters() -> [AVAudioNode]
```

Returns the current filters.

### setFilters

```swift title="Declaration"
public func setFilters(_ value: [AVAudioNode] = []) -> Self
```

Replaces the filters and reconnects them when the graph is connected.

### setDetune

```swift title="Declaration"
public func setDetune(_ value: CGFloat) -> Self
```

Sets the detuning in cents.

### getDetune

```swift title="Declaration"
public func getDetune() -> CGFloat
```

Returns the detuning in cents.

### getFilter

```swift title="Declaration"
public func getFilter() -> AVAudioNode?
```

Returns the first filter, if any.

### setFilter

```swift title="Declaration"
public func setFilter(_ filter: AVAudioNode? = nil) -> Self
```

Applies a single filter, or clears filters when `nil` is passed.

### setPlaybackRate

```swift title="Declaration"
public func setPlaybackRate(_ value: CGFloat) -> Self
```

Sets the playback rate.

### getPlaybackRate

```swift title="Declaration"
public func getPlaybackRate() -> CGFloat
```

Returns the playback rate.

### onEnded

```swift title="Declaration"
public func onEnded()
```

Called when playback finishes.

### getLoop

```swift title="Declaration"
public func getLoop() -> Bool
```

Returns the loop flag.

### setLoop

```swift title="Declaration"
public func setLoop(_ value: Bool) -> Self
```

Sets the loop flag.

### setLoopStart

```swift title="Declaration"
public func setLoopStart(_ value: CGFloat) -> Self
```

Sets the loop start time in seconds.

### setLoopEnd

```swift title="Declaration"
public func setLoopEnd(_ value: CGFloat) -> Self
```

Sets the loop end time in seconds.

### getVolume

```swift title="Declaration"
public func getVolume() -> CGFloat
```

Returns the volume.

### setVolume

```swift title="Declaration"
public func setVolume(_ value: CGFloat) -> Self
```

Sets the volume.

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies the source audio values into this instance.

### clone

```swift title="Declaration"
open override func clone(_ recursive: Bool = true) -> Self
```

Returns a new audio object with copied values.

Defined in `Sources/ThreeAudio/Core/Audio.swift` and module `ThreeAudio`.

