# Iridescence Lamp

Iridescent GLB lamp lit by an HDR equirectangular environment map.

- Three.js example: [webgl_loader_gltf_iridescence](https://threejs.org/examples/webgl_loader_gltf_iridescence.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let gltf = try await GLTFLoader().loadAsync(glbPath)
scene.add(gltf.scene)
scene.environment = hdrTexture
```
