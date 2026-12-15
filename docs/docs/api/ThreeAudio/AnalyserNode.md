---
title: "AnalyserNode"
sidebar_label: "AnalyserNode"
description: "An analysis node that provides FFT frequency and time-domain data for PCM audio."
---

```swift title="Declaration"
public final class AnalyserNode
```

An analysis node that provides FFT frequency and time-domain data for PCM audio.

The node mirrors the Web Audio `AnalyserNode` surface with an Accelerate vDSP FFT.
Feed it live audio through `AudioAnalyser` or offline PCM buffers through `process(_:)`.

```js
const analyser = audioContext.createAnalyser();
analyser.fftSize = 1024;
analyser.getByteFrequencyData( data );
```

```swift
let analyser = AnalyserNode(fftSize: 1024)
analyser.process(buffer)
let data = analyser.getByteFrequencyData()
```

## Initializers

### init

```swift title="Declaration"
public init(fftSize: Int = 2048)
```

Creates an analysis node with the given FFT size.

## Properties

### fftSize

```swift title="Declaration"
public var fftSize: Int
```

The FFT window size in samples. Must be a power of two between 32 and 32768.

### frequencyBinCount

```swift title="Declaration"
public var frequencyBinCount: Int
```

Half the FFT size, matching the number of frequency bins.

### smoothingTimeConstant

```swift title="Declaration"
public var smoothingTimeConstant: CGFloat
```

The smoothing factor applied between consecutive frequency analyses, clamped to 0...1.

### minDecibels

```swift title="Declaration"
public var minDecibels: CGFloat = -100
```

The minimum decibel value used when converting frequency data to bytes.

### maxDecibels

```swift title="Declaration"
public var maxDecibels: CGFloat = -30
```

The maximum decibel value used when converting frequency data to bytes.

### sampleRate

```swift title="Declaration"
public private(set) var sampleRate: Double = 44_100
```

The sample rate of the most recently processed audio.

## Methods

### process

```swift title="Declaration"
public func process(_ buffer: AVAudioPCMBuffer)
```

Processes a PCM buffer, mixing its channels to mono for analysis.

### process (2)

```swift title="Declaration"
public func process(_ samples: [CGFloat], sampleRate: Double = 44_100)
```

Processes mono samples for analysis.

- Parameters:
  - samples: Mono samples in the range -1...1.
  - sampleRate: The sample rate of the samples.

### getByteFrequencyData

```swift title="Declaration"
public func getByteFrequencyData() -> [UInt8]
```

Returns byte frequency data using the configured decibel range.

### getFloatFrequencyData

```swift title="Declaration"
public func getFloatFrequencyData() -> [CGFloat]
```

Returns floating-point frequency data in decibels.

### getByteTimeDomainData

```swift title="Declaration"
public func getByteTimeDomainData() -> [UInt8]
```

Returns byte time-domain data mapped from -1...1 to 0...255.

### getFloatTimeDomainData

```swift title="Declaration"
public func getFloatTimeDomainData() -> [CGFloat]
```

Returns the most recent time-domain samples.

Defined in `Sources/ThreeAudio/Nodes/AnalyserNode.swift` and module `ThreeAudio`.

