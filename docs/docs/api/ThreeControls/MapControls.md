---
title: "MapControls"
sidebar_label: "MapControls"
description: "Controls for transforming a camera over a map from a bird's eye view."
---

```swift title="Declaration"
open class MapControls: OrbitControls
```

Controls for transforming a camera over a map from a bird's eye view.

Shares its implementation with `OrbitControls` but uses a preset for
mouse and touch interaction and disables screen-space panning by default.

- Orbit: Right mouse, or left mouse + ctrl/meta/shift / touch: two-finger rotate.
- Zoom: Middle mouse, or mouse wheel / touch: two-finger spread or squish.
- Pan: Left mouse, or arrow keys / touch: one-finger move.

```js
const controls = new MapControls( camera, renderer.domElement );
controls.update();
```

```swift
let controls = MapControls(camera, host)
controls.update()
```

## Initializers

### init

```swift title="Declaration"
public override init(_ object: Object3D, _ host: (any ControlsHost)? = nil)
```

Creates a map controls instance.

Defined in `Sources/ThreeControls/Navigation/MapControls.swift` and module `ThreeControls`.

