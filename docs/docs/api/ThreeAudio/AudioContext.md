---
title: "AudioContext"
sidebar_label: "AudioContext"
description: "Manages the shared AVFoundation audio context used by the audio classes."
---

```swift title="Declaration"
public final class AudioContext
```

Manages the shared AVFoundation audio context used by the audio classes.

The context wraps an `AVAudioEngine` and exposes offline manual rendering for
deterministic analysis and testing without audio output hardware.

```js
const context = THREE.AudioContext.getContext();
THREE.AudioContext.setContext( context );
```

```swift
let context = AudioContext.getContext()
AudioContext.setContext(context)
```

## Initializers

### init

```swift title="Declaration"
public init(
    format: AVAudioFormat? = nil,
    now: @escaping @MainActor () -> CGFloat =
```

Creates an audio context with an engine, processing format, and monotonic clock.

- Parameters:
  - format: The PCM format used for graph connections. Defaults to 44.1 kHz stereo float PCM.
  - now: A clock returning elapsed seconds. Defaults to the system uptime.

## Properties

### engine

```swift title="Declaration"
public let engine: AVAudioEngine
```

The underlying AVAudioEngine instance.

### destination

```swift title="Declaration"
public let destination: AVAudioMixerNode
```

The mixer node that receives audio from listeners and other graph nodes.

### processingFormat

```swift title="Declaration"
public let processingFormat: AVAudioFormat
```

The PCM format used for graph connections unless a source buffer specifies another format.

### currentTime

```swift title="Declaration"
public var currentTime: CGFloat
```

The current context time in seconds, measured from context creation.

### sampleRate

```swift title="Declaration"
public var sampleRate: Double
```

The sample rate of the processing format.

### isRunning

```swift title="Declaration"
public var isRunning: Bool
```

Whether the underlying audio engine is running.

### isOfflineRendering

```swift title="Declaration"
public var isOfflineRendering: Bool
```

Whether the context was started for offline manual rendering.

## Methods

### getContext

```swift title="Declaration"
public static func getContext() -> AudioContext
```

Returns the shared audio context, creating it on first access.

### setContext

```swift title="Declaration"
public static func setContext(_ value: AudioContext)
```

Replaces the shared audio context.

### attach

```swift title="Declaration"
public func attach(_ node: AVAudioNode)
```

Attaches a node to the underlying engine if it is not already attached.

### start

```swift title="Declaration"
public func start() throws
```

Starts the audio engine for real-time output.

Call this before or during playback when audio output is expected. On iOS, this
activates the shared `AVAudioSession` for playback before starting the engine.
Throws a typed `AudioContextError` when no output hardware or usable format is available.

### startOffline

```swift title="Declaration"
public func startOffline(
    format: AVAudioFormat? = nil,
    maximumFrameCount: AVAudioFrameCount = 4096,
) throws
```

Starts the audio engine in offline manual rendering mode.

Offline rendering requires no audio output hardware and advances only when
`renderOffline(_:)` is called.

- Parameters:
  - format: The rendering PCM format. Defaults to `processingFormat`.
  - maximumFrameCount: The largest buffer that `renderOffline(_:)` accepts.

### renderOffline

```swift title="Declaration"
public func renderOffline(_ frameCount: AVAudioFrameCount) throws -> AVAudioPCMBuffer
```

Renders the next block of offline audio into a new PCM buffer.

- Parameter frameCount: The number of frames to render.
- Returns: A buffer with `frameCount` frames in the engine's manual rendering format.

### stop

```swift title="Declaration"
public func stop()
```

Stops the audio engine and leaves offline manual rendering mode.

Defined in `Sources/ThreeAudio/Core/AudioContext.swift` and module `ThreeAudio`.

