---
title: Migration Guide
sidebar_label: Migration Guide
description: A step-by-step translation guide for moving Three.js code to ThreeSwift.
sidebar_position: 2
---
ThreeSwift keeps the Three.js class API. Most code keeps the same structure. This guide follows the common translation order: imports, type names, parameter structs, math values, constants, renderer, loaders, events, buffers, shaders, and concurrency. Defaults and units match Three.js unless this guide notes a platform change.

## 1. Replace imports

Use `import ThreeSwift` for the umbrella module. Import one module, such as `ThreeMath`, when you need only that module. The package has no JavaScript runtime. Each class comes from the Swift package.

```js
import * as THREE from 'three';

const scene = new THREE.Scene();
const clock = new THREE.Clock();
```

```swift
import ThreeSwift

@MainActor
func makeScene() {
    let scene = Scene()
    let clock = Clock()
}
```

## 2. Keep class and method names

Type names stay the same (`Scene`, `Mesh`, `PerspectiveCamera`, `BufferGeometry`, `MeshStandardMaterial`, and others). Remove `new`. Constructors that take a geometry and material use labeled arguments. Math initializers stay positional and keep the Three.js argument order.

```js
const camera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const box = new THREE.Mesh(
  new THREE.BoxGeometry(1, 1, 1),
  new THREE.MeshNormalMaterial()
);
```

```swift
let camera = PerspectiveCamera(75, 16.0 / 9.0, 0.1, 1000)
let box = Mesh(
    geometry: BoxGeometry(1, 1, 1),
    material: MeshNormalMaterial()
)
```

Method base names stay the same. Methods that return `this` in Three.js become `@discardableResult` mutating methods that return `Self`. Call chains work without temporary variables. JavaScript getters and setters become Swift properties. JavaScript `null` and `undefined` become optionals.

## 3. Translate parameters objects

JavaScript option objects become nested `Parameters` structs passed with the `parameters:` label. Defaults match Three.js. Swift extensions may add labeled convenience initializers. The Three.js API uses `parameters: .init(...)`.

```js
const material = new THREE.MeshStandardMaterial({
  color: 0x2194ce,
  roughness: 0.4,
  metalness: 0.1,
  transparent: true,
  opacity: 0.9,
});
```

```swift
let material = MeshStandardMaterial(parameters: .init(
    color: 0x2194ce,
    roughness: 0.4,
    metalness: 0.1,
    transparent: true,
    opacity: 0.9
))
```

## 4. Treat math as value types

`Vector3`, `Matrix4`, `Color`, `Quaternion`, `Euler`, and other math types are `Sendable` structs with Float32 simd values. A vector assignment copies the value. It does not share a reference like a JavaScript object. Use `var` for local values that change. Mutating methods return `Self` and are `@discardableResult`. Use `copy` to write a local vector back to a node:

```js
mesh.position.set(0, 1, 0);
mesh.position.add(new THREE.Vector3(1, 0, 0));
camera.position.z = 5;

const offset = new THREE.Vector3(1, 0, 0);
offset.add(new THREE.Vector3(0, 0, 1));
mesh.position.copy(offset);
```

```swift
mesh.position.set(0, 1, 0)
mesh.position.add(Vector3(1, 0, 0))
camera.position.z = 5

var offset = Vector3(1, 0, 0)
offset.add(Vector3(0, 0, 1))
mesh.position.copy(offset)
```

`let a = mesh.position` makes a copy. Changing `a` does not change the node. Change the property directly, or call `mesh.position.copy(a)` after you edit a `var`. Angles use radians. Use `MathUtils.degToRad` and `MathUtils.radToDeg` for conversion. Matrices use column-major order and the same `elements` order. `applyMatrix4` and `applyQuaternion` change the value in place.

## 5. Map enums and constants

JavaScript string and number constants become Swift enums and top-level compatibility constants with the same names. Both refer to the same values.

```js
material.side = THREE.DoubleSide;
renderer.outputColorSpace = THREE.SRGBColorSpace;
texture.minFilter = THREE.LinearFilter;
```

```swift
material.side = DoubleSide      // or material.side = .double
renderer.outputColorSpace = SRGBColorSpace
texture.minFilter = LinearFilter
```

## 6. Replace WebGLRenderer with MetalRenderer

`MetalRenderer` replaces `WebGLRenderer`. `NodeMetalRenderer` replaces `WebGPURenderer`. `ThreeSwift` provides migration typealiases, so old names compile. Use the Metal names in new code. `MetalRenderer` takes a `MetalCanvas` and a `Parameters` struct. `MetalCanvas` wraps a `CAMetalLayer` or an `MTKView`, or uses `OffscreenMetalCanvas` for headless rendering. There is no DOM canvas or WebGL context type.

```js
const canvas = document.querySelector('canvas');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setSize(1280, 720);
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.render(scene, camera);
```

```swift
@MainActor
func draw(canvas: CAMetalLayer, scene: Scene, camera: Camera) throws {
    let renderer = MetalRenderer(canvas: canvas, parameters: .init(antialias: true))
    renderer.setSize(width: 1280, height: 720)
    renderer.outputColorSpace = SRGBColorSpace
    renderer.render(scene, camera)
}
```

Renderer platform differences: `Line` and `LineSegments` draw at 1 pixel. Use `Line2` for wider lines. Maximum point size depends on the device. `powerPreference` is ignored. `forceContextLoss()` does nothing because there is no WebGL context. `renderer.setAnimationLoop` uses a `CADisplayLink` loop with an injectable scheduler for tests.

## 7. Await async loaders

Loaders that use I/O are `async` in ThreeSwift. Use `try await loader.loadAsync(url)` and handle errors with `do`/`catch`. Errors are `ThreeError.loader(String)` or a loader-specific error. The callback form `load(url:onLoad:onProgress:onError:)` exists where the Three.js API defines it. Loaders complete on the main actor. Networking uses `URLSession`. The Swift API has no `fetch` or `XMLHttpRequest`.

```js
const gltf = await loader.loadAsync('models/duck.glb');
scene.add(gltf.scene);
```

```swift
@MainActor
func loadModel(_ loader: GLTFLoader, into scene: Scene) async {
    do {
        let gltf = try await loader.loadAsync("models/duck.glb")
        scene.add(gltf.scene)
    } catch {
        print("Failed to load model: \(error)")
    }
}
```

## 8. Register events with EventDispatcher

Event names match Three.js. `EventDispatcher` uses typed event names and closures. `addEventListener` returns a listener token. `removeEventListener` removes the listener. Remove each closure you add. Do not rely on the dispatcher outliving the subscriber.

```js
function onDispose(event) {
  // handle event
}
mesh.addEventListener('dispose', onDispose);
mesh.removeEventListener('dispose', onDispose);
```

```swift
let listener = mesh.addEventListener("dispose") { event in
    // handle event
}
mesh.removeEventListener("dispose", listener)
```

## 9. Convert arrays and buffer attributes

JavaScript typed arrays become Swift arrays or typed storage in `BufferAttribute`. The item size stays explicit. `setAttribute` and `getAttribute` keep their Three.js names. Geometry payloads are `Sendable` value types. You can prepare them off the main actor and pass them back.

```js
const geometry = new THREE.BufferGeometry();
const positions = new Float32Array([
  0, 0, 0,
  1, 0, 0,
  0, 1, 0,
]);
geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3));
```

```swift
let geometry = BufferGeometry()
let positions: [Float] = [
    0, 0, 0,
    1, 0, 0,
    0, 1, 0,
]
geometry.setAttribute("position", BufferAttribute(positions, 3))
```

## 10. Translate shaders

Use a built-in material before you write GLSL. Built-in materials cover most scenes. Construct `MeshBasicMaterial`, `MeshStandardMaterial`, or another built-in material with matching parameters. The renderer selects the built-in Metal shader variant.

### ShaderMaterial

`ShaderMaterial` and `RawShaderMaterial` accept the same GLSL uniforms and defines as Three.js. `ThreeShaderTranspiler` translates the GLSL ES 3.00 subset used by Three.js. Built-in uniforms such as `modelViewMatrix`, `projectionMatrix`, `position`, and `uv` keep their Three.js names. `gl_FragColor`, `gl_FragData`, `texture2D`, `texture`, and varyings become Metal equivalents. Precision qualifiers are ignored. Implicit integer and float conversions become explicit. `onBeforeCompile` and `customProgramCacheKey` work as in Three.js.

```js
const material = new THREE.ShaderMaterial({
  uniforms: {
    time: { value: 0 },
  },
  vertexShader: `
    varying vec2 vUv;
    void main() {
      vUv = uv;
      gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
    }
  `,
  fragmentShader: `
    uniform float time;
    varying vec2 vUv;
    void main() {
      gl_FragColor = vec4(vUv, sin(time), 1.0);
    }
  `,
});
```

```swift
let material = ShaderMaterial(parameters: .init(
    uniforms: [
        "time": .init(value: 0),
    ],
    vertexShader: """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """,
    fragmentShader: """
        uniform float time;
        varying vec2 vUv;
        void main() {
            gl_FragColor = vec4(vUv, sin(time), 1.0);
        }
        """
))
```

Unsupported constructs fail with a diagnostic. The diagnostic includes the source location and a caret snippet. Shader compile failures throw `ThreeError.shaderCompilation(material:defines:message:)`.

### MetalShaderMaterial

`MetalShaderMaterial` accepts native Metal Shading Language source and a uniform dictionary. Use it when a GLSL shader is outside the translator subset or when you migration a shader by hand. Use the same color rules: uniform colors use linear-sRGB working space. Mark sRGB textures with `colorSpace = SRGBColorSpace`. The fragment epilogue applies tone mapping and output color space unless `toneMapped = false`.

```js
const material = new THREE.ShaderMaterial({
  uniforms: {
    color: { value: new THREE.Color(0xff0000) },
  },
  vertexShader: `
    void main() {
      gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
    }
  `,
  fragmentShader: `
    uniform vec3 color;
    void main() {
      gl_FragColor = vec4(color, 1.0);
    }
  `,
});
```

```swift
let material = MetalShaderMaterial(
    uniforms: ["color": Color(0xff0000)],
    vertexShader: """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexOut {
            float4 position [[position]];
        };

        vertex VertexOut vertexMain(uint vertexID [[vertex_id]],
                                    constant float3 *positions [[buffer(0)]]) {
            VertexOut out;
            out.position = float4(positions[vertexID], 1.0);
            return out;
        }
        """,
    fragmentShader: """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexOut {
            float4 position [[position]];
        };

        fragment float4 fragmentMain(VertexOut in [[stage_in]],
                                     constant float3 &color [[buffer(1)]]) {
            return float4(color, 1.0);
        }
        """
)
```

## 11. Account for strict concurrency

Three.js uses a single event loop and changes scene objects from callbacks. Swift 6 strict concurrency makes isolation explicit. Each mutable scene object is `@MainActor`. Math value types are `Sendable`. Build and change scenes in `@MainActor` functions or types, or use `await MainActor.run { ... }`. Background work uses `nonisolated` functions or `Task.detached` with `Sendable` payloads. Apply results on the main actor. Keep scene objects on the main actor.

```js
function configureMesh(mesh, scene) {
  mesh.position.set(0, 1, 0);
  scene.add(mesh);
}
```

```swift
@MainActor
func configureMesh(_ mesh: Mesh, in scene: Scene) {
    mesh.position.set(0, 1, 0)
    scene.add(mesh)
}

// Call from nonisolated code with:
// await MainActor.run { configureMesh(mesh, in: scene) }
```

ThreeSwift has no DOM, WebGL, Web Audio, or WebXR APIs. Browser-only calls map to Apple equivalents or do not apply. `HTMLCanvasElement`, `ImageBitmap`, and `HTMLImageElement` map to `MetalCanvas` and `ImageSource`. `AudioContext` maps to `ThreeAudio` over AVFoundation. Video textures use `VideoTexture` over `AVPlayerItemVideoOutput`.

## Checklist

- Build the code with `swift build -Xswiftc -warnings-as-errors`.
- Check that the scene graph, property defaults, and units match the Three.js snippet.
- Await each loader and handle errors with `do`/`catch`.
- Check the translated behavior against the original scene.
- Remove browser-only APIs: `document`, `window`, `HTMLCanvasElement`, and `WebGL*`.
