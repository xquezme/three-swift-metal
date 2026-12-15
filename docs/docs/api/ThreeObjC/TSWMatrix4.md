---
title: "TSWMatrix4"
sidebar_label: "TSWMatrix4"
description: "Public class TSWMatrix4 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMatrix4: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### elements

```swift title="Declaration"
@objc public var elements: [CGFloat]
```

## Methods

### identity

```swift title="Declaration"
@objc public func identity() -> TSWMatrix4
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWMatrix4
```

### copy

```swift title="Declaration"
@objc public func copy(_ other: TSWMatrix4) -> TSWMatrix4
```

### multiply

```swift title="Declaration"
@objc public func multiply(_ other: TSWMatrix4) -> TSWMatrix4
```

### invert

```swift title="Declaration"
@objc public func invert() -> TSWMatrix4
```

### transpose

```swift title="Declaration"
@objc public func transpose() -> TSWMatrix4
```

### makeTranslation

```swift title="Declaration"
@objc(makeTranslationX:y:z:) public func makeTranslation(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat)
```

### makeScale

```swift title="Declaration"
@objc(makeScaleX:y:z:) public func makeScale(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat)
```

### makeRotationX

```swift title="Declaration"
@objc(makeRotationX:) public func makeRotationX(_ theta: CGFloat)
```

### makeRotationY

```swift title="Declaration"
@objc(makeRotationY:) public func makeRotationY(_ theta: CGFloat)
```

### makeRotationZ

```swift title="Declaration"
@objc(makeRotationZ:) public func makeRotationZ(_ theta: CGFloat)
```

### determinant

```swift title="Declaration"
@objc public func determinant() -> CGFloat
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

