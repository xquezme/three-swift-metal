---
title: "Vector4"
sidebar_label: "Vector4"
description: "Class representing a 4D vector."
---

```swift title="Declaration"
public struct Vector4: Sendable, Equatable, Hashable, Sequence
```

Class representing a 4D vector.

```js
const a = new THREE.Vector4( 0, 1, 0, 0 );
const b = new THREE.Vector4();
const d = a.dot( b );
```

```swift
var a = Vector4(0, 1, 0, 0)
let b = Vector4()
let d = a.dot(b)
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

The x value of this vector.

### y

```swift title="Declaration"
public var y: CGFloat
```

The y value of this vector.

### z

```swift title="Declaration"
public var z: CGFloat
```

The z value of this vector.

### w

```swift title="Declaration"
public var w: CGFloat
```

The w value of this vector.

### width

```swift title="Declaration"
public var width: CGFloat
```

Alias for `z`.

### height

```swift title="Declaration"
public var height: CGFloat
```

Alias for `w`.

### isVector4

```swift title="Declaration"
public var isVector4: Bool
```

The type flag corresponding to Three.js `isVector4`.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Self
```

### setScalar

```swift title="Declaration"
public mutating func setScalar(_ scalar: CGFloat) -> Self
```

### setX

```swift title="Declaration"
public mutating func setX(_ x: CGFloat) -> Self
```

### setY

```swift title="Declaration"
public mutating func setY(_ y: CGFloat) -> Self
```

### setZ

```swift title="Declaration"
public mutating func setZ(_ z: CGFloat) -> Self
```

### setW

```swift title="Declaration"
public mutating func setW(_ w: CGFloat) -> Self
```

### setComponent

```swift title="Declaration"
public mutating func setComponent(_ index: Int, _ value: CGFloat) throws -> Self
```

### getComponent

```swift title="Declaration"
public func getComponent(_ index: Int) throws -> CGFloat
```

### clone

```swift title="Declaration"
public func clone() -> Vector4
```

### copy

```swift title="Declaration"
public mutating func copy(_ v: Vector4) -> Self
```

### copy (2)

```swift title="Declaration"
public mutating func copy(_ v: Vector3) -> Self
```

### add

```swift title="Declaration"
public mutating func add(_ v: Vector4) -> Self
```

### addScalar

```swift title="Declaration"
public mutating func addScalar(_ s: CGFloat) -> Self
```

### addVectors

```swift title="Declaration"
public mutating func addVectors(_ a: Vector4, _ b: Vector4) -> Self
```

### addScaledVector

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector4, _ s: CGFloat) -> Self
```

### addScaledVector (2)

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector3, _ s: CGFloat) -> Self
```

### sub

```swift title="Declaration"
public mutating func sub(_ v: Vector4) -> Self
```

### subScalar

```swift title="Declaration"
public mutating func subScalar(_ s: CGFloat) -> Self
```

### subVectors

```swift title="Declaration"
public mutating func subVectors(_ a: Vector4, _ b: Vector4) -> Self
```

### multiply

```swift title="Declaration"
public mutating func multiply(_ v: Vector4) -> Self
```

### multiplyScalar

```swift title="Declaration"
public mutating func multiplyScalar(_ scalar: CGFloat) -> Self
```

### applyMatrix4

```swift title="Declaration"
public mutating func applyMatrix4(_ m: Matrix4) -> Self
```

### divide

```swift title="Declaration"
public mutating func divide(_ v: Vector4) -> Self
```

### divideScalar

```swift title="Declaration"
public mutating func divideScalar(_ scalar: CGFloat) -> Self
```

### setAxisAngleFromQuaternion

```swift title="Declaration"
public mutating func setAxisAngleFromQuaternion(_ q: Quaternion) -> Self
```

### setAxisAngleFromRotationMatrix

```swift title="Declaration"
public mutating func setAxisAngleFromRotationMatrix(_ m: Matrix4) -> Self
```

### setFromMatrixPosition

```swift title="Declaration"
public mutating func setFromMatrixPosition(_ m: Matrix4) -> Self
```

### min

```swift title="Declaration"
public mutating func min(_ v: Vector4) -> Self
```

### max

```swift title="Declaration"
public mutating func max(_ v: Vector4) -> Self
```

### clamp

```swift title="Declaration"
public mutating func clamp(_ min: Vector4, _ max: Vector4) -> Self
```

### clampScalar

```swift title="Declaration"
public mutating func clampScalar(_ minVal: CGFloat, _ maxVal: CGFloat) -> Self
```

### clampLength

```swift title="Declaration"
public mutating func clampLength(_ min: CGFloat, _ max: CGFloat) -> Self
```

### floor

```swift title="Declaration"
public mutating func floor() -> Self
```

### ceil

```swift title="Declaration"
public mutating func ceil() -> Self
```

### round

```swift title="Declaration"
public mutating func round() -> Self
```

### roundToZero

```swift title="Declaration"
public mutating func roundToZero() -> Self
```

### negate

```swift title="Declaration"
public mutating func negate() -> Self
```

### dot

```swift title="Declaration"
public func dot(_ v: Vector4) -> CGFloat
```

### lengthSq

```swift title="Declaration"
public func lengthSq() -> CGFloat
```

### length

```swift title="Declaration"
public func length() -> CGFloat
```

### manhattanLength

```swift title="Declaration"
public func manhattanLength() -> CGFloat
```

### normalize

```swift title="Declaration"
public mutating func normalize() -> Self
```

### setLength

```swift title="Declaration"
public mutating func setLength(_ length: CGFloat = .nan) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ v: Vector4, _ alpha: CGFloat) -> Self
```

### lerpVectors

```swift title="Declaration"
public mutating func lerpVectors(_ v1: Vector4, _ v2: Vector4, _ alpha: CGFloat) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ v: Vector4) -> Bool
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

### random

```swift title="Declaration"
public mutating func random() -> Self
```

### makeIterator

```swift title="Declaration"
public func makeIterator() -> IndexingIterator<[CGFloat]>
```

Defined in `Sources/ThreeMath/Math/Vector4.swift` and module `ThreeMath`.

