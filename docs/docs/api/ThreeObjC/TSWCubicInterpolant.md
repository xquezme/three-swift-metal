---
title: "TSWCubicInterpolant"
sidebar_label: "TSWCubicInterpolant"
description: "Public class TSWCubicInterpolant in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCubicInterpolant: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithParameterPositions:sampleValues:sampleSize:) public init(
    parameterPositions: [CGFloat],
    sampleValues: [CGFloat],
    sampleSize: Int,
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

### settings

```swift title="Declaration"
@objc public var settings: TSWInterpolantSettings?
```

## Methods

### evaluate

```swift title="Declaration"
@objc(evaluate:) public func evaluate(_ t: CGFloat) -> [NSNumber]
```

Defined in `Sources/ThreeObjC/Core/TSWInterpolantsAndCore.swift` and module `ThreeObjC`.

