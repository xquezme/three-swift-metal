---
title: "SphericalHarmonics3"
sidebar_label: "SphericalHarmonics3"
description: "A third-order spherical harmonics expansion used for light probes."
---

```swift title="Declaration"
public struct SphericalHarmonics3: Sendable, Equatable, Hashable
```

A third-order spherical harmonics expansion used for light probes.

```js
const sh = new THREE.SphericalHarmonics3();
sh.coefficients[ 0 ].set( 1, 0, 0 );
const radiance = sh.getAt( new THREE.Vector3( 0, 1, 0 ), new THREE.Vector3() );
```

```swift
var sh = SphericalHarmonics3()
sh.coefficients[0].set(1, 0, 0)
var radiance = Vector3()
sh.getAt(Vector3(0, 1, 0), &radiance)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### isSphericalHarmonics3

```swift title="Declaration"
public var isSphericalHarmonics3: Bool
```

The type flag corresponding to Three.js `isSphericalHarmonics3`.

### coefficients

```swift title="Declaration"
public var coefficients: [Vector3]
```

The nine SH coefficients.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ coefficients: [Vector3]) -> Self
```

### zero

```swift title="Declaration"
public mutating func zero() -> Self
```

### getAt

```swift title="Declaration"
public func getAt(_ normal: Vector3, _ target: inout Vector3) -> Vector3
```

### getIrradianceAt

```swift title="Declaration"
public func getIrradianceAt(_ normal: Vector3, _ target: inout Vector3) -> Vector3
```

### add

```swift title="Declaration"
public mutating func add(_ sh: SphericalHarmonics3) -> Self
```

### addScaledSH

```swift title="Declaration"
public mutating func addScaledSH(_ sh: SphericalHarmonics3, _ s: CGFloat) -> Self
```

### scale

```swift title="Declaration"
public mutating func scale(_ s: CGFloat) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ sh: SphericalHarmonics3, _ alpha: CGFloat) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ sh: SphericalHarmonics3) -> Bool
```

### copy

```swift title="Declaration"
public mutating func copy(_ sh: SphericalHarmonics3) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> SphericalHarmonics3
```

### fromArray

```swift title="Declaration"
public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self
```

### toArray

```swift title="Declaration"
public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat]
```

### toArray (2)

```swift title="Declaration"
public func toArray() -> [CGFloat]
```

### getBasisAt

```swift title="Declaration"
public static func getBasisAt(_ normal: Vector3, _ shBasis: inout [CGFloat])
```

Defined in `Sources/ThreeMath/Noise/SphericalHarmonics3.swift` and module `ThreeMath`.

