---
title: Add-ons
sidebar_label: Add-ons
description: Loaders, exporters, controls, animation, audio, helpers, post-processing, and platform hosts.
sidebar_position: 4
---

Three.js add-ons are Swift modules in ThreeSwift. Each add-on uses the class API and ships in its own target. Import only the add-on that your app uses.

| Add-on | Module | Start here |
| --- | --- | --- |
| Loaders | `ThreeLoaders` | [Loaders](loaders.md) |
| Exporters | `ThreeExporters` | [ThreeExporters](../modules/ThreeExporters.md) |
| Post-processing | `ThreePostprocessing` | [Post-processing](postprocessing.md) |
| Controls | `ThreeControls` | [Controls](controls.md) |
| Animation | `ThreeAnimation` | [ThreeAnimation](../modules/ThreeAnimation.md) |
| Audio | `ThreeAudio` | [ThreeAudio](../modules/ThreeAudio.md) |
| Helpers | `ThreeHelpers` | [ThreeHelpers](../modules/ThreeHelpers.md) |
| Curves and geometry generators | `ThreeCurves`, `ThreeGeometries` | [ThreeGeometries](../modules/ThreeGeometries.md) |
| Node materials | `ThreeNodes` | [ThreeNodes](../modules/ThreeNodes.md) |
| SwiftUI host | `ThreeRenderMetal` | [SwiftUI hosting](swiftui.md) |
| Objective-C facade | `ThreeObjC` | [Objective-C](objective-c.md) |

## Use an add-on

Add the module import to the scene code. Add-ons keep Three.js class names.

```js
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';

const controls = new OrbitControls( camera, renderer.domElement );
controls.update();
```

```swift
import ThreeControls
import ThreeRenderMetal

let controls = OrbitControls(camera, host)
controls.update()
```

:::tip
Open [Modules](../modules/index.md) to compare target dependencies. Open the [API Reference](../api/index.md) to list every public type.
:::
