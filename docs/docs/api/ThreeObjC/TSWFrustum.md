---
title: "TSWFrustum"
sidebar_label: "TSWFrustum"
description: "Public class TSWFrustum in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFrustum: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithPlanes:) public init(planes: [TSWPlane])
```

## Properties

### planeCount

```swift title="Declaration"
@objc public var planeCount: Int
```

## Methods

### plane

```swift title="Declaration"
@objc(planeAt:) public func plane(at index: Int) -> TSWPlane?
```

### intersectsSphere

```swift title="Declaration"
@objc(intersectsSphere:) public func intersectsSphere(_ sphere: TSWSphere) -> Bool
```

### intersectsBox

```swift title="Declaration"
@objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool
```

### containsPoint

```swift title="Declaration"
@objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWFrustum
```

Defined in `Sources/ThreeObjC/Core/TSWInterpolantsAndCore.swift` and module `ThreeObjC`.

