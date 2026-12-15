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

#### Properties

##### radius

```swift title="Declaration"
public var radius: CGFloat
```

##### tube

```swift title="Declaration"
public var tube: CGFloat
```

##### tubularSegments

```swift title="Declaration"
public var tubularSegments: CGFloat
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: CGFloat
```

##### p

```swift title="Declaration"
public var p: CGFloat
```

##### q

```swift title="Declaration"
public var q: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ radius: CGFloat = 1,
    _ tube: CGFloat = 0.4,
    _ tubularSegments: CGFloat = 64,
    _ radialSegments: CGFloat = 8,
    _ p: CGFloat = 2,
    _ q: CGFloat = 3,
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

Defined in `Sources/ThreeGeometries/Primitives/TorusKnotGeometry.swift` and module `ThreeGeometries`.

