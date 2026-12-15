# Pointer Lock Game

First-person scene with displaced floor geometry, 500 colored boxes, hemisphere light, and fog.

- Three.js example: [misc_controls_pointerlock](https://threejs.org/examples/misc_controls_pointerlock.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let floor = Mesh(floorGeometry, MeshBasicMaterial(parameters: .init(vertexColors: true, color: 0xffffff)))
scene.add(floor)
```
