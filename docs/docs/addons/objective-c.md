---
title: Objective-C
sidebar_label: Objective-C
description: Use the ThreeObjC facade from Objective-C code.
sidebar_position: 6
---

`ThreeObjC` provides Objective-C wrappers for math values, scene objects, cameras, lights, geometries, materials, textures, loaders, exporters, controls, animation, audio, helpers, post-processing, and Metal rendering.

## Build a scene

Class names start with `TSW`. Each wrapper uses `@MainActor`.

```js
const geometry = new THREE.BoxGeometry( 1, 1, 1 );
const material = new THREE.MeshStandardMaterial( { color: 0x33ccff } );
const mesh = new THREE.Mesh( geometry, material );
scene.add( mesh );
```

```swift
let geometry = BoxGeometry(1, 1, 1)
let material = MeshStandardMaterial(parameters: .init(color: 0x33ccff))
let mesh = Mesh(geometry: geometry, material: material)
scene.add(mesh)
```

```objectivec
#import <Foundation/Foundation.h>
@import ThreeObjC;

TSWScene *scene = [[TSWScene alloc] init];
TSWBoxGeometry *geometry = [[TSWBoxGeometry alloc] initWithWidth:1 height:1 depth:1];
TSWMeshStandardMaterial *material =
    [[TSWMeshStandardMaterial alloc] initWithColorHex:0x33ccff metalness:0.2 roughness:0.4];
TSWMesh *mesh = [[TSWMesh alloc] initWithGeometry:geometry material:material];
[scene addChild:mesh];
```

## Run the example

The repository includes a macOS Objective-C example package.

```bash
make example-objc-build
make example-objc-run
```

Use `make example-objc-render` to write one PNG and exit. Open the [API Reference](../api/index.md) for the API list.
