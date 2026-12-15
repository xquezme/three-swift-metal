# Collada Skinning

Stormtrooper Collada scene loaded with ColladaLoader, animated by AnimationMixer over a grid floor.

- Three.js example: [webgl_loader_collada_skinning](https://threejs.org/examples/webgl_loader_collada_skinning.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let collada = try await ColladaLoader().loadAsync(daePath)
scene.add(collada.scene)
let mixer = AnimationMixer(collada.scene)
```
