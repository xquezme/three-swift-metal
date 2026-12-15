---
title: "Cylindrical"
sidebar_label: "Cylindrical"
description: "A point in 3D space represented with cylindrical coordinates."
---

```swift title="Declaration"
public struct Cylindrical: Sendable, Equatable, Hashable
```

A point in 3D space represented with cylindrical coordinates.

```js
const cylindrical = new THREE.Cylindrical( 10, Math.PI / 8, 20 );
const v = new THREE.Vector3().setFromCylindrical( cylindrical );
```

```swift
let cylindrical = Cylindrical(10, .pi / 8, 20)
let v = Vector3().setFromCylindrical(cylindrical)
```

## Initializers

### init

```swift title="Declaration"
public init(_ radius: Float = 1, _ theta: Float = 0, _ y: Float = 0)
```

## Properties

### radius

```swift title="Declaration"
public var radius: Float
```

The distance from the origin to the point in the x-z plane.

### theta

```swift title="Declaration"
public var theta: Float
```

The counterclockwise angle in radians from the positive z axis.

### y

```swift title="Declaration"
public var y: Float
```

The height above the x-z plane.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ radius: Float, _ theta: Float, _ y: Float) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ other: Cylindrical) -> Self
```

### setFromVector3

```swift title="Declaration"
public mutating func setFromVector3(_ v: Vector3) -> Self
```

### setFromCartesianCoords

```swift title="Declaration"
public mutating func setFromCartesianCoords(_ x: Float, _ y: Float, _ z: Float) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Cylindrical
```

Defined in `Sources/ThreeMath/Cylindrical.swift` and module `ThreeMath`.

