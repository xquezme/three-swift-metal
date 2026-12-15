---
title: "Box3"
sidebar_label: "Box3"
description: "An axis-aligned bounding box in 3D space."
---

```swift title="Declaration"
public struct Box3: Sendable, Equatable, Hashable
```

An axis-aligned bounding box in 3D space.

```js
const box = new THREE.Box3();
box.setFromCenterAndSize( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 2, 2, 2 ) );
const center = box.getCenter( new THREE.Vector3() );
```

```swift
var box = Box3()
box.setFromCenterAndSize(Vector3(0, 0, 0), Vector3(2, 2, 2))
var center = Vector3()
box.getCenter(&center)
```

## Nested Types

### JSON

```swift title="Declaration"
public struct JSON: Sendable, Equatable, Hashable
```

A serialized representation of a bounding box.

```js
const json = box.toJSON();
```

```swift
let json = box.toJSON()
```

#### Initializers

##### init

```swift title="Declaration"
public init(min: [Float], max: [Float])
```

#### Properties

##### min

```swift title="Declaration"
public var min: [Float]
```

##### max

```swift title="Declaration"
public var max: [Float]
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ min: Vector3 = Vector3(Float.infinity, Float.infinity, Float.infinity),
    _ max: Vector3 = Vector3(-Float.infinity, -Float.infinity, -Float.infinity)
)
```

## Properties

### isBox3

```swift title="Declaration"
public var isBox3: Bool
```

The type flag corresponding to Three.js `isBox3`.

### min

```swift title="Declaration"
public var min: Vector3
```

The lower boundary of the box.

### max

```swift title="Declaration"
public var max: Vector3
```

The upper boundary of the box.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ min: Vector3, _ max: Vector3) -> Self
```

### setFromArray

```swift title="Declaration"
public mutating func setFromArray(_ array: [Float]) -> Self
```

### setFromBufferAttribute

```swift title="Declaration"
public mutating func setFromBufferAttribute(_ attribute: any BufferAttributeReadable) -> Self
```

### setFromPoints

```swift title="Declaration"
public mutating func setFromPoints(_ points: [Vector3]) -> Self
```

### setFromCenterAndSize

```swift title="Declaration"
public mutating func setFromCenterAndSize(_ center: Vector3, _ size: Vector3) -> Self
```

### setFromObject

```swift title="Declaration"
public mutating func setFromObject(_ object: any Object3DBoundsSource, _ precise: Bool = false) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Box3
```

### copy

```swift title="Declaration"
public mutating func copy(_ box: Box3) -> Self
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
public func getCenter(_ target: inout Vector3) -> Vector3
```

### getSize

```swift title="Declaration"
public func getSize(_ target: inout Vector3) -> Vector3
```

### expandByPoint

```swift title="Declaration"
public mutating func expandByPoint(_ point: Vector3) -> Self
```

### expandByVector

```swift title="Declaration"
public mutating func expandByVector(_ vector: Vector3) -> Self
```

### expandByScalar

```swift title="Declaration"
public mutating func expandByScalar(_ scalar: Float) -> Self
```

### expandByObject

```swift title="Declaration"
public mutating func expandByObject(_ object: any Object3DBoundsSource, _ precise: Bool = false) -> Self
```

### containsPoint

```swift title="Declaration"
public func containsPoint(_ point: Vector3) -> Bool
```

### containsBox

```swift title="Declaration"
public func containsBox(_ box: Box3) -> Bool
```

### getParameter

```swift title="Declaration"
public func getParameter(_ point: Vector3, _ target: inout Vector3) -> Vector3
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box3) -> Bool
```

### intersectsSphere

```swift title="Declaration"
public func intersectsSphere(_ sphere: Sphere) -> Bool
```

### intersectsPlane

```swift title="Declaration"
public func intersectsPlane(_ plane: Plane) -> Bool
```

### intersectsTriangle

```swift title="Declaration"
public func intersectsTriangle(_ triangle: Triangle) -> Bool
```

### clampPoint

```swift title="Declaration"
public func clampPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3
```

### distanceToPoint

```swift title="Declaration"
public func distanceToPoint(_ point: Vector3) -> Float
```

### getBoundingSphere

```swift title="Declaration"
public func getBoundingSphere(_ target: inout Sphere) -> Sphere
```

### intersect

```swift title="Declaration"
public mutating func intersect(_ box: Box3) -> Self
```

### union

```swift title="Declaration"
public mutating func union(_ box: Box3) -> Self
```

### applyMatrix4

```swift title="Declaration"
public mutating func applyMatrix4(_ matrix: Matrix4) -> Self
```

### translate

```swift title="Declaration"
public mutating func translate(_ offset: Vector3) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ box: Box3) -> Bool
```

### toJSON

```swift title="Declaration"
public func toJSON() -> JSON
```

### fromJSON

```swift title="Declaration"
public mutating func fromJSON(_ json: JSON) -> Self
```

Defined in `Sources/ThreeMath/Box3.swift` and module `ThreeMath`.

