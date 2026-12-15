---
title: "RenderStats"
sidebar_label: "RenderStats"
description: "Statistics for one scene render."
---

```swift title="Declaration"
public final class RenderStats: ObjectStats
```

Statistics for one scene render.

```js
const stats = new RenderStats( 'scene:f1', scene, camera, null );
```

```swift
let stats = RenderStats(uid: "scene:f1", scene: scene, camera: camera, renderTarget: nil)
```

## Initializers

### init

```swift title="Declaration"
public init(uid: String, scene: Scene?, camera: Camera?, renderTarget: RenderTarget?)
```

Creates render statistics.

## Properties

### scene

```swift title="Declaration"
public let scene: Scene?
```

The rendered scene.

### camera

```swift title="Declaration"
public let camera: Camera?
```

The active camera.

### renderTarget

```swift title="Declaration"
public let renderTarget: RenderTarget?
```

The render target, or nil for the screen.

### isRenderStats

```swift title="Declaration"
public override var isRenderStats: Bool
```

Whether these statistics describe a render call.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

