# Unreal Bloom

Animated GLB model rendered through EffectComposer with UnrealBloomPass and OutputPass.

- Three.js example: [webgl_postprocessing_unreal_bloom](https://threejs.org/examples/webgl_postprocessing_unreal_bloom.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let composer = try EffectComposer(renderer: renderer)
composer.addPass(RenderPass(scene: scene, camera: camera))
composer.addPass(UnrealBloomPass(resolution: Vector2(800, 500), strength: 1.5, radius: 0.4, threshold: 0.85))
```
