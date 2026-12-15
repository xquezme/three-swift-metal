---
title: "OctahedronGeometry"
sidebar_label: "OctahedronGeometry"
description: "A geometry for an octahedron."
---

```swift title="Declaration"
public final class OctahedronGeometry: PolyhedronGeometry
```

A geometry for an octahedron.

```js
const geometry = new THREE.OctahedronGeometry();
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const octahedron = new THREE.Mesh( geometry, material );
scene.add( octahedron );
```

```swift
let geometry = OctahedronGeometry()
geometry.computeBoundingSphere()
```

## Initializers

### init

```swift title="Declaration"
public init(_ radius: CGFloat = 1, _ detail: Int = 0)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> OctahedronGeometry
```

## Type Aliases

### Parameters

```swift title="Declaration"
public typealias Parameters = PolyhedronGeometry.Parameters
```

The constructor parameters used to generate the geometry.

Defined in `Sources/ThreeGeometries/Polyhedra/OctahedronGeometry.swift` and module `ThreeGeometries`.

