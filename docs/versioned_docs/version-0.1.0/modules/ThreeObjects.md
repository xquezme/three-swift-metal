---
title: ThreeObjects
sidebar_label: ThreeObjects
description: Scene graph objects, cameras, lights, instancing, and batching following the Three.js API.
sidebar_position: 9
---
Build scenes with meshes, lines, points, sprites, cameras, lights, instancing, and batching.

## Scene graph

```js
const scene = new THREE.Scene();
const mesh = new THREE.Mesh( new THREE.BoxGeometry( 1, 1, 1 ), new THREE.MeshBasicMaterial() );
scene.add( mesh );
```

```swift
let scene = Scene()
let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
scene.add(mesh)
```

## Cameras

```js
const camera = new THREE.PerspectiveCamera( 50, 16 / 9, 0.1, 2000 );
scene.add( camera );
```

```swift
let camera = PerspectiveCamera(50, 16 / 9, 0.1, 2000)
scene.add(camera)
```

## Lights and shadows

```js
const directionalLight = new THREE.DirectionalLight( 0xffffff, 0.5 );
directionalLight.position.set( 1, 2, 3 );
directionalLight.castShadow = true;
scene.add( directionalLight );
```

```swift
let directionalLight = DirectionalLight(0xffffff, 0.5)
directionalLight.position.set(1, 2, 3)
directionalLight.castShadow = true
scene.add(directionalLight)
```

## Instancing

```js
const instanced = new THREE.InstancedMesh( geometry, material, 100 );
instanced.setMatrixAt( 0, matrix );
instanced.instanceMatrix.needsUpdate = true;
```

```swift
let instanced = InstancedMesh(geometry, material, 100)
instanced.setMatrixAt(0, matrix)
instanced.instanceMatrix.needsUpdate = true
```

`InstancedMesh` stores a local transform and optional RGB color per instance; the Metal renderer
draws all instances in one instanced draw and reads the per-instance buffers when their versions
change.

## Batching

```js
const batched = new THREE.BatchedMesh( 100, 5000, 10000, material );
const geometryId = batched.addGeometry( geometry );
const instanceId = batched.addInstance( geometryId );
batched.setMatrixAt( instanceId, matrix );
```

```swift
let batched = BatchedMesh(100, 5000, 10000, material)
let geometryId = try batched.addGeometry(geometry)
let instanceId = try batched.addInstance(geometryId)
try batched.setMatrixAt(instanceId, matrix)
```

`BatchedMesh` pools vertex and index buffers for multiple geometries and instances. The Metal
renderer draws the active instances with per-instance transforms, RGBA colors, visibility, frustum
culling, sorting, and shadow casting.
