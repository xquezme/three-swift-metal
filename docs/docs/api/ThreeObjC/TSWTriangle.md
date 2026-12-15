---
title: "TSWTriangle"
sidebar_label: "TSWTriangle"
description: "Public class TSWTriangle in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTriangle: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithA:b:c:) public init(a: TSWVector3, b: TSWVector3, c: TSWVector3)
```

## Properties

### a

```swift title="Declaration"
@objc public var a: TSWVector3
```

### b

```swift title="Declaration"
@objc public var b: TSWVector3
```

### c

```swift title="Declaration"
@objc public var c: TSWVector3
```

## Methods

### clone

```swift title="Declaration"
@objc public func clone() -> TSWTriangle
```

### getArea

```swift title="Declaration"
@objc public func getArea() -> CGFloat
```

### getMidpoint

```swift title="Declaration"
@objc(midpoint:) public func getMidpoint(_ target: TSWVector3) -> TSWVector3
```

### getNormal

```swift title="Declaration"
@objc(normal:) public func getNormal(_ target: TSWVector3) -> TSWVector3
```

### containsPoint

```swift title="Declaration"
@objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool
```

### isFrontFacing

```swift title="Declaration"
@objc(isFrontFacing:) public func isFrontFacing(_ direction: TSWVector3) -> Bool
```

### intersectsBox

```swift title="Declaration"
@objc(intersectsBox:) public func intersectsBox(_ box: TSWBox3) -> Bool
```

### equals

```swift title="Declaration"
@objc(equals:) public func equals(_ triangle: TSWTriangle) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathGeometryTextureFacades.swift` and module `ThreeObjC`.

