---
title: "EffectComposer"
sidebar_label: "EffectComposer"
description: "Manages a chain of post-processing passes that produce the final frame."
---

```swift title="Declaration"
public final class EffectComposer
```

Manages a chain of post-processing passes that produce the final frame.

Passes run in the order they are added or inserted. The last enabled pass renders to the
canvas unless `renderToScreen` is `false`. The composer owns two internal render targets
and swaps them between passes as passes request through `Pass/needsSwap`.

```js
const composer = new EffectComposer( renderer );
const renderPass = new RenderPass( scene, camera );
composer.addPass( renderPass );
const shaderPass = new ShaderPass( CopyShader );
composer.addPass( shaderPass );
composer.render();
```

```swift
let composer = try EffectComposer(renderer: renderer)
let renderPass = RenderPass(scene: scene, camera: camera)
composer.addPass(renderPass)
let shaderPass = ShaderPass(shader: .copy)
composer.addPass(shaderPass)
composer.render()
```

## Initializers

### init

```swift title="Declaration"
public init(
    renderer: MetalRenderer,
    renderTarget: MetalRenderTarget? = nil,
    sampleCount: Int? = nil,
) throws(MetalRenderError)
```

Creates a composer with two internal render targets.

When `renderTarget` is `nil`, the buffers use the renderer canvas dimensions and pixel
format (falling back to `.bgra8Unorm_srgb` for unsupported canvas formats) with a
`.depth32Float` depth attachment and the requested MSAA sample count. When a target is
supplied, its dimensions, pixel format, depth format, mipmap setting, and sample count are
used for both buffers.

- Parameters:
  - renderer: The renderer used to execute passes.
  - renderTarget: An optional template render target for the internal buffers.
  - sampleCount: The MSAA sample count for internally created buffers. Defaults to `1`,
    or to the template target's sample count when `renderTarget` is supplied. A value that
    differs from the template target's sample count throws
    `MetalRenderError.invalidRenderTarget`.
- Throws: `MetalRenderError` when the internal render targets cannot be created.

## Properties

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

The renderer executing the pass chain.

### renderTarget1

```swift title="Declaration"
public var renderTarget1: MetalRenderTarget
```

The first internal render target.

### renderTarget2

```swift title="Declaration"
public var renderTarget2: MetalRenderTarget
```

The second internal render target.

### writeBuffer

```swift title="Declaration"
public var writeBuffer: MetalRenderTarget
```

The buffer passes usually write their result into.

### readBuffer

```swift title="Declaration"
public var readBuffer: MetalRenderTarget
```

The buffer holding the result of the previous pass.

### renderToScreen

```swift title="Declaration"
public var renderToScreen: Bool = true
```

Whether the final pass renders to the canvas instead of an internal buffer.
Defaults to `true`.

### passes

```swift title="Declaration"
public var passes: [Pass] = []
```

The ordered pass chain.

## Methods

### swapBuffers

```swift title="Declaration"
public func swapBuffers()
```

Swaps the read and write buffers.

### addPass

```swift title="Declaration"
public func addPass(_ pass: Pass)
```

Adds a pass to the end of the chain and sets its size to the effective buffer size.

- Parameter pass: The pass to add.

### insertPass

```swift title="Declaration"
public func insertPass(_ pass: Pass, _ index: Int)
```

Inserts a pass at the given index and sets its size to the effective buffer size.

- Parameters:
  - pass: The pass to insert.
  - index: The position in the chain; values past the end append the pass.

### removePass

```swift title="Declaration"
public func removePass(_ pass: Pass)
```

Removes the given pass from the chain.

- Parameter pass: The pass to remove.

### isLastEnabledPass

```swift title="Declaration"
public func isLastEnabledPass(_ passIndex: Int) -> Bool
```

Returns whether the pass at the given index is the last enabled pass in the chain.

- Parameter passIndex: The index of the pass to test.
- Returns: `true` when no later pass in the chain is enabled.

### render

```swift title="Declaration"
public func render(deltaTime: CGFloat? = nil)
```

Runs all enabled passes and restores the renderer's active render target.

- Parameter deltaTime: The elapsed time in seconds. When `nil`, the composer computes the
  delta from its internal timer.

### reset

```swift title="Declaration"
public func reset(_ renderTarget: MetalRenderTarget? = nil)
```

Disposes the internal render targets and recreates them.

When `renderTarget` is `nil`, the buffers are recreated at the renderer canvas size with
a pixel ratio of `1`. When a target is supplied, it becomes the first buffer and a new
matching buffer becomes the second. Passes are not resized or disposed.

- Parameter renderTarget: An optional replacement render target.

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

Resizes the internal render targets and every pass in the chain.

The effective buffer size is the logical size multiplied by `setPixelRatio(_:)`.

- Parameters:
  - width: The logical width in pixels.
  - height: The logical height in pixels.

### setPixelRatio

```swift title="Declaration"
public func setPixelRatio(_ pixelRatio: CGFloat)
```

Sets the device pixel ratio and resizes the internal render targets and passes.

- Parameter pixelRatio: The ratio applied to the logical composer size.

### dispose

```swift title="Declaration"
public func dispose()
```

Disposes the two internal render targets.

As in Three.js, passes are owned by the caller and are not disposed by the composer.

Defined in `Sources/ThreePostprocessing/Core/EffectComposer.swift` and module `ThreePostprocessing`.

