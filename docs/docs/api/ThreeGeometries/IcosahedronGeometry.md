---
title: "IcosahedronGeometry"
sidebar_label: "IcosahedronGeometry"
description: "A geometry for an icosahedron."
---

```swift title="Declaration"
public final class IcosahedronGeometry: PolyhedronGeometry
```

A geometry for an icosahedron.

```js
const geometry = new THREE.IcosahedronGeometry();
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const icosahedron = new THREE.Mesh( geometry, material );
scene.add( icosahedron );
```

```swift
let geometry = IcosahedronGeometry()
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
public override func clone() -> IcosahedronGeometry
```

## Type Aliases

### Parameters

```swift title="Declaration"
public typealias Parameters = PolyhedronGeometry.Parameters
```

The constructor parameters used to generate the geometry.

Defined in `Sources/ThreeGeometries/Polyhedra/IcosahedronGeometry.swift` and module `ThreeGeometries`.

