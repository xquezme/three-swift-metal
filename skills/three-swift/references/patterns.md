# Translation patterns

## Scenes and actors

Every mutable scene object is `@MainActor`. Put scene creation and mutation in a `@MainActor` function, type, or task; math value types cross actor boundaries freely.

```swift
@MainActor
func buildScene() -> Scene {
    let scene = Scene()
    let mesh = Mesh(
        geometry: BoxGeometry(1, 1, 1),
        material: MeshStandardMaterial(parameters: .init(color: 0x00ff00))
    )
    scene.add(mesh)
    return scene
}
```

## Mutating vectors and matrices

Math types are `Sendable` structs, not references. A `let` vector cannot be mutated, and assigning a vector copies it. Mutating methods return `Self` and are `@discardableResult`, preserving Three.js call chains.

```js
mesh.position.set(0, 1, 0);
mesh.position.add(new THREE.Vector3(1, 0, 0));
```

```swift
mesh.position.set(0, 1, 0)
mesh.position.add(Vector3(1, 0, 0))
```

Use a local copy when the node property is read-only in context:

```swift
var position = mesh.position
position.set(0, 1, 0)
position.add(Vector3(1, 0, 0))
mesh.position = position
```

## Material parameters

JS constructor objects become nested `Parameters` structs; defaults are identical to Three.js.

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

## Enums and constants

Three.js integer/string constants map to Swift enums, with top-level compatibility constants available for line-by-line translations.

```js
material.side = THREE.DoubleSide;
renderer.outputColorSpace = THREE.SRGBColorSpace;
```

```swift
material.side = DoubleSide      // or material.side = .double
renderer.outputColorSpace = SRGBColorSpace
```

## Renderer

`WebGLRenderer` becomes `MetalRenderer`. The constructor takes a `MetalCanvas`: a `CAMetalLayer` wrapper, an `MTKView` wrapper, or an offscreen canvas.

```swift
@MainActor
func draw(canvas: CAMetalLayer) throws {
    let renderer = MetalRenderer(canvas: canvas, parameters: .init(antialias: true))
    renderer.setSize(width: 1280, height: 720)
    renderer.render(scene, camera)
}
```

## Loaders

Loaders that perform I/O are `async` in ThreeSwift. The callback form (`load(url:onLoad:onProgress:onError:)`) is also available where the Three.js API defines it.

```js
const gltf = await loader.loadAsync('models/duck.glb');
scene.add(gltf.scene);
```

```swift
let gltf = try await loader.loadAsync("models/duck.glb")
scene.add(gltf.scene)
```

## Events

`EventDispatcher` uses typed event names and closures; listeners receive the event object and are removed with the same listener token.

```swift
let listener = mesh.addEventListener("dispose") { event in
    // handle event
}
```
