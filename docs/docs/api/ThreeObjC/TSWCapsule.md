---
title: "TSWCapsule"
sidebar_label: "TSWCapsule"
description: "Public class TSWCapsule in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCapsule: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithStart:end:radius:) public init(start: TSWVector3, end: TSWVector3, radius: CGFloat)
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

### radius

```swift title="Declaration"
@objc public var radius: CGFloat
```

## Methods

### clone

```swift title="Declaration"
@objc public func clone() -> TSWCapsule
```

### getCenter

```swift title="Declaration"
@objc(center:) public func getCenter(_ target: TSWVector3) -> TSWVector3
```

### intersectsBox

```swift title="Declaration"
@objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathGeometryTextureFacades.swift` and module `ThreeObjC`.

