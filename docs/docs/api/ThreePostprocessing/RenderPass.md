---
title: "RenderPass"
sidebar_label: "RenderPass"
description: "A post-processing pass that renders a scene with a camera."
---

```swift title="Declaration"
public final class RenderPass: Pass
```

A post-processing pass that renders a scene with a camera.

The pass renders into the read buffer when `renderToScreen` is `false` and into the canvas
when it is `true`, without swapping buffers (`needsSwap` is `false`). Clear color and clear
alpha overrides apply for the duration of the pass and are restored afterwards. A scene
background color still takes precedence over the clear color, as in Three.js.

```js
const renderPass = new RenderPass( scene, camera );
composer.addPass( renderPass );
```

```swift
let renderPass = RenderPass(scene: scene, camera: camera)
composer.addPass(renderPass)
```

The renderer clears color and depth at the start of every scene render, so `clear = false`
cannot preserve the previous contents of the destination buffer. `clearDepth = true` clears
depth before the scene render when a depth attachment is available. When `overrideMaterial`
is set, single-material `Mesh` objects render with that material and their original
materials are restored afterwards; line, point, sprite, and multi-material objects are not
overridden.

## Initializers

### init

```swift title="Declaration"
public init(
    scene: Scene,
    camera: Camera,
    overrideMaterial: Material? = nil,
    clearColor: Color? = nil,
    clearAlpha: CGFloat? = nil,
    clearDepth: Bool = false,
    clear: Bool = true,
)
```

Creates a render pass.

- Parameters:
  - scene: The scene to render.
  - camera: The camera used to render the scene.
  - overrideMaterial: An optional material applied to single-material meshes.
  - clearColor: An optional clear color override.
  - clearAlpha: An optional clear alpha override.
  - clearDepth: Whether to clear depth before rendering. Defaults to `false`.
  - clear: Whether the pass clears before rendering. Defaults to `true`.

## Properties

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene to render.

### camera

```swift title="Declaration"
public var camera: Camera
```

The camera used to render the scene.

### overrideMaterial

```swift title="Declaration"
public var overrideMaterial: Material?
```

The material used for every single-material mesh during the pass, or `nil` to keep the
scene materials.

### clearColor

```swift title="Declaration"
public var clearColor: Color?
```

The clear color used during the pass, or `nil` to keep the renderer clear color.

### clearAlpha

```swift title="Declaration"
public var clearAlpha: CGFloat?
```

The clear alpha used during the pass, or `nil` to keep the renderer clear alpha.

### clearDepth

```swift title="Declaration"
public var clearDepth: Bool
```

Whether to clear the depth attachment before rendering the scene.

## Methods

### render

```swift title="Declaration"
public override func render(
    renderer: MetalRenderer,
    writeBuffer: MetalRenderTarget,
    readBuffer: MetalRenderTarget,
    deltaTime: CGFloat,
    maskActive: Bool,
)
```

Renders the scene into the read buffer or the canvas.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The write buffer; a render pass does not write into it.
  - readBuffer: The buffer receiving the scene render when not rendering to the canvas.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

Defined in `Sources/ThreePostprocessing/Core/RenderPass.swift` and module `ThreePostprocessing`.

