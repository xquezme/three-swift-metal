---
title: "MeshSurfaceSampler"
sidebar_label: "MeshSurfaceSampler"
description: "A surface sampler that picks weighted random points on a mesh."
---

```swift title="Declaration"
open class MeshSurfaceSampler
```

A surface sampler that picks weighted random points on a mesh.

```js
const sampler = new MeshSurfaceSampler( mesh ).build();
sampler.sample( position );
```

```swift
let sampler = MeshSurfaceSampler(mesh).build()
var position = Vector3()
sampler.sample(&position)
```

## Initializers

### init

```swift title="Declaration"
public init(_ mesh: Mesh)
```

## Properties

### geometry

```swift title="Declaration"
public let geometry: BufferGeometry
```

The geometry sampled by this instance.

### randomFunction

```swift title="Declaration"
public var randomFunction: () -> CGFloat
```

The random number generator used for sampling.

### indexAttribute

```swift title="Declaration"
public let indexAttribute: BufferAttribute?
```

The geometry index attribute, if indexed.

### positionAttribute

```swift title="Declaration"
public let positionAttribute: BufferAttribute?
```

The position attribute.

### normalAttribute

```swift title="Declaration"
public let normalAttribute: BufferAttribute?
```

The normal attribute, if present.

### colorAttribute

```swift title="Declaration"
public let colorAttribute: BufferAttribute?
```

The color attribute, if present.

### uvAttribute

```swift title="Declaration"
public let uvAttribute: BufferAttribute?
```

The UV attribute, if present.

### weightAttribute

```swift title="Declaration"
public var weightAttribute: BufferAttribute?
```

The optional per-vertex weight attribute.

### distribution

```swift title="Declaration"
public var distribution: [CGFloat]?
```

The cumulative face weight distribution built by `build()`.

## Methods

### setWeightAttribute

```swift title="Declaration"
public func setWeightAttribute(_ name: String?) -> Self
```

Uses a named geometry attribute to weight the face distribution.

### build

```swift title="Declaration"
public func build() -> Self
```

Builds the cumulative face-weight distribution.

### setRandomGenerator

```swift title="Declaration"
public func setRandomGenerator(_ randomFunction: @escaping () -> CGFloat) -> Self
```

Replaces the random number generator used for sampling.

### sample

```swift title="Declaration"
public func sample(_ targetPosition: inout Vector3) -> Self
```

Samples a point into the target position.

### sample (2)

```swift title="Declaration"
public func sample(_ targetPosition: inout Vector3, _ targetNormal: inout Vector3) -> Self
```

Samples a point and normal into the target values.

### sample (3)

```swift title="Declaration"
public func sample(
    _ targetPosition: inout Vector3,
    _ targetNormal: inout Vector3,
    _ targetColor: inout Color,
) -> Self
```

Samples a point, normal, and color into the target values.

### sample (4)

```swift title="Declaration"
public func sample(
    _ targetPosition: inout Vector3,
    _ targetNormal: inout Vector3,
    _ targetColor: inout Color,
    _ targetUV: inout Vector2,
) -> Self
```

Samples a point, normal, color, and UV into the target values.

Defined in `Sources/ThreeObjects/Meshes/MeshSurfaceSampler.swift` and module `ThreeObjects`.

