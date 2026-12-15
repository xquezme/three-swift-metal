---
title: "SSAARenderPass"
sidebar_label: "SSAARenderPass"
description: "Re-renders a scene with jittered camera offsets and accumulates the samples."
---

```swift title="Declaration"
open class SSAARenderPass: Pass
```

Re-renders a scene with jittered camera offsets and accumulates the samples.

```js
const ssaaRenderPass = new SSAARenderPass( scene, camera );
ssaaRenderPass.sampleLevel = 3;
composer.addPass( ssaaRenderPass );
```

```swift
let ssaaRenderPass = SSAARenderPass(scene: scene, camera: camera)
ssaaRenderPass.sampleLevel = 3
composer.addPass(ssaaRenderPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    scene: Scene,
    camera: Camera,
    clearColor: Color = Color(0, 0, 0),
    clearAlpha: CGFloat = 0,
)
```

Creates an SSAA render pass.

## Properties

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene to render.

### camera

```swift title="Declaration"
public let camera: Camera
```

The camera used to render the scene.

### sampleLevel

```swift title="Declaration"
public var sampleLevel: Int = 4
```

The sample level. The number of samples is `2^sampleLevel`.

### unbiased

```swift title="Declaration"
public var unbiased: Bool = true
```

Whether sample weights are varied to cancel accumulation rounding.

### stencilBuffer

```swift title="Declaration"
public var stencilBuffer: Bool = false
```

Whether a stencil buffer is requested. The Metal render target has no stencil attachment.

### clearColor

```swift title="Declaration"
public var clearColor: Color
```

The clear color used for each jittered scene render.

### clearAlpha

```swift title="Declaration"
public var clearAlpha: CGFloat
```

The clear alpha used for each jittered scene render.

## Methods

### setSize

```swift title="Declaration"
open override func setSize(width: Int, height: Int)
```

### render

```swift title="Declaration"
open override func render(
    renderer: MetalRenderer,
    writeBuffer: MetalRenderTarget,
    readBuffer: MetalRenderTarget,
    deltaTime: CGFloat,
    maskActive: Bool,
)
```

### dispose

```swift title="Declaration"
open override func dispose()
```

Defined in `Sources/ThreePostprocessing/Passes/SSAARenderPass.swift` and module `ThreePostprocessing`.

