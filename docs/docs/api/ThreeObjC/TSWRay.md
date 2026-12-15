---
title: "TSWRay"
sidebar_label: "TSWRay"
description: "Public class TSWRay in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRay: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(origin: TSWVector3, direction: TSWVector3)
```

## Properties

### origin

```swift title="Declaration"
@objc public var origin: TSWVector3
```

### direction

```swift title="Declaration"
@objc public var direction: TSWVector3
```

## Methods

### intersectSphere

```swift title="Declaration"
@objc(intersectSphere:) public func intersectSphere(_ sphere: TSWSphere) -> TSWVector3?
```

### distanceToPoint

```swift title="Declaration"
@objc(distanceToPoint:) public func distanceToPoint(_ point: TSWVector3) -> CGFloat
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

