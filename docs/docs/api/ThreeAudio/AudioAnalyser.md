---
title: "AudioAnalyser"
sidebar_label: "AudioAnalyser"
description: "Analyses the output of an Audio source."
---

```swift title="Declaration"
public final class AudioAnalyser
```

Analyses the output of an `Audio` source.

```js
const listener = new THREE.AudioListener();
const sound = new THREE.Audio( listener );
sound.setBuffer( buffer );
const analyser = new THREE.AudioAnalyser( sound, 32 );
const data = analyser.getAverageFrequency();
```

```swift
let listener = AudioListener()
let sound = Audio(listener)
sound.setBuffer(buffer)
let analyser = AudioAnalyser(sound, 32)
let data = analyser.getAverageFrequency()
```

## Initializers

### init

```swift title="Declaration"
public init(_ audio: Audio, _ fftSize: Int = 2048)
```

Creates an analyser for the given audio source.

- Parameters:
  - audio: The audio source to analyze.
  - fftSize: The FFT window size in samples. Defaults to 2048.

## Properties

### analyser

```swift title="Declaration"
public let analyser: AnalyserNode
```

The analysis node used to compute frequency and time-domain data.

### data

```swift title="Declaration"
public var data: [UInt8]
```

The byte frequency data buffer, sized to `frequencyBinCount`.

### fftSize

```swift title="Declaration"
public var fftSize: Int
```

The FFT window size in samples.

### frequencyBinCount

```swift title="Declaration"
public var frequencyBinCount: Int
```

Half the FFT size, matching the number of frequency bins.

### smoothingTimeConstant

```swift title="Declaration"
public var smoothingTimeConstant: CGFloat
```

The smoothing factor applied between consecutive frequency analyses.

### minDecibels

```swift title="Declaration"
public var minDecibels: CGFloat
```

The minimum decibel value used when converting frequency data to bytes.

### maxDecibels

```swift title="Declaration"
public var maxDecibels: CGFloat
```

The maximum decibel value used when converting frequency data to bytes.

## Methods

### getFrequencyData

```swift title="Declaration"
public func getFrequencyData() -> [UInt8]
```

Returns the byte frequency data of the audio.

### getAverageFrequency

```swift title="Declaration"
public func getAverageFrequency() -> CGFloat
```

Returns the average of the byte frequency data.

### getByteFrequencyData

```swift title="Declaration"
public func getByteFrequencyData() -> [UInt8]
```

Returns the byte frequency data, matching the Web Audio analysis method name.

### getFloatFrequencyData

```swift title="Declaration"
public func getFloatFrequencyData() -> [CGFloat]
```

Returns floating-point frequency data in decibels.

### getTimeDomainData

```swift title="Declaration"
public func getTimeDomainData() -> [CGFloat]
```

Returns the most recent time-domain samples.

### getByteTimeDomainData

```swift title="Declaration"
public func getByteTimeDomainData() -> [UInt8]
```

Returns byte time-domain data.

### process

```swift title="Declaration"
public func process(_ buffer: AVAudioPCMBuffer)
```

Processes a PCM buffer directly for offline analysis.

### process (2)

```swift title="Declaration"
public func process(_ samples: [CGFloat], sampleRate: Double = 44_100)
```

Processes mono samples directly for offline analysis.

Defined in `Sources/ThreeAudio/Nodes/AudioAnalyser.swift` and module `ThreeAudio`.

