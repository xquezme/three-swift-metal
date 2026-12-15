# Keyframe Animation

GLB model with keyframe animation tracks, scaled into a sunlit scene and driven by AnimationMixer.

- Three.js example: [webgl_animation_keyframes](https://threejs.org/examples/webgl_animation_keyframes.html)
- Swift source: `Examples/Gallery/Sources/GalleryCore/`
- Preview: `snapshot.png`

```swift
let mixer = AnimationMixer(model)
mixer.clipAction(clip).play()
scene.add(model)
```
