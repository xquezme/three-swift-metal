---
title: ThreeDSL
sidebar_label: ThreeDSL
description: Optional result-builder layer for building ThreeSwift scenes.
sidebar_position: 18
---
`ThreeDSL` is an optional result-builder layer for Three.swift. It builds ordinary
`ThreeObjects` instances through `Scene`, `Group`, and `Mesh` initializers, chainable
node and scene modifiers, and geometry, material, light, and helper factories.
Material factories accept class `Parameters` values to preserve every material option.
The class API never depends on this module.

## Building a scene

```js
const scene = new THREE.Scene();

const cube = new THREE.Mesh(
  new THREE.BoxGeometry( 1, 1, 1 ),
  new THREE.MeshStandardMaterial( { color: 0x00ff00, roughness: 0.5 } )
);
cube.position.set( 0, 0.5, 0 );
cube.castShadow = true;
scene.add( cube );

const cluster = new THREE.Group();
cluster.name = 'cluster';
for ( let i = 0; i < 3; i ++ ) {
  const sphere = new THREE.Mesh(
    new THREE.SphereGeometry( 0.25, 32, 16 ),
    new THREE.MeshLambertMaterial( { color: 0x3366ff } )
  );
  sphere.name = 'sphere-' + i;
  sphere.position.set( i - 1, 1, 0 );
  cluster.add( sphere );
}
scene.add( cluster );

const camera = new THREE.PerspectiveCamera( 50, 1.5, 0.1, 100 );
camera.position.set( 0, 2, 5 );
scene.add( camera );
```

```swift
import ThreeDSL
import ThreeObjects

let scene = Scene {
    Mesh(
        geometry: .box(1, 1, 1),
        material: .standard(color: 0x00ff00, roughness: 0.5)
    )
    .position(x: 0, y: 0.5, z: 0)
    .castShadow()

    Group {
        for index in 0..<3 {
            Mesh(geometry: .sphere(radius: 0.25), material: .lambert(color: 0x3366ff))
                .name("sphere-\(index)")
                .position(x: Float(index) - 1, y: 1, z: 0)
        }
    }
    .name("cluster")

    Object3D.perspectiveCamera(fov: 50, aspect: 1.5, near: 0.1, far: 100)
        .position(x: 0, y: 2, z: 5)
}
```

## Factories and builders

Geometry factories are static helpers on `BufferGeometry`, material factories are static
helpers on `Material`, and materials can be supplied through a trailing result builder:

```js
const mesh = new THREE.Mesh(
  new THREE.BoxGeometry( 1, 1, 1 ),
  new THREE.MeshStandardMaterial( { color: 0x00ff00 } )
);
```

```swift
let mesh = Mesh(geometry: .box()) {
    .standard(color: 0x00ff00)
}
```
