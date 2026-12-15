---
title: "Sphere"
sidebar_label: "Sphere"
description: "An analytical 3D sphere defined by a center and radius."
---

```swift title="Declaration"
public struct Sphere: Sendable, Equatable, Hashable
```

An analytical 3D sphere defined by a center and radius.

```js
const sphere = new THREE.Sphere( new THREE.Vector3( 0, 0, 0 ), 5 );
const contains = sphere.containsPoint( new THREE.Vector3( 1, 0, 0 ) );
```

```swift
let sphere = Sphere(Vector3(0, 0, 0), 5)
let contains = sphere.containsPoint(Vector3(1, 0, 0))
```

## Nested Types

### JSON

```swift title="Declaration"
public struct JSON: Sendable, Equatable, Hashable
```

A serialized representation of a bounding sphere.

```js
const json = sphere.toJSON();
```

```swift
let json = sphere.toJSON()
```

#### Initializers

##### init

```swift title="Declaration"
public init(radius: Float, center: [Float])
```

#### Properties

##### radius

```swift title="Declaration"
public var radius: Float
```

##### center

```swift title="Declaration"
public var center: [Float]
```

## Initializers

### init

```swift title="Declaration"
public init(_ center: Vector3 = Vector3(), _ radius: Float = -1)
```

## Properties

### isSphere

```swift title="Declaration"
public var isSphere: Bool
```

The type flag corresponding to Three.js `isSphere`.

### center

```swift title="Declaration"
public var center: Vector3
```

The center of the sphere.

### radius

```swift title="Declaration"
public var radius: Float
```

The radius of the sphere.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ center: Vector3, _ radius: Float) -> Self
```

### setFromPoints

```swift title="Declaration"
public mutating func setFromPoints(_ points: [Vector3], _ optionalCenter: Vector3? = nil) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ sphere: Sphere) -> Self
```

### isEmpty

```swift title="Declaration"
public func isEmpty() -> Bool
```

### makeEmpty

```swift title="Declaration"
public mutating func makeEmpty() -> Self
```

### containsPoint

```swift title="Declaration"
public func containsPoint(_ point: Vector3) -> Bool
```

### distanceToPoint

```swift title="Declaration"
public func distanceToPoint(_ point: Vector3) -> Float
```

### intersectsSphere

```swift title="Declaration"
public func intersectsSphere(_ sphere: Sphere) -> Bool
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box3) -> Bool
```

### intersectsPlane

```swift title="Declaration"
public func intersectsPlane(_ plane: Plane) -> Bool
```

### clampPoint

```swift title="Declaration"
public func clampPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3
```

### getBoundingBox

```swift title="Declaration"
public func getBoundingBox(_ target: inout Box3) -> Box3
```

### applyMatrix4

```swift title="Declaration"
public mutating func applyMatrix4(_ matrix: Matrix4) -> Self
```

### translate

```swift title="Declaration"
public mutating func translate(_ offset: Vector3) -> Self
```

### expandByPoint

```swift title="Declaration"
public mutating func expandByPoint(_ point: Vector3) -> Self
```

### union

```swift title="Declaration"
public mutating func union(_ sphere: Sphere) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ sphere: Sphere) -> Bool
```

### clone

```swift title="Declaration"
public func clone() -> Sphere
```

### toJSON

```swift title="Declaration"
public func toJSON() -> JSON
```

### fromJSON

```swift title="Declaration"
public mutating func fromJSON(_ json: JSON) -> Self
```

Defined in `Sources/ThreeMath/Sphere.swift` and module `ThreeMath`.

