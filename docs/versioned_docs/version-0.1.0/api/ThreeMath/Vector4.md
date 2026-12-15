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
public init(_ x: Float = 0, _ y: Float = 0, _ z: Float = 0, _ w: Float = 1)
```

## Properties

### x

```swift title="Declaration"
public var x: Float
```

The x value of this vector.

### y

```swift title="Declaration"
public var y: Float
```

The y value of this vector.

### z

```swift title="Declaration"
public var z: Float
```

The z value of this vector.

### w

```swift title="Declaration"
public var w: Float
```

The w value of this vector.

### width

```swift title="Declaration"
public var width: Float
```

Alias for `z`.

### height

```swift title="Declaration"
public var height: Float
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
public mutating func set(_ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Self
```

### setScalar

```swift title="Declaration"
public mutating func setScalar(_ scalar: Float) -> Self
```

### setX

```swift title="Declaration"
public mutating func setX(_ x: Float) -> Self
```

### setY

```swift title="Declaration"
public mutating func setY(_ y: Float) -> Self
```

### setZ

```swift title="Declaration"
public mutating func setZ(_ z: Float) -> Self
```

### setW

```swift title="Declaration"
public mutating func setW(_ w: Float) -> Self
```

### setComponent

```swift title="Declaration"
public mutating func setComponent(_ index: Int, _ value: Float) throws -> Self
```

### getComponent

```swift title="Declaration"
public func getComponent(_ index: Int) throws -> Float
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
public mutating func addScalar(_ s: Float) -> Self
```

### addVectors

```swift title="Declaration"
public mutating func addVectors(_ a: Vector4, _ b: Vector4) -> Self
```

### addScaledVector

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector4, _ s: Float) -> Self
```

### addScaledVector (2)

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector3, _ s: Float) -> Self
```

### sub

```swift title="Declaration"
public mutating func sub(_ v: Vector4) -> Self
```

### subScalar

```swift title="Declaration"
public mutating func subScalar(_ s: Float) -> Self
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
public mutating func multiplyScalar(_ scalar: Float) -> Self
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
public mutating func divideScalar(_ scalar: Float) -> Self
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
public mutating func clampScalar(_ minVal: Float, _ maxVal: Float) -> Self
```

### clampLength

```swift title="Declaration"
public mutating func clampLength(_ min: Float, _ max: Float) -> Self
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
public func dot(_ v: Vector4) -> Float
```

### lengthSq

```swift title="Declaration"
public func lengthSq() -> Float
```

### length

```swift title="Declaration"
public func length() -> Float
```

### manhattanLength

```swift title="Declaration"
public func manhattanLength() -> Float
```

### normalize

```swift title="Declaration"
public mutating func normalize() -> Self
```

### setLength

```swift title="Declaration"
public mutating func setLength(_ length: Float = .nan) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ v: Vector4, _ alpha: Float) -> Self
```

### lerpVectors

```swift title="Declaration"
public mutating func lerpVectors(_ v1: Vector4, _ v2: Vector4, _ alpha: Float) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ v: Vector4) -> Bool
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
public func makeIterator() -> IndexingIterator<[Float]>
```

Defined in `Sources/ThreeMath/Vector4.swift` and module `ThreeMath`.

