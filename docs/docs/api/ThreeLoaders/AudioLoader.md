---
title: "AudioLoader"
sidebar_label: "AudioLoader"
description: "Loads audio files and decodes them into AVAudioPCMBuffer objects."
---

```swift title="Declaration"
open class AudioLoader: Loader
```

Loads audio files and decodes them into `AVAudioPCMBuffer` objects.

The browser Web Audio `AudioBuffer` is replaced by `AVAudioPCMBuffer`, decoded
through `AVAudioFile`. Remote files are buffered to a temporary file before
decoding because `AVAudioFile` reads from URLs.

```js
const loader = new THREE.AudioLoader();
const audioBuffer = await loader.loadAsync( 'audio/ambient_ocean.ogg' );
```

```swift
let loader = AudioLoader()
let audioBuffer = try await loader.loadAsync("audio/ambient_ocean.wav") as? AVAudioPCMBuffer
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((AVAudioPCMBuffer) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading an audio file and decodes it into an `AVAudioPCMBuffer`.

```js
loader.load( 'audio/ambient_ocean.ogg', ( audioBuffer ) => console.log( audioBuffer.duration ) );
```

```swift
loader.load("audio/ambient_ocean.wav") { audioBuffer in
    print(audioBuffer.frameLength, audioBuffer.format.sampleRate)
}
```

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads an audio file asynchronously and returns an `AVAudioPCMBuffer`.

```js
const audioBuffer = await loader.loadAsync( 'audio/ambient_ocean.ogg' );
```

```swift
let audioBuffer = try await loader.loadAsync("audio/ambient_ocean.wav") as? AVAudioPCMBuffer
```

Defined in `Sources/ThreeLoaders/Data/AudioLoader.swift` and module `ThreeLoaders`.

