---
title: "Quaternion"
sidebar_label: "Quaternion"
description: "A quaternion. Quaternions represent rotations."
---

```swift title="Declaration"
public struct Quaternion: Sendable, Equatable, Hashable, Sequence
```

A quaternion. Quaternions represent rotations.

```js
const quaternion = new THREE.Quaternion();
quaternion.setFromAxisAngle( new THREE.Vector3( 0, 1, 0 ), Math.PI / 2 );
const vector = new THREE.Vector3( 1, 0, 0 );
vector.applyQuaternion( quaternion );
```

```swift
var quaternion = Quaternion()
quaternion.setFromAxisAngle(Vector3(0, 1, 0), .pi / 2)
var vector = Vector3(1, 0, 0)
vector.applyQuaternion(quaternion)
```

## Initializers

### init

```swift title="Declaration"
public init(_ x: CGFloat = 0, _ y: CGFloat = 0, _ z: CGFloat = 0, _ w: CGFloat = 1)
```

## Properties

### x

```swift title="Declaration"
public var x: CGFloat
```

The x value of this quaternion.

### y

```swift title="Declaration"
public var y: CGFloat
```

The y value of this quaternion.

### z

```swift title="Declaration"
public var z: CGFloat
```

The z value of this quaternion.

### w

```swift title="Declaration"
public var w: CGFloat
```

The w value of this quaternion.

### isQuaternion

```swift title="Declaration"
public var isQuaternion: Bool
```

The type flag corresponding to Three.js `isQuaternion`.

## Methods

### slerpFlat

```swift title="Declaration"
public static func slerpFlat(
    _ dst: inout [CGFloat],
    _ dstOffset: Int,
    _ src0: [CGFloat],
    _ srcOffset0: Int,
    _ src1: [CGFloat],
    _ srcOffset1: Int,
    _ t: CGFloat,
)
```

Interpolates between two quaternions via SLERP in flat arrays.

### multiplyQuaternionsFlat

```swift title="Declaration"
public static func multiplyQuaternionsFlat(
    _ dst: inout [CGFloat],
    _ dstOffset: Int,
    _ src0: [CGFloat],
    _ srcOffset0: Int,
    _ src1: [CGFloat],
    _ srcOffset1: Int,
) -> [CGFloat]
```

Multiplies two quaternions stored in flat arrays.

### set

```swift title="Declaration"
public mutating func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Quaternion
```

### copy

```swift title="Declaration"
public mutating func copy(_ quaternion: Quaternion) -> Self
```

### setFromEuler

```swift title="Declaration"
public mutating func setFromEuler(_ euler: Euler, _ update: Bool = true) -> Self
```

### setFromAxisAngle

```swift title="Declaration"
public mutating func setFromAxisAngle(_ axis: Vector3, _ angle: CGFloat) -> Self
```

### setFromRotationMatrix

```swift title="Declaration"
public mutating func setFromRotationMatrix(_ m: Matrix4) -> Self
```

### setFromUnitVectors

```swift title="Declaration"
public mutating func setFromUnitVectors(_ vFrom: Vector3, _ vTo: Vector3) -> Self
```

### angleTo

```swift title="Declaration"
public func angleTo(_ q: Quaternion) -> CGFloat
```

### rotateTowards

```swift title="Declaration"
public mutating func rotateTowards(_ q: Quaternion, _ step: CGFloat) -> Self
```

### identity

```swift title="Declaration"
public mutating func identity() -> Self
```

### invert

```swift title="Declaration"
public mutating func invert() -> Self
```

### conjugate

```swift title="Declaration"
public mutating func conjugate() -> Self
```

### dot

```swift title="Declaration"
public func dot(_ v: Quaternion) -> CGFloat
```

### lengthSq

```swift title="Declaration"
public func lengthSq() -> CGFloat
```

### length

```swift title="Declaration"
public func length() -> CGFloat
```

### normalize

```swift title="Declaration"
public mutating func normalize() -> Self
```

### multiply

```swift title="Declaration"
public mutating func multiply(_ q: Quaternion) -> Self
```

### premultiply

```swift title="Declaration"
public mutating func premultiply(_ q: Quaternion) -> Self
```

### multiplyQuaternions

```swift title="Declaration"
public mutating func multiplyQuaternions(_ a: Quaternion, _ b: Quaternion) -> Self
```

### slerp

```swift title="Declaration"
public mutating func slerp(_ qb: Quaternion, _ t: CGFloat) -> Self
```

### slerpQuaternions

```swift title="Declaration"
public mutating func slerpQuaternions(_ qa: Quaternion, _ qb: Quaternion, _ t: CGFloat) -> Self
```

### random

```swift title="Declaration"
public mutating func random() -> Self
```

### equals

```swift title="Declaration"
public func equals(_ quaternion: Quaternion) -> Bool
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

### fromBufferAttribute

```swift title="Declaration"
public mutating func fromBufferAttribute(_ attribute: BufferAttributeReadable, _ index: Int) -> Self
```

### toJSON

```swift title="Declaration"
public func toJSON() -> [CGFloat]
```

### makeIterator

```swift title="Declaration"
public func makeIterator() -> IndexingIterator<[CGFloat]>
```

### operator ==

```swift title="Declaration"
public static func == (lhs: Quaternion, rhs: Quaternion) -> Bool
```

### hash

```swift title="Declaration"
public func hash(into hasher: inout Hasher)
```

Defined in `Sources/ThreeMath/Math/Quaternion.swift` and module `ThreeMath`.

