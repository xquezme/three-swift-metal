---
title: "DodecahedronGeometry"
sidebar_label: "DodecahedronGeometry"
description: "A geometry for a dodecahedron."
---

```swift title="Declaration"
public final class DodecahedronGeometry: PolyhedronGeometry
```

A geometry for a dodecahedron.

```js
const geometry = new THREE.DodecahedronGeometry();
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const dodecahedron = new THREE.Mesh( geometry, material );
scene.add( dodecahedron );
```

```swift
let geometry = DodecahedronGeometry()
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
public override func clone() -> DodecahedronGeometry
```

## Type Aliases

### Parameters

```swift title="Declaration"
public typealias Parameters = PolyhedronGeometry.Parameters
```

The constructor parameters used to generate the geometry.

Defined in `Sources/ThreeGeometries/Polyhedra/DodecahedronGeometry.swift` and module `ThreeGeometries`.

