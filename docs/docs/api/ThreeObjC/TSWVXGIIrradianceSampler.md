---
title: "TSWVXGIIrradianceSampler"
sidebar_label: "TSWVXGIIrradianceSampler"
description: "Public class TSWVXGIIrradianceSampler in ThreeObjC."
---

```swift title="Declaration"
public class TSWVXGIIrradianceSampler: NSObject
```

## Properties

### volume

```swift title="Declaration"
@objc public var volume: TSWVXGIVolume
```

### coneCount

```swift title="Declaration"
@objc public var coneCount: Int
```

## Methods

### callAsFunction

```swift title="Declaration"
@objc(callAsFunction:normal:sample:) public func callAsFunction(
    _ position: TSWVector3,
    _ normal: TSWVector3,
    _ sample: CGFloat,
) -> TSWVector3
```

### callAsFunction2

```swift title="Declaration"
@objc(callAsFunctionPosition:normal:sample:) public func callAsFunction2(
    position: TSWVector3,
    normal: TSWVector3,
    sample: CGFloat,
) -> TSWVector3
```

### sampleIrradiance

```swift title="Declaration"
@objc(sampleIrradiance:normal:sample:screenCoordinate:) public func sampleIrradiance(
    _ position: TSWVector3,
    _ normal: TSWVector3,
    _ sample: CGFloat,
    screenCoordinate: TSWVector2?,
) -> TSWVector3
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

