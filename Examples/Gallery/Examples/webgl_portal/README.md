# Recursive Portal

Two portals render each other through reflected cameras and Metal render targets.

- Three.js example: [webgl_portal](https://threejs.org/examples/webgl_portal.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
renderer.setRenderTarget(target)
renderer.render(scene, portalCamera)
renderer.setRenderTarget(nil)
```
