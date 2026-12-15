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

## Properties

### radius

```swift title="Declaration"
public var radius: CGFloat
```

The Euclidean distance from the point to the origin.

### phi

```swift title="Declaration"
public var phi: CGFloat
```

The polar angle in radians from the y axis.

### theta

```swift title="Declaration"
public var theta: CGFloat
```

The azimuthal angle in radians around the y axis.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ radius: CGFloat, _ phi: CGFloat, _ theta: CGFloat) -> Self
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
public mutating func setFromCartesianCoords(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Spherical
```

Defined in `Sources/ThreeMath/Math/Spherical.swift` and module `ThreeMath`.

