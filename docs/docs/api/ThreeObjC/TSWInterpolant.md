---
title: "TSWInterpolant"
sidebar_label: "TSWInterpolant"
description: "Public class TSWInterpolant in ThreeObjC."
---

```swift title="Declaration"
public final class TSWInterpolant: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(parameterPositions: [CGFloat], sampleValues: [CGFloat], sampleSize: Int)
```

### init (3)

```swift title="Declaration"
public init(linearInterpolant: TSWLinearInterpolant)
```

### init (4)

```swift title="Declaration"
public init(cubicInterpolant: TSWCubicInterpolant)
```

### init (5)

```swift title="Declaration"
public init(discreteInterpolant: TSWDiscreteInterpolant)
```

### init (6)

```swift title="Declaration"
public init(quaternionLinearInterpolant: TSWQuaternionLinearInterpolant)
```

## Properties

### parameterPositions

```swift title="Declaration"
@objc public var parameterPositions: [CGFloat]
```

### cachedIndex

```swift title="Declaration"
@objc public var cachedIndex: Int
```

### resultBuffer

```swift title="Declaration"
@objc public var resultBuffer: [CGFloat]
```

### sampleValues

```swift title="Declaration"
@objc public var sampleValues: [CGFloat]
```

### valueSize

```swift title="Declaration"
@objc public var valueSize: Int
```

### settings

```swift title="Declaration"
@objc public var settings: TSWInterpolantSettings?
```

### defaultSettings

```swift title="Declaration"
@objc public var defaultSettings: TSWInterpolantSettings
```

## Methods

### getSettings

```swift title="Declaration"
@objc public func getSettings() -> TSWInterpolantSettings
```

### evaluate

```swift title="Declaration"
public func evaluate(_ t: CGFloat) -> [CGFloat]
```

### copySampleValue

```swift title="Declaration"
public func copySampleValue(_ index: Int) -> [CGFloat]
```

### interpolate

```swift title="Declaration"
public func interpolate(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat]
```

### intervalChanged

```swift title="Declaration"
public func intervalChanged(_ i1: Int, _ t0: CGFloat, _ t1: CGFloat)
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

