# ASCII Effect

Sphere over a ground plane shown through a cell shader that maps luminance to an ASCII glyph atlas.

- Three.js example: [webgl_effects_ascii](https://threejs.org/examples/webgl_effects_ascii.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let ascii = ShaderPass(shader: asciiShader)
composer.addPass(RenderPass(scene: scene, camera: camera))
composer.addPass(ascii)
```
