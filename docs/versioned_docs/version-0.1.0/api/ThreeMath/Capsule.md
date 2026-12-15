---
title: "Capsule"
sidebar_label: "Capsule"
description: "A capsule defined by a line segment and a radius."
---

```swift title="Declaration"
public struct Capsule: Sendable, Equatable, Hashable
```

A capsule defined by a line segment and a radius.

```js
const capsule = new Capsule( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 0, 1, 0 ), 1 );
const hits = capsule.intersectsBox( box );
```

```swift
let capsule = Capsule(Vector3(0, 0, 0), Vector3(0, 1, 0), 1)
let hits = capsule.intersectsBox(box)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ start: Vector3 = Vector3(0, 0, 0),
    _ end: Vector3 = Vector3(0, 1, 0),
    _ radius: Float = 1
)
```

## Properties

### start

```swift title="Declaration"
public var start: Vector3
```

The start point of the capsule's central segment.

### end

```swift title="Declaration"
public var end: Vector3
```

The end point of the capsule's central segment.

### radius

```swift title="Declaration"
public var radius: Float
```

The capsule radius.

## Methods

### clone

```swift title="Declaration"
public func clone() -> Capsule
```

Returns a copy of this capsule.

### set

```swift title="Declaration"
public mutating func set(_ start: Vector3, _ end: Vector3, _ radius: Float) -> Self
```

Sets the capsule values.

### copy

```swift title="Declaration"
public mutating func copy(_ capsule: Capsule) -> Self
```

Copies values from another capsule.

### getCenter

```swift title="Declaration"
public func getCenter(_ target: inout Vector3) -> Vector3
```

Writes the capsule center into the target vector.

### translate

```swift title="Declaration"
public mutating func translate(_ v: Vector3) -> Self
```

Translates the capsule segment by the given vector.

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box3) -> Bool
```

Returns whether the capsule intersects an axis-aligned box.

Defined in `Sources/ThreeMath/Capsule.swift` and module `ThreeMath`.

