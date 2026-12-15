---
title: "Spherical"
sidebar_label: "Spherical"
description: "A point in 3D space represented with spherical coordinates."
---

```swift title="Declaration"
public struct Spherical: Sendable, Equatable, Hashable
```

A point in 3D space represented with spherical coordinates.

```js
const spherical = new THREE.Spherical( 10, Math.PI / 4, Math.PI / 2 );
const v = new THREE.Vector3().setFromSpherical( spherical );
```

```swift
let spherical = Spherical(10, .pi / 4, .pi / 2)
let v = Vector3().setFromSpherical(spherical)
```

## Initializers

### init

```swift title="Declaration"
public init(_ radius: Float = 1, _ phi: Float = 0, _ theta: Float = 0)
```

## Properties

### radius

```swift title="Declaration"
public var radius: Float
```

The Euclidean distance from the point to the origin.

### phi

```swift title="Declaration"
public var phi: Float
```

The polar angle in radians from the y axis.

### theta

```swift title="Declaration"
public var theta: Float
```

The azimuthal angle in radians around the y axis.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ radius: Float, _ phi: Float, _ theta: Float) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ other: Spherical) -> Self
```

### makeSafe

```swift title="Declaration"
public mutating func makeSafe() -> Self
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
public func clone() -> Spherical
```

Defined in `Sources/ThreeMath/Spherical.swift` and module `ThreeMath`.

