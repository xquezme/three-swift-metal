---
title: "TSWLine3"
sidebar_label: "TSWLine3"
description: "Public class TSWLine3 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLine3: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithStart:end:) public init(start: TSWVector3, end: TSWVector3)
```

## Properties

### start

```swift title="Declaration"
@objc public var start: TSWVector3
```

### end

```swift title="Declaration"
@objc public var end: TSWVector3
```

## Methods

### center

```swift title="Declaration"
@objc(centerTarget:) public func center(target: TSWVector3) -> TSWVector3
```

### delta

```swift title="Declaration"
@objc(deltaTarget:) public func delta(target: TSWVector3) -> TSWVector3
```

### distanceSq

```swift title="Declaration"
@objc public func distanceSq() -> CGFloat
```

### distance

```swift title="Declaration"
@objc public func distance() -> CGFloat
```

### at

```swift title="Declaration"
@objc(at:target:) public func at(_ t: CGFloat, target: TSWVector3) -> TSWVector3
```

### closestPointToPointParameter

```swift title="Declaration"
@objc(closestPointToPointParameter:clampToLine:) public func closestPointToPointParameter(
    _ point: TSWVector3,
    clampToLine: Bool,
) -> CGFloat
```

### closestPointToPoint

```swift title="Declaration"
@objc(closestPointToPoint:clampToLine:target:) public func closestPointToPoint(
    _ point: TSWVector3,
    clampToLine: Bool,
    target: TSWVector3,
) -> TSWVector3
```

### distanceSqToLine3

```swift title="Declaration"
@objc(distanceSqToLine3:) public func distanceSqToLine3(_ line: TSWLine3) -> CGFloat
```

### equals

```swift title="Declaration"
@objc(equals:) public func equals(_ line: TSWLine3) -> Bool
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWLine3
```

Defined in `Sources/ThreeObjC/Core/TSWInterpolantsAndCore.swift` and module `ThreeObjC`.

