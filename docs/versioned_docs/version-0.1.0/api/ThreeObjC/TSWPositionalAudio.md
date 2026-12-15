---
title: "TSWPositionalAudio"
sidebar_label: "TSWPositionalAudio"
description: "Public class TSWPositionalAudio in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPositionalAudio: TSWAudio
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### getRefDistance

```swift title="Declaration"
@objc public func getRefDistance() -> Float
```

### setRefDistance

```swift title="Declaration"
@objc(setRefDistance:) public func setRefDistance(_ value: Float)
```

### getRolloffFactor

```swift title="Declaration"
@objc public func getRolloffFactor() -> Float
```

### setRolloffFactor

```swift title="Declaration"
@objc(setRolloffFactor:) public func setRolloffFactor(_ value: Float)
```

### getMaxDistance

```swift title="Declaration"
@objc public func getMaxDistance() -> Float
```

### setMaxDistance

```swift title="Declaration"
@objc(setMaxDistance:) public func setMaxDistance(_ value: Float)
```

### getConeInnerAngle

```swift title="Declaration"
@objc public func getConeInnerAngle() -> Float
```

### getConeOuterAngle

```swift title="Declaration"
@objc public func getConeOuterAngle() -> Float
```

### getConeOuterGain

```swift title="Declaration"
@objc public func getConeOuterGain() -> Float
```

### setDirectionalCone

```swift title="Declaration"
@objc(setDirectionalConeWithInnerAngle:outerAngle:outerGain:) public func setDirectionalCone(_ innerAngle: Float, _ outerAngle: Float, _ outerGain: Float)
```

Defined in `Sources/ThreeObjC/TSWAudio.swift` and module `ThreeObjC`.

