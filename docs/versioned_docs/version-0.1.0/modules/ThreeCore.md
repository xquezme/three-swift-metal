---
title: ThreeCore
sidebar_label: ThreeCore
description: Core primitives, scene-graph base classes, buffer attributes, render targets, and loader base types.
sidebar_position: 3
---
Use core primitives, scene-graph base classes, buffer attributes, render targets, and loader base types.

## Scene graph

```js
const scene = new THREE.Object3D();
const child = new THREE.Object3D();
scene.add( child );
child.position.set( 1, 2, 3 );
```

```swift
let scene = Object3D()
let child = Object3D()
scene.add(child)
child.position.set(1, 2, 3)
```

## Buffer attributes

```js
const attribute = new THREE.Float32BufferAttribute( [ 0, 0, 0, 1, 0, 0 ], 3 );
attribute.setY( 0, 2 );
```

```swift
let attribute = Float32BufferAttribute([0, 0, 0, 1, 0, 0], 3)
attribute.setY(0, 2)
```

## Raycasting

```js
const raycaster = new THREE.Raycaster( origin, new THREE.Vector3( 0, 0, - 1 ) );
const hits = raycaster.intersectObject( object );
```

```swift
let raycaster = Raycaster(origin, Vector3(0, 0, -1))
let hits = raycaster.intersectObject(object)
```
