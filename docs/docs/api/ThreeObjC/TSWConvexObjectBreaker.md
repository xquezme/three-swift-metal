---
title: "TSWConvexObjectBreaker"
sidebar_label: "TSWConvexObjectBreaker"
description: "Public class TSWConvexObjectBreaker in ThreeObjC."
---

```swift title="Declaration"
public final class TSWConvexObjectBreaker: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMinSizeForBreak:smallDelta:) public init(minSizeForBreak: CGFloat, smallDelta: CGFloat)
```

## Properties

### minSizeForBreak

```swift title="Declaration"
@objc public var minSizeForBreak: CGFloat
```

### smallDelta

```swift title="Declaration"
@objc public var smallDelta: CGFloat
```

## Methods

### prepareBreakableObject

```swift title="Declaration"
@objc(prepareBreakableObject:mass:velocity:angularVelocity:breakable:) public func prepareBreakableObject(
    _ object: TSWObject3D,
    mass: CGFloat,
    velocity: TSWVector3,
    angularVelocity: TSWVector3,
    breakable: Bool,
)
```

### subdivideByImpact

```swift title="Declaration"
public func subdivideByImpact(
    _ object: TSWMesh,
    pointOfImpact: TSWVector3,
    normal: TSWVector3,
    maxRadialIterations: Int,
    maxRandomIterations: Int,
) -> [TSWMesh]
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexObjectBreaker.swift` and module `ThreeObjC`.

