# Spotlight

Lucy PLY model on a shadowed plane under a shadow-casting spotlight with a projected texture.

- Three.js example: [webgl_lights_spotlight](https://threejs.org/examples/webgl_lights_spotlight.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let spotLight = SpotLight(0xffffff, 100, 0, Float.pi / 6, 1, 2)
spotLight.map = map
spotLight.castShadow = true
scene.add(spotLight)
```
