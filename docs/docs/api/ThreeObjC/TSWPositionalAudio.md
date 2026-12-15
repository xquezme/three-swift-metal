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
@objc public func getRefDistance() -> CGFloat
```

### setRefDistance

```swift title="Declaration"
@objc(setRefDistance:) public func setRefDistance(_ value: CGFloat)
```

### getRolloffFactor

```swift title="Declaration"
@objc public func getRolloffFactor() -> CGFloat
```

### setRolloffFactor

```swift title="Declaration"
@objc(setRolloffFactor:) public func setRolloffFactor(_ value: CGFloat)
```

### getMaxDistance

```swift title="Declaration"
@objc public func getMaxDistance() -> CGFloat
```

### setMaxDistance

```swift title="Declaration"
@objc(setMaxDistance:) public func setMaxDistance(_ value: CGFloat)
```

### getConeInnerAngle

```swift title="Declaration"
@objc public func getConeInnerAngle() -> CGFloat
```

### getConeOuterAngle

```swift title="Declaration"
@objc public func getConeOuterAngle() -> CGFloat
```

### getConeOuterGain

```swift title="Declaration"
@objc public func getConeOuterGain() -> CGFloat
```

### setDirectionalCone

```swift title="Declaration"
@objc(setDirectionalConeWithInnerAngle:outerAngle:outerGain:) public func setDirectionalCone(
    _ innerAngle: CGFloat,
    _ outerAngle: CGFloat,
    _ outerGain: CGFloat,
)
```

Defined in `Sources/ThreeObjC/Audio/TSWAudio.swift` and module `ThreeObjC`.

