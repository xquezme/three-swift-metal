---
title: ThreeControls
sidebar_label: ThreeControls
description: Camera and object interaction controls over platform-neutral pointer events.
sidebar_position: 13
---
Camera and object interaction controls following the Three.js add-on
controls. Controls do not touch platform UI. The application forwards
`ControlsPointerEvent`, `ControlsWheelEvent`, and `ControlsKeyEvent` values to
explicit handler methods, and a `ControlsHost` supplies viewport bounds, cursor
state, pointer capture, and pointer lock.

## Transform controls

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

## Arcball controls

```js
const controls = new ArcballControls( camera, renderer.domElement, scene );
controls.target.set( 0, 0, 0 );
controls.saveState();
```

```swift
let controls = ArcballControls(camera, host, scene)
controls.target.set(0, 0, 0)
controls.saveState()
```

## Orbit controls

```js
const controls = new OrbitControls( camera, renderer.domElement );
camera.position.set( 0, 20, 100 );
controls.update();
```

```swift
let controls = OrbitControls(camera, host)
camera.position.set(0, 20, 100)
controls.update()
```

## Drag controls

```js
const controls = new DragControls( objects, camera, renderer.domElement );
controls.addEventListener( 'dragstart', function ( event ) {
	event.object.material.emissive.set( 0xaaaaaa );
} );
```

```swift
let controls = DragControls(objects, camera, host)
controls.addEventListener("dragstart") { event in
    let object = event.value("object", as: Object3D.self)
}
```

## Pointer lock controls

```js
const controls = new PointerLockControls( camera, document.body );
controls.addEventListener( 'lock', function () {
	menu.style.display = 'none';
} );
```

```swift
let controls = PointerLockControls(camera, host)
controls.addEventListener("lock") { event in
    // update menu visibility
}
```
