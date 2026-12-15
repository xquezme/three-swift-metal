---
title: "TorusKnotGeometry"
sidebar_label: "TorusKnotGeometry"
description: "A torus knot whose shape is defined by the coprime integers p and q."
---

```swift title="Declaration"
public final class TorusKnotGeometry: BufferGeometry
```

A torus knot whose shape is defined by the coprime integers `p` and `q`.

```js
const geometry = new THREE.TorusKnotGeometry( 10, 3, 100, 16 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const torusKnot = new THREE.Mesh( geometry, material );
scene.add( torusKnot );
```

```swift
let geometry = TorusKnotGeometry(10, 3, 100, 16)
geometry.computeBoundingSphere()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(
    radius: Float = 1,
    tube: Float = 0.4,
    tubularSegments: Float = 64,
    radialSegments: Float = 8,
    p: Float = 2,
    q: Float = 3
)
```

#### Properties

##### radius

```swift title="Declaration"
public var radius: Float
```

##### tube

```swift title="Declaration"
public var tube: Float
```

##### tubularSegments

```swift title="Declaration"
public var tubularSegments: Float
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: Float
```

##### p

```swift title="Declaration"
public var p: Float
```

##### q

```swift title="Declaration"
public var q: Float
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ radius: Float = 1,
    _ tube: Float = 0.4,
    _ tubularSegments: Float = 64,
    _ radialSegments: Float = 8,
    _ p: Float = 2,
    _ q: Float = 3
)
```

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> TorusKnotGeometry
```

Defined in `Sources/ThreeGeometries/TorusKnotGeometry.swift` and module `ThreeGeometries`.

