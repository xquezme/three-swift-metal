---
title: "Vector2"
sidebar_label: "Vector2"
description: "Class representing a 2D vector."
---

```swift title="Declaration"
public struct Vector2: Sendable, Equatable, Hashable, Sequence
```

Class representing a 2D vector.

```js
const a = new THREE.Vector2( 0, 1 );
const b = new THREE.Vector2();
const d = a.distanceTo( b );
```

```swift
var a = Vector2(0, 1)
let b = Vector2()
let d = a.distanceTo(b)
```

## Initializers

### init

```swift title="Declaration"
public init(_ x: Float = 0, _ y: Float = 0)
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

### width

```swift title="Declaration"
public var width: Float
```

Alias for `x`.

### height

```swift title="Declaration"
public var height: Float
```

Alias for `y`.

### isVector2

```swift title="Declaration"
public var isVector2: Bool
```

The type flag corresponding to Three.js `isVector2`.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ x: Float, _ y: Float) -> Self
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
public func clone() -> Vector2
```

### copy

```swift title="Declaration"
public mutating func copy(_ v: Vector2) -> Self
```

### add

```swift title="Declaration"
public mutating func add(_ v: Vector2) -> Self
```

### addScalar

```swift title="Declaration"
public mutating func addScalar(_ s: Float) -> Self
```

### addVectors

```swift title="Declaration"
public mutating func addVectors(_ a: Vector2, _ b: Vector2) -> Self
```

### addScaledVector

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector2, _ s: Float) -> Self
```

### sub

```swift title="Declaration"
public mutating func sub(_ v: Vector2) -> Self
```

### subScalar

```swift title="Declaration"
public mutating func subScalar(_ s: Float) -> Self
```

### subVectors

```swift title="Declaration"
public mutating func subVectors(_ a: Vector2, _ b: Vector2) -> Self
```

### multiply

```swift title="Declaration"
public mutating func multiply(_ v: Vector2) -> Self
```

### multiplyScalar

```swift title="Declaration"
public mutating func multiplyScalar(_ scalar: Float) -> Self
```

### divide

```swift title="Declaration"
public mutating func divide(_ v: Vector2) -> Self
```

### divideScalar

```swift title="Declaration"
public mutating func divideScalar(_ scalar: Float) -> Self
```

### applyMatrix3

```swift title="Declaration"
public mutating func applyMatrix3(_ m: Matrix3) -> Self
```

### min

```swift title="Declaration"
public mutating func min(_ v: Vector2) -> Self
```

### max

```swift title="Declaration"
public mutating func max(_ v: Vector2) -> Self
```

### clamp

```swift title="Declaration"
public mutating func clamp(_ min: Vector2, _ max: Vector2) -> Self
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
public func dot(_ v: Vector2) -> Float
```

### cross

```swift title="Declaration"
public func cross(_ v: Vector2) -> Float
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

### angle

```swift title="Declaration"
public func angle() -> Float
```

### angleTo

```swift title="Declaration"
public func angleTo(_ v: Vector2) -> Float
```

### distanceTo

```swift title="Declaration"
public func distanceTo(_ v: Vector2) -> Float
```

### distanceToSquared

```swift title="Declaration"
public func distanceToSquared(_ v: Vector2) -> Float
```

### manhattanDistanceTo

```swift title="Declaration"
public func manhattanDistanceTo(_ v: Vector2) -> Float
```

### setLength

```swift title="Declaration"
public mutating func setLength(_ length: Float = .nan) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ v: Vector2, _ alpha: Float) -> Self
```

### lerpVectors

```swift title="Declaration"
public mutating func lerpVectors(_ v1: Vector2, _ v2: Vector2, _ alpha: Float) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ v: Vector2) -> Bool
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

### rotateAround

```swift title="Declaration"
public mutating func rotateAround(_ center: Vector2, _ angle: Float) -> Self
```

### random

```swift title="Declaration"
public mutating func random() -> Self
```

### makeIterator

```swift title="Declaration"
public func makeIterator() -> IndexingIterator<[Float]>
```

Defined in `Sources/ThreeMath/Vector2.swift` and module `ThreeMath`.

