---
title: Controls
sidebar_label: Controls
description: Orbit, transform, arcball, drag, and pointer lock controls.
sidebar_position: 3
---

`ThreeControls` moves cameras and objects from pointer, wheel, and key events. Controls do not touch platform UI. Forward `ControlsPointerEvent`, `ControlsWheelEvent`, and `ControlsKeyEvent` values from your view.

## Orbit controls

```js
const controls = new OrbitControls( camera, renderer.domElement );
camera.position.set( 0, 20, 100 );
controls.update();
```

```swift
import ThreeControls

let controls = OrbitControls(camera, host)
camera.position.set(0, 20, 100)
controls.update()
```

## Transform controls

`TransformControls` attaches to a mesh and adds a helper to the scene.

```js
const controls = new TransformControls( camera, renderer.domElement );
scene.add( controls.getHelper() );
controls.attach( mesh );
```

```swift
let controls = TransformControls(camera, host)
scene.add(controls.getHelper())
controls.attach(mesh)
```

## Other controls

| Control | Use |
| --- | --- |
| `OrbitControls` | Orbit, zoom, and pan a camera |
| `TransformControls` | Move, rotate, and scale a selected object |
| `ArcballControls` | Rotate around a pivot with arcball motion |
| `DragControls` | Drag objects across a plane |
| `PointerLockControls` | First-person look and movement |

Open [ThreeControls](../modules/ThreeControls.md) for events and host configuration.
