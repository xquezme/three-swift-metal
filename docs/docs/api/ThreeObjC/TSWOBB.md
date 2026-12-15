---
title: "TSWOBB"
sidebar_label: "TSWOBB"
description: "Public class TSWOBB in ThreeObjC."
---

```swift title="Declaration"
public final class TSWOBB: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCenter:halfSize:rotation:) public init(
    center: TSWVector3,
    halfSize: TSWVector3,
    rotation: TSWMatrix3,
)
```

## Properties

### center

```swift title="Declaration"
@objc public var center: TSWVector3
```

### halfSize

```swift title="Declaration"
@objc public var halfSize: TSWVector3
```

### rotation

```swift title="Declaration"
@objc public var rotation: TSWMatrix3
```

## Methods

### set

```swift title="Declaration"
@objc(setCenter:halfSize:rotation:) public func set(center: TSWVector3, halfSize: TSWVector3, rotation: TSWMatrix3)
```

### copy

```swift title="Declaration"
@objc(copy:) @discardableResult public func copy(_ obb: TSWOBB) -> TSWOBB
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWOBB
```

### size

```swift title="Declaration"
@objc public func size() -> TSWVector3
```

### clampPoint

```swift title="Declaration"
@objc(clampPoint:target:) public func clampPoint(_ point: TSWVector3, target: TSWVector3) -> TSWVector3
```

### containsPoint

```swift title="Declaration"
@objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool
```

### intersectsBox3

```swift title="Declaration"
@objc(intersectsBox3:) public func intersectsBox3(_ box3: TSWBox3) -> Bool
```

### intersectsSphere

```swift title="Declaration"
@objc(intersectsSphere:) public func intersectsSphere(_ sphere: TSWSphere) -> Bool
```

### intersectsOBB

```swift title="Declaration"
@objc(intersectsOBB:) public func intersectsOBB(_ obb: TSWOBB) -> Bool
```

### fromBox3

```swift title="Declaration"
@objc(fromBox3:) @discardableResult public func fromBox3(_ box3: TSWBox3) -> TSWOBB
```

### applyMatrix4

```swift title="Declaration"
@objc(applyMatrix4:) @discardableResult public func applyMatrix4(_ matrix: TSWMatrix4) -> TSWOBB
```

### equals

```swift title="Declaration"
@objc(equals:) public func equals(_ obb: TSWOBB) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathAndCoreExtras.swift` and module `ThreeObjC`.

