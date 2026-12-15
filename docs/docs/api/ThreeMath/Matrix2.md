---
title: "Matrix2"
sidebar_label: "Matrix2"
description: "A 2x2 matrix."
---

```swift title="Declaration"
public struct Matrix2: Sendable, Equatable, Hashable
```

A 2x2 matrix.

Arguments to the initializer and `set(_:_:_:_:)` are in row-major order, while `elements` is stored in column-major order.

```js
const m = new THREE.Matrix2();
m.set( 11, 12,
       21, 22 );
const elements = m.elements;
```

```swift
var m = Matrix2()
m.set(11, 12,
      21, 22)
let elements = m.elements
```

## Initializers

### init

```swift title="Declaration"
public init()
```

### init (2)

```swift title="Declaration"
public init(_ n11: CGFloat, _ n12: CGFloat, _ n21: CGFloat, _ n22: CGFloat)
```

## Properties

### isMatrix2

```swift title="Declaration"
public var isMatrix2: Bool
```

The type flag corresponding to Three.js `isMatrix2`.

### elements

```swift title="Declaration"
public var elements: [CGFloat]
```

The column-major matrix elements.

## Methods

### identity

```swift title="Declaration"
public mutating func identity() -> Self
```

### fromArray

```swift title="Declaration"
public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self
```

### set

```swift title="Declaration"
public mutating func set(_ n11: CGFloat, _ n12: CGFloat, _ n21: CGFloat, _ n22: CGFloat) -> Self
```

### operator ==

```swift title="Declaration"
public static func == (lhs: Matrix2, rhs: Matrix2) -> Bool
```

### hash

```swift title="Declaration"
public func hash(into hasher: inout Hasher)
```

Defined in `Sources/ThreeMath/Math/Matrix2.swift` and module `ThreeMath`.

