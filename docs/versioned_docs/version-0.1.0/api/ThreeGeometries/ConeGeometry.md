---
title: "ConeGeometry"
sidebar_label: "ConeGeometry"
description: "A geometry for a cone."
---

```swift title="Declaration"
public final class ConeGeometry: CylinderGeometry
```

A geometry for a cone.

```js
const geometry = new THREE.ConeGeometry( 5, 20, 32 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const cone = new THREE.Mesh( geometry, material );
scene.add( cone );
```

```swift
let geometry = ConeGeometry(5, 20, 32)
geometry.computeBoundingBox()
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ radius: Float = 1,
    _ height: Float = 1,
    _ radialSegments: Float = 32,
    _ heightSegments: Float = 1,
    _ openEnded: Bool = false,
    _ thetaStart: Float = 0,
    _ thetaLength: Float = .pi * 2
)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> ConeGeometry
```

## Type Aliases

### Parameters

```swift title="Declaration"
public typealias Parameters = CylinderGeometry.Parameters
```

The constructor parameters used to generate the geometry.

Defined in `Sources/ThreeGeometries/ConeGeometry.swift` and module `ThreeGeometries`.

