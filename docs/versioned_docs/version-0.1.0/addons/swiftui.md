---
title: SwiftUI
sidebar_label: SwiftUI
description: Host a live ThreeSwift scene in a SwiftUI view with MetalView.
sidebar_position: 5
---

`MetalView` hosts a `PlatformMetalView` and `MetalRenderHost` in SwiftUI. The view is part of `ThreeRenderMetal`; no separate SwiftUI module is required.

## Show a scene

Create a scene and a camera. Pass both to `MetalView`. SwiftUI starts the render host when the view appears.

```js
// SwiftUI is an Apple platform API. Use MetalView in Swift code.
```

```swift
import SwiftUI
import ThreeSwift

struct ContentView: View {
    private let scene = Scene()
    private let camera = PerspectiveCamera(60, 1, 0.1, 100)

    var body: some View {
        MetalView(scene: scene, camera: camera)
            .ignoresSafeArea()
    }
}
```

## Use callbacks

`MetalView` accepts callbacks for host setup, frames, display changes, memory warnings, Reduce Motion, and errors.

```js
// Use Swift callbacks to observe frames and display changes.
```

```swift
MetalView(
    scene: scene,
    camera: camera,
    onHostReady: { host in
        host.renderer.shadowMap.enabled = true
    },
    onFrame: { _ in
        camera.rotation.y += 0.01
    },
    onError: { error in
        print(error.localizedDescription)
    }
)
```

## Lifecycle

| Event | Result |
| --- | --- |
| SwiftUI mounts the view | The host starts rendering |
| State changes | The host receives the new scene, camera, and callbacks |
| SwiftUI removes the view | The host disposes its GPU resources |

Open [ThreeRenderMetal](../modules/ThreeRenderMetal.md) for renderer features and native Metal options.
