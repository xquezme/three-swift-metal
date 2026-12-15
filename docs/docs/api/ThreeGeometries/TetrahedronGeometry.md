---
title: "TetrahedronGeometry"
sidebar_label: "TetrahedronGeometry"
description: "A geometry for a tetrahedron."
---

```swift title="Declaration"
public final class TetrahedronGeometry: PolyhedronGeometry
```

A geometry for a tetrahedron.

```js
const geometry = new THREE.TetrahedronGeometry();
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const tetrahedron = new THREE.Mesh( geometry, material );
scene.add( tetrahedron );
```

```swift
let geometry = TetrahedronGeometry()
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
public override func clone() -> TetrahedronGeometry
```

## Type Aliases

### Parameters

```swift title="Declaration"
public typealias Parameters = PolyhedronGeometry.Parameters
```

The constructor parameters used to generate the geometry.

Defined in `Sources/ThreeGeometries/Polyhedra/TetrahedronGeometry.swift` and module `ThreeGeometries`.

