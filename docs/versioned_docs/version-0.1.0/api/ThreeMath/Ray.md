---
title: "Ray"
sidebar_label: "Ray"
description: "A ray that emits from an origin in a direction."
---

```swift title="Declaration"
public struct Ray: Sendable, Equatable, Hashable
```

A ray that emits from an origin in a direction.

```js
const ray = new THREE.Ray( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 0, 0, - 1 ) );
const point = ray.at( 5, new THREE.Vector3() );
```

```swift
let ray = Ray(Vector3(0, 0, 0), Vector3(0, 0, -1))
var point = Vector3()
ray.at(5, &point)
```

## Initializers

### init

```swift title="Declaration"
public init(_ origin: Vector3 = Vector3(), _ direction: Vector3 = Vector3(0, 0, -1))
```

## Properties

### origin

```swift title="Declaration"
public var origin: Vector3
```

The origin of the ray.

### direction

```swift title="Declaration"
public var direction: Vector3
```

The normalized direction of the ray.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ origin: Vector3, _ direction: Vector3) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ ray: Ray) -> Self
```

### at

```swift title="Declaration"
public func at(_ t: Float, _ target: inout Vector3) -> Vector3
```

### lookAt

```swift title="Declaration"
public mutating func lookAt(_ v: Vector3) -> Self
```

### recast

```swift title="Declaration"
public mutating func recast(_ t: Float) -> Self
```

### closestPointToPoint

```swift title="Declaration"
public func closestPointToPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3
```

### distanceToPoint

```swift title="Declaration"
public func distanceToPoint(_ point: Vector3) -> Float
```

### distanceSqToPoint

```swift title="Declaration"
public func distanceSqToPoint(_ point: Vector3) -> Float
```

### distanceSqToSegment

```swift title="Declaration"
public func distanceSqToSegment(_ v0: Vector3, _ v1: Vector3) -> Float
```

### distanceSqToSegment (2)

```swift title="Declaration"
public func distanceSqToSegment(_ v0: Vector3, _ v1: Vector3, _ optionalPointOnRay: inout Vector3) -> Float
```

### distanceSqToSegment (3)

```swift title="Declaration"
public func distanceSqToSegment(
    _ v0: Vector3,
    _ v1: Vector3,
    _ optionalPointOnRay: inout Vector3,
    _ optionalPointOnSegment: inout Vector3
) -> Float
```

### distanceSqToSegment (4)

```swift title="Declaration"
public func distanceSqToSegment(
    _ v0: Vector3,
    _ v1: Vector3,
    _ optionalPointOnRay: inout Vector3?,
    _ optionalPointOnSegment: inout Vector3?
) -> Float
```

### intersectSphere

```swift title="Declaration"
public func intersectSphere(_ sphere: Sphere, _ target: inout Vector3) -> Vector3?
```

### intersectsSphere

```swift title="Declaration"
public func intersectsSphere(_ sphere: Sphere) -> Bool
```

### distanceToPlane

```swift title="Declaration"
public func distanceToPlane(_ plane: Plane) -> Float?
```

### intersectPlane

```swift title="Declaration"
public func intersectPlane(_ plane: Plane, _ target: inout Vector3) -> Vector3?
```

### intersectsPlane

```swift title="Declaration"
public func intersectsPlane(_ plane: Plane) -> Bool
```

### intersectBox

```swift title="Declaration"
public func intersectBox(_ box: Box3, _ target: inout Vector3) -> Vector3?
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box3) -> Bool
```

### intersectTriangle

```swift title="Declaration"
public func intersectTriangle(
    _ a: Vector3,
    _ b: Vector3,
    _ c: Vector3,
    _ backfaceCulling: Bool,
    _ target: inout Vector3
) -> Vector3?
```

### applyMatrix4

```swift title="Declaration"
public mutating func applyMatrix4(_ matrix4: Matrix4) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ ray: Ray) -> Bool
```

### clone

```swift title="Declaration"
public func clone() -> Ray
```

Defined in `Sources/ThreeMath/Ray.swift` and module `ThreeMath`.

