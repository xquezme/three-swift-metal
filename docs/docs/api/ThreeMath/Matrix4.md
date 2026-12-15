---
title: "Matrix4"
sidebar_label: "Matrix4"
description: "A 4x4 matrix."
---

```swift title="Declaration"
public struct Matrix4: Sendable, Equatable, Hashable
```

A 4x4 matrix.

Arguments to the initializer and `set` are in row-major order, while `elements` is stored in column-major order. The matrix uses the same 64-byte, 16-byte-aligned layout as `simd_double4x4`.

```js
const m = new THREE.Matrix4();
m.set( 11, 12, 13, 14,
       21, 22, 23, 24,
       31, 32, 33, 34,
       41, 42, 43, 44 );
const elements = m.elements;
```

```swift
var m = Matrix4()
m.set(11, 12, 13, 14,
      21, 22, 23, 24,
      31, 32, 33, 34,
      41, 42, 43, 44)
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
    _ n14: CGFloat,
    _ n21: CGFloat,
    _ n22: CGFloat,
    _ n23: CGFloat,
    _ n24: CGFloat,
    _ n31: CGFloat,
    _ n32: CGFloat,
    _ n33: CGFloat,
    _ n34: CGFloat,
    _ n41: CGFloat,
    _ n42: CGFloat,
    _ n43: CGFloat,
    _ n44: CGFloat,
)
```

## Properties

### isMatrix4

```swift title="Declaration"
public var isMatrix4: Bool
```

The type flag corresponding to Three.js `isMatrix4`.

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
    _ n14: CGFloat,
    _ n21: CGFloat,
    _ n22: CGFloat,
    _ n23: CGFloat,
    _ n24: CGFloat,
    _ n31: CGFloat,
    _ n32: CGFloat,
    _ n33: CGFloat,
    _ n34: CGFloat,
    _ n41: CGFloat,
    _ n42: CGFloat,
    _ n43: CGFloat,
    _ n44: CGFloat,
) -> Self
```

Sets the matrix elements, given in row-major order.

### identity

```swift title="Declaration"
public mutating func identity() -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Matrix4
```

### copy

```swift title="Declaration"
public mutating func copy(_ m: Matrix4) -> Self
```

### copyPosition

```swift title="Declaration"
public mutating func copyPosition(_ m: Matrix4) -> Self
```

### setFromMatrix3

```swift title="Declaration"
public mutating func setFromMatrix3(_ m: Matrix3) -> Self
```

### extractBasis

```swift title="Declaration"
public mutating func extractBasis(_ xAxis: inout Vector3, _ yAxis: inout Vector3, _ zAxis: inout Vector3) -> Self
```

### makeBasis

```swift title="Declaration"
public mutating func makeBasis(_ xAxis: Vector3, _ yAxis: Vector3, _ zAxis: Vector3) -> Self
```

### extractRotation

```swift title="Declaration"
public mutating func extractRotation(_ m: Matrix4) -> Self
```

### makeRotationFromEuler

```swift title="Declaration"
public mutating func makeRotationFromEuler(_ euler: Euler) -> Self
```

### makeRotationFromQuaternion

```swift title="Declaration"
public mutating func makeRotationFromQuaternion(_ q: Quaternion) -> Self
```

### lookAt

```swift title="Declaration"
public mutating func lookAt(_ eye: Vector3, _ target: Vector3, _ up: Vector3) -> Self
```

### multiply

```swift title="Declaration"
public mutating func multiply(_ m: Matrix4) -> Self
```

### premultiply

```swift title="Declaration"
public mutating func premultiply(_ m: Matrix4) -> Self
```

### multiplyMatrices

```swift title="Declaration"
public mutating func multiplyMatrices(_ a: Matrix4, _ b: Matrix4) -> Self
```

### multiplyScalar

```swift title="Declaration"
public mutating func multiplyScalar(_ s: CGFloat) -> Self
```

### determinant

```swift title="Declaration"
public func determinant() -> CGFloat
```

### determinantAffine

```swift title="Declaration"
public func determinantAffine() -> CGFloat
```

### transpose

```swift title="Declaration"
public mutating func transpose() -> Self
```

### setPosition

```swift title="Declaration"
public mutating func setPosition(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

### setPosition (2)

```swift title="Declaration"
public mutating func setPosition(_ v: Vector3) -> Self
```

### invert

```swift title="Declaration"
public mutating func invert() -> Self
```

### scale

```swift title="Declaration"
public mutating func scale(_ v: Vector3) -> Self
```

### getMaxScaleOnAxis

```swift title="Declaration"
public func getMaxScaleOnAxis() -> CGFloat
```

### makeTranslation

```swift title="Declaration"
public mutating func makeTranslation(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

### makeTranslation (2)

```swift title="Declaration"
public mutating func makeTranslation(_ v: Vector3) -> Self
```

### makeRotationX

```swift title="Declaration"
public mutating func makeRotationX(_ theta: CGFloat) -> Self
```

### makeRotationY

```swift title="Declaration"
public mutating func makeRotationY(_ theta: CGFloat) -> Self
```

### makeRotationZ

```swift title="Declaration"
public mutating func makeRotationZ(_ theta: CGFloat) -> Self
```

### makeRotationAxis

```swift title="Declaration"
public mutating func makeRotationAxis(_ axis: Vector3, _ angle: CGFloat) -> Self
```

### makeScale

```swift title="Declaration"
public mutating func makeScale(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

### makeShear

```swift title="Declaration"
public mutating func makeShear(
    _ xy: CGFloat,
    _ xz: CGFloat,
    _ yx: CGFloat,
    _ yz: CGFloat,
    _ zx: CGFloat,
    _ zy: CGFloat,
) -> Self
```

### compose

```swift title="Declaration"
public mutating func compose(_ position: Vector3, _ quaternion: Quaternion, _ scale: Vector3) -> Self
```

### decompose

```swift title="Declaration"
public mutating func decompose(
    _ position: inout Vector3,
    _ quaternion: inout Quaternion,
    _ scale: inout Vector3,
) -> Self
```

### makePerspective

```swift title="Declaration"
public mutating func makePerspective(
    _ left: CGFloat,
    _ right: CGFloat,
    _ top: CGFloat,
    _ bottom: CGFloat,
    _ near: CGFloat,
    _ far: CGFloat,
    _ coordinateSystem: CoordinateSystem = WebGLCoordinateSystem,
    _ reversedDepth: Bool = false,
) -> Self
```

### makeOrthographic

```swift title="Declaration"
public mutating func makeOrthographic(
    _ left: CGFloat,
    _ right: CGFloat,
    _ top: CGFloat,
    _ bottom: CGFloat,
    _ near: CGFloat,
    _ far: CGFloat,
    _ coordinateSystem: CoordinateSystem = WebGLCoordinateSystem,
    _ reversedDepth: Bool = false,
) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ matrix: Matrix4) -> Bool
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

### operator ==

```swift title="Declaration"
public static func == (lhs: Matrix4, rhs: Matrix4) -> Bool
```

### hash

```swift title="Declaration"
public func hash(into hasher: inout Hasher)
```

Defined in `Sources/ThreeMath/Math/Matrix4.swift` and module `ThreeMath`.

