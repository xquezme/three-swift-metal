---
title: ThreeGeometries
sidebar_label: ThreeGeometries
description: Buffer geometry and built-in geometry primitives following the Three.js API.
sidebar_position: 8
---
Build position, normal, color, and index buffers with built-in geometry primitives.

## Building geometry

```js
const geometry = new THREE.BufferGeometry();
geometry.setAttribute( 'position', new THREE.Float32BufferAttribute( [ 0, 0, 0, 1, 0, 0, 0, 1, 0 ], 3 ) );
geometry.setIndex( [ 0, 1, 2 ] );
geometry.computeBoundingSphere();
```

```swift
let geometry = BufferGeometry()
geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
geometry.setIndex([0, 1, 2])
geometry.computeBoundingSphere()
```

## Built-in primitives

```js
const box = new THREE.BoxGeometry( 2, 3, 4, 2, 3, 4 );
const sphere = new THREE.SphereGeometry( 1, 32, 16 );
```

```swift
let box = BoxGeometry(2, 3, 4, 2, 3, 4)
let sphere = SphereGeometry(1, 32, 16)
```

## Curve-based geometries

```js
const shape = new THREE.Shape();
shape.moveTo( 0, 0 );
shape.lineTo( 2, 0 );
shape.lineTo( 2, 2 );
const extrude = new THREE.ExtrudeGeometry( shape );
const lathe = new THREE.LatheGeometry();
const tube = new THREE.TubeGeometry();
```

```swift
let shape = Shape()
shape.moveTo(0, 0)
shape.lineTo(2, 0)
shape.lineTo(2, 2)
let extrude = ExtrudeGeometry(shape)
let lathe = LatheGeometry()
let tube = TubeGeometry()
```

`ShapeUtils` and `Earcut` provide contour area checks and polygon triangulation for
shape-based geometries.
