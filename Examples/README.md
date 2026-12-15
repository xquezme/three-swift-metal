# Examples

These examples build and run with Swift Package Manager.

- `Showcase/`: macOS app with a physical-material scene, soft shadows, colored lights, and 4× MSAA. It renders an interactive window and can write `assets/hero.png` offscreen.
- `ObjectiveC/`: macOS Objective-C app for the `ThreeObjC` product. It uses the expanded Objective-C facade and can write a PNG with `--render <output.png>`.

```bash
make example-run
make example-render
make example-objc-build
make example-objc-run
make example-objc-render
```
