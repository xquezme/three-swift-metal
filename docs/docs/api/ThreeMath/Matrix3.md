---
title: "Matrix3"
sidebar_label: "Matrix3"
description: "A 3x3 matrix."
---

```swift title="Declaration"
public struct Matrix3: Sendable, Equatable, Hashable
```

A 3x3 matrix.

Arguments to the initializer and `set(_:_:_:_:_:_:_:_:_:)` are in row-major order, while `elements` is stored in column-major order.

```js
const m = new THREE.Matrix3();
m.set( 11, 12, 13,
       21, 22, 23,
       31, 32, 33 );
const elements = m.elements;
```

```swift
var m = Matrix3()
m.set(11, 12, 13,
      21, 22, 23,
      31, 32, 33)
let elements = m.elements
```

## Initializers

### init

```swift title="Declaration"
public init()
```

### init (2)

```swift title="Declaration"
public init(
    _ n11: CGFloat,
    _ n12: CGFloat,
    _ n13: CGFloat,
    _ n21: CGFloat,
    _ n22: CGFloat,
    _ n23: CGFloat,
    _ n31: CGFloat,
    _ n32: CGFloat,
    _ n33: CGFloat,
)
```

## Properties

### isMatrix3

```swift title="Declaration"
public var isMatrix3: Bool
```

The type flag corresponding to Three.js `isMatrix3`.

### elements

```swift title="Declaration"
public var elements: [CGFloat]
```

The column-major matrix elements.

## Methods

### set

```swift title="Declaration"
public mutating func set(
    _ n11: CGFloat,
    _ n12: CGFloat,
    _ n13: CGFloat,
    _ n21: CGFloat,
    _ n22: CGFloat,
    _ n23: CGFloat,
    _ n31: CGFloat,
    _ n32: CGFloat,
    _ n33: CGFloat,
) -> Self
```

Sets the matrix elements, given in row-major order.

### identity

```swift title="Declaration"
public mutating func identity() -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ m: Matrix3) -> Self
```

### extractBasis

```swift title="Declaration"
public mutating func extractBasis(_ xAxis: inout Vector3, _ yAxis: inout Vector3, _ zAxis: inout Vector3) -> Self
```

### setFromMatrix4

```swift title="Declaration"
public mutating func setFromMatrix4(_ m: Matrix4) -> Self
```

### multiply

```swift title="Declaration"
public mutating func multiply(_ m: Matrix3) -> Self
```

### premultiply

```swift title="Declaration"
public mutating func premultiply(_ m: Matrix3) -> Self
```

### multiplyMatrices

```swift title="Declaration"
public mutating func multiplyMatrices(_ a: Matrix3, _ b: Matrix3) -> Self
```

### multiplyScalar

```swift title="Declaration"
public mutating func multiplyScalar(_ s: CGFloat) -> Self
```

### determinant

```swift title="Declaration"
public func determinant() -> CGFloat
```

### invert

```swift title="Declaration"
public mutating func invert() -> Self
```

### transpose

```swift title="Declaration"
public mutating func transpose() -> Self
```

### getNormalMatrix

```swift title="Declaration"
public mutating func getNormalMatrix(_ matrix4: Matrix4) -> Self
```

### transposeIntoArray

```swift title="Declaration"
public mutating func transposeIntoArray(_ r: inout [CGFloat]) -> Self
```

### setUvTransform

```swift title="Declaration"
public mutating func setUvTransform(
    _ tx: CGFloat,
    _ ty: CGFloat,
    _ sx: CGFloat,
    _ sy: CGFloat,
    _ rotation: CGFloat,
    _ cx: CGFloat,
    _ cy: CGFloat,
) -> Self
```

### scale

```swift title="Declaration"
public mutating func scale(_ sx: CGFloat, _ sy: CGFloat) -> Self
```

### rotate

```swift title="Declaration"
public mutating func rotate(_ theta: CGFloat) -> Self
```

### translate

```swift title="Declaration"
public mutating func translate(_ tx: CGFloat, _ ty: CGFloat) -> Self
```

### makeTranslation

```swift title="Declaration"
public mutating func makeTranslation(_ x: CGFloat, _ y: CGFloat) -> Self
```

### makeTranslation (2)

```swift title="Declaration"
public mutating func makeTranslation(_ v: Vector2) -> Self
```

### makeRotation

```swift title="Declaration"
public mutating func makeRotation(_ theta: CGFloat) -> Self
```

### makeScale

```swift title="Declaration"
public mutating func makeScale(_ x: CGFloat, _ y: CGFloat) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ matrix: Matrix3) -> Bool
```

### fromArray

```swift title="Declaration"
public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self
```

### toArray

```swift title="Declaration"
public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat]
```

### toArray (2)

```swift title="Declaration"
public func toArray() -> [CGFloat]
```

### clone

```swift title="Declaration"
public func clone() -> Matrix3
```

### operator ==

```swift title="Declaration"
public static func == (lhs: Matrix3, rhs: Matrix3) -> Bool
```

### hash

```swift title="Declaration"
public func hash(into hasher: inout Hasher)
```

Defined in `Sources/ThreeMath/Math/Matrix3.swift` and module `ThreeMath`.

