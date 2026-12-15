---
title: "TSWAnalyserNode"
sidebar_label: "TSWAnalyserNode"
description: "Public class TSWAnalyserNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnalyserNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(fftSize: Int)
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
@objc public var smoothingTimeConstant: CGFloat
```

### minDecibels

```swift title="Declaration"
@objc public var minDecibels: CGFloat
```

### maxDecibels

```swift title="Declaration"
@objc public var maxDecibels: CGFloat
```

### sampleRate

```swift title="Declaration"
@objc public var sampleRate: Double
```

## Methods

### process

```swift title="Declaration"
public func process(_ buffer: AVAudioPCMBuffer)
```

### process (2)

```swift title="Declaration"
public func process(samples: [CGFloat], sampleRate: Double)
```

### getByteFrequencyData

```swift title="Declaration"
@objc public func getByteFrequencyData() -> [UInt8]
```

### getFloatFrequencyData

```swift title="Declaration"
@objc public func getFloatFrequencyData() -> [CGFloat]
```

### getByteTimeDomainData

```swift title="Declaration"
@objc public func getByteTimeDomainData() -> [UInt8]
```

### getFloatTimeDomainData

```swift title="Declaration"
@objc public func getFloatTimeDomainData() -> [CGFloat]
```

Defined in `Sources/ThreeObjC/Audio/TSWExportAudioFacades.swift` and module `ThreeObjC`.

