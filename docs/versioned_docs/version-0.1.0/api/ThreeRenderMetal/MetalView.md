---
title: "MetalView"
sidebar_label: "MetalView"
description: "A SwiftUI view that hosts a PlatformMetalView and MetalRenderHost."
---

```swift title="Declaration"
public struct MetalView: View
```

A SwiftUI view that hosts a `PlatformMetalView` and `MetalRenderHost`.

The view creates and starts a render host when SwiftUI mounts it. It updates the host's
scene, camera, and callbacks when SwiftUI updates the view, and disposes the host when
SwiftUI removes the view.

```js
// SwiftUI is an Apple platform API. Use MetalView in Swift code.
```

```swift
struct ContentView: View {
    var body: some View {
        MetalView(scene: scene, camera: camera)
    }
}
```

## Initializers

### init

```swift title="Declaration"
public init(
    scene: ThreeObjects.Scene? = nil,
    camera: Camera? = nil,
    parameters: MetalRenderer.Parameters = MetalRenderer.Parameters(antialias: true),
    lifecycle: MetalAppLifecycle? = nil,
    onHostReady: ((MetalRenderHost) -> Void)? = nil,
    onFrame: ((CFTimeInterval) -> Void)? = nil,
    onDisplayTraitsChange: ((MetalDisplayTraits) -> Void)? = nil,
    onMemoryWarning: (() -> Void)? = nil,
    onDisplayConfigurationChange: (() -> Void)? = nil,
    onReduceMotionChange: ((Bool) -> Void)? = nil,
    onError: ((Error) -> Void)? = nil
)
```

Creates a Metal-backed SwiftUI view.

The renderer parameters apply when SwiftUI creates the host.

- Parameters:
  - scene: The scene to render each frame.
  - camera: The camera used to render the scene.
  - parameters: The Metal renderer creation parameters.
  - lifecycle: An optional lifecycle monitor shared with the host.
  - onHostReady: A callback invoked with the host before rendering starts.
  - onFrame: A callback invoked once per frame with the frame timestamp.
  - onDisplayTraitsChange: A callback invoked when display traits change.
  - onMemoryWarning: A callback invoked when the system reports a memory warning.
  - onDisplayConfigurationChange: A callback invoked when the display configuration changes.
  - onReduceMotionChange: A callback invoked when Reduce Motion changes.
  - onError: A callback invoked when the host cannot be created.

## Properties

### body

```swift title="Declaration"
public var body: some View
```

Defined in `Sources/ThreeRenderMetal/MetalView.swift` and module `ThreeRenderMetal`.

