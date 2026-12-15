---
title: "Box2"
sidebar_label: "Box2"
description: "An axis-aligned bounding box in 2D space."
---

```swift title="Declaration"
public struct Box2: Sendable, Equatable, Hashable
```

An axis-aligned bounding box in 2D space.

```js
const box = new THREE.Box2();
box.setFromCenterAndSize( new THREE.Vector2( 0, 0 ), new THREE.Vector2( 2, 2 ) );
const center = box.getCenter( new THREE.Vector2() );
```

```swift
var box = Box2()
box.setFromCenterAndSize(Vector2(0, 0), Vector2(2, 2))
var center = Vector2()
box.getCenter(&center)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ min: Vector2 = Vector2(Float.infinity, Float.infinity),
    _ max: Vector2 = Vector2(-Float.infinity, -Float.infinity)
)
```

## Properties

### isBox2

```swift title="Declaration"
public var isBox2: Bool
```

The type flag corresponding to Three.js `isBox2`.

### min

```swift title="Declaration"
public var min: Vector2
```

The lower boundary of the box.

### max

```swift title="Declaration"
public var max: Vector2
```

The upper boundary of the box.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ min: Vector2, _ max: Vector2) -> Self
```

### setFromPoints

```swift title="Declaration"
public mutating func setFromPoints(_ points: [Vector2]) -> Self
```

### setFromCenterAndSize

```swift title="Declaration"
public mutating func setFromCenterAndSize(_ center: Vector2, _ size: Vector2) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Box2
```

### copy

```swift title="Declaration"
public mutating func copy(_ box: Box2) -> Self
```

### makeEmpty

```swift title="Declaration"
public mutating func makeEmpty() -> Self
```

### isEmpty

```swift title="Declaration"
public func isEmpty() -> Bool
```

### getCenter

```swift title="Declaration"
public func getCenter(_ target: inout Vector2) -> Vector2
```

### getSize

```swift title="Declaration"
public func getSize(_ target: inout Vector2) -> Vector2
```

### expandByPoint

```swift title="Declaration"
public mutating func expandByPoint(_ point: Vector2) -> Self
```

### expandByVector

```swift title="Declaration"
public mutating func expandByVector(_ vector: Vector2) -> Self
```

### expandByScalar

```swift title="Declaration"
public mutating func expandByScalar(_ scalar: Float) -> Self
```

### containsPoint

```swift title="Declaration"
public func containsPoint(_ point: Vector2) -> Bool
```

### containsBox

```swift title="Declaration"
public func containsBox(_ box: Box2) -> Bool
```

### getParameter

```swift title="Declaration"
public func getParameter(_ point: Vector2, _ target: inout Vector2) -> Vector2
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box2) -> Bool
```

### clampPoint

```swift title="Declaration"
public func clampPoint(_ point: Vector2, _ target: inout Vector2) -> Vector2
```

### distanceToPoint

```swift title="Declaration"
public func distanceToPoint(_ point: Vector2) -> Float
```

### intersect

```swift title="Declaration"
public mutating func intersect(_ box: Box2) -> Self
```

### union

```swift title="Declaration"
public mutating func union(_ box: Box2) -> Self
```

### translate

```swift title="Declaration"
public mutating func translate(_ offset: Vector2) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ box: Box2) -> Bool
```

Defined in `Sources/ThreeMath/Box2.swift` and module `ThreeMath`.

