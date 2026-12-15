---
title: "TSWAudioAnalyser"
sidebar_label: "TSWAudioAnalyser"
description: "Public class TSWAudioAnalyser in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAudioAnalyser: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(audio: TSWAudio, fftSize: Int)
```

## Properties

### fftSize

```swift title="Declaration"
@objc public var fftSize: Int
```

### frequencyBinCount

```swift title="Declaration"
@objc public var frequencyBinCount: Int
```

### smoothingTimeConstant

```swift title="Declaration"
@objc public var smoothingTimeConstant: Float
```

## Methods

### getFrequencyData

```swift title="Declaration"
@objc public func getFrequencyData() -> [UInt8]
```

### getAverageFrequency

```swift title="Declaration"
@objc public func getAverageFrequency() -> Float
```

### getByteFrequencyData

```swift title="Declaration"
@objc public func getByteFrequencyData() -> [UInt8]
```

### getFloatFrequencyData

```swift title="Declaration"
@objc public func getFloatFrequencyData() -> [Float]
```

### getTimeDomainData

```swift title="Declaration"
@objc public func getTimeDomainData() -> [Float]
```

Defined in `Sources/ThreeObjC/TSWAudio.swift` and module `ThreeObjC`.

