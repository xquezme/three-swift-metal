---
title: Getting Started
sidebar_label: Getting Started
description: Install ThreeSwift, build a first scene, and follow the main-actor rule.
sidebar_position: 1
---

import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

ThreeSwift is an independent Swift package for Apple platforms that migrated the Three.js API. It uses Metal as the only renderer. It keeps the Three.js class API and adds Swift value-type math and an optional result-builder layer.

## Requirements

- iOS 18+, macOS 15+, tvOS 18+, or visionOS 2+
- Swift 6.2+ and Xcode 26+
- A Metal-capable device for rendering

## Install

<Tabs>
<TabItem value="spm" label="Swift Package Manager" default>

Add the package to `Package.swift`:

```text
dependencies: [
    .package(url: "https://github.com/xquezme/three-swift.git", from: "0.1.0")
]
```

Import `ThreeSwift` for the full API. Import one module, such as `ThreeMath`, for a smaller dependency set.

</TabItem>
<TabItem value="xcode" label="Xcode">

1. Open **File > Add Package Dependencies**.
2. Enter `https://github.com/xquezme/three-swift`.
3. Select the package products that your target uses.
4. Add `import ThreeSwift` to your source file.

</TabItem>
</Tabs>

## First scene

Create a scene, a camera, and a mesh. Render the scene with `MetalRenderer`.

```js
import * as THREE from 'three';

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry = new THREE.BoxGeometry(1, 1, 1);
const material = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh = new THREE.Mesh(geometry, material);

scene.add(mesh);
camera.position.z = 5;

const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setSize(1280, 720);
renderer.render(scene, camera);
```

```typescript
import * as THREE from 'three';

const scene: THREE.Scene = new THREE.Scene();
const camera: THREE.PerspectiveCamera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry: THREE.BoxGeometry = new THREE.BoxGeometry(1, 1, 1);
const material: THREE.MeshStandardMaterial = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh: THREE.Mesh = new THREE.Mesh(geometry, material);

scene.add(mesh);
camera.position.z = 5;

const renderer: THREE.WebGLRenderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setSize(1280, 720);
renderer.render(scene, camera);
```

```swift
import ThreeSwift

@MainActor
func makeScene(canvas: MetalCanvas) throws {
    let scene = Scene()
    let camera = PerspectiveCamera(75, 16.0 / 9.0, 0.1, 1000)
    let geometry = BoxGeometry(1, 1, 1)
    let material = MeshStandardMaterial(parameters: .init(color: 0x00ff00))
    let mesh = Mesh(geometry: geometry, material: material)

    scene.add(mesh)
    camera.position.z = 5

    let renderer = try MetalRenderer(canvas: canvas, parameters: .init(antialias: true))
    renderer.setSize(width: 1280, height: 720)
    renderer.render(scene, camera)
}
```

Pass constructor options in a `Parameters` struct with the `parameters:` label. `MetalRenderer` replaces `WebGLRenderer`. It accepts a `MetalCanvas`: a `CAMetalLayer` wrapper, an `MTKView` wrapper, or an `OffscreenMetalCanvas` for headless rendering. Angles use radians. Coordinates are right-handed and Y-up. Matrices are column-major.

## Show the scene in SwiftUI

Use `MetalView` to host the renderer. The view is part of `ThreeRenderMetal`.

```js
// SwiftUI is an Apple platform API. Use MetalView in Swift code.
```

```swift
import SwiftUI
import ThreeSwift

struct ContentView: View {
    private let scene = Scene()
    private let camera = PerspectiveCamera(60, 1, 0.1, 100)

    var body: some View {
        MetalView(scene: scene, camera: camera)
            .ignoresSafeArea()
    }
}
```

## Main-actor rule

Scene graph nodes, geometries, materials, textures, renderers, loaders, controls, and animation mixers use `@MainActor`. Mark functions and types that construct or change scene objects with `@MainActor`. Use `await MainActor.run { ... }` to switch to the main actor. Math value types such as `Vector3`, `Matrix4`, `Color`, and `MathUtils` are `Sendable` structs.

```js
function buildScene() {
  const scene = new THREE.Scene();
  const mesh = new THREE.Mesh(
    new THREE.BoxGeometry(1, 1, 1),
    new THREE.MeshStandardMaterial()
  );
  scene.add(mesh);
  return scene;
}
```

```swift
@MainActor
func buildScene() -> Scene {
    let scene = Scene()
    let mesh = Mesh(
        geometry: BoxGeometry(1, 1, 1),
        material: MeshStandardMaterial()
    )
    scene.add(mesh)
    return scene
}
```

:::note
Use `MetalRenderer(offscreenWidth:height:)` for image export. Use `readPixels()` or `readRenderTargetPixels(_:)` to read image data.
:::
