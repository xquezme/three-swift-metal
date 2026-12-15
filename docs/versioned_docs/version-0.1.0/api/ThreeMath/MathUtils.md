---
title: "MathUtils"
sidebar_label: "MathUtils"
description: "A collection of math utility functions."
---

```swift title="Declaration"
public enum MathUtils
```

A collection of math utility functions.

```js
const clamped = THREE.MathUtils.clamp( 1.5, 0, 1 );
const radians = THREE.MathUtils.degToRad( 90 );
```

```swift
let clamped = MathUtils.clamp(1.5, 0, 1)
let radians = MathUtils.degToRad(90)
```

## Nested Types

### TypedArrayKind

```swift title="Declaration"
public enum TypedArrayKind: Sendable, Hashable
```

Identifies the component storage used by the normalization helpers.

```js
const normalized = THREE.MathUtils.normalize( 0.5, new Uint8Array() );
```

```swift
let normalized = MathUtils.normalize(0.5, .uint8)
```

#### Enumeration Cases

##### float32

```swift title="Declaration"
case float32
```

##### float64

```swift title="Declaration"
case float64
```

##### uint32

```swift title="Declaration"
case uint32
```

##### uint16

```swift title="Declaration"
case uint16
```

##### uint8

```swift title="Declaration"
case uint8
```

##### uint8Clamped

```swift title="Declaration"
case uint8Clamped
```

##### int32

```swift title="Declaration"
case int32
```

##### int16

```swift title="Declaration"
case int16
```

##### int8

```swift title="Declaration"
case int8
```

### ProperEulerOrder

```swift title="Declaration"
public enum ProperEulerOrder: String, Sendable, Hashable
```

Identifies the axis order used by `setQuaternionFromProperEuler(_:_:_:_:_:)`.

```js
THREE.MathUtils.setQuaternionFromProperEuler( q, a, b, c, 'XYX' );
```

```swift
MathUtils.setQuaternionFromProperEuler(&q, a, b, c, .xyx)
```

#### Enumeration Cases

##### xyx

```swift title="Declaration"
case xyx = "XYX"
case yzy = "YZY"
case zxz = "ZXZ"
case xzx = "XZX"
case yxy = "YXY"
case zyz = "ZYZ"
}
```

## Properties

### RAD2DEG

```swift title="Declaration"
public static let RAD2DEG: Float = 180 / .pi
```

The number of degrees in one radian.

### DEG2RAD

```swift title="Declaration"
public static let DEG2RAD: Float = .pi / 180
```

The number of radians in one degree.

## Methods

### generateUUID

```swift title="Declaration"
public static func generateUUID() -> String
```

Generates a version 4 UUID string.

### clamp

```swift title="Declaration"
public static func clamp(_ value: Float, _ min: Float, _ max: Float) -> Float
```

Clamps the given value between min and max.

### euclideanModulo

```swift title="Declaration"
public static func euclideanModulo(_ n: Float, _ m: Float) -> Float
```

Computes the Euclidean modulo of the given parameters that is `( ( n % m ) + m ) % m`.

### mapLinear

```swift title="Declaration"
public static func mapLinear(_ x: Float, _ a1: Float, _ a2: Float, _ b1: Float, _ b2: Float) -> Float
```

Performs a linear mapping from range `<a1, a2>` to range `<b1, b2>` for the given value.

### inverseLerp

```swift title="Declaration"
public static func inverseLerp(_ x: Float, _ y: Float, _ value: Float) -> Float
```

Returns the percentage in the closed interval `[0, 1]` of the given value between start and end.

### lerp

```swift title="Declaration"
public static func lerp(_ x: Float, _ y: Float, _ t: Float) -> Float
```

Returns a value linearly interpolated from two known points based on the given interval.

### damp

```swift title="Declaration"
public static func damp(_ x: Float, _ y: Float, _ lambda: Float, _ dt: Float) -> Float
```

Smoothly interpolates a number from `x` to `y` toward a target using a frame-rate independent damping factor.

### pingpong

```swift title="Declaration"
public static func pingpong(_ x: Float, _ length: Float = 1) -> Float
```

Returns a value that alternates between `0` and the given `length`.

### smoothstep

```swift title="Declaration"
public static func smoothstep(_ x: Float, _ min: Float, _ max: Float) -> Float
```

Returns a smooth Hermite interpolation between `0` and `1` for the given range.

### smootherstep

```swift title="Declaration"
public static func smootherstep(_ x: Float, _ min: Float, _ max: Float) -> Float
```

Returns a smoother Hermite interpolation with zero first and second derivatives at the bounds.

### randInt

```swift title="Declaration"
public static func randInt(_ low: Int, _ high: Int) -> Int
```

Returns a random integer from the inclusive `<low, high>` interval.

### randFloat

```swift title="Declaration"
public static func randFloat(_ low: Float, _ high: Float) -> Float
```

Returns a random float from the `<low, high>` interval.

### randFloatSpread

```swift title="Declaration"
public static func randFloatSpread(_ range: Float) -> Float
```

Returns a random float from the `<-range/2, range/2>` interval.

### seededRandom

```swift title="Declaration"
public static func seededRandom(_ s: Int? = nil) -> Float
```

Returns a deterministic pseudo-random float in the interval `[0, 1]`.

### degToRad

```swift title="Declaration"
public static func degToRad(_ degrees: Float) -> Float
```

Converts degrees to radians.

### radToDeg

```swift title="Declaration"
public static func radToDeg(_ radians: Float) -> Float
```

Converts radians to degrees.

### isPowerOfTwo

```swift title="Declaration"
public static func isPowerOfTwo(_ value: Float) -> Bool
```

Returns `true` if the given integer value is a power of two.

### ceilPowerOfTwo

```swift title="Declaration"
public static func ceilPowerOfTwo(_ value: Float) -> Float
```

Returns the smallest power of two that is greater than or equal to the given number.

### floorPowerOfTwo

```swift title="Declaration"
public static func floorPowerOfTwo(_ value: Float) -> Float
```

Returns the largest power of two that is less than or equal to the given number.

### setQuaternionFromProperEuler

```swift title="Declaration"
public static func setQuaternionFromProperEuler(
    _ q: inout Quaternion,
    _ a: Float,
    _ b: Float,
    _ c: Float,
    _ order: ProperEulerOrder
)
```

Sets the given quaternion from intrinsic proper Euler angles in the given order.

### getNormalizationScale

```swift title="Declaration"
public static func getNormalizationScale(_ kind: TypedArrayKind) -> Float?
```

Returns the normalization factor for the given component kind, or `nil` for floating point storage.

### normalize

```swift title="Declaration"
public static func normalize(_ value: Float, _ kind: TypedArrayKind) -> Float
```

Normalizes a floating point value to the range of the given component kind.

### denormalize

```swift title="Declaration"
public static func denormalize(_ value: Float, _ kind: TypedArrayKind) -> Float
```

Denormalizes a component value according to the given component kind.

Defined in `Sources/ThreeMath/MathUtils.swift` and module `ThreeMath`.

