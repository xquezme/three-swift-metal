# Interactive Cubes

Two thousand colored cubes with orbiting camera and raycast emissive highlighting, using ThreeDSL scene builders and factories.

- Three.js example: [webgl_interactive_cubes](https://threejs.org/examples/webgl_interactive_cubes.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let geometry = BufferGeometry.box(width: 1, height: 1, depth: 1)
let object = Mesh(geometry: geometry) {
    .lambert(color: randomColor)
}
.position(x: x, y: y, z: z)
.rotation(x: rotationX, y: rotationY, z: rotationZ)
.scale(x: scaleX, y: scaleY, z: scaleZ)
```
