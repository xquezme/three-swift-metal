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
public init(_ x: CGFloat = 0, _ y: CGFloat = 0)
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

### width

```swift title="Declaration"
public var width: CGFloat
```

Alias for `x`.

### height

```swift title="Declaration"
public var height: CGFloat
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
public mutating func set(_ x: CGFloat, _ y: CGFloat) -> Self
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
public mutating func addScalar(_ s: CGFloat) -> Self
```

### addVectors

```swift title="Declaration"
public mutating func addVectors(_ a: Vector2, _ b: Vector2) -> Self
```

### addScaledVector

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector2, _ s: CGFloat) -> Self
```

### sub

```swift title="Declaration"
public mutating func sub(_ v: Vector2) -> Self
```

### subScalar

```swift title="Declaration"
public mutating func subScalar(_ s: CGFloat) -> Self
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
public mutating func multiplyScalar(_ scalar: CGFloat) -> Self
```

### divide

```swift title="Declaration"
public mutating func divide(_ v: Vector2) -> Self
```

### divideScalar

```swift title="Declaration"
public mutating func divideScalar(_ scalar: CGFloat) -> Self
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
public func dot(_ v: Vector2) -> CGFloat
```

### cross

```swift title="Declaration"
public func cross(_ v: Vector2) -> CGFloat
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

### angle

```swift title="Declaration"
public func angle() -> CGFloat
```

### angleTo

```swift title="Declaration"
public func angleTo(_ v: Vector2) -> CGFloat
```

### distanceTo

```swift title="Declaration"
public func distanceTo(_ v: Vector2) -> CGFloat
```

### distanceToSquared

```swift title="Declaration"
public func distanceToSquared(_ v: Vector2) -> CGFloat
```

### manhattanDistanceTo

```swift title="Declaration"
public func manhattanDistanceTo(_ v: Vector2) -> CGFloat
```

### setLength

```swift title="Declaration"
public mutating func setLength(_ length: CGFloat = .nan) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ v: Vector2, _ alpha: CGFloat) -> Self
```

### lerpVectors

```swift title="Declaration"
public mutating func lerpVectors(_ v1: Vector2, _ v2: Vector2, _ alpha: CGFloat) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ v: Vector2) -> Bool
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

### rotateAround

```swift title="Declaration"
public mutating func rotateAround(_ center: Vector2, _ angle: CGFloat) -> Self
```

### random

```swift title="Declaration"
public mutating func random() -> Self
```

### makeIterator

```swift title="Declaration"
public func makeIterator() -> IndexingIterator<[CGFloat]>
```

Defined in `Sources/ThreeMath/Math/Vector2.swift` and module `ThreeMath`.

