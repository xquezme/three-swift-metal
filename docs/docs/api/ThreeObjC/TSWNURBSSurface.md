---
title: "TSWNURBSSurface"
sidebar_label: "TSWNURBSSurface"
description: "Public class TSWNURBSSurface in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNURBSSurface: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithDegree1:degree2:knots1:knots2:controlPoints:) public init(
    degree1: Int,
    degree2: Int,
    knots1: [CGFloat],
    knots2: [CGFloat],
    controlPoints: [[TSWVector4]],
)
```

## Properties

### degree1

```swift title="Declaration"
@objc public var degree1: Int
```

### degree2

```swift title="Declaration"
@objc public var degree2: Int
```

## Methods

### getPoint

```swift title="Declaration"
@objc(getPointT1:t2:) public func getPoint(_ t1: CGFloat, _ t2: CGFloat) -> TSWVector3
```

Defined in `Sources/ThreeObjC/Render/TSWVolumeOctreeCurveFacades.swift` and module `ThreeObjC`.

