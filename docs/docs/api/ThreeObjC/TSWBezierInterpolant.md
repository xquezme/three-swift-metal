---
title: "TSWBezierInterpolant"
sidebar_label: "TSWBezierInterpolant"
description: "Public class TSWBezierInterpolant in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBezierInterpolant: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

### init (2)

```swift title="Declaration"
public convenience init(parameterPositions: [CGFloat], sampleValues: [CGFloat], sampleSize: Int)
```

### init (3)

```swift title="Declaration"
public init(
    parameterPositions: [CGFloat],
    sampleValues: [CGFloat],
    sampleSize: Int,
    resultBuffer: [NSNumber]?,
    inTangents: [NSNumber]?,
    outTangents: [NSNumber]?,
)
```

## Properties

### parameterPositions

```swift title="Declaration"
@objc public var parameterPositions: [CGFloat]
```

### sampleValues

```swift title="Declaration"
@objc public var sampleValues: [CGFloat]
```

### valueSize

```swift title="Declaration"
@objc public var valueSize: Int
```

### resultBuffer

```swift title="Declaration"
@objc public var resultBuffer: [CGFloat]
```

### cachedIndex

```swift title="Declaration"
@objc public var cachedIndex: Int
```

### inTangents

```swift title="Declaration"
@objc public var inTangents: [NSNumber]?
```

### outTangents

```swift title="Declaration"
@objc public var outTangents: [NSNumber]?
```

### settings

```swift title="Declaration"
@objc public var settings: TSWInterpolantSettings?
```

## Methods

### interpolate

```swift title="Declaration"
public func interpolate(i1: Int, t0: CGFloat, t: CGFloat, t1: CGFloat) -> [NSNumber]
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

