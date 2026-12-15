# UltraHDR Texture

Rough metal torus knot lit by an equirectangular HDR environment.

- Three.js example: [webgl_loader_texture_ultrahdr](https://threejs.org/examples/webgl_loader_texture_ultrahdr.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let torus = Mesh(TorusKnotGeometry(1, 0.4, 128, 128, 1, 3), MeshStandardMaterial(parameters: .init(roughness: 0.25, metalness: 0.75)))
scene.add(torus)
```
