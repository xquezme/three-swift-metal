---
title: "Triangle"
sidebar_label: "Triangle"
description: "A geometric triangle defined by three corner vertices."
---

```swift title="Declaration"
public struct Triangle: Sendable, Equatable, Hashable
```

A geometric triangle defined by three corner vertices.

```js
const triangle = new THREE.Triangle(
  new THREE.Vector3( 0, 0, 0 ),
  new THREE.Vector3( 1, 0, 0 ),
  new THREE.Vector3( 0, 1, 0 )
);
const area = triangle.getArea();
```

```swift
let triangle = Triangle(
    Vector3(0, 0, 0),
    Vector3(1, 0, 0),
    Vector3(0, 1, 0)
)
let area = triangle.getArea()
```

## Initializers

### init

```swift title="Declaration"
public init(_ a: Vector3 = Vector3(), _ b: Vector3 = Vector3(), _ c: Vector3 = Vector3())
```

## Properties

### a

```swift title="Declaration"
public var a: Vector3
```

The first corner of the triangle.

### b

```swift title="Declaration"
public var b: Vector3
```

The second corner of the triangle.

### c

```swift title="Declaration"
public var c: Vector3
```

The third corner of the triangle.

## Methods

### getNormal

```swift title="Declaration"
public static func getNormal(_ a: Vector3, _ b: Vector3, _ c: Vector3, _ target: inout Vector3) -> Vector3
```

### getBarycoord

```swift title="Declaration"
public static func getBarycoord(
    _ point: Vector3,
    _ a: Vector3,
    _ b: Vector3,
    _ c: Vector3,
    _ target: inout Vector3
) -> Vector3?
```

### containsPoint

```swift title="Declaration"
public static func containsPoint(_ point: Vector3, _ a: Vector3, _ b: Vector3, _ c: Vector3) -> Bool
```

### getInterpolation

```swift title="Declaration"
public static func getInterpolation(
    _ point: Vector3,
    _ p1: Vector3,
    _ p2: Vector3,
    _ p3: Vector3,
    _ v1: Vector3,
    _ v2: Vector3,
    _ v3: Vector3,
    _ target: inout Vector3
) -> Vector3?
```

### getInterpolation (2)

```swift title="Declaration"
public static func getInterpolation(
    _ point: Vector3,
    _ p1: Vector3,
    _ p2: Vector3,
    _ p3: Vector3,
    _ v1: Vector4,
    _ v2: Vector4,
    _ v3: Vector4,
    _ target: inout Vector4
) -> Vector4?
```

### getInterpolatedAttribute

```swift title="Declaration"
public static func getInterpolatedAttribute(
    _ attr: any BufferAttributeReadable,
    _ i1: Int,
    _ i2: Int,
    _ i3: Int,
    _ barycoord: Vector3,
    _ target: inout Vector3
) -> Vector3
```

### isFrontFacing

```swift title="Declaration"
public static func isFrontFacing(_ a: Vector3, _ b: Vector3, _ c: Vector3, _ direction: Vector3) -> Bool
```

### set

```swift title="Declaration"
public mutating func set(_ a: Vector3, _ b: Vector3, _ c: Vector3) -> Self
```

### setFromPointsAndIndices

```swift title="Declaration"
public mutating func setFromPointsAndIndices(_ points: [Vector3], _ i0: Int, _ i1: Int, _ i2: Int) -> Self
```

### setFromAttributeAndIndices

```swift title="Declaration"
public mutating func setFromAttributeAndIndices(
    _ attribute: any BufferAttributeReadable,
    _ i0: Int,
    _ i1: Int,
    _ i2: Int
) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Triangle
```

### copy

```swift title="Declaration"
public mutating func copy(_ triangle: Triangle) -> Self
```

### getArea

```swift title="Declaration"
public func getArea() -> Float
```

### getMidpoint

```swift title="Declaration"
public func getMidpoint(_ target: inout Vector3) -> Vector3
```

### getNormal (2)

```swift title="Declaration"
public func getNormal(_ target: inout Vector3) -> Vector3
```

### getPlane

```swift title="Declaration"
public func getPlane(_ target: inout Plane) -> Plane
```

### getBarycoord (2)

```swift title="Declaration"
public func getBarycoord(_ point: Vector3, _ target: inout Vector3) -> Vector3?
```

### getInterpolation (3)

```swift title="Declaration"
public func getInterpolation(
    _ point: Vector3,
    _ v1: Vector3,
    _ v2: Vector3,
    _ v3: Vector3,
    _ target: inout Vector3
) -> Vector3?
```

### getInterpolation (4)

```swift title="Declaration"
public func getInterpolation(
    _ point: Vector3,
    _ v1: Vector4,
    _ v2: Vector4,
    _ v3: Vector4,
    _ target: inout Vector4
) -> Vector4?
```

### containsPoint (2)

```swift title="Declaration"
public func containsPoint(_ point: Vector3) -> Bool
```

### isFrontFacing (2)

```swift title="Declaration"
public func isFrontFacing(_ direction: Vector3) -> Bool
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box3) -> Bool
```

### closestPointToPoint

```swift title="Declaration"
public func closestPointToPoint(_ p: Vector3, _ target: inout Vector3) -> Vector3
```

### equals

```swift title="Declaration"
public func equals(_ triangle: Triangle) -> Bool
```

Defined in `Sources/ThreeMath/Triangle.swift` and module `ThreeMath`.

