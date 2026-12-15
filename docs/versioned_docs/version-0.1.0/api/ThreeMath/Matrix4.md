---
title: "Matrix4"
sidebar_label: "Matrix4"
description: "A 4x4 matrix."
---

```swift title="Declaration"
public struct Matrix4: Sendable, Equatable, Hashable
```

A 4x4 matrix.

Arguments to the initializer and `set` are in row-major order, while `elements` is stored in column-major order. The matrix uses the same 64-byte, 16-byte-aligned layout as `simd_float4x4`.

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
    _ n11: Float, _ n12: Float, _ n13: Float, _ n14: Float,
    _ n21: Float, _ n22: Float, _ n23: Float, _ n24: Float,
    _ n31: Float, _ n32: Float, _ n33: Float, _ n34: Float,
    _ n41: Float, _ n42: Float, _ n43: Float, _ n44: Float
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
public var elements: [Float]
```

The column-major matrix elements.

## Methods

### set

```swift title="Declaration"
public mutating func set(
    _ n11: Float, _ n12: Float, _ n13: Float, _ n14: Float,
    _ n21: Float, _ n22: Float, _ n23: Float, _ n24: Float,
    _ n31: Float, _ n32: Float, _ n33: Float, _ n34: Float,
    _ n41: Float, _ n42: Float, _ n43: Float, _ n44: Float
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
public mutating func multiplyScalar(_ s: Float) -> Self
```

### determinant

```swift title="Declaration"
public func determinant() -> Float
```

### determinantAffine

```swift title="Declaration"
public func determinantAffine() -> Float
```

### transpose

```swift title="Declaration"
public mutating func transpose() -> Self
```

### setPosition

```swift title="Declaration"
public mutating func setPosition(_ x: Float, _ y: Float, _ z: Float) -> Self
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
public func getMaxScaleOnAxis() -> Float
```

### makeTranslation

```swift title="Declaration"
public mutating func makeTranslation(_ x: Float, _ y: Float, _ z: Float) -> Self
```

### makeTranslation (2)

```swift title="Declaration"
public mutating func makeTranslation(_ v: Vector3) -> Self
```

### makeRotationX

```swift title="Declaration"
public mutating func makeRotationX(_ theta: Float) -> Self
```

### makeRotationY

```swift title="Declaration"
public mutating func makeRotationY(_ theta: Float) -> Self
```

### makeRotationZ

```swift title="Declaration"
public mutating func makeRotationZ(_ theta: Float) -> Self
```

### makeRotationAxis

```swift title="Declaration"
public mutating func makeRotationAxis(_ axis: Vector3, _ angle: Float) -> Self
```

### makeScale

```swift title="Declaration"
public mutating func makeScale(_ x: Float, _ y: Float, _ z: Float) -> Self
```

### makeShear

```swift title="Declaration"
public mutating func makeShear(
    _ xy: Float, _ xz: Float,
    _ yx: Float, _ yz: Float,
    _ zx: Float, _ zy: Float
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
    _ scale: inout Vector3
) -> Self
```

### makePerspective

```swift title="Declaration"
public mutating func makePerspective(
    _ left: Float,
    _ right: Float,
    _ top: Float,
    _ bottom: Float,
    _ near: Float,
    _ far: Float,
    _ coordinateSystem: CoordinateSystem = WebGLCoordinateSystem,
    _ reversedDepth: Bool = false
) -> Self
```

### makeOrthographic

```swift title="Declaration"
public mutating func makeOrthographic(
    _ left: Float,
    _ right: Float,
    _ top: Float,
    _ bottom: Float,
    _ near: Float,
    _ far: Float,
    _ coordinateSystem: CoordinateSystem = WebGLCoordinateSystem,
    _ reversedDepth: Bool = false
) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ matrix: Matrix4) -> Bool
```

### fromArray

```swift title="Declaration"
public mutating func fromArray(_ array: [Float], _ offset: Int = 0) -> Self
```

### toArray

```swift title="Declaration"
public func toArray(_ array: inout [Float], _ offset: Int = 0) -> [Float]
```

### toArray (2)

```swift title="Declaration"
public func toArray() -> [Float]
```

### operator ==

```swift title="Declaration"
public static func == (lhs: Matrix4, rhs: Matrix4) -> Bool
```

### hash

```swift title="Declaration"
public func hash(into hasher: inout Hasher)
```

Defined in `Sources/ThreeMath/Matrix4.swift` and module `ThreeMath`.

