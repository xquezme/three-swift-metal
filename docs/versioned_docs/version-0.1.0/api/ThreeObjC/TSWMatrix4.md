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
@objc public var elements: [Float]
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
@objc(makeTranslationX:y:z:) public func makeTranslation(_ x: Float, _ y: Float, _ z: Float)
```

### makeScale

```swift title="Declaration"
@objc(makeScaleX:y:z:) public func makeScale(_ x: Float, _ y: Float, _ z: Float)
```

### makeRotationX

```swift title="Declaration"
@objc(makeRotationX:) public func makeRotationX(_ theta: Float)
```

### makeRotationY

```swift title="Declaration"
@objc(makeRotationY:) public func makeRotationY(_ theta: Float)
```

### makeRotationZ

```swift title="Declaration"
@objc(makeRotationZ:) public func makeRotationZ(_ theta: Float)
```

### determinant

```swift title="Declaration"
@objc public func determinant() -> Float
```

Defined in `Sources/ThreeObjC/TSWMath.swift` and module `ThreeObjC`.

