# Examples

Ten Three.js examples migrated to ThreeSwift. The `Examples/Gallery` SwiftUI app hosts every scene with Observation.

## Keyframe Animation

GLB model with keyframe animation tracks, scaled into a sunlit scene and driven by AnimationMixer.

![Keyframe Animation preview](/img/examples/webgl_animation_keyframes.png)

- Three.js: [webgl_animation_keyframes](https://threejs.org/examples/webgl_animation_keyframes.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_animation_keyframes.html
```

```swift
let mixer = AnimationMixer(model)
mixer.clipAction(clip).play()
scene.add(model)
```

## ASCII Effect

Sphere over a ground plane shown through a cell shader that maps luminance to an ASCII glyph atlas.

![ASCII Effect preview](/img/examples/webgl_effects_ascii.png)

- Three.js: [webgl_effects_ascii](https://threejs.org/examples/webgl_effects_ascii.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_effects_ascii.html
```

```swift
let ascii = ShaderPass(shader: asciiShader)
composer.addPass(RenderPass(scene: scene, camera: camera))
composer.addPass(ascii)
```

## Interactive Cubes

Two thousand colored cubes with orbiting camera and raycast emissive highlighting, built with ThreeDSL scene builders and factories.

![Interactive Cubes preview](/img/examples/webgl_interactive_cubes.png)

- Three.js: [webgl_interactive_cubes](https://threejs.org/examples/webgl_interactive_cubes.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_interactive_cubes.html
```

```swift
let geometry = BufferGeometry.box(width: 1, height: 1, depth: 1)
let object = Mesh(geometry: geometry) {
    .lambert(color: randomColor)
}
.position(x: x, y: y, z: z)
.rotation(x: rotationX, y: rotationY, z: rotationZ)
.scale(x: scaleX, y: scaleY, z: scaleZ)
```

## Spotlight

Lucy PLY model on a shadowed plane under a shadow-casting spotlight with a projected texture.

![Spotlight preview](/img/examples/webgl_lights_spotlight.png)

- Three.js: [webgl_lights_spotlight](https://threejs.org/examples/webgl_lights_spotlight.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_lights_spotlight.html
```

```swift
let spotLight = SpotLight(0xffffff, 100, 0, Float.pi / 6, 1, 2)
spotLight.map = map
spotLight.castShadow = true
scene.add(spotLight)
```

## Collada Skinning

Stormtrooper Collada scene loaded with ColladaLoader, animated by AnimationMixer over a grid floor.

![Collada Skinning preview](/img/examples/webgl_loader_collada_skinning.png)

- Three.js: [webgl_loader_collada_skinning](https://threejs.org/examples/webgl_loader_collada_skinning.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_loader_collada_skinning.html
```

```swift
let collada = try await ColladaLoader().loadAsync(daePath)
scene.add(collada.scene)
let mixer = AnimationMixer(collada.scene)
```

## Iridescence Lamp

Iridescent GLB lamp lit by an HDR equirectangular environment map.

![Iridescence Lamp preview](/img/examples/webgl_loader_gltf_iridescence.png)

- Three.js: [webgl_loader_gltf_iridescence](https://threejs.org/examples/webgl_loader_gltf_iridescence.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_loader_gltf_iridescence.html
```

```swift
let gltf = try await GLTFLoader().loadAsync(glbPath)
scene.add(gltf.scene)
scene.environment = hdrTexture
```

## UltraHDR Texture

Rough metal torus knot lit by an equirectangular HDR environment.

![UltraHDR Texture preview](/img/examples/webgl_loader_texture_ultrahdr.png)

- Three.js: [webgl_loader_texture_ultrahdr](https://threejs.org/examples/webgl_loader_texture_ultrahdr.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_loader_texture_ultrahdr.html
```

```swift
let torus = Mesh(TorusKnotGeometry(1, 0.4, 128, 128, 1, 3), MeshStandardMaterial(parameters: .init(roughness: 0.25, metalness: 0.75)))
scene.add(torus)
```

## Pointer Lock Game

First-person scene with displaced floor geometry, 500 colored boxes, hemisphere light, and fog.

![Pointer Lock Game preview](/img/examples/misc_controls_pointerlock.png)

- Three.js: [misc_controls_pointerlock](https://threejs.org/examples/misc_controls_pointerlock.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/misc_controls_pointerlock.html
```

```swift
let floor = Mesh(floorGeometry, MeshBasicMaterial(parameters: .init(vertexColors: true, color: 0xffffff)))
scene.add(floor)
```

## Recursive Portal

Two portals render each other through reflected cameras and Metal render targets.

![Recursive Portal preview](/img/examples/webgl_portal.png)

- Three.js: [webgl_portal](https://threejs.org/examples/webgl_portal.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_portal.html
```

```swift
renderer.setRenderTarget(target)
renderer.render(scene, portalCamera)
renderer.setRenderTarget(nil)
```

## Unreal Bloom

Animated GLB model rendered through EffectComposer with UnrealBloomPass and OutputPass.

![Unreal Bloom preview](/img/examples/webgl_postprocessing_unreal_bloom.png)

- Three.js: [webgl_postprocessing_unreal_bloom](https://threejs.org/examples/webgl_postprocessing_unreal_bloom.html)
- Swift: [`Examples/Gallery`](https://github.com/xquezme/three-swift/tree/main/Examples/Gallery)

```js
// https://threejs.org/examples/webgl_postprocessing_unreal_bloom.html
```

```swift
let composer = try EffectComposer(renderer: renderer)
composer.addPass(RenderPass(scene: scene, camera: camera))
composer.addPass(UnrealBloomPass(resolution: Vector2(800, 500), strength: 1.5, radius: 0.4, threshold: 0.85))
```
