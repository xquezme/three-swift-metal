---
title: ThreeHelpers
sidebar_label: ThreeHelpers
description: Scene-graph helpers for axes, grids, bounds, lights, cameras, and skeletons.
sidebar_position: 12
---
Show axes, grids, bounds, lights, cameras, and skeletons with scene helpers.

## Axes and grids

```js
const axes = new THREE.AxesHelper( 5 );
const grid = new THREE.GridHelper( 10, 10 );
scene.add( axes, grid );
```

```swift
let axes = AxesHelper(5)
let grid = GridHelper(10, 10)
scene.add(axes, grid)
```

## Bounds and planes

```js
const box = new THREE.BoxHelper( mesh, 0xffff00 );
const plane = new THREE.PlaneHelper( new THREE.Plane( new THREE.Vector3( 0, 1, 0 ), 0 ), 1 );
scene.add( box, plane );
```

```swift
let box = BoxHelper(mesh, 0xffff00)
let plane = PlaneHelper(Plane(Vector3(0, 1, 0), 0), 1)
scene.add(box, plane)
```

## Lights, cameras, and skeletons

```js
const lightHelper = new THREE.PointLightHelper( pointLight, 1 );
const cameraHelper = new THREE.CameraHelper( camera );
const skeletonHelper = new THREE.SkeletonHelper( skinnedMesh );
scene.add( lightHelper, cameraHelper, skeletonHelper );
```

```swift
let lightHelper = PointLightHelper(pointLight, 1)
let cameraHelper = CameraHelper(camera)
let skeletonHelper = SkeletonHelper(skinnedMesh)
scene.add(lightHelper, cameraHelper, skeletonHelper)
```
