---
title: "ShapeGeometry"
sidebar_label: "ShapeGeometry"
description: "Creates a one-sided polygonal geometry from one or more path shapes."
---

```swift title="Declaration"
public final class ShapeGeometry: BufferGeometry
```

Creates a one-sided polygonal geometry from one or more path shapes.

```js
const arcShape = new THREE.Shape()
	.moveTo( 5, 1 )
	.absarc( 1, 1, 4, 0, Math.PI * 2, false );

const geometry = new THREE.ShapeGeometry( arcShape );
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00, side: THREE.DoubleSide } );
const mesh = new THREE.Mesh( geometry, material );
scene.add( mesh );
```

```swift
let arcShape = Shape()
arcShape.moveTo(5, 1)
arcShape.absarc(1, 1, 4, 0, .pi * 2, false)

let geometry = ShapeGeometry(arcShape)
geometry.computeBoundingBox()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(shapes: [Shape] = [], curveSegments: Float = 12)
```

#### Properties

##### shapes

```swift title="Declaration"
public var shapes: [Shape]
```

The shapes used to generate the geometry.

##### curveSegments

```swift title="Declaration"
public var curveSegments: Float
```

The number of curve segments per shape.

## Initializers

### init

```swift title="Declaration"
public convenience init(_ shapes: [Shape]? = nil, _ curveSegments: Float = 12)
```

Creates a shape geometry from an array of shapes.

### init (2)

```swift title="Declaration"
public convenience init(_ shape: Shape, _ curveSegments: Float = 12)
```

Creates a shape geometry from a single shape.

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
public override func clone() -> ShapeGeometry
```

Defined in `Sources/ThreeGeometries/ShapeGeometry.swift` and module `ThreeGeometries`.

