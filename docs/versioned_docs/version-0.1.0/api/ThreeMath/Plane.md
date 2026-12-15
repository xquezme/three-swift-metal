---
title: "Plane"
sidebar_label: "Plane"
description: "A two-dimensional surface in 3D space represented by a unit normal and a constant."
---

```swift title="Declaration"
public struct Plane: Sendable, Equatable, Hashable
```

A two-dimensional surface in 3D space represented by a unit normal and a constant.

```js
const plane = new THREE.Plane( new THREE.Vector3( 0, 1, 0 ), 0 );
const distance = plane.distanceToPoint( new THREE.Vector3( 0, 2, 0 ) );
```

```swift
let plane = Plane(Vector3(0, 1, 0), 0)
let distance = plane.distanceToPoint(Vector3(0, 2, 0))
```

## Nested Types

### JSON

```swift title="Declaration"
public struct JSON: Sendable, Equatable, Hashable
```

A serialized representation of a plane.

```js
const json = plane.toJSON();
```

```swift
let json = plane.toJSON()
```

#### Initializers

##### init

```swift title="Declaration"
public init(normal: [Float], constant: Float)
```

#### Properties

##### normal

```swift title="Declaration"
public var normal: [Float]
```

##### constant

```swift title="Declaration"
public var constant: Float
```

## Initializers

### init

```swift title="Declaration"
public init(_ normal: Vector3 = Vector3(1, 0, 0), _ constant: Float = 0)
```

## Properties

### isPlane

```swift title="Declaration"
public var isPlane: Bool
```

The type flag corresponding to Three.js `isPlane`.

### normal

```swift title="Declaration"
public var normal: Vector3
```

A unit length vector defining the normal of the plane.

### constant

```swift title="Declaration"
public var constant: Float
```

The signed distance from the origin to the plane.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ normal: Vector3, _ constant: Float) -> Self
```

### setComponents

```swift title="Declaration"
public mutating func setComponents(_ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Self
```

### setFromNormalAndCoplanarPoint

```swift title="Declaration"
public mutating func setFromNormalAndCoplanarPoint(_ normal: Vector3, _ point: Vector3) -> Self
```

### setFromCoplanarPoints

```swift title="Declaration"
public mutating func setFromCoplanarPoints(_ a: Vector3, _ b: Vector3, _ c: Vector3) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ plane: Plane) -> Self
```

### normalize

```swift title="Declaration"
public mutating func normalize() -> Self
```

### negate

```swift title="Declaration"
public mutating func negate() -> Self
```

### distanceToPoint

```swift title="Declaration"
public func distanceToPoint(_ point: Vector3) -> Float
```

### distanceToSphere

```swift title="Declaration"
public func distanceToSphere(_ sphere: Sphere) -> Float
```

### projectPoint

```swift title="Declaration"
public func projectPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3
```

### intersectLine

```swift title="Declaration"
public func intersectLine(_ line: Line3, _ target: inout Vector3, _ clampToLine: Bool = true) -> Vector3?
```

### intersectsLine

```swift title="Declaration"
public func intersectsLine(_ line: Line3) -> Bool
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box3) -> Bool
```

### intersectsSphere

```swift title="Declaration"
public func intersectsSphere(_ sphere: Sphere) -> Bool
```

### coplanarPoint

```swift title="Declaration"
public func coplanarPoint(_ target: inout Vector3) -> Vector3
```

### applyMatrix4

```swift title="Declaration"
public mutating func applyMatrix4(_ matrix: Matrix4, _ optionalNormalMatrix: Matrix3? = nil) -> Self
```

### translate

```swift title="Declaration"
public mutating func translate(_ offset: Vector3) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ plane: Plane) -> Bool
```

### clone

```swift title="Declaration"
public func clone() -> Plane
```

### toJSON

```swift title="Declaration"
public func toJSON() -> JSON
```

### fromJSON

```swift title="Declaration"
public mutating func fromJSON(_ json: JSON) -> Self
```

Defined in `Sources/ThreeMath/Plane.swift` and module `ThreeMath`.

